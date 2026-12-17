# Changes to [MINGW-packages/mingw-w64-gcc/PKGBUILD](https://github.com/msys2/MINGW-packages/blob/master/mingw-w64-gcc/PKGBUILD)

- Import from https://github.com/msys2/MINGW-packages/pull/34417
- Dropped `--with-pkgversion` and `--with-bugurl` to avoid confusion.
- Dropped `--disable-win32-registry` since it's the default in GCC 17.
- Dropped all TO-DROP patches.
  > They are already applied for GCC 17.
- Drop `0021-bootstrap-gnattools-Pass-target-sysroot-flags-to-boo.patch`
  > Has been fixed upstream in r17-6361-g7cd316dfa1e1b7
- Refresh `3001-fix-codeview-crashes.patch` for several GCC 17 updates.
