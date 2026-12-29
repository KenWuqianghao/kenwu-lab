#!/usr/bin/env bash
# CI entry point. Run from the result folder: bash checks/ci.sh   (needs Python 3.12 or 3.13 with venv, and network for the packages)
# check.py: all cases of the proof except m = 7; the enumeration must leave the recorded output unchanged.
# m = 7 (m7.sh, 3459386 graphs, about 6 minutes, needs geng of nauty) is not repeated here; its output is checks/out/m7.txt.
set -euo pipefail
cd "$(dirname "$0")/.."
out="$(mktemp -d)"
trap 'rm -rf "$out"' EXIT
python3 -m venv "$out/venv"
"$out/venv/bin/pip" install -q -r checks/requirements.txt
cp -r checks "$out/checks"
"$out/venv/bin/python" "$out/checks/check.py" 3 | tee "$out/check.txt"
tail -n 1 "$out/check.txt" | grep -qx "ALL PASS"
for f in enum layer3 direct8; do diff "checks/out/$f.txt" "$out/checks/out/$f.txt"; done
echo "ci.sh: all checks passed"
