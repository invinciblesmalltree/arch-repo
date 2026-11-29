#!/bin/bash
# Follow archlinuxcn's magpie: its version, and its no-auto-update.patch.
# Prints the version this PKGBUILD now builds. Run as a user with updpkgsums.
set -euo pipefail
cd "$(dirname "$0")/.."
cn=https://raw.githubusercontent.com/archlinuxcn/repo/master/archlinuxcn/magpie
new=$(curl -fsSL "$cn/PKGBUILD" | sed -n 's/^pkgver=//p')
cur=$(sed -n 's/^pkgver=//p' PKGBUILD)
[[ $new =~ ^[0-9][0-9.]*$ ]] || { echo "unexpected archlinuxcn pkgver: $new" >&2; exit 1; }
if [[ $new != "$cur" && $(vercmp "$new" "$cur") -gt 0 ]]; then
  sed -i -e "s/^pkgver=.*/pkgver=$new/" -e "s/^pkgrel=.*/pkgrel=1/" PKGBUILD
  curl -fsSL "$cn/no-auto-update.patch" -o no-auto-update.patch
  echo "updated $cur -> $new" >&2
fi
updpkgsums >&2
makepkg --printsrcinfo > .SRCINFO
sed -n 's/^pkgver=//p' PKGBUILD
