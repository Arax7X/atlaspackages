#!/usr/bin/env bash
set -euo pipefail

echo "AtlasPackages package index"
echo "==========================="

found=0
while IFS= read -r pkgbuild; do
  found=$((found + 1))
  package_dir=$(dirname "$pkgbuild")
  package_name=$(basename "$package_dir")
  echo "- $package_name"
done < <(find packages -mindepth 2 -maxdepth 2 -name PKGBUILD | sort)

if [[ $found -eq 0 ]]; then
  echo "No packages found."
  exit 1
fi
