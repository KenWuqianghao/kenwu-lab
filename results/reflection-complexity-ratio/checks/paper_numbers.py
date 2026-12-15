#!/usr/bin/env python3
"""Check that the table rows of paper/paper.tex are the numbers of checks/expected/."""
import re
import sys

tex = re.sub(r"\s+", " ", open("paper/paper.tex").read())
verify = open("checks/expected/verify.txt").read()
other = open("checks/expected/independent_check.txt").read()
want = []
for L, row in re.findall(r"L = (\d\.\d{4})\s+r/C = (.*)", verify):
    want.append(L + " & " + " & ".join(row.split()))
for row in re.findall(r"rho = \d, L = \S+: (.*)", verify):
    want.append(" & ".join(row.split(" | ")))
small = re.search(r"n = 0\.\.8: (.*)", verify).group(1)
want.append("$" + small.replace(" ", "$, $") + "$")
for n, C, r, ratio in re.findall(r"triangular, n = (1000): C = (\d+), r = (\d+), r/C = ([\d.]+)", other):
    want.append(f"$C({n})={C}$ and $r({n})={r}$")
missing = [w for w in want if w not in tex]
print("paper numbers match checks/expected" if not missing else f"missing in paper.tex: {missing}")
sys.exit(1 if missing else 0)
