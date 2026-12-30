#!/usr/bin/env bash
set -euo pipefail

mkdir -p repo

if [[ $# -eq 0 ]]; then
  pkgbuilds=()
  while IFS= read -r pkgbuild; do
    pkgbuilds+=("$pkgbuild")
  done < <(find packages -mindepth 2 -maxdepth 2 -name PKGBUILD | sort)
else
  pkgbuilds=("$@")
fi

if [[ ${#pkgbuilds[@]} -eq 0 ]]; then
  echo "No PKGBUILD files found." >&2
  exit 1
fi

if ! command -v makepkg >/dev/null 2>&1; then
  echo "makepkg is required; run this script inside Arch Linux." >&2
  exit 1
fi

# Set here because makepkg.conf may send packages elsewhere or compress them differently.
export PKGDEST="$PWD/repo" PKGEXT=.pkg.tar.zst

for pkgbuild in "${pkgbuilds[@]}"; do
  package_dir=$(dirname "$pkgbuild")
  echo "Building $package_dir"
  (
    cd "$package_dir"
    makepkg --cleanbuild --clean --syncdeps --noconfirm --force
  )
done
