#!/usr/bin/env bash
# CI entry point. Run from the result folder: bash checks/ci.sh
# Runs the four check scripts and compares their printed output with data/expected_*.txt.
set -euo pipefail
cd "$(dirname "$0")/.."
python3 -m pip install -q -r checks/requirements.txt
out=$(mktemp -d)
python3 checks/check_identity.py > "$out/identity.txt"
python3 checks/check_exact_bound.py > "$out/exact_bound.txt"
python3 checks/check_spikes.py > "$out/spikes.txt"
python3 checks/check_window.py > "$out/window.txt"
for f in identity exact_bound spikes window; do
  python3 checks/compare.py "$out/$f.txt" "data/expected_$f.txt"
done
echo "ci.sh: all checks passed"
