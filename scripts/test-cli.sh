#!/usr/bin/env bash

set -euo pipefail

project_root="$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)"
valid_fixture="$project_root/tests/fixtures/katametafun-cli.型.mp"
invalid_fixture="$project_root/tests/fixtures/katametafun-cli-invalid.型.mp"
temp_root="${KATAMETAFUN_TMPDIR:-${TMPDIR:-/tmp}}"
work_dir="$(mktemp -d "$temp_root/katametafun-cli.XXXXXX")"

cp "$valid_fixture" "$work_dir/図形.型.mp"
cp "$invalid_fixture" "$work_dir/不正.型.mp"

TEXMFHOME="$project_root/texmf" \
  mtxrun --script katametafun --check "$work_dir/図形.型.mp"

TEXMFHOME="$project_root/texmf" \
  mtxrun --script katametafun --compile "$work_dir/図形.型.mp"
test -s "$work_dir/図形.mp"
grep -q "pair A, B;" "$work_dir/図形.mp"

cp "$work_dir/図形.mp" "$work_dir/保全.mp"
if TEXMFHOME="$project_root/texmf" \
    mtxrun --script katametafun --compile "$work_dir/不正.型.mp" \
      --output="$work_dir/保全.mp" >"$work_dir/invalid.log" 2>&1; then
  echo "error: invalid typed MetaFun input unexpectedly succeeded" >&2
  exit 1
fi
grep -q "不正.型.mp:2:8: type error: Point + Point is undefined" "$work_dir/invalid.log"
cmp "$work_dir/図形.mp" "$work_dir/保全.mp"

TEXMFHOME="$project_root/texmf" \
  mtxrun --script katametafun --compile "$work_dir/図形.型.mp" \
    --output="$work_dir/明示.mp"
cmp "$work_dir/図形.mp" "$work_dir/明示.mp"

echo "ok: typed MetaFun CLI test passed"
echo "artifacts=$work_dir"
