#!/usr/bin/env bash
# CI entry point. Run from the result folder: bash checks/ci.sh   (python3, standard library only)
# 1. checks/check.py: the examples and the family of the proof for k = 4,...,8.
# 2. The matrices and the numbers of the paper agree with exact integer arithmetic.
set -euo pipefail
cd "$(dirname "$0")/.."
python3 -I checks/check.py
python3 -I - <<'PY'
import re
tex = open("paper/paper.tex").read()
mats = [[[int(x) for x in row.split("&")] for row in m.split(r"\\")] for m in re.findall(r"\\begin\{pmatrix\}([-0-9&\\]+)\\end\{pmatrix\}", tex)]
M, A, S = mats
mul = lambda X, Y: [[sum(a * b for a, b in zip(r, c)) for c in zip(*Y)] for r in X]
assert mul(M, M) == A and min(map(min, A)) == 12
assert mul(mul(A, A), M)[0][1] == -1436831
N = [[x + (i == j) for j, x in enumerate(r)] for i, r in enumerate(M)]
N2 = mul(N, N)
assert min(map(min, N2)) == 8 and mul(mul(N2, N2), N)[0][1] == -1116176
assert S == [[2, 1, 10, 0, 0], [1, 2, 0, 10, 0], [10, 0, 100, 0, 50], [0, 10, 0, 100, 50], [0, 0, 50, 50, 75]]
for s in ("-1436831", "-1116176", "x^2(x-101)(x^2-372x+21315)", "-19.175"):
    assert s in tex, s
print("ok   matrices and numbers of paper.tex")
PY
echo "ci.sh: all checks passed"
