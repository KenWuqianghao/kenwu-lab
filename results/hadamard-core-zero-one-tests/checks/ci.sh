#!/usr/bin/env bash
# CI entry point. Run from the result folder: bash checks/ci.sh
# 1. check.py: exact check of every computed step of the proof (standard library, integers only, a few seconds).
# 2. The order-5 table of the paper is the one that make_tables.py writes from certificate.json.
# 3. stress.py: random exact tests of the theorem itself (not part of the proof).
# A Lean file, when present, is compiled by a separate CI job.
set -euo pipefail
cd "$(dirname "$0")/.."
out="$(mktemp -d)"
python3 -I checks/check.py | tee "$out/check.txt"
diff "$out/check.txt" checks/expected/check.txt
python3 -I checks/make_tables.py | diff - paper/table5.tex
echo "paper/table5.tex agrees with checks/certificate.json"
python3 -I checks/stress.py | tee "$out/stress.txt"
diff "$out/stress.txt" checks/expected/stress.txt
echo "ci.sh: all checks passed"
