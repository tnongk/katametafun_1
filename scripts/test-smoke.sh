#!/usr/bin/env bash

set -euo pipefail

project_root="$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)"
fixture="$project_root/tests/fixtures/metafun-smoke.tex"
boundary_fixture="$project_root/tests/fixtures/metafun-boundary.tex"
typed_fixture="$project_root/tests/fixtures/katametafun-valid.tex"
invalid_typed_fixture="$project_root/tests/fixtures/katametafun-invalid.tex"
compat_fixture="$project_root/tests/fixtures/katametafun-compat.tex"
mp_group_fixture="$project_root/tests/fixtures/katametafun-mp-group.tex"
temp_root="${METYPOST_TMPDIR:-/private/tmp}"
work_dir="$(mktemp -d "$temp_root/metypost-smoke.XXXXXX")"
home_dir="$work_dir/home"
cache_dir="$work_dir/cache"

mkdir -p "$home_dir" "$cache_dir"
cp "$fixture" "$work_dir/metafun-smoke.tex"
cp "$boundary_fixture" "$work_dir/metafun-boundary.tex"
cp "$typed_fixture" "$work_dir/katametafun-valid.tex"
cp "$invalid_typed_fixture" "$work_dir/katametafun-invalid.tex"
cp "$compat_fixture" "$work_dir/katametafun-compat.tex"
cp "$mp_group_fixture" "$work_dir/katametafun-mp-group.tex"

cp "$project_root"/tests/fixtures/katametafun-file* "$work_dir/"

context_path="$(command -v context)"
luametatex_path="$(command -v luametatex)"

