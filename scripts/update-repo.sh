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

repo-add --new "$database" "${packages[@]}"
ln -sf "$(basename "$database")" repo/atlaspackages.db
# Only link a signature that exists, so no broken link is published.
if [[ -f "$database.sig" ]]; then
  ln -sf "$(basename "$database").sig" repo/atlaspackages.db.sig
fi

echo "Updated $database"
