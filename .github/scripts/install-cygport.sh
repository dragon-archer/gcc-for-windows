#!/usr/bin/env bash
set -euo pipefail

repository=${PWD}/work/repository
if [[ ${1:-} == prepare ]]; then
  release_dir=${repository}/x86_64/release
  mkdir -p "${release_dir}"
  tar -C artifacts/packages --exclude='*-debuginfo' -cf - . | tar -C "${release_dir}" -xf -
  mksetupini --arch x86_64 --releasearea "${repository}" \
    --inifile "${repository}/x86_64/setup.ini" \
    --disable-check missing-depended-package \
    --disable-check missing-required-package \
    --disable-check missing-build-depended-package
  find "${release_dir}" -name '*.hint' ! -name '*-src.hint' -printf '%h\n' |
    sed 's|.*/||' | paste -sd, > "${repository}/packages.txt"
  exit 0
fi
IFS= read -r package_list < "${repository}/packages.txt"
mkdir -p artifacts/logs
"$(cygpath -u "${CYGWIN_SETUP}")" \
  --quiet-mode --local-install --no-verify --upgrade-also --only-site --allow-test-packages \
  --root "${CYGWIN_ROOT}" --local-package-dir "$(cygpath -w "${repository}")" \
  --site "file:///$(cygpath -m "${repository}")" --packages "${package_list}" \
  2>&1 | tee artifacts/logs/setup.log
