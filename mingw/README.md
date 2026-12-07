# Changes to [MINGW-packages/mingw-w64-gcc/PKGBUILD](https://github.com/msys2/MINGW-packages/blob/master/mingw-w64-gcc/PKGBUILD)

- Import from https://github.com/msys2/MINGW-packages/pull/30935
- Dropped `--with-pkgversion` and `--with-bugurl` to avoid confusion.
- Dropped all TO-DROP patches.
  > They are already applied for GCC 17.
- Drop `0021-bootstrap-gnattools-Pass-target-sysroot-flags-to-boo.patch`
  > Has been fixed upstream in r17-6361-g7cd316dfa1e1b7
- Drop `3001-fix-codeview-crashes.patch`
  > Has been fixed upstream by several GCC 17 updates.
