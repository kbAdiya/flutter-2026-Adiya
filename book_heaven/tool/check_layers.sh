#!/usr/bin/env bash
cd "$(dirname "$0")/.." || exit 1

violations=$(
  grep -rl --include='*.dart' 'package:http' lib | grep -v -e '^lib/core/api/' -e '_repository\.dart$'
  grep -rl --include='*.dart' 'package:flutter/material' lib | grep -e '^lib/core/api/' -e '_model\.dart$' -e '_repository\.dart$'
)
if [ -n "$violations" ]; then
  printf '%s\n' "$violations"
  exit 1
fi
