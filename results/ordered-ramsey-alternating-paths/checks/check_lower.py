"""Check the four lower-bound colourings by brute force.

Each certificate in lower_bounds.json is a level word w of length n = f(a,b) - 1. The edge ij is blue when
the levels w[i], w[j] are at cyclic distance at most 1 modulo 2a - 1, and red otherwise. For each cell this
script checks, over all increasing tuples:
  - there is no red C_a^mon (and, for a = 3, no red K_3),
  - there is no blue P_b^alt,
so R_ord(C_a^mon, P_b^alt) > n. Two positive controls show that the search is not vacuous: the colouring has a
blue P_{b-1}^alt and, for a >= 4, a red C_{a-1}^mon.
It also checks that the word is the one that construction() below (the colouring of the Lean proof) gives.
"""
import json
import os
import sys

from patterns import blue_alt_path, f413, red_clique, red_mon_cycle


def construction(a, b):
    """Level word of the colouring in Solution.lean (levels 0..T, T = 2a - 2), as a list."""
    m = b - 1
    o = (m - 1) // 2
    e = m - o
    T = 2 * a - 2
    w = ([0] + [0, 1] * o) if m % 2 == 0 else ([0, 1] * o + [0])
    for level in range(2, T - 1):
        w += [level] * (e if level % 2 == 0 else o)
    w += ([T, T - 1] * o + [T]) if m % 2 == 0 else ([T - 1, T] * o)
    return w


def colouring(w, a):
    q = 2 * a - 1
    n = len(w)
    red = [[False] * n for _ in range(n)]
    for i in range(n):
        for j in range(n):
            d = (w[i] - w[j]) % q
            red[i][j] = i != j and min(d, q - d) >= 2
    return red


def main():
    here = os.path.dirname(os.path.abspath(__file__))
    with open(os.path.join(here, "lower_bounds.json")) as fh:
        certs = json.load(fh)
    ok = True
    for c in certs:
        a, b, n = c["a"], c["b"], c["n"]
        w = [int(t) for t in c["levels"].split()]
        red = colouring(w, a)
        cyc = red_mon_cycle(red, a)
        path = blue_alt_path(red, b)
        ctl_path = blue_alt_path(red, b - 1)
        ctl_cyc = red_mon_cycle(red, a - 1) if a >= 4 else "n/a"
        good = (len(w) == n == f413(a, b) - 1 and w == construction(a, b)
                and all(red[i][j] == red[j][i] for i in range(n) for j in range(n))
                and cyc is None and path is None and ctl_path is not None and ctl_cyc is not None)
        line = (f"(a,b)=({a},{b}) n={n} f-1={f413(a, b) - 1} word=construction:{w == construction(a, b)} "
                f"red C_{a}^mon:{cyc} blue P_{b}^alt:{path} control blue P_{b - 1}^alt:{ctl_path is not None} "
                f"control red C_{a - 1}^mon:{ctl_cyc if ctl_cyc == 'n/a' else ctl_cyc is not None}")
        if a == 3:
            tri = red_clique(red, 3)
            good = good and tri is None
            line += f" red K_3:{tri}"
        print(line + (" OK" if good else " FAIL"))
        ok = ok and good
    print("all lower-bound colourings valid" if ok else "FAILED")
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
