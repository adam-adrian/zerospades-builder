# Maintainer: Adam Adrian <4.adam.adrian@gmail.com>

_pkgbase=zerospades
pkgname=${_pkgbase}-git
pkgver=0.0.9.r0.g0000000
pkgrel=1
pkgdesc="Compatible client of Ace of Spades 0.75 (OpenSpades fork, built from git main with x86-64-v3)"
arch=(x86_64)
url="https://github.com/zerospades/$_pkgbase"
license=('GPL-3.0-or-later')
depends=(
    curl
    freetype2
    gcc-libs
    glew
    glibc
    hicolor-icon-theme
    libglvnd
    libogg
    openal
    opus
    opusfile
    sdl2
    sdl2_image
    zlib
)
makedepends=(
    cmake
    git
    imagemagick
    ninja
    unzip
    zip
)
provides=("${_pkgbase}=${pkgver}")
conflicts=("${_pkgbase}")
options=('!debug')
source=(
    "git+${url}.git"
    "https://github.com/yvt/openspades-paks/releases/download/r33/OpenSpadesDevPackage-r33.zip"
    "https://github.com/yvt/openspades/releases/download/v0.1.1b/NotoFonts.pak"
)
noextract=(
    "OpenSpadesDevPackage-r33.zip"
    "NotoFonts.pak"
)
sha256sums=(
    'SKIP'
    '0927dc323a0b3aba0ee8d1d68d6b544b00fe654740fead6d1faad37aac77a2ad'
    '55060c64d62a34167dfb4d5809c69baaa21f724fe653f05170564a5e90445f4d'
)

pkgver() {
    cd "$_pkgbase"
    git describe --long --tags --abbrev=7 --match="v[0-9]*" HEAD |
        sed 's/^v//;s/\([^-]*-g\)/r\1/;s/-/./g'
}

prepare() {
    # OpenAL Soft 1.25+ removed legacy AL/efx-creative.h
    sed -i '/#include <AL\/efx-creative\.h>/d' "$_pkgbase/Sources/Audio/ALFuncs.h"
}

build() {
    export CFLAGS="${CFLAGS/-march=x86-64/-march=x86-64-v3}"
    export CXXFLAGS="${CXXFLAGS/-march=x86-64/-march=x86-64-v3}"
    export ZEROSPADES_DEVPAK_PATH="$srcdir/OpenSpadesDevPackage-r33.zip"

    cmake -S "$_pkgbase" -B build -G Ninja \
        -DCMAKE_BUILD_TYPE=Release \
        -DCMAKE_INSTALL_PREFIX=/usr \
        -DCMAKE_CXX_STANDARD=17 \
        -DZEROSPADES_INSTALL_BINARY=bin \
        -DUSE_INTERNAL_OPENAL=OFF

    cmake --build build
}

package() {
    DESTDIR="$pkgdir" cmake --install build

    install -Dm644 "$srcdir/NotoFonts.pak" \
        "$pkgdir/usr/share/games/zerospades/Resources/NotoFonts.pak"
    install -Dm644 "$_pkgbase/LICENSE" \
        "$pkgdir/usr/share/licenses/$pkgname/LICENSE"
}
