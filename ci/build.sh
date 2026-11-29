#!/bin/bash
# Runs inside archlinux:base-devel with the repository at /pkg.
# Updates the PKGBUILD to archlinuxcn's version, builds it when the release
# lacks that package (or FORCE=1), and makes a one-package pacman repo in out/.
set -euo pipefail
pacman -Syu --noconfirm --needed git pacman-contrib go gtk4 webkitgtk-6.0 >/dev/null
useradd -m builder
owner=$(stat -c %u:%g /pkg)
chown -R builder: /pkg
trap 'chown -R "$owner" /pkg' EXIT
cd /pkg
su builder -c 'bash ci/update.sh' > /tmp/ver
. <(grep -E '^(pkgname|pkgver|pkgrel)=' PKGBUILD)
file="$pkgname-$pkgver-$pkgrel-$(uname -m).pkg.tar.zst"
echo "package: $file"
if [[ ${FORCE:-0} != 1 ]] && grep -qxF "$file" released.txt 2>/dev/null; then
  echo "already released"; exit 0
fi
su builder -c 'makepkg -f --noconfirm --nocheck'
rm -rf out; mkdir out
mv "$file" out/
repo-add out/magpie-gtk4.db.tar.gz "out/$file"
# release assets cannot be symlinks
for f in db files; do rm -f "out/magpie-gtk4.$f"; cp "out/magpie-gtk4.$f.tar.gz" "out/magpie-gtk4.$f"; done
ls -la out
