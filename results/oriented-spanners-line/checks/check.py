#!/usr/bin/env python3
"""One-page plane oriented spanners of points on a line. Standard library, exact integer arithmetic.
1. The 10-point set with minimum dilation 46/17 > 1+Phi: all 1430 maximal 1-PPB graphs.
2. Lemma 3: every maximal 1-PPB graph on 2k points, k = 2..6 (7 with --long).
3. Theorem 2: the merging algorithm, with its invariants and the dilation of its output, on random and structured sets."""
import random
import sys
from fractions import Fraction as F
from functools import lru_cache


def fail(msg):
    print("FAIL", msg)
    sys.exit(1)


def le_phi(a, b, c):
    """a <= b + c*Phi, exact, for integers a, b, c with c >= 0. (2(a-b)-c)/c <= sqrt 5."""
    s = 2 * (a - b) - c
    return s <= 0 or s * s <= 5 * c * c


@lru_cache(None)
def triangulations(l, r):
    """Edge sets (span >= 2) of all triangulations over the points l..r, with the edge (l, r)."""
    if r - l < 2:
        return [()]
    return [a + b + ((l, r),) for m in range(l + 1, r) for a in triangulations(l, m) for b in triangulations(m, r)]


def shortest_walks(p, back):
    """Floyd-Warshall on the oriented graph: baseline to the right, back edges to the left."""
    n, inf = len(p), 10**30
    d = [[0 if i == j else inf for j in range(n)] for i in range(n)]
    for i in range(n - 1):
        d[i][i + 1] = p[i + 1] - p[i]
    for l, r in back:
        d[r][l] = p[r] - p[l]
    for k in range(n):
        for i in range(n):
            x = d[i][k]
            if x < inf:
                for j in range(n):
                    if x + d[k][j] < d[i][j]:
                        d[i][j] = x + d[k][j]
    return d


def dilation(p, back):
    """Oriented dilation over ALL pairs, from the definition."""
    n, d, w = len(p), shortest_walks(p, back), F(0)
    for i in range(n):
        for j in range(i + 1, n):
            tri = min(abs(p[i] - p[j]) + abs(p[i] - p[k]) + abs(p[j] - p[k]) for k in range(n) if k not in (i, j))
            w = max(w, F(d[i][j] + d[j][i], tri))
    return w


def points(gaps):
    p = [0]
    for g in gaps:
        p.append(p[-1] + g)
    return p


SECOND = (855, 1, 500, 51, 1000, 51, 500, 1, 855)
TIGHT = (87436, 99376, 60707, 6893, 7393, 100000, 1, 99980, 61824)


def part1():
    p = [0, 50, 51, 138, 139, 239, 240, 327, 328, 378]
    graphs = triangulations(0, 9)
    best = min(dilation(p, g) for g in graphs)
    if len(graphs) != 1430 or best != F(46, 17) or le_phi(best.numerator, best.denominator, best.denominator):
        fail(f"10-point set {best}")
    print(f"ok   10 points, {len(graphs)} graphs: minimum dilation {best} = {float(best):.5f} > 1+Phi")
    best = min(dilation(points(SECOND), g) for g in graphs)
    if best != F(1407, 501):
        fail(f"second 10-point set {best}")
    print(f"ok   second 10-point set: minimum dilation {best} = {float(best):.5f}")


def part2(kmax):
    """Points a_1,b_1,...,a_k,b_k = 0..2k-1. Claim: in every graph some inner point of some interval j has only closed walks
    whose extent contains the intervals j-1, j, j+1 (those that exist)."""
    for k in range(2, kmax + 1):
        n = 2 * k
        for g in triangulations(0, n - 1):
            if not any(all_walks_long(g, m, k) for m in range(1, n - 1)):
                fail(f"k={k} graph {g}")
        print(f"ok   Lemma 3, k={k}: all {len(triangulations(0, n - 1))} maximal graphs have a forced point")


def all_walks_long(g, m, k):
    j = m // 2
    left, right = 2 * max(j - 1, 0), 2 * min(j + 1, k - 1) + 1
    ext = [(l, r) for l, r in g if l < m < r]
    a, b = [l for l, r in g if r == m], [r for l, r in g if l == m]
    ext += [(l, r) for l in a for r in b]
    return all(l <= left and r >= right for l, r in ext)


