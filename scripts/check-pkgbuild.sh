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
  # makepkg refuses these only when the build starts.
  pkgver=$(sed -n 's/^pkgver=\([^#[:space:]]*\).*/\1/p' "$pkgbuild" | tr -d "\"'" | head -n1)
  if [[ "$pkgver" == *-* || "$pkgver" == *:* || "$pkgver" == */* ]]; then
    echo "$pkgbuild: pkgver '$pkgver' must not contain - : or /" >&2
    exit 1
  fi
  pkgrel=$(sed -n 's/^pkgrel=\([^#[:space:]]*\).*/\1/p' "$pkgbuild" | tr -d "\"'" | head -n1)
  if [[ "$pkgrel" != \$* && ! "$pkgrel" =~ ^[0-9]+(\.[0-9]+)?$ ]]; then
    echo "$pkgbuild: pkgrel '$pkgrel' must be a number" >&2
    exit 1
  fi
  # Every source list needs checksums of its own, also the ones for one architecture.
  while IFS= read -r suffix; do
    if ! grep -qE "^(ck|md5|sha1|sha224|sha256|sha384|sha512|b2)sums$suffix=" "$pkgbuild"; then
      echo "$pkgbuild: source$suffix has no checksums (run updpkgsums)" >&2
      exit 1
    fi
  done < <(sed -nE 's/^source(_[a-z0-9_]+)?=\([[:space:]]*([^)[:space:]].*)?$/\1/p' "$pkgbuild")
  echo "Checked $pkgbuild"

  if command -v namcap >/dev/null 2>&1 && command -v makepkg >/dev/null 2>&1; then
    if bash -n "$pkgbuild" >/dev/null 2>&1; then
      (cd "$(dirname "$pkgbuild")" && namcap PKGBUILD)
    fi
  fi
done
