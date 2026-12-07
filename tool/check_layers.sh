#!/usr/bin/env bash
set -euo pipefail
# R10: Only core/api or *_repository.dart may import package:http.
# Print nothing and exit 0 on success; otherwise print the offending paths.
violations=""
while IFS= read -r filename; do
  case "$filename" in
    lib/core/api/*|*_repository.dart) ;;
    *) violations+="$filename"$'\n' ;;
  esac
done < <(grep -rl 'package:http' lib --include='*.dart' || true)
if [[ -n "$violations" ]]; then
  printf '%s' "$violations"
  exit 1
fi
