"""Exact checks of the family P_q (paper, Section 4) for small q.

Usage: python3 -I checks/family.py
For q = 2..6 every configuration of load at most q is listed from the definition (eq. 8 of the source):
1. sum p = m q, and each machine has exactly q configurations of load q: its q - 1 fillers and
   the set of its q point jobs.
2. The point with value 1/q on these configurations is in CLP(P_q, q), so LP(P_q) = q.
3. The equations of a copy (sum of a_t over t != k is 1, for each k) have the unique solution
   a_t = 1/q (exact Gaussian elimination).
4. An assignment has makespan q + 1.
For q = 2, 3, 4 an exact simplex method that does not use steps 1 to 3 decides:
5. CLP(P_q, q) is feasible, and it is empty when one machine is removed from the list of one
   point job.
6. (Proposition 6) The union of P_2 scaled by 3 and P_3 scaled by 2 at T = 6: feasible, empty at
   T = 5 by volume, empty when a point job of P_3 loses one machine.
"""
import os
import sys
from fractions import Fraction as Fr
from itertools import combinations

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from exact_lp import check_point, configs, lp_feasible_exact


def build(q):
    """Machine (c,t) has index (q+1)c + t. Returns sizes, machine lists, number of machines."""
    idx = lambda c, t: (q + 1) * c + t
    p, M = [], []
    for c in range(q):
        for k in range(q + 1):
            p.append(1)
            M.append([idx(c, t) for t in range(q + 1) if t != k])
    for t in range(q + 1):
        for _ in range(q - 1):
            p.append(q)
            M.append([idx(c, t) for c in range(q)])
    return p, M, q * (q + 1)


def unique_solution(rows, rhs):
    """Solution of a square system; fails if it is singular."""
    A = [[Fr(v) for v in r] + [Fr(b)] for r, b in zip(rows, rhs)]
    n = len(A)
    for k in range(n):
        r = next(r for r in range(k, n) if A[r][k] != 0)
        A[k], A[r] = A[r], A[k]
        A[k] = [v / A[k][k] for v in A[k]]
        for r in range(n):
            if r != k:
                f = A[r][k]
                A[r] = [a - f * b for a, b in zip(A[r], A[k])]
    return [row[-1] for row in A]


def drop(M, j, i):
    return [[v for v in Mj if not (jj == j and v == i)] for jj, Mj in enumerate(M)]


def main():
    for q in range(2, 7):
        p, M, m = build(q)
        n, points = len(p), q * (q + 1)
        assert sum(p) == m * q
        x, count = [], 0
        for i in range(m):
            J = [j for j in range(n) if i in M[j]]
            cfg = [C for r in range(len(J) + 1) for C in combinations(J, r) if sum(p[j] for j in C) <= q]
            full = [C for C in cfg if sum(p[j] for j in C) == q]
            fillers = [(j,) for j in J if j >= points]
            assert sorted(full) == sorted(fillers + [tuple(j for j in J if j < points)])
            assert len(full) == q
            count += len(full)
            x += [(i, C, Fr(1, q)) for C in full]
        assert check_point(p, M, m, q, x)
        a = unique_solution([[int(t != k) for t in range(q + 1)] for k in range(q + 1)], [1] * (q + 1))
        assert a == [Fr(1, q)] * (q + 1)
        load = [0] * m
        for c in range(q):
            for k in range(q + 1):
                i = (q + 1) * c + (k + 1) % (q + 1)
                assert i in M[(q + 1) * c + k]
                load[i] += 1
        for t in range(q + 1):
            for f in range(q - 1):
                i = (q + 1) * f + t
                assert i in M[points + (q - 1) * t + f]
                load[i] += q
        assert max(load) == q + 1
        print(f"q={q}: {m} machines, {n} jobs, LP = {q}, {count} full configurations, "
              f"each point job has weight exactly 1/{q} on {q} machines, makespan {max(load)}: verified")

    for q in (2, 3, 4):
        p, M, m = build(q)
        feasible = lp_feasible_exact(p, M, m, q, configs(p, M, m, q))
        D = drop(M, 0, M[0][0])
        dropped = lp_feasible_exact(p, D, m, q, configs(p, D, m, q))
        assert feasible and not dropped
        print(f"q={q}: exact simplex: CLP(P,{q}) feasible: {feasible}; "
              f"after one machine of P(0,0) is removed: {dropped}")

    (pa, Ma, ma), (pb, Mb, mb) = build(2), build(3)
    p = [3 * v for v in pa] + [2 * v for v in pb]
    M = Ma + [[i + ma for i in Mj] for Mj in Mb]
    m = ma + mb
    assert sum(p) == 6 * m
    feasible = lp_feasible_exact(p, M, m, 6, configs(p, M, m, 6))
    D = drop(M, len(pa), M[len(pa)][0])
    dropped = lp_feasible_exact(p, D, m, 6, configs(p, D, m, 6))
    assert feasible and not dropped
    print(f"union of 3*P_2 and 2*P_3: {m} machines, {len(p)} jobs, sum p = {sum(p)} = 6m, "
          f"CLP(P,6) feasible: {feasible}; after one machine of a point job is removed: {dropped}")


if __name__ == "__main__":
    main()
