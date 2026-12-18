#!/usr/bin/env bash
# CI entry point. Run from the result folder: bash checks/ci.sh   (python3, standard library only)
# 1. checks/check.py: the identity of Theorem 1, Tang's triples, Corollaries 1 and 2, the matrix identity (4), Remark 3.
# 2. The numbers that the paper takes from it occur in paper/paper.tex.
set -euo pipefail
cd "$(dirname "$0")/.."
python3 -I checks/check.py
python3 -I - <<'PY'
tex = open("paper/paper.tex").read()
for s in ("p=13,17,19,23,37,41,43,47,59,61,67,71,73,89,97", "$3072$", "$120$ coefficients", "$n<20000$", "r_d=2^{p-1}",
          "r_0=p\\,Q_2\\bigl(\\frac{pp'-1}{12}\\bigr)+[p=p']", "16\\prod_{m\\ge1}(1+q^m)^{10}", "$25$ triples"):
    assert s in tex, s
print("ok   numbers found in paper.tex")
PY
echo "ci.sh: all checks passed"
