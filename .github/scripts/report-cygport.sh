#!/usr/bin/env bash
set -euo pipefail
export LC_ALL=C

mode=${1:?snapshot or report is required}
report_dir=artifacts/logs/package-reports
mkdir -p "${report_dir}"
exec > >(tee -a "${report_dir}/report.log") 2>&1
IFS=, read -r -a packages < work/repository/packages.txt
cygcheck -cd > "${report_dir}/${mode}-installed.txt"
export PATH=/usr/x86_64-w64-mingw32/sys-root/mingw/bin:${PATH}

if [[ ${mode} == snapshot ]]; then
  curl -fsSL "${CYGWIN_MIRROR}/x86_64/setup.xz" |
    xz -dc > "${report_dir}/official-setup.ini"
fi

save_manifest() {
  local prefix=$1 version=${2%-*} major path
  printf '%s %s\n' "${package}" "$2" > "${prefix}.meta"
  major=${version%%.*}
  while IFS= read -r path; do
    path=${path//"${version}"/PKGVER}
    path=${path//"/${major}/"/\/PKGVER\/}
    printf '%s\n' "${path//"gcc-${major}/"/gcc-PKGVER/}"
  done | sort > "${prefix}.files"
}

for package in "${packages[@]}"; do
  prefix=${report_dir}/${package}
  version=$(awk -v package="${package}" '$1 == package { print $2 }' "${report_dir}/${mode}-installed.txt")
  case ${mode} in
    snapshot)
      if [[ -n ${version} ]]; then
        cygcheck -l "${package}" | save_manifest "${prefix}-official" "${version}"
      else
        official_package=$(awk -v package="${package}" '
          $1 == "@" { selected = ($2 == package) }
          selected && $1 == "version:" { version = $2 }
          selected && $1 == "install:" { print version, $2, $4; exit }
        ' "${report_dir}/official-setup.ini")
        if [[ -z ${official_package} ]]; then
          echo "::notice::No official package baseline for ${package}."
          continue
        fi
        read -r version archive checksum <<< "${official_package}"
        archive_file=${report_dir}/${archive##*/}
        curl -fsSL "${CYGWIN_MIRROR}/${archive}" -o "${archive_file}"
        printf '%s  %s\n' "${checksum}" "${archive_file}" | sha512sum -c -
        tar -tf "${archive_file}" | sed -e '/\/$/d' -e 's|^\./||' -e 's|^|/|' |
          save_manifest "${prefix}-official" "${version}"
        rm "${archive_file}"
      fi
      ;;
    report)
      if [[ -z ${version} ]]; then
        echo "Package is not installed: ${package}" >&2
        exit 1
      fi
      expected_version=$(awk -v package="${package}" '
        $1 == "@" { selected = ($2 == package) }
        selected && $1 == "version:" { print $2; exit }
      ' work/repository/x86_64/setup.ini)
      if [[ -z ${expected_version} || ${version} != "${expected_version}" ]]; then
        echo "Installed version mismatch for ${package}: expected ${expected_version:-missing from local repository}, got ${version}" >&2
        exit 1
      fi
      cygcheck -l "${package}" | tee "${prefix}-installed.files" | save_manifest "${prefix}-built" "${version}"
      if [[ -f ${prefix}-official.meta ]]; then
        echo "::group::[meta-diff] ${package} (installed version)"
        diff -u "${prefix}-official.meta" "${prefix}-built.meta" || true
        echo '::endgroup::'

        echo "::group::[file-diff] ${package}"
        diff -u "${prefix}-official.files" "${prefix}-built.files" || true
        echo '::endgroup::'
      else
        echo "::notice::No official package baseline for ${package}; skipping package comparison."
        cat "${prefix}-built.meta"
      fi

      echo "::group::[runtime-dependencies] ${package}"
      while IFS= read -r binary; do
        echo "${binary}:"
        cygcheck "${binary}" | grep -iv 'windows\|api-ms\|ext-ms\|HvsiFileTrust\|PdmUtilities\|wpaxholder\|AzureAttest\|WTDSENSOR\|wtdccm\|SAMSRV\|LSASRV' || true
      done < <(grep -iE '\.(exe|dll|pyd)$' "${prefix}-installed.files")
      echo '::endgroup::'
      ;;
    *) echo "Unknown report mode: ${mode}" >&2; exit 2 ;;
  esac
done
