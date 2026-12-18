#!/usr/bin/env bash
# CI entry point. Run from the result folder: bash checks/ci.sh   (under 1 minute)
# 1. verify.py: brute-force counts for the three constructions; output as in expected/verify.txt.
# 2. independent_check.py: the same counts with other data structures and larger n.
# 3. Every number that the paper takes from these two outputs occurs in paper/paper.tex.
# The Lean file is compiled by a separate CI job (axiom audit and lake comparator).
set -euo pipefail
cd "$(dirname "$0")/.."
out="$(mktemp -d)"
python3 -I checks/verify.py | tee "$out/verify.txt"
diff "$out/verify.txt" checks/expected/verify.txt
python3 -I checks/independent_check.py | tee "$out/independent_check.txt"
diff "$out/independent_check.txt" checks/expected/independent_check.txt
python3 -I checks/paper_numbers.py
echo "ci.sh: all checks passed"
