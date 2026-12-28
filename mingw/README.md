# Changes to [MINGW-packages/mingw-w64-gcc/PKGBUILD](https://github.com/msys2/MINGW-packages/blob/master/mingw-w64-gcc/PKGBUILD)

- Dropped `--with-pkgversion` and `--with-bugurl` to avoid confusion.
- Dropped `--disable-win32-registry` since it's the default in GCC 17.
- Dropped all TO-DROP patches.
  > They are already applied for GCC 17.
- Refresh `3001-fix-codeview-crashes.patch` for several GCC 17 updates.
