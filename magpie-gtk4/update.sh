#!/bin/bash
# Run by ci/build.sh after pkgver moved to $1: take archlinuxcn's patch for it.
set -euo pipefail
curl -fsSL https://raw.githubusercontent.com/archlinuxcn/repo/master/archlinuxcn/magpie/no-auto-update.patch -o no-auto-update.patch
