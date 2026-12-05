"""Compare the CNF of encode.py with the brute-force search of patterns.py on random colourings.

For a random colouring of K_n, fix every edge variable of the CNF to the colouring. Each remaining clause then has
at most one positive auxiliary literal (Horn form; the script asserts this), so unit propagation from "all
auxiliaries false" decides satisfiability. The CNF must be satisfiable exactly when the colouring has no red
C_a^mon and no blue P_b^alt. The parameters cover the four cells: 3 <= a <= 7, 3 <= b <= 10.
"""
import random
import sys

from encode import Enc
from patterns import blue_alt_path, red_mon_cycle


def horn_sat(clauses, fixed):
    rest = []
    for c in clauses:
        open_lits = []
        sat = False
        for lit in c:
            v = abs(lit)
            if v in fixed:
                if fixed[v] == (lit > 0):
                    sat = True
                    break
            else:
                open_lits.append(lit)
        if not sat:
            assert sum(1 for lit in open_lits if lit > 0) <= 1, "clause not Horn"
            rest.append(open_lits)
    true = set()
    changed = True
    while changed:
        changed = False
        for c in rest:
            pos = [lit for lit in c if lit > 0]
            if all(-lit in true for lit in c if lit < 0):
                if not pos:
                    return False
                if pos[0] not in true:
                    true.add(pos[0])
                    changed = True
    return True


def main(trials=4000, seed=2026):
    rng = random.Random(seed)
    good = bad = 0
    for _ in range(trials):
        n = rng.randint(3, 11)
        a = rng.randint(3, 7)
        b = rng.randint(3, 10)
        p = rng.choice([0.2, 0.35, 0.5, 0.65, 0.8])
        red = [[False] * n for _ in range(n)]
        for i in range(n):
            for j in range(i + 1, n):
                red[i][j] = red[j][i] = rng.random() < p
        enc = Enc(n, a, b)
        assert sorted(enc.E) == [(i, j) for i in range(n) for j in range(i + 1, n)]
        sat = horn_sat(enc.clauses, {v: red[i][j] for (i, j), v in enc.E.items()})
        has = (a <= n and red_mon_cycle(red, a) is not None) or (b <= n and blue_alt_path(red, b) is not None)
        if sat == has:
            print(f"MISMATCH n={n} a={a} b={b} cnf_sat={sat} pattern={has}")
            return 1
        good += sat
        bad += not sat
    print(f"encode.py agrees with brute force on {trials} random colourings "
          f"({good} without either pattern, {bad} with one)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