case "$context_path:$luametatex_path" in
  /nix/store/*:/nix/store/*) ;;
  *)
    echo "error: context and luametatex must both come from /nix/store" >&2
    echo "context=$context_path" >&2
    echo "luametatex=$luametatex_path" >&2
    exit 1
    ;;
esac

if ! (
  cd "$work_dir"
  HOME="$home_dir" TEXMFCACHE="$cache_dir" TEXMFHOME="$project_root/texmf" \
    mtxrun --generate >generate.log 2>&1
  HOME="$home_dir" TEXMFCACHE="$cache_dir" TEXMFHOME="$project_root/texmf" \
    context --make en >format.log 2>&1
  HOME="$home_dir" TEXMFCACHE="$cache_dir" TEXMFHOME="$project_root/texmf" \
    context --nonstopmode metafun-smoke.tex >context.log 2>&1
  HOME="$home_dir" TEXMFCACHE="$cache_dir" TEXMFHOME="$project_root/texmf" \
    context --nonstopmode metafun-boundary.tex >boundary.log 2>&1
  HOME="$home_dir" TEXMFCACHE="$cache_dir" TEXMFHOME="$project_root/texmf" \
    context --nonstopmode katametafun-valid.tex >typed.log 2>&1
  HOME="$home_dir" TEXMFCACHE="$cache_dir" TEXMFHOME="$project_root/texmf" \
    context --nonstopmode katametafun-compat.tex >compat.log 2>&1
  HOME="$home_dir" TEXMFCACHE="$cache_dir" TEXMFHOME="$project_root/texmf" \
    context --nonstopmode katametafun-mp-group.tex >mp-group.log 2>&1
  HOME="$home_dir" TEXMFCACHE="$cache_dir" TEXMFHOME="$project_root/texmf" \
    context --nonstopmode katametafun-file.tex >typed-file.log 2>&1
  if HOME="$home_dir" TEXMFCACHE="$cache_dir" TEXMFHOME="$project_root/texmf" \
      context --once --nonstopmode katametafun-invalid.tex >typed-invalid.log 2>&1; then
    echo "error: invalid typed MetaFun input unexpectedly succeeded" >&2
    exit 1
  fi
); then
  echo "error: ConTeXt failed; artifacts are in $work_dir" >&2
  for diagnostic_log in generate.log format.log context.log boundary.log typed.log compat.log mp-group.log typed-file.log typed-invalid.log; do
    if [[ -f "$work_dir/$diagnostic_log" ]]; then
      echo "--- $diagnostic_log" >&2
      tail -n 40 "$work_dir/$diagnostic_log" >&2
    fi
  done
  exit 1
fi

pdf="$work_dir/metafun-smoke.pdf"
log="$work_dir/context.log"
boundary_pdf="$work_dir/metafun-boundary.pdf"
boundary_log="$work_dir/boundary.log"
typed_pdf="$work_dir/katametafun-valid.pdf"
typed_log="$work_dir/typed.log"
compat_pdf="$work_dir/katametafun-compat.pdf"
compat_log="$work_dir/compat.log"
mp_group_pdf="$work_dir/katametafun-mp-group.pdf"
mp_group_log="$work_dir/mp-group.log"
invalid_typed_log="$work_dir/typed-invalid.log"

test -s "$pdf"
pages="$(pdfinfo "$pdf" | awk '/^Pages:/ { print $2 }')"

if [[ ! "$pages" =~ ^[0-9]+$ ]] || (( pages < 1 )); then
  echo "error: generated PDF has no pages" >&2
  exit 1
fi

grep -q "This is MPLIB for LuaMetaTeX" "$log"
grep -q "result saved in file: metafun-smoke.pdf" "$log"
test -s "$boundary_pdf"
grep -q "katametafun.*boundary.*data-type=string.*replacements=1.*tex-line=0" "$boundary_log"
grep -q "metapost.*log.*name 'typed_probe'.*command 'tag'.*detail 'numeric'" "$boundary_log"
grep -q "metapost.*log.*name 'typed_probe'.*command 'tag'.*detail 'known'" "$boundary_log"
grep -q "result saved in file: metafun-boundary.pdf" "$boundary_log"
test -s "$typed_pdf"
grep -q "This is MPLIB for LuaMetaTeX" "$typed_log"
pdftotext "$typed_pdf" "$work_dir/typed.txt"
grep -q "♯2" "$work_dir/typed.txt"
grep -q "metapost.*log.*name '点・終点'.*command 'tag'.*detail 'pair'" "$typed_log"
grep -q "metapost.*log.*name '点😀'.*command 'tag'.*detail 'pair'" "$typed_log"
grep -q "result saved in file: katametafun-valid.pdf" "$typed_log"
test -s "$compat_pdf"
grep -q "This is MPLIB for LuaMetaTeX" "$compat_log"
grep -q "result saved in file: katametafun-compat.pdf" "$compat_log"
test -s "$mp_group_pdf"
mp_group_width="$(pdfinfo "$mp_group_pdf" | awk '/^Page size:/ { print $3 }')"
mp_group_height="$(pdfinfo "$mp_group_pdf" | awk '/^Page size:/ { print $5 }')"
if ! awk -v width="$mp_group_width" -v height="$mp_group_height" \
    'BEGIN { exit !(width >= 40 && height >= 40) }'; then
  echo "error: typed MetaFun group drawing was empty (${mp_group_width}x${mp_group_height} pt)" >&2
  exit 1
fi
grep -q "This is MPLIB for LuaMetaTeX" "$mp_group_log"
grep -q "result saved in file: katametafun-mp-group.pdf" "$mp_group_log"
grep -q "katametafun.*katametafun-invalid.tex:7:10: type error: Point + Point is undefined" "$invalid_typed_log"
if grep -q "This is MPLIB for LuaMetaTeX" "$invalid_typed_log"; then
  echo "error: MPLIB ran after a typed MetaFun type error" >&2
  exit 1
fi

test -s "$work_dir/katametafun-file.pdf"
file_width="$(pdfinfo "$work_dir/katametafun-file.pdf" | awk '/^Page size:/ { print $3 }')"
awk -v width="$file_width" 'BEGIN { exit !(width >= 40) }'
test ! -e "$work_dir/typed-mp-erased.mp"

echo "ok: isolated MetaFun smoke test passed"
echo "context=$context_path"
echo "luametatex=$luametatex_path"
echo "pages=$pages"
echo "artifacts=$work_dir"
