#!/usr/bin/env bash
# CI entry point. Run from the result folder: bash checks/ci.sh   (needs python3 with venv, and network for the packages)
# 1. check.py: standard library only.
# 2. computed/run.py: exact counts and searches; must leave the recorded logs unchanged.
set -euo pipefail
cd "$(dirname "$0")/.."
out="$(mktemp -d)"
python3 -I checks/check.py | tee "$out/check.txt"
tail -n 1 "$out/check.txt" | grep -q "ALL PASS"
python3 -m venv "$out/venv"
"$out/venv/bin/pip" install -q -r checks/requirements.txt
cp -r checks/computed "$out/computed"
"$out/venv/bin/python" -I "$out/computed/run.py"
diff -r checks/computed/logs "$out/computed/logs"
echo "ci.sh: all checks passed"
