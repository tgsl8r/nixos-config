#!/usr/bin/env bash
set -uo pipefail
f=$(jq -r '.tool_input.file_path // empty')
[[ "$f" == *.nix ]] || exit 0

if ! out=$(nixfmt "$f" 2>&1); then
  printf 'nixfmt failed on %s (likely a syntax error):\n%s\n' "$f" "$out" >&2
  exit 2
fi
if ! out=$(statix check "$f" 2>&1); then
  printf 'statix issues in %s:\n%s\n' "$f" "$out" >&2
  exit 2
fi
