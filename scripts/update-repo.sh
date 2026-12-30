#!/usr/bin/env bash
set -euo pipefail

if ! command -v repo-add >/dev/null 2>&1; then
  echo "repo-add is required; install pacman-contrib." >&2
  exit 1
fi

mkdir -p repo
database=repo/atlaspackages.db.tar.gz

shopt -s nullglob
packages=(repo/*.pkg.tar.zst)
if [[ ${#packages[@]} -eq 0 ]]; then
  echo "No built packages found in repo/" >&2
  exit 1
fi

# Files are taken in name order, where 1.0.9 comes after 1.0.10, so never go back a version.
# A version that is listed already is added again: a rebuild has a new checksum.
sign=()
if [[ -n "${GPGKEY:-}" ]]; then
  sign=(--sign --key "$GPGKEY")
else
  # An old signature would not match the database written now.
  rm -f "$database.sig" repo/atlaspackages.db.sig repo/atlaspackages.files.tar.gz.sig repo/atlaspackages.files.sig
fi
repo-add --prevent-downgrade "${sign[@]}" "$database" "${packages[@]}"
ln -sf "$(basename "$database")" repo/atlaspackages.db
# Only link a signature that exists, so no broken link is published.
if [[ -f "$database.sig" ]]; then
  ln -sf "$(basename "$database").sig" repo/atlaspackages.db.sig
fi

echo "Updated $database"
