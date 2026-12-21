#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
while IFS= read -r -d '' first; do
  target="${first%.wiki-part-000}"
  cat -- "$target".wiki-part-* > "$target.tmp"
  mv -- "$target.tmp" "$target"
done < <(find . -type f -name '*.wiki-part-000' -print0)
