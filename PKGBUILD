# Maintainer: invinciblesmalltree <https://github.com/invinciblesmalltree>
# Based on archlinuxcn/magpie by Gavin Luo <lunt.luo@gmail.com>
#
# The same source and version as archlinuxcn's magpie, built against GTK 4 and
# WebKitGTK 6.0 (Wails v3's default stack) instead of GTK 3 and WebKitGTK 4.1,
# with WebKit's PreferPageRenderingUpdatesNear60FPS turned off, so the UI
# follows the display's refresh rate instead of 60 fps.
# https://github.com/yetone/magpie/issues/8116

pkgname=magpie-gtk4
_pkgname=magpie
pkgver=0.1.5069
pkgrel=1
pkgdesc='One place to pick every AI coding agent model (GTK4 build, follows the display refresh rate)'
arch=('x86_64' 'aarch64')
url='https://usemagpie.ai'
license=('MIT')
depends=('gtk4' 'webkitgtk-6.0')
makedepends=('go')
provides=("magpie=$pkgver")
conflicts=('magpie' 'magpie-bin' 'magpie-git')
options=('!debug')
source=("$_pkgname-$pkgver.tar.gz::https://github.com/yetone/magpie/archive/refs/tags/v$pkgver.tar.gz"
        no-auto-update.patch
        native-refresh.patch)
sha256sums=('aa26d7a41ba890ee82a0fe81d2e9bf7f64be6892bc25cbe836776f85c0b9a69e'
            'bc210da9950142064c1f360fbc263aff99bca67a6ee031c7de5afad0ddc37a06'
            '08bd831240e33d8c3cf395ad5c50b4280ebfc947902cd7c0747d7b66f48cb670')

prepare() {
  cd "$_pkgname-$pkgver"
  export GOPATH="$srcdir"
  patch -Np1 -i ../no-auto-update.patch
  go mod download -modcacherw

  # A copy of the Wails module the release pins, with the Near60 patch,
  # used in place of the module cache's.
  local wails
  wails=$(go list -m -f '{{.Dir}}' github.com/wailsapp/wails/v3)
  rm -rf "$srcdir/wails"
  cp -r "$wails" "$srcdir/wails"
  chmod -R u+w "$srcdir/wails"
  patch -d "$srcdir/wails" -Np1 -i "$srcdir/native-refresh.patch"
  go mod edit -replace "github.com/wailsapp/wails/v3=$srcdir/wails"
}

build() {
  cd "$_pkgname-$pkgver"
  export GOPATH="$srcdir"
  export GOFLAGS="-buildmode=pie -trimpath -mod=readonly -modcacherw"
  export CGO_CFLAGS="$CFLAGS"
  export CGO_LDFLAGS="$LDFLAGS"
  # no gtk3 tag: Wails v3 builds on GTK 4 and WebKitGTK 6.0
  go build -tags 'production' \
    -ldflags "-s -w -X main.version=v$pkgver -extldflags \"$LDFLAGS\"" \
    -o "$_pkgname" .
}

package() {
  cd "$_pkgname-$pkgver"
  install -Dm755 "$_pkgname" "$pkgdir/usr/bin/$_pkgname"
  install -Dm644 build/icon/magpie.svg \
    "$pkgdir/usr/share/icons/hicolor/scalable/apps/$_pkgname.svg"
  install -Dm644 LICENSE "$pkgdir/usr/share/licenses/$pkgname/LICENSE"
  install -d "$pkgdir/usr/share/applications"
  # GTK 4's window class is the application id, org.wails.magpie
  cat > "$pkgdir/usr/share/applications/$_pkgname.desktop" <<DESKTOP
[Desktop Entry]
Type=Application
Name=magpie
Comment=Every agent's model. One place.
Exec=$_pkgname %u
Icon=$_pkgname
StartupWMClass=org.wails.magpie
Categories=Development;Utility;
MimeType=x-scheme-handler/magpie;
Terminal=false
DESKTOP
}
