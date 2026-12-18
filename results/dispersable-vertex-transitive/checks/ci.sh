#!/usr/bin/env bash
# bash checks/ci.sh        : check.py, and both enumeration programs for b = 0..4
# bash checks/ci.sh full   : the same, with b = 0..6 (all cases of Theorem 4)
# CXX selects the C++17 compiler (default: c++).
set -euo pipefail
cd "$(dirname "$0")/.."
last=4; [ "${1:-}" = full ] && last=6
out="$(mktemp -d)"
python3 -I checks/check.py | tee "$out/check.txt"
diff "$out/check.txt" checks/expected/check.txt
${CXX:-c++} -O3 -std=c++17 -o "$out/enum" checks/enum.cpp
${CXX:-c++} -O3 -std=c++17 -o "$out/second" checks/second.cpp
"$out/enum" 15 8 0 "$last" 2>&1 | sed 's/ sets T=.* layouts/ layouts/' | tee "$out/enum.txt"
diff "$out/enum.txt" <(head -n $((last+1)) checks/expected/enum.txt)
for b in $(seq 0 "$last"); do "$out/second" 15 "$b" 8 2>&1 | grep '^b='; done | tee "$out/second.txt"
diff "$out/second.txt" <(head -n $((last+1)) checks/expected/second.txt)
echo "ci.sh: all checks passed (b = 0..$last)"
