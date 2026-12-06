pkgver=${GCC_PKGVER}
pkgrel=${GCC_PKGREL}
_pkgver=${GCC_BASEVER}

if [[ ${GCC_COMBINATION} == mingw ]]; then
  source=("gcc-${GCC_PKGVER}.tar.xz" "${source[@]:2}")
  sha256sums=(SKIP "${sha256sums[@]:2}")
  _sourcedir=gcc-${pkgver}
  _libdir=lib/gcc/${CHOST}/${_pkgver}
else
  source=("gcc-${GCC_PKGVER}.tar.xz" "${source[@]:1}")
  sha256sums=(SKIP "${sha256sums[@]:1}")
fi

if [[ ${GCC_COMBINATION} == msys2-cross ]]; then
  _targetpkgs=("${_mingw_suff}-${GCC_ENVIRONMENT}-${_realname}")
  pkgname=("${_targetpkgs[@]}")
  makedepends=("${makedepends[@]/${_mingw_suff}-/${_mingw_suff}-${GCC_ENVIRONMENT}-}")
fi
