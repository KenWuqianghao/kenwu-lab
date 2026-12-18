#!/usr/bin/env bash
# CI entry point. Run from the result folder: bash checks/ci.sh   (python3, standard library only)
# 1. checks/check.py: the algebras of Theorem 1, the counts for p = 2 and 3, tests of Theorem 2 and of its proof.
# 2. The numbers that the paper takes from it occur in paper/paper.tex.
set -euo pipefail
cd "$(dirname "$0")/.."
python3 -I checks/check.py
python3 -I - <<'PY'
from fractions import Fraction as F
tex = open("paper/paper.tex").read()
for s in (r"q^{2p-1}+q^3+2q^2-2q-2+\frac1q", r"2368=18.5\cdot128", "$841/3$"): assert s in tex, s
val = lambda p, q: q**(2*p-1) + q**3 + 2*q*q - 2*q - 2 + F(1, q)
assert val(2, 2) == F(37, 2) and val(3, 3) == F(841, 3) and val(2, 2) * 128 == 2368
print("ok   numbers found in paper.tex")
PY
echo "ci.sh: all checks passed"
