#!/usr/bin/env bash
# CI entry point. Run from the result folder: bash checks/ci.sh
# Installs the pinned packages, runs the two check scripts, and compares their output with data/expected_*.txt.
set -euo pipefail
cd "$(dirname "$0")/.."
python3 -m pip install -q -r checks/requirements.txt
out=$(mktemp -d)
python3 checks/check_steps.py > "$out/check_steps.txt"
python3 checks/numeric_tables.py > "$out/numeric_tables.txt"
for f in check_steps numeric_tables; do
  python3 checks/compare.py "$out/$f.txt" "data/expected_$f.txt"
done
echo "ci.sh: all checks passed"
