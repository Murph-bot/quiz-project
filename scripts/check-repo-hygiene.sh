#!/usr/bin/env bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$root"

fail=0

if [[ ! -f LICENSE ]]; then
  echo "error: missing LICENSE at repository root" >&2
  fail=1
fi

while IFS= read -r env_file; do
  [[ -z "$env_file" ]] && continue
  if [[ "$env_file" != ".env.example" ]]; then
    echo "error: tracked env file must not be committed (found: $env_file). Use .env.example only." >&2
    fail=1
  fi
done < <(git ls-files | grep -E '(^|/)\.env(\.|$)' || true)

if [[ "$fail" -ne 0 ]]; then
  exit 1
fi

echo "repo hygiene OK"