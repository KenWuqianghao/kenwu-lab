#!/usr/bin/env bash
# Build the pinned SAT solver and proof checker into $TOOLS (default: checks/tools).
#   Kissat 4.0.1   (tag rel-4.0.1, commit 43f02cf3e992cb44653b35e5cb26f93281552ae0)
#   drat-trim      (commit 2e3b2dc0ecf938addbd779d42877b6ed69d9a985)
# Needs git, make and a C compiler ($CC, default cc). About 2 minutes.
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
TOOLS="${TOOLS:-$HERE/tools}"
CC="${CC:-cc}"
KISSAT_COMMIT=43f02cf3e992cb44653b35e5cb26f93281552ae0
DRAT_COMMIT=2e3b2dc0ecf938addbd779d42877b6ed69d9a985
mkdir -p "$TOOLS"

if [ ! -x "$TOOLS/kissat/build/kissat" ]; then
  rm -rf "$TOOLS/kissat"
  git clone -q https://github.com/arminbiere/kissat.git "$TOOLS/kissat"
  git -C "$TOOLS/kissat" checkout -q "$KISSAT_COMMIT"
  (cd "$TOOLS/kissat" && CC="$CC" ./configure > configure.log 2>&1 && make -C build -j4 kissat > build.log 2>&1)
fi
if [ ! -x "$TOOLS/drat-trim/drat-trim" ]; then
  rm -rf "$TOOLS/drat-trim"
  git clone -q https://github.com/marijnheule/drat-trim.git "$TOOLS/drat-trim"
  git -C "$TOOLS/drat-trim" checkout -q "$DRAT_COMMIT"
  (cd "$TOOLS/drat-trim" && $CC drat-trim.c -std=gnu99 -O2 -o drat-trim)
fi
test "$(git -C "$TOOLS/kissat" rev-parse HEAD)" = "$KISSAT_COMMIT"
test "$(git -C "$TOOLS/drat-trim" rev-parse HEAD)" = "$DRAT_COMMIT"
echo "kissat $("$TOOLS/kissat/build/kissat" --version) at $KISSAT_COMMIT"
echo "drat-trim at $DRAT_COMMIT"
