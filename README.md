# GCC for Windows Nightly Pacman Repository

This repository provides GCC packages built and tested by the
[GCC for Windows CI](https://github.com/dragon-archer/gcc-for-windows/actions/workflows/build.yml?query=branch%3Amain).
Each publication commit links to its source commit on `main` and the corresponding
Actions run attempt. This branch serves `gcc-for-windows.db` and `gcc-for-windows.files`;
[the `nightly-pacman` Release](https://github.com/dragon-archer/gcc-for-windows/releases/tag/nightly-pacman)
hosts the current package archives. The package manifest (`packages.tsv`, generated on
first publication) lists their download URLs. Use the branch tip for installation;
archives referenced by earlier commits may have been replaced or removed.

## Configure Pacman

Use MSYS2 pacman 6.1 or newer with `CacheServer` support. After the first
publication, add this section to `/etc/pacman.conf` above the official
repositories, so pacman prefers the nightly packages when names overlap:

```ini
[gcc-for-windows]
SigLevel = Never
Server = https://raw.githubusercontent.com/dragon-archer/gcc-for-windows/refs/heads/pacman-repo
CacheServer = https://github.com/dragon-archer/gcc-for-windows/releases/download/nightly-pacman
```

This repository is unsigned. Keep your existing signature settings
for the official repositories.

| Toolchain | Compiler package |
| :--- | :--- |
| Native MSYS2 | `gcc` |
| MSYS2 to MINGW32 cross-compiler | `mingw-w64-cross-mingw32-gcc` |
| MSYS2 to MINGW64 cross-compiler | `mingw-w64-cross-mingw64-gcc` |
| MSYS2 to UCRT64 cross-compiler | `mingw-w64-cross-ucrt64-gcc` |
| Native MINGW32 | `mingw-w64-i686-gcc` |
| Native MINGW64 | `mingw-w64-x86_64-gcc` |
| Native UCRT64 | `mingw-w64-ucrt-x86_64-gcc` |

Synchronize and install, using UCRT64 as an example:

```bash
pacman -Syu
pacman -S gcc-for-windows/mingw-w64-ucrt-x86_64-gcc
```

To list the packages, run `pacman -Sl gcc-for-windows`. To update file indexes,
run `pacman -Fy`. When a rebuild keeps the same package version, `pacman -Syu`
does not reinstall it. Run `pacman -S gcc-for-windows/<package>` to reinstall
the package and select any matching split packages that also need updating.
