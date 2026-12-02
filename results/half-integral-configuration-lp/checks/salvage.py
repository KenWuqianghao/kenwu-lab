"""Exact checks of the limits of Theorem 2 (paper, Sections 4 and 5).

Usage: python3 -I checks/salvage.py
1. Proposition 8: P_q without the fillers F(q,1..q-2) has, at T = q, a half-integral point with at
   most two machines per job, and more than q(q-1) fillers remain (q = 3..12).
2. Proposition 7: the configurations of sP_3 at each T with 3s <= T < 4s are those of P_3 at T = 3 (s = 1..5).
3. The 10-job instance: LP = 14 and IP = 15; job 0 needs all its three machines at T = 14; no proper
   subset of the jobs, and no smaller machine lists with all jobs, gives a gap of 15/14 or more.
"""
import os
import sys
from fractions import Fraction as Fr
from itertools import combinations, product

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from exact_lp import check_point, configs, lp_feasible_exact
from family import build

HALF = Fr(1, 2)


def feasible(p, M, m, T):
    return lp_feasible_exact(p, M, m, T, configs(p, M, m, T))


def makespan(p, M, m):
    best = sum(p)
    for a in product(*M):
        load = [0] * m
        for j, i in enumerate(a):
            load[i] += p[j]
        best = min(best, max(load))
    return best


for q in range(3, 13):
    p, M, m = build(q)
    points = q * (q + 1)
    keep = points + q * (q - 1) + 1
    p, M = p[:keep], M[:keep]
    x = []
    point_machines = {c: [c, (c + 1) % q, q] for c in range(q)}
    for c in range(q):
        need = [2] * (q + 1)
        for t in point_machines[c]:
            C = [k for k in range(q + 1) if k != t and need[k] > 0]
            for k in C:
                need[k] -= 1
            x.append(((q + 1) * c + t, [(q + 1) * c + k for k in C], HALF))
    for t in range(q + 1):
        H = [c for c in range(q) if t in point_machines[c]]
        U = [c for c in range(q) if t not in point_machines[c]]
        first = points + (q - 1) * t
        count = q - 1 if t < q else 1
        for f, c in enumerate(U):
            x.append(((q + 1) * c + t, [first + f], Fr(1)))
        for c in H[:2]:
            x.append(((q + 1) * c + t, [first + count - 1], HALF))
        for c in H[2:]:
            x.append(((q + 1) * c + t, [], HALF))
    assert check_point(p, M, m, q, x)
    assert {v for _, _, v in x} <= {HALF, Fr(1)}
    used = {}
    for i, C, _ in x:
        for j in C:
            used.setdefault(j, set()).add(i)
    assert max(map(len, used.values())) == 2
    assert len(p) - points == q * q - q + 1 > q * (q - 1)
    print(f"q={q}: after {q - 2} fillers are deleted: half-integral point, at most 2 machines per job, "
          f"{len(p) - points} fillers > {q * (q - 1)}: verified")

p, M, m = build(3)
base = configs(p, M, m, 3)
for s in range(1, 6):
    for T in range(3 * s, 4 * s):
        assert configs([s * v for v in p], M, m, T) == base
print("s=1..5: the configurations of sP_3 at each T in [3s,4s) are those of P_3 at 3: verified")

p = [5, 1, 5, 6, 10, 8, 3, 9, 6, 8]
M = [[1, 2, 4], [2, 3], [1, 4], [2, 3], [3, 4], [0, 3], [2], [0, 2], [0, 3], [1]]
m = 5
assert not feasible(p, M, m, 13) and feasible(p, M, m, 14)
assert makespan(p, M, m) == 15
for i in M[0]:
    assert not feasible(p, [[a for a in M[0] if a != i]] + M[1:], m, 14)
print(f"10-job instance: {len(p)} jobs, {m} machines, LP = 14, IP = 15, "
      "job 0 needs all its 3 machines at T = 14: verified")


def keeps_gap(p, M):
    """IP/LP >= 15/14, that is, the configuration LP is feasible at floor(14 IP / 15)."""
    T = 14 * makespan(p, M, m) // 15
    return T >= max(p) and sum(p) <= m * T and feasible(p, M, m, T)


subsets = [J for r in range(1, 10) for J in combinations(range(10), r)]
assert not any(keeps_gap([p[j] for j in J], [M[j] for j in J]) for J in subsets)
print(f"10-job instance: none of the {len(subsets)} nonempty proper job subsets has gap at least 15/14: verified")
lists = [[list(s) for r in range(1, len(Mj) + 1) for s in combinations(Mj, r)] for Mj in M]
choices = list(product(*lists))
assert not any(keeps_gap(p, list(N)) for N in choices if list(N) != M)
print(f"10-job instance: none of the {len(choices) - 1} smaller choices of the machine lists has gap at least 15/14: verified")
keep = [j for j in range(10) if j not in (1, 5, 6)]
p, M = [p[j] for j in keep], [[1, 4]] + [M[j] for j in keep[1:]]
assert max(map(len, M)) <= 2
assert not feasible(p, M, m, 12) and feasible(p, M, m, 13) and makespan(p, M, m) == 15
print("10-job instance without jobs 1, 5, 6 and with M_0 = {1,4}: at most 2 machines per job, LP = 13, IP = 15: verified")
