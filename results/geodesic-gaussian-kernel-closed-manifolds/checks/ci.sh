#!/usr/bin/env bash
# CI entry point. Run from the result folder: bash checks/ci.sh
# Runs the two check scripts and compares their output with data/expected_*.txt.
set -euo pipefail
cd "$(dirname "$0")/.."
python3 -m pip install -q -r checks/requirements.txt
out=$(mktemp -d)
python3 checks/check_series.py > "$out/series.txt"
python3 checks/check_gram.py > "$out/gram.txt"
for f in series gram; do
  python3 checks/compare.py "$out/$f.txt" "data/expected_$f.txt"
done
echo "ci.sh: all checks passed"
