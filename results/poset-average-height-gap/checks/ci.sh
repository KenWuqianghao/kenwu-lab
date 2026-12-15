#!/usr/bin/env bash
# CI entry point. Run from the result folder: bash checks/ci.sh
# check.py: exact checks of the finite statements and of single steps (standard library, a few seconds).
# The main theorem has a written proof in the paper. No program checks it.
set -euo pipefail
cd "$(dirname "$0")/.."
out="$(mktemp -d)"
python3 -I checks/check.py | tee "$out/check.txt"
diff "$out/check.txt" checks/expected/check.txt
echo "ci.sh: all checks passed"
