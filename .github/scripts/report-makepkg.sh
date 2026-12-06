#!/usr/bin/env bash
set -euo pipefail

export LC_ALL=C
repository=${MSYSTEM,,}

report_dir=artifacts/logs/package-reports
mkdir -p "${report_dir}"
exec > >(tee "${report_dir}/report.log") 2>&1

pacman --noconfirm -Fy
pacman -S --needed --noconfirm mingw-w64-ucrt-x86_64-ntldd

normalize_version() {
  local version path
  version=$(sed -n 's/^Version *: *//p' <<< "$1")
  version=${version#*~}
  version=${version%-*}
  version=${version%%+*}
  while IFS= read -r path; do
    printf '%s\n' "${path//"${version}"/PKGVER}"
  done
}

for package_file in artifacts/packages/*.pkg.tar.*; do
  [[ ${package_file} == *.sig ]] && continue
  built=$(pacman -Qip "${package_file}" | sed '/Compressed Size/d')
  package=$(sed -n 's/^Name *: *//p' <<< "${built}")

  if official=$(pacman -Si "${repository}/${package}" | sed '/Download Size/d'); then
    echo "::group::[meta-diff] ${package}"
    diff -u <(printf '%s\n' "${official}") <(printf '%s\n' "${built}") || true
    echo '::endgroup::'

    echo "::group::[file-diff] ${package}"
    diff -u \
      <(pacman -Fl "${repository}/${package}" | sed 's|^[^ ]* |/|' | normalize_version "${official}" | sort) \
      <(pacman -Qlqp "${package_file}" | normalize_version "${built}" | sort) || true
    echo '::endgroup::'
  else
    echo "No official ${repository}/${package} baseline; skipping package comparison."
  fi

  echo "::group::[runtime-dependencies] ${package}"
  while IFS= read -r binary; do
    echo "${binary}:"
    /ucrt64/bin/ntldd -M "${binary}" | grep -iv 'windows\|api-ms\|ext-ms\|HvsiFileTrust\|PdmUtilities\|wpaxholder\|AzureAttest\|SAMSRV\|LSASRV' || true
  done < <(pacman -Qlq "${package}" | grep -iE '\.(exe|dll|pyd)$')
  echo '::endgroup::'
done
