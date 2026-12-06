#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

matches=$(grep -rl --include='*.dart' 'package:http' lib || true)
violations=$(printf '%s\n' "$matches" | grep -Ev '^(lib/core/api/.*|lib/.*_repository\.dart)?$' || true)
if [ -n "$violations" ]; then
  printf '%s\n' "$violations"
  exit 1
fi
