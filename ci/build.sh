#!/bin/bash
# Runs inside archlinux:base-devel with the repository at /pkg.
# For every directory with a PKGBUILD: moves pkgver to what nvchecker.toml
# finds upstream, builds what the [insmtr] database lacks (everything with
# FORCE=1), and leaves the new packages and database in out/.
set -euo pipefail
: "${REPO_URL:?}"   # https://github.com/<owner>/<repo>/releases/download/repo
db=insmtr
pacman -Syu --noconfirm --needed git pacman-contrib nvchecker jq sudo >/dev/null
useradd -m builder
echo 'builder ALL=(ALL) NOPASSWD: /usr/bin/pacman' > /etc/sudoers.d/builder
owner=$(stat -c %u:%g /pkg)
trap 'chown -R "$owner" /pkg' EXIT
cd /pkg
rm -rf out changed keep.txt; mkdir out
# build outside /pkg: Go would find its .git, which builder does not own
as_builder() { su builder -c "export BUILDDIR=/home/builder/build; $1"; }

# the repository as published, so a package can depend on another of its
if curl -fsSL "$REPO_URL/$db.db.tar.gz" -o "out/$db.db.tar.gz"; then
  curl -fsSL "$REPO_URL/$db.files.tar.gz" -o "out/$db.files.tar.gz" || true
  printf '\n[%s]\nSigLevel = Optional TrustAll\nServer = %s\n' "$db" "$REPO_URL" >> /etc/pacman.conf
  pacman -Sy >/dev/null
else
  rm -f "out/$db.db.tar.gz"
fi
in_db() { [[ -f out/$db.db.tar.gz ]] && tar -xzOf "out/$db.db.tar.gz" --wildcards '*/desc' | grep -qxF "$1"; }

keys=$(mktemp)
[[ -n ${GITHUB_TOKEN:-} ]] && printf '[keys]\ngithub = "%s"\n' "$GITHUB_TOKEN" > "$keys"
nvchecker -c nvchecker.toml -k "$keys" || echo "nvchecker reported errors; packages it found nothing for keep their version" >&2
rm -f "$keys"

built=(); names=()
for dir in */; do
  dir=${dir%/}
  [[ -f $dir/PKGBUILD ]] || continue
  chown -R builder: "$dir"
  new=$(jq -r --arg p "$dir" '.data[$p].version // empty' /tmp/newver.json 2>/dev/null || true)
  cur=$(sed -n 's/^pkgver=//p' "$dir/PKGBUILD")
  if [[ -n $new && ! $new =~ ^[A-Za-z0-9._+]+$ ]]; then
    echo "$dir: upstream version '$new' is not a pkgver, skipped" >&2
  elif [[ -n $new && $(vercmp "$new" "$cur") -gt 0 ]]; then
    echo "$dir: $cur -> $new"
    as_builder "cd '$dir' && sed -i -e 's/^pkgver=.*/pkgver=$new/' -e 's/^pkgrel=.*/pkgrel=1/' PKGBUILD"
    [[ -x $dir/update.sh ]] && as_builder "cd '$dir' && ./update.sh '$new'"
    as_builder "cd '$dir' && updpkgsums"
  fi
  as_builder "cd '$dir' && makepkg --printsrcinfo > .SRCINFO"
  mapfile -t -O "${#names[@]}" names < <(sed -n 's/^pkgname = //p' "$dir/.SRCINFO")
  mapfile -t files < <(as_builder "cd '$dir' && makepkg --packagelist" | xargs -n1 basename)
  need=${FORCE:-0}
  for f in "${files[@]}"; do in_db "$f" || need=1; done
  if [[ $need != 1 ]]; then echo "$dir: in the repository"; continue; fi
  echo "$dir: building ${files[*]}"
  as_builder "cd '$dir' && makepkg -fs --noconfirm --nocheck"
  for f in "${files[@]}"; do mv "$dir/$f" out/; built+=("out/$f"); done
done

(( ${#built[@]} )) && repo-add "out/$db.db.tar.gz" "${built[@]}" && touch changed
# a package whose directory is gone leaves the repository
if [[ -f out/$db.db.tar.gz ]]; then
  for n in $(tar -xzOf "out/$db.db.tar.gz" --wildcards '*/desc' | awk '/^%NAME%$/{getline; print}'); do
    printf '%s\n' "${names[@]}" | grep -qxF "$n" || { repo-remove "out/$db.db.tar.gz" "$n"; touch changed; }
  done
  tar -xzOf "out/$db.db.tar.gz" --wildcards '*/desc' | awk '/^%FILENAME%$/{getline; print}' > keep.txt
  # release assets cannot be symlinks
  for f in db files; do
    rm -f "out/$db.$f"
    [[ -f out/$db.$f.tar.gz ]] && cp "out/$db.$f.tar.gz" "out/$db.$f"
  done
fi
ls -la out
