#!/usr/bin/env bash
# CI entry point. Run from the result folder: bash checks/ci.sh   (python3, standard library only)
# 1. checks/check.py: the 10-point sets, Lemma 3 for k <= 6, the algorithm of Theorem 2.
# 2. The numbers that the paper takes from it occur in paper/paper.tex.
set -euo pipefail
cd "$(dirname "$0")/.."
python3 -I checks/check.py
python3 -I - <<'PY'
tex = open("paper/paper.tex").read()
for s in ("t(P)=46/17", "$1430$", "469/167", "461786/100001", "855,1,500,51,1000,51,500,1,855", "0,50,51,138,139,239,240,327,328,378"):
    assert s in tex, s
print("ok   numbers found in paper.tex")
PY
echo "ci.sh: all checks passed"
