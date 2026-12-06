#!/usr/bin/env bash
set -euo pipefail
shopt -s nullglob

readonly repository=gcc-for-windows
readonly release_url="${GITHUB_SERVER_URL}/${GITHUB_REPOSITORY}/releases/download/${RELEASE_TAG}"
readonly -a variants=(msys2-msys msys2-cross-{mingw32,mingw64,ucrt64} mingw-{mingw32,mingw64,ucrt64})

artifact_dir=$1
stage=$2
assets_dir=$stage/assets
index_dir=$stage/index
manifest=$index_dir/packages.tsv
mkdir -p "$assets_dir" "$index_dir"
printf 'asset\turl\n' > "$manifest"

packages=()
for variant in "${variants[@]}"; do
    previous_count=${#packages[@]}
    for package in "$artifact_dir/$variant-packages/"*.pkg.tar.*; do
        [[ $package != *.sig ]] || continue
        filename=${package##*/}
        asset=${filename//[^a-zA-Z0-9._-]/_}
        size=$(stat -c %s -- "$package")
        if [[ -e $assets_dir/$asset ]] || (( size >= 2 * 1024 * 1024 * 1024 )); then
            echo "Release asset name collision or size limit exceeded: $asset" >&2
            exit 1
        fi
        mv -- "$package" "$assets_dir/$asset"
        packages+=("$assets_dir/$asset")
        printf '%s\t%s/%s\n' "$asset" "$release_url" "$asset" >> "$manifest"
    done
    if (( ${#packages[@]} == previous_count )); then
        echo "Missing packages for $variant" >&2
        exit 1
    fi
done

repo-add "$index_dir/$repository.db.tar.gz" "${packages[@]}"
rm -- "$index_dir/$repository.db" "$index_dir/$repository.files"
mv -- "$index_dir/$repository.db.tar.gz" "$index_dir/$repository.db"
mv -- "$index_dir/$repository.files.tar.gz" "$index_dir/$repository.files"
