#!/usr/bin/env bash
# CI entry point. Run from the result folder: bash checks/ci.sh   (needs python3 and a C compiler; CC selects it)
# 1. checks/check.py: all numbers of the paper except the order-39 example, exact integers.
# 2. checks/separators.c: the table nu_k of the cubic graph with 38 vertices (order-39 example).
# 3. The numbers that the paper takes from these programs occur in paper/paper.tex.
set -euo pipefail
cd "$(dirname "$0")/.."
python3 -I checks/check.py
out="$(mktemp -d)"
${CC:-cc} -O2 -o "$out/separators" checks/separators.c
"$out/separators" 8 < data/cubic38.txt | tee "$out/table.txt"
python3 -I - "$out/table.txt" <<'PY'
import sys
from fractions import Fraction
nu = list(map(int, open(sys.argv[1]).read().split()))
tex = open("paper/paper.tex").read()
lines = open("data/cubic38.txt").read().split("\n")[1:58]
deg = [0] * 38
for l in lines:
    for v in l.split(): deg[int(v)] += 1
assert deg == [3] * 38 and len({frozenset(l.split()) for l in lines}) == 57
kappa = min(Fraction(c, k) for k, c in enumerate(nu, 1))
bound = kappa * 19 * 19 - 2 * 57
assert len(nu) == 19 and kappa == Fraction(4, 9) and 46 < bound < 47
for s in ("(" + ",".join(map(str, nu)) + ")", r"\kappa=\frac49", r"\ge47>39", r"\ge99-72=27>25", r"\ge508>116", r"\defc(G)\ge146", r"\defc(B)\ge538"):
    assert s in tex, s
print("ok   order 39: def_c >=", -(-bound.numerator // bound.denominator), "> 39; numbers found in paper.tex")
PY
echo "ci.sh: all checks passed"
