#!/usr/bin/env bash
set -euo pipefail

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

for pkgbuild in "${pkgbuilds[@]}"; do
  if [[ ! -f "$pkgbuild" ]]; then
    echo "Missing PKGBUILD: $pkgbuild" >&2
    exit 1
  fi

  bash -n "$pkgbuild"
  for field in pkgname pkgver pkgrel pkgdesc license arch; do
    if ! grep -qE "^$field=" "$pkgbuild"; then
      echo "$pkgbuild: $field is missing" >&2
      exit 1
    fi
  done
  echo "Checked $pkgbuild"

  if command -v namcap >/dev/null 2>&1 && command -v makepkg >/dev/null 2>&1; then
    if bash -n "$pkgbuild" >/dev/null 2>&1; then
      (cd "$(dirname "$pkgbuild")" && namcap PKGBUILD)
    fi
  fi
done
