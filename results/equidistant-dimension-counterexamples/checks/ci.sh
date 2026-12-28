#!/usr/bin/env bash
# CI entry point. Run from the result folder: bash checks/ci.sh   (CXX selects the C++17 compiler, default c++)
# 1. check.py: all claims of the paper except order 81 and the searches that need nauty.
# 2. search/order81.cpp: orders 27 and 81, exhaustive; summary lines as in search/order81-exact.log.
set -euo pipefail
cd "$(dirname "$0")/.."
out="$(mktemp -d)"
python3 -I checks/check.py | tee "$out/check.txt"
tail -n 1 "$out/check.txt" | grep -q "ALL PASS"
${CXX:-c++} -O2 -std=c++17 -o "$out/order81" checks/search/order81.cpp
"$out/order81" 27 81 | grep "^n=" | tee "$out/order81.txt"
diff "$out/order81.txt" checks/search/order81-exact.log
echo "ci.sh: all checks passed"
