# Changes to [MSYS2-packages/mingw-w64-cross-gcc/PKGBUILD](https://github.com/msys2/MSYS2-packages/blob/master/mingw-w64-cross-gcc/PKGBUILD)

- Introduce `_pkgver` for the GCC version and use it instead of `pkgver` in the version-specific runtime library and executable paths.
  > Can be upstreamed on next cleanup.
- Dropped `--with-pkgversion` and `--with-bugurl` to avoid confusion.
- Dropped `--disable-win32-registry` since it's the default in GCC 17.
- Dropped all TO-DROP patches.
  > They are already applied for GCC 17.
- Drop `0101-Cygwin-enable-libgccjit-not-just-for-MingW.patch`
  > Has been fixed upstream in r17-5417-gfbbe6708ef01b2
- Refresh `0007-Cygwin-__cxa-atexit.patch` for r17-6691-ga32ff1ce797ac1.