def merge_spanner(p):
    """The algorithm of Theorem 2. Returns the back edges. Asserts the invariants after each step."""
    n = len(p)
    cut, edges, first_l, first_r = list(range(n)), [], {}, {}
    gap = lambda i: p[i + 1] - p[i]                     # gap i is between the points i and i+1

    def join(i):                                        # join the blocks on both sides of cut[i]
        l, r = cut[i - 1], cut[i + 1]
        edges.append((l, r))
        first_r.setdefault(l, p[r] - p[l])
        first_l.setdefault(r, p[r] - p[l])
        del cut[i]

    size = lambda i: p[cut[i + 1]] - p[cut[i]]          # block i is between cut[i] and cut[i+1]
    single = lambda i: cut[i + 1] - cut[i] == 1
    while len(cut) > 2:
        i = min(range(1, len(cut) - 1), key=lambda i: p[cut[i + 1]] - p[cut[i - 1]])
        s = p[cut[i + 1]] - p[cut[i - 1]]
        P, Q = i - 1, i
        bu = P > 0 and single(P - 1) and not le_phi(s, 2 * gap(cut[P]), size(P - 1))
        bz = Q + 2 < len(cut) and single(Q + 1) and not le_phi(s, 2 * gap(cut[Q + 1] - 1), size(Q + 1))
        if not (bu or bz):
            join(i)
        elif not single(P) and not single(Q):
            if bz:
                join(i + 1)
            if bu:
                join(i - 1)
        else:
            if (bu and single(P)) or (bz and single(Q)) or (bu and bz):
                fail("a blocked end next to a single gap")
            join(i)
            join(i - 1 if bu else i)
        for c in range(1, len(cut) - 1):
            m = cut[c]
            g, h, A, B = gap(m - 1), gap(m), size(c - 1), size(c)
            if single(c - 1) and single(c):
                continue
            if single(c - 1):
                good = le_phi(B, 2 * h, g) and first_r[m] <= 2 * h + g
            elif single(c):
                good = le_phi(A, 2 * g, h) and first_l[m] <= 2 * g + h
            else:
                good = le_phi(first_l[m] + first_r[m], 3 * (g + h), g + h)
            if not good:
                fail(f"invariant at {m} {p}")
    return edges


def part3(runs):
    rng, worst = random.Random(1), F(0)
    for t in range(runs):
        n = rng.randint(3, 22)
        kind = t % 4
        if kind == 0:
            gaps = [rng.randint(1, 1000) for _ in range(n - 1)]
        elif kind == 1:
            gaps = [int(10 ** (rng.random() * 8)) for _ in range(n - 1)]
        elif kind == 2:
            gaps = [rng.choice([1, 1000, 1618, 2618, 2000, 1999, 500]) * 1000 + rng.randint(0, 9) for _ in range(n - 1)]
        else:
            gaps = [rng.randint(1, 20) if i % 2 else rng.randint(300, 3000) * 100 for i in range(n - 1)]
        p = points(gaps)
        e = merge_spanner(p)
        if len(e) != n - 2 or any(a < c < b < d for a, b in e for c, d in e):
            fail("not a maximal one-page plane graph")
        x = dilation(p, e)
        if not le_phi(x.numerator, 3 * x.denominator, x.denominator):
            fail(f"dilation {x} {p}")
        worst = max(worst, x)
    x = dilation(points(TIGHT), merge_spanner(points(TIGHT)))
    if not (F(4617, 1000) < x and le_phi(x.numerator, 3 * x.denominator, x.denominator)):
        fail(f"extreme set {x}")
    print(f"ok   Theorem 2: a 10-point set with output dilation {x} = {float(x):.5f}")
    print(f"ok   Theorem 2: {runs} sets, invariants hold, largest dilation of the output {float(worst):.4f} <= 3+Phi = 4.6180")


if __name__ == "__main__":
    part1()
    part2(7 if "--long" in sys.argv else 6)
    part3(40000 if "--long" in sys.argv else 4000)
    print("PASS")
