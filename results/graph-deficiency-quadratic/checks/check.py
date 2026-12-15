#!/usr/bin/env python3
"""Checks for "The deficiency of a graph can be quadratic in its order". Standard library, exact integers.
Run from the result folder: python3 -I checks/check.py"""
import itertools, random
from fractions import Fraction
from pathlib import Path
DATA = Path(__file__).resolve().parent.parent / "data"


def need(ok, text):
    if not ok:
        raise SystemExit("FAIL: " + text)
    print("ok  ", text)


def max_matching(adj, left, right):
    mate = {}
    def grow(u, seen):
        for v in adj[u]:
            if v in right and v not in seen:
                seen.add(v)
                if v not in mate or grow(mate[v], seen):
                    mate[v] = u
                    return True
        return False
    return sum(grow(u, set()) for u in left)


def cut_table(adj, cmax):
    """nu_k for k <= n/2 by enumeration of the separators C with |C| <= cmax (Koenig)."""
    n = len(adj); mask = [sum(1 << w for w in adj[v]) for v in range(n)]
    nu = [0] + [cmax + 1] * (n // 2); full = (1 << n) - 1
    for c in range(cmax, 0, -1):
        for C in itertools.combinations(range(n), c):
            rest = full
            for v in C: rest &= ~(1 << v)
            sums = 1
            while rest:
                comp = front = rest & -rest
                while front:
                    nxt = 0
                    while front:
                        b = front & -front; nxt |= mask[b.bit_length() - 1]; front ^= b
                    front = nxt & rest & ~comp; comp |= front
                rest &= ~comp; sums |= sums << bin(comp).count("1")
            for k in range(1, n // 2 + 1):
                lo = max(0, k - c)
                if nu[k] > c and sums >> lo & ((1 << (k - lo + 1)) - 1): nu[k] = c
    return nu[1:]


def deficiency(nv, coloured):
    S = [[] for _ in range(nv)]
    for u, v, c in coloured: S[u].append(c); S[v].append(c)
    if any(len(set(s)) != len(s) for s in S): raise SystemExit("FAIL: colouring not proper")
    return [max(s) - min(s) + 1 - len(s) if s else 0 for s in S]


# 1. The cone over the McGee graph, order 25
n = 24; adj = [set() for _ in range(n)]
for i in range(n):
    for j in (i + 1, i - 1, i + (12, 7, -7)[i % 3]): adj[i].add(j % n); adj[j % n].add(i)
need(all(len(a) == 3 for a in adj), "McGee graph: 24 vertices, 3-regular")
nu = cut_table(adj, 6)
need(nu == [1, 2, 3, 3, 4, 4, 5, 5, 6, 6, 7, 7], f"McGee graph: nu_1..nu_12 = {nu}")
total = 2 * sum(nu[:-1]) + nu[-1]
need(total - 2 * 36 == 27 > 25, f"def(McGee cone) >= {total} - 72 = 27 > 25")
rnd = random.Random(1)
for _ in range(3000):
    k = rnd.randint(1, 12); S = set(rnd.sample(range(n), k))
    if max_matching(adj, S, set(range(n)) - S) < nu[k - 1]: raise SystemExit("FAIL: table against matchings")
print("ok   3000 random cuts of the McGee graph respect the table (direct matchings)")
col = [tuple(map(int, l.split())) for l in open(DATA / "mcgee_cone_44.txt")]
E = {frozenset((i, j)) for i in range(n) for j in adj[i]} | {frozenset((i, 24)) for i in range(n)}
need({frozenset(e[:2]) for e in col} == E and len(col) == len(E) and sum(deficiency(25, col)) == 44,
     "data/mcgee_cone_44.txt is a colouring of the McGee cone with deficiency 44")


# 2. Projective planes over the prime field F_q
def plane(q):
    P = [(1, a, b) for a in range(q) for b in range(q)] + [(0, 1, a) for a in range(q)] + [(0, 0, 1)]
    N = [{j for j, y in enumerate(P) if sum(s * t for s, t in zip(x, y)) % q == 0} for x in P]
    ok = all(len(a) == q + 1 for a in N) and all(len(a & b) == 1 for a, b in itertools.combinations(N, 2))
    return ok and all((i in N[j]) == (j in N[i]) for i in range(len(P)) for j in range(i))


for q in (2, 3, 5, 7, 11):
    need(plane(q), f"PG(2,{q}): n = {q*q+q+1}, symmetric, degrees {q+1}, two neighbourhoods share one point")


def g(q, x):  # |N*(X)| >= g for |X| = x, rounded up
    m = q * q + q + 1
    return -(-(m + q) * x // (q + x))


for q in (2, 3, 4, 5, 7, 8, 9, 11, 13):
    m = q * q + q + 1
    for s in range(1, m // 2 + 1):
        d = max(min(x, s + x - Fraction((m + q) * x, q + x)) for x in range(1, s + 1))
        if d * m > 2 * q * s: raise SystemExit("FAIL: Lemma 8")
    for s in range(1, m + 1):
        d = max(min(x, s - Fraction((m + q) * x, q + x)) for x in range(1, s + 1))
        if d > 0 and d * d * m > q * s * s: raise SystemExit("FAIL: Lemma 9")
print("ok   Lemmas 8 and 9 (inequalities) for q <= 13, all sizes")
q, m = 7, 57
v = Fraction((m - 2 * q) * (m - 1), 4) - m * (q + 1)
need(v == 146 > m + 1, f"Theorem 1(a), q = 7: def_c >= {v} > {m+1}")
q, m = 11, 133  # (1-2r) m(m-1)/2 - 2m(q+1) > 2m+2 with r = sqrt(q/m)
lhs = Fraction(m * (m - 1), 2) - 2 * m * (q + 1)
t = lhs - 537
need(t > 0 and t * t * m > q * (m * (m - 1)) ** 2, "Theorem 1(b), q = 11: def_c > 537, so >= 538 > 268")

need(Fraction(91 * (81 - 63 - 4), 4) == Fraction(637, 2) and 2 * 91 + 1 == 183, "Theorem 1(c), q = 9: def_c >= 318.5, so >= 319 > 183")
need(all((q * q + q + 1) * (q * q - 7 * q - 4) > 4 * (2 * (q * q + q + 1) + 1) for q in range(9, 10000)) and 73 * 4 < 4 * 147,
     "Theorem 1(c): the bound is more than 2n+1 for 9 <= q < 10000, not for q = 8")
for q in (3, 4, 5, 7, 8, 9):  # number of crossing vertices: k >= min(s, n-s)
    m = q * q + q + 1; gg = [Fraction((m + q) * x, q + x) for x in range(m + 1)]
    for s in range(m + 1):
        for x in range(s + 1):
            for y in range(max(0, m - x - min(s, m - s) + 1), m - s + 1):  # for other y, n-x-y is sufficient
                if gg[x] - x + gg[y] - y < min(s, m - s): raise SystemExit("FAIL: Theorem 1(c)")
print("ok   Theorem 1(c): k >= min(s, n-s) for all s, x, y, for q = 3, 4, 5, 7, 8, 9")


def erdos_cross(q, seed):
    """Random proper colouring of the graph F; each threshold must have k >= min(s, n-s) crossing vertices."""
    P = [(1, a, b) for a in range(q) for b in range(q)] + [(0, 1, a) for a in range(q)] + [(0, 0, 1)]
    m = len(P); R = random.Random(seed); c = list(range(m)); R.shuffle(c)
    S = [{c[l]} for l in range(m)] + [set() for _ in range(m)]; mode = seed % 3
    ed = [(l, m + p) for l in range(m) for p in range(m) if sum(a * b for a, b in zip(P[l], P[p])) % q == 0]; R.shuffle(ed)
    for l, p in ed:
        want = (c[l], m // 2, R.randrange(m))[mode]; d = 0
        while True:
            t = [z for z in (want + d, want - d) if z not in S[l] and z not in S[p]]
            if t: S[l].add(t[0]); S[p].add(t[0]); break
            d += 1
    for th in range(m - 1):
        s = th + 1; k = sum(min(z) <= th < max(z) for z in S)
        if k < min(s, m - s): return False
    return True


need(all(erdos_cross(q, sd) for q in (5, 7, 11) for sd in range(6)), "Theorem 1(c): crossing vertices in 18 random colourings of F, q = 5, 7, 11")


def bipartite_bound(q):
    """Minimum over colour orders: each threshold adds at most one point and at most one line."""
    m = q * q + q + 1
    D = [[max(min(x, max(0, x - max(0, g(q, x) - b))) for x in range(a + 1)) if a else 0 for b in range(m + 1)]
         for a in range(m + 1)]
    def nu2(a, b):
        if a + b > m: a, b = m - a, m - b
        return a + b - D[a][b] - D[b][a]
    f = [[0] * (m + 1) for _ in range(m + 1)]
    for a in range(m + 1):
        for b in range(m + 1):
            if a or b:
                f[a][b] = nu2(a, b) + min(f[i][j] for i, j in ((a - 1, b), (a, b - 1), (a - 1, b - 1)) if i >= 0 <= j)
    return f[m][m] - 2 * m * (q + 1)


v = bipartite_bound(7)
need(v == 508 > 116, f"double cone over the incidence graph of PG(2,7): def >= {v} > 116")


# 3. The colourings of the upper bounds, on random sparse graphs with hubs (greedy blocks instead of Vizing blocks)
def greedy(edges):
    used, out = {}, []
    for u, v in edges:
        c = 0
        while c in used.setdefault(u, set()) or c in used.setdefault(v, set()): c += 1
        used[u].add(c); used[v].add(c); out.append((u, v, c))
    return out, 1 + max((c for *_, c in out), default=0)


for trial in range(60):
    h, w = rnd.randint(0, 4), rnd.randint(20, 90)
    low = [(h + i, h + j) for i, j in itertools.combinations(range(w), 2) if rnd.random() < 3 / w]
    low += [(i, j) for i, j in itertools.combinations(range(h), 2)]
    block, b = greedy(low); p = (w + 1) // 2; C = [(u, v, p + 1 + c) for u, v, c in block]
    for i in range(1, h + 1):
        for j in range(1, w + 1):
            if rnd.random() < .9:
                c = i + j - 1; C.append((i - 1, h + j - 1, c if c <= p else c + b))
    d = deficiency(h + w, C)
    if any(d[h + j - 1] > abs(p - j) + h + b for j in range(1, w + 1)): raise SystemExit("FAIL: Theorem 2 colouring")
print("ok   colouring in the proof of Theorem 2(a): 60 random graphs, proper, def(w_j) <= |p-j|+h+b")
for al in range(0, 400):
    for be in range(0, al + 1):
        if al <= 3 * be: val = Fraction((al + be) ** 2, 16) + Fraction(be * (al - be), 2) + Fraction((3 * be - al) ** 2, 16); okay = val == Fraction((al + be) ** 2, 8)
        else: okay = 8 * be * (al - be) <= (al + be) ** 2
        if not okay: raise SystemExit("FAIL: bipartite cost")
print("ok   identity (al-om)^2/4 + be*om + ((be-om)+)^2/4 <= (al+be)^2/8 for al <= 400")
print("PASS")
