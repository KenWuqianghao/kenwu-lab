#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
python3 -m pip install -q -r checks/requirements.txt
out=$(mktemp -d)
python3 checks/all.py > "$out/all.txt"
python3 checks/cert.py > "$out/cert.txt"
python3 checks/descent_check.py > "$out/descent_check.txt"
for f in all cert descent_check; do
  python3 checks/compare.py "$out/$f.txt" "data/expected_$f.txt"
done
echo "ci.sh: all checks passed"
