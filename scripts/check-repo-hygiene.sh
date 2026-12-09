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

if ! python3 <<'PY'
import glob
import re
import sys
from pathlib import Path

create_table = re.compile(
    r"CREATE\s+TABLE\s+(?:IF\s+NOT\s+EXISTS\s+)?"
    r'(?:"?public"?\.)?"?([A-Za-z_][A-Za-z0-9_]*)"?',
    re.IGNORECASE,
)

paths = sorted(glob.glob("drizzle/migrations/*.sql")) + sorted(glob.glob("supabase/migrations/*.sql"))
errors: list[str] = []

for path in paths:
    sql = Path(path).read_text(encoding="utf-8")
    for match in create_table.finditer(sql):
        table = match.group(1)
        qual = f"public.{table}"
        enable = re.compile(
            rf"ALTER\s+TABLE\s+(?:{re.escape(qual)}|{re.escape(table)})\s+ENABLE\s+ROW\s+LEVEL\s+SECURITY",
            re.IGNORECASE,
        )
        if not enable.search(sql):
            errors.append(f"{path}: table {qual} is created without ENABLE ROW LEVEL SECURITY")

for line in errors:
    print(f"error: {line}", file=sys.stderr)

sys.exit(1 if errors else 0)
PY
then
  fail=1
fi

if [[ "$fail" -ne 0 ]]; then
  exit 1
fi

echo "repo hygiene OK"