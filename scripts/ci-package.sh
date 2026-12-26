#!/usr/bin/env bash
# Check one package the way CI does: type-check and format-check it, add it
# to a fresh `fastc new` project at the commit under test, run its example
# and compare the output, and run the package's own tests (sqlite).
#
# Usage, from the repository root, with `fastc` on PATH:
#
#   scripts/ci-package.sh json
#   for p in packages/*/; do scripts/ci-package.sh "$(basename "$p")"; done
#
# The package is added from this checkout with
#   fastc add file://<repo> --path packages/<name> --rev <HEAD>
# when the compiler supports packages in a subdirectory, and as a path
# dependency on packages/<name> otherwise (fastC 1.5 and earlier), so the
# script works against both the latest release and fastC main.
set -euo pipefail

name=${1:?usage: scripts/ci-package.sh <package>}
root=$(pwd)
dir="$root/packages/$name"
[ -f "$dir/fastc.toml" ] || { echo "error: $dir/fastc.toml not found" >&2; exit 2; }

# The module name a consumer imports: what the old per-repository CI used.
case "$name" in
  sqlite) module=sqlite ;;
  *) module="fastc_core_${name//-/_}" ;;
esac

# How to run the example, and what its output must contain.
run_args=()
cflags=()
expect_lines=()   # each must be a whole line of the output
expect_substr=""  # must appear somewhere in the output
expect_regex=""   # a whole line must match this extended regular expression
case "$name" in
  base64) expect_lines=('ZmFzdEMgdjEuMA==') ;;
  bitset) expect_lines=('64 flags checked') ;;
  cli) run_args=(-- --count 3 --verbose); expect_lines=('verbose') ;;
  crypto-primitives) expect_lines=('ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad') ;;
  csv) expect_substr='nuts, hex;30' ;;
  http) expect_lines=('200') ;;
  json) expect_lines=('{"id":42,"big":5000000000,"name":"alice","ok":true}') ;;
  log) expect_lines=('user="alice" requests=42 [INFO] hourly stats' '[WARN] disk 91% full') ;;
  regex) expect_lines=('66 at 6..8' 'matches: 2') ;;
  sqlite) cflags=(--cflags=-lsqlite3); expect_lines=('ada' 'grace') ;;
  time) expect_lines=('1970-01-01T00:00:00Z') ;;
  timer-queue) expect_lines=('timer order and cancellation checked') ;;
  toml) expect_lines=('port=8080' 'debug=true' 'timeout=30') ;;
  uuid) expect_regex='^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$' ;;
  *) ;;  # exit status only
esac

echo "== packages/$name (module $module)"

# fastc-lang/fastC#65: a package whose src/lib.fc is only comments must not pass.
code=$(grep -cvE '^[[:space:]]*((//|/\*|\*).*)?$' "$dir/src/lib.fc" || true)
pub=$(grep -cE '^[[:space:]]*pub[[:space:]]+(fn|use|struct|enum)[[:space:]]' "$dir/src/lib.fc" || true)
echo "src/lib.fc: $code code lines, $pub public items"
if [ "$code" -eq 0 ] || [ "$pub" -eq 0 ]; then
  echo "::error file=packages/$name/src/lib.fc::src/lib.fc has no code or no public items; this package would vendor nothing"
  exit 1
fi

python3 scripts/check_facade.py "$name"

(cd "$dir" && fastc check src/lib.fc && fastc fmt --check src/lib.fc)
# The prelude facades must not introduce a runtime check in a wrapper.
# SQLite has its own FFI implementation and separate API and contract tests.
if [ "$name" != sqlite ]; then
  (cd "$dir" && fastc prove --level V3 src/lib.fc)
fi
example=$(find "$dir/examples" -maxdepth 1 -name '*.fc' | sort | head -n 1)
[ -n "$example" ] || { echo "error: packages/$name/examples has no .fc file" >&2; exit 1; }
fastc fmt --check "$example"

# `fastc add` clones this checkout, and a clone only gets its branches. On a
# pull request HEAD is a detached merge commit no branch points at, so point
# one at it.
rev=$(git rev-parse HEAD)
git branch -f ci-under-test "$rev" >/dev/null

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
cd "$work"
fastc new consumer >/dev/null
cd consumer
if fastc add --help | grep -q -- '--path'; then
  fastc add "file://$root" --path "packages/$name" --rev "$rev" --name "$module" --yes
  grep -q "subdir = \"packages/$name\"" fastc.lock || { echo "::error::fastc.lock does not record subdir packages/$name"; cat fastc.lock; exit 1; }
else
  echo "fastc $(fastc --version) has no 'fastc add --path': using a path dependency on packages/$name"
  if grep -q '^\[dependencies\]' fastc.toml; then
    sed -i.bak "/^\[dependencies\]/a\\
$module = { path = \"$dir\" }
" fastc.toml
  else
    printf '\n[dependencies]\n%s = { path = "%s" }\n' "$module" "$dir" >> fastc.toml
  fi
fi
cp "$example" src/main.fc
fastc run ${cflags[@]+"${cflags[@]}"} ${run_args[@]+"${run_args[@]}"} | tee out.txt
for line in ${expect_lines[@]+"${expect_lines[@]}"}; do
  grep -qxF -- "$line" out.txt || { echo "::error::packages/$name: example output lacks the line: $line"; exit 1; }
done
if [ -n "$expect_substr" ]; then
  grep -qF -- "$expect_substr" out.txt || { echo "::error::packages/$name: example output lacks: $expect_substr"; exit 1; }
fi

if [ -n "$expect_regex" ]; then
  grep -qE -- "$expect_regex" out.txt || { echo "::error::packages/$name: no output line matches $expect_regex"; exit 1; }
fi

# The package's own test projects (they depend on it by path).
if [ "$name" = sqlite ]; then
  (cd "$dir/tests/api" && fastc run --cflags=-lsqlite3)
  cd "$dir/tests/contracts"
  fastc build --cc --cflags=-lsqlite3
  for c in column-before-step column-out-of-range column-after-done \
           step-after-finalize double-close bind-index-zero; do
    set +e
    ./build/main "$c" > "$work/case.txt" 2>&1
    rc=$?
    set -e
    if [ "$rc" -eq 0 ] || [ "$rc" -eq 77 ] || ! grep -q "contract violated" "$work/case.txt"; then
      echo "::error::sqlite contract case $c did not stop on a contract violation (exit $rc)"
      cat "$work/case.txt"
      exit 1
    fi
    echo "ok   $c: $(grep -o 'contract violated.*' "$work/case.txt")"
  done
  rm -rf build .fastc
fi
echo "ok   packages/$name"
