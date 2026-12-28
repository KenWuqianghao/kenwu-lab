

#!/usr/bin/env python3
"""Checks for the paper "Counterexamples to two conjectures on the equidistant dimension of graphs".

Standalone, Python 3 standard library only, exact integer arithmetic.  Usage: python3 check.py [largest order of trees, default 16]
The test of all trees uses 3 processes (order 18: about 2 minutes).
Section numbers in the output are those of the paper.  The last line is ALL PASS if each claim holds.
Not here: order 81 (search/order81.cpp; search/order81.py needs OR-Tools) and the other searches in search/ (need nauty).
"""
import sys
import time
from multiprocessing import Pool
from itertools import combinations, product
T0 = time.time()
RESULTS = []


def claim(text, ok):
    RESULTS.append(bool(ok))
    print("%s  %s  [%.0f s]" % ("PASS" if ok else "FAIL", text, time.time() - T0), flush=True)


# ---------------------------------------------------------------- definitions
def neighbours(n, edges):
    N = [set() for _ in range(n)]
    for a, b in edges:
        assert a != b
        N[a].add(b)
        N[b].add(a)
    return N


def distances(N):
    out = []
    for r in range(len(N)):
        D = {r: 0}
        queue = [r]
        for x in queue:
            for y in N[x]:
                if y not in D:
                    D[y] = D[x] + 1
                    queue.append(y)
        assert len(D) == len(N), "graph is not connected"
        out.append([D[i] for i in range(len(N))])
    return out


def resolving(d, W):
    return all(any(d[x][w] != d[y][w] for w in W) for x, y in combinations(range(len(d)), 2))


def equalizer(d, S):
    inside = set(S)
    rest = [v for v in range(len(d)) if v not in inside]
    return all(any(d[x][s] == d[y][s] for s in S) for x, y in combinations(rest, 2))


def doubly_resolving(d, D):
    return all(len({d[u][x] - d[u][y] for u in D}) > 1 for x, y in combinations(range(len(d)), 2))


def minimum_sets(d, test):
    """Brute force: all sets of minimum size that pass the test."""
    for k in range(1, len(d) + 1):
        found = [c for c in combinations(range(len(d)), k) if test(d, c)]
        if found:
            return k, found


def R(d, x, y):
    return {u for u in range(len(d)) if d[y][u] - d[x][u] != 1}


# ---------------------------------------------------------------- Section 3: the graph H
H = [(0, 3), (0, 10), (0, 11), (0, 12), (1, 5), (1, 10), (1, 11), (1, 12), (2, 11), (3, 7), (3, 8),
     (3, 11), (4, 11), (5, 6), (5, 9), (5, 11), (6, 12), (9, 12)]
RSETS = {(11, 2): {2}, (11, 4): {4}, (3, 7): {7}, (3, 8): {8}, (0, 10): {1, 5, 10}, (5, 6): {0, 6, 12}, (5, 9): {0, 9, 12}}


# ---------------------------------------------------------------- Section 4: the family G_m
def family(m):
    r = (m - 1).bit_length()
    names = ["h", "beta", "gamma"] + [("z", t) for t in range(r)] + [(c, i) for i in range(m) for c in "apxbqy"]
    I = {v: k for k, v in enumerate(names)}
    E = [("h", "beta")]
    for i in range(m):
        a, p, x, b, q, y = [(c, i) for c in "apxbqy"]
        E += [(a, p), (p, x), (a, x), (b, q), (q, y), (b, y), (a, q), (b, p)]
        E += [("h", a), ("h", b), ("beta", b), ("gamma", a), ("gamma", p)]
        E += [(a, ("a", k)) for k in range(i)]
        E += [(("z", t), v) for t in range(r) if i >> t & 1 for v in (a, b)]
    return I, distances(neighbours(len(I), [(I[u], I[v]) for u, v in E])), r


# Table 2: distances from (a_i, b_i, p_i, q_i, x_i, y_i) to the vertex of the row
TABLE = {"h": "112222", "beta": "212232", "gamma": "121223", "z1": "112222", "z0": "233334",
         "a_i": "021112", "b_i": "201121", "p_i": "110212", "q_i": "112021", "x_i": "121203", "y_i": "212130",
         "a_k": "122223", "b_k": "223333", "p_k": "232334", "q_k": "233334", "x_k": "233334", "y_k": "334444"}


def true_rows(I, d, m, r):
    """All rows of Table 2, for all i, k, t, from the BFS distances."""
    rows = {}
    for i in range(m):
        col = [I[c, i] for c in "abpqxy"]

        def put(name, u):
            rows.setdefault(name, set()).add("".join(str(d[c][u]) for c in col))
        for s in ("h", "beta", "gamma"):
            put(s, I[s])
        for t in range(r):
            put("z%d" % (i >> t & 1), I["z", t])
        for k in range(m):
            for c in "abpqxy":
                put(c + ("_i" if k == i else "_k"), I[c, k])
    return rows


# ---------------------------------------------------------------- Section 5: trees
def path(n):
    return [(i, i + 1) for i in range(n - 1)]


def path_plus_leaf(n, j):
    """P_{n-1} = v_1..v_{n-1} (numbers 0..n-2) and one leaf (number n-1) at v_j."""
    return path(n - 1) + [(j - 1, n - 1)]


def eqdim_definition(n, edges):
    d = distances(neighbours(n, edges))
    need = [sum(1 << w for w in range(n) if w in (x, y) or d[x][w] == d[y][w]) for x, y in combinations(range(n), 2)]
    for k in range(n + 1):
        for S in combinations(range(n), k):
            s = sum(1 << v for v in S)
            if all(s & q for q in need):
                return k


def bad_triples(N, d):
    """Triples x, c, y with deg(c) = 2, x and y on different sides of c, d(x,c) = d(y,c), one colour class."""
    out = set()
    for c in range(len(N)):
        if len(N[c]) == 2:
            l, r = N[c]
            for x in range(len(N)):
                if d[x][l] < d[x][c] and d[x][c] % 2 == 0:
                    out |= {frozenset((x, c, y)) for y in range(len(N)) if d[y][r] < d[y][c] and d[y][c] == d[x][c]}
    return out


def has_free_set(X, triples, size):
    """Is there a subset of X with `size` elements and no triple inside?  Exact depth-first search."""
    pos = {v: i for i, v in enumerate(X)}
    ends = [[] for _ in X]
    for t in triples:
        if min(t) in pos:
            q = sorted(pos[v] for v in t)
            ends[q[2]].append(1 << q[0] | 1 << q[1])

    def go(i, A, k):
        if k == size:
            return True
        if k + len(X) - i < size:
            return False
        return (all(A & e != e for e in ends[i]) and go(i + 1, A | 1 << i, k + 1)) or go(i + 1, A, k)
    return go(0, 0, 0)


def free_number(n, edges):
    """f(T) of Lemma 5."""
    N = neighbours(n, edges)
    d = distances(N)
    triples = bad_triples(N, d)
    f = 0
    for par in (0, 1):
        X = [v for v in range(n) if d[0][v] % 2 == par]
        while has_free_set(X, triples, f + 1):
            f += 1
    return f


def lemma5_holds(n, edges):
    """For each set A: V - A is a distance-equalizer set iff A is in one colour class and contains no bad triple."""
    N = neighbours(n, edges)
    d = distances(N)
    need = [sum(1 << w for w in range(n) if w in (x, y) or d[x][w] == d[y][w]) for x, y in combinations(range(n), 2)]
    triples = [sum(1 << v for v in t) for t in bad_triples(N, d)]
    X0 = sum(1 << v for v in range(n) if d[0][v] % 2 == 0)
    full = (1 << n) - 1
    return all(all((full ^ A) & q for q in need) == ((not A & X0 or not A & ~X0) and all(A & t != t for t in triples))
               for A in range(full + 1))


def r_values(M):
    """r(1..M): largest subset of {1..m} with no 3-term arithmetic progression, exact.
    r(m) <= r(m-1)+1, with equality only for a set that contains 1 and m."""
    r = [0, 1]
    for m in range(2, M + 1):
        size = r[-1] + 1

        def go(i, A, k):              # A = chosen elements below i (bit v = element v); m is chosen
            if k == size:
                return True
            if i == m or k + r[m - i] < size:
                return False
            free = not any(A >> (i - s) & 1 and A >> (i - 2 * s) & 1 for s in range(1, (i + 1) // 2))
            free = free and not (2 * i > m and A >> (2 * i - m) & 1)
            return (free and go(i + 1, A | 1 << i, k + 1)) or go(i + 1, A, k)
        r.append(size if size <= 2 or go(2, 2, 2) else r[-1])
    return r


def prufer_tree(code, n):
    deg = [1 + code.count(v) for v in range(n)]
    edges = []
    for c in code:
        leaf = deg.index(1)
        edges.append((leaf, c))
        deg[leaf] -= 1
        deg[c] -= 1
    return edges + [tuple(v for v in range(n) if deg[v] == 1)]


def code(N, root, parent):
    return "(" + "".join(sorted(code(N, u, root) for u in N[root] if u != parent)) + ")"


def canonical(N):
    """Canonical code of a tree: the smaller root code over its one or two centres."""
    deg = [len(a) for a in N]
    layer = [v for v in range(len(N)) if deg[v] <= 1]
    left = len(N)
    while left > 2:
        left -= len(layer)
        nxt = []
        for v in layer:
            for u in N[v]:
                deg[u] -= 1
                if deg[u] == 1:
                    nxt.append(u)
        layer = nxt
    return min(code(N, c, -1) for c in layer)


def children(e):
    """Add one leaf to the tree e in all ways: (canonical code, edges)."""
    n = len(e) + 2
    return [(canonical(neighbours(n, f)), f) for f in (e + [(v, n - 1)] for v in range(n - 1))]


def exception(job):
    """(order, maximum degree, f) if eqdim(T) > eqdim(P_n), that is f(T) < target; else None."""
    e, target = job
    n = len(e) + 1
    N = neighbours(n, e)
    d = distances(N)
    triples = bad_triples(N, d)
    if any(has_free_set([v for v in range(n) if d[0][v] % 2 == par], triples, target) for par in (0, 1)):
        return None
    return n, max(map(len, N)), free_number(n, e)


def check_H():
    d = distances(neighbours(13, H))
    (dim, Ws), (eqd, Ss), (psi, Ds) = [minimum_sets(d, t) for t in (resolving, equalizer, doubly_resolving)]
    claim("H (13 vertices, %d edges): dim = %d, eqdim = %d, psi = %d, all subsets (want 3, 3, 7)" % (len(H), dim, eqd, psi),
          (len(H), dim, eqd, psi) == (18, 3, 3, 7) and (4, 8, 9) in Ws and (0, 3, 11) in Ss)
    vectors = {0: "222", 1: "232", 2: "233", 3: "213", 5: "231", 6: "342", 7: "324", 10: "333", 11: "122", 12: "331"}
    claim("H: the ten distance vectors to (4, 8, 9)", all("".join(str(d[v][w]) for w in (4, 8, 9)) == s for v, s in vectors.items()))
    classes = [(0, 2, {1, 2, 4, 5, 6, 7, 8, 9}), (3, 2, {1, 2, 4, 5, 10, 12}), (11, 2, {6, 7, 8, 9, 10, 12})]
    outside = [v for v in range(13) if v not in (0, 3, 11)]
    claim("H: the three equidistant classes of S = {0, 3, 11} cover all pairs outside S",
          all(all(d[s][v] == k for v in C) for s, k, C in classes)
          and all(any({x, y} <= C for _, _, C in classes) for x, y in combinations(outside, 2)))
    claim("H: the seven sets R(x, y), and 6 and 9 are twins",
          all(R(d, *p) == s for p, s in RSETS.items())
          and all(d[6][u] == d[9][u] for u in range(13) if u not in (6, 9)))
    ok = True
    for t in range(1, 41):
        n = 13 + t
        new = list(range(13, n))
        d = distances(neighbours(n, H + [(3, v) for v in new]))
        ok &= resolving(d, [4, 8, 9] + new) and equalizer(d, [0, 3, 11])
        ok &= all(R(d, *p) == s for p, s in RSETS.items()) and all(R(d, 3, v) == {v} for v in new)
        ok &= all(d[6][u] == d[9][u] for u in range(n) if u not in (6, 9))
    claim("H plus t leaves at vertex 3, t = 1..40: the certificates of Theorem 2(b)", ok)


def check_family():
    ok_table = ok_sets = ok_R = True
    for m in range(2, 34):
        I, d, r = family(m)
        rows = true_rows(I, d, m, r)
        ok_table &= rows == {k: {v} for k, v in TABLE.items()}
        W = [I[v] for v in I if v in ("h", "beta", "gamma") or v[0] == "z"]
        S = [I[v] for v in I if v in ("h", "gamma") or v[0] == "a"]
        ok_sets &= len(I) == 6 * m + 3 + r and len(W) == r + 3 and len(S) == m + 2 and resolving(d, W) and equalizer(d, S)
        ok_R &= all(R(d, I["a", i], I["x", i]) == {I[c, i] for c in "xpb"}
                    and R(d, I["b", i], I["y", i]) == {I[c, i] for c in "yqa"} for i in range(m))
    claim("G_m, m = 2..33: each entry of Table 2, for all i, k, t", ok_table)
    claim("G_m, m = 2..33: order 6m+3+r, resolving set of size r+3, distance-equalizer set of size m+2", ok_sets)
    claim("G_m, m = 2..33: R(a_i,x_i) = {x_i,p_i,b_i} and R(b_i,y_i) = {y_i,q_i,a_i}", ok_R)


def check_trees(M):
    T9 = path_plus_leaf(9, 4)
    claim("T_9: eqdim = %d, P_9: eqdim = %d, all subsets (want 6, 5)" % (eqdim_definition(9, T9), eqdim_definition(9, path(9))),
          eqdim_definition(9, T9) == 6 and eqdim_definition(9, path(9)) == 5)
    N9 = neighbours(9, T9)
    want = {frozenset(v - 1 for v in t) for t in ((4, 6, 8), (1, 3, 5), (1, 3, 9), (3, 5, 7), (9, 5, 7))}   # u = 9
    claim("T_9: the bad triples are v4v6v8, v1v3v5, v1v3u, v3v5v7, uv5v7", bad_triples(N9, distances(N9)) == want)
    ok = True
    count = 0
    for n in range(3, 8):
        for code in product(range(n), repeat=n - 2):
            e = prufer_tree(code, n)
            count += 1
            ok &= lemma5_holds(n, e) and eqdim_definition(n, e) == n - free_number(n, e)
    claim("Lemma 5 agrees with the definition for each vertex set of all %d labelled trees of order 3..7" % count, ok)
    r = r_values(41)
    claim("r(1..14) = %s, r(39), r(40), r(41) = %s" % (r[1:15], r[39:42]),
          r[1:15] == [1, 2, 2, 3, 4, 4, 4, 4, 5, 5, 6, 6, 7, 8] and r[39:42] == [14, 15, 16])
    claim("eqdim(P_n) = n - r(ceil(n/2)) from the definition, n = 2..12",
          all(eqdim_definition(n, path(n)) == n - r[(n + 1) // 2] for n in range(2, 13)))
    values = {j: 27 - free_number(27, path_plus_leaf(27, j)) for j in range(2, 14)}
    claim("order 27: eqdim(P_27) = %d; P_26 plus a leaf at v_j, 2 <= j <= 13, has eqdim 20 exactly for j = %s, else at most 19"
          % (27 - free_number(27, path(27)), [j for j in values if values[j] == 20]),
          27 - free_number(27, path(27)) == 19 and max(values.values()) == 20
          and [j for j in values if values[j] == 20] == [4, 5, 12, 13])
    counts = [1]
    hits = []
    level = [[]]
    with Pool(3) as pool:
        for n in range(2, M + 1):
            seen = {}
            for pairs in pool.imap(children, level, chunksize=200):
                for c, f in pairs:
                    seen.setdefault(c, f)
            level = list(seen.values())
            counts.append(len(level))
            hits += [h for h in pool.imap(exception, [(e, r[(n + 1) // 2]) for e in level], chunksize=200) if h]
    known = [1, 1, 1, 2, 3, 6, 11, 23, 47, 106, 235, 551, 1301, 3159, 7741, 19320, 48629, 123867]
    claim("trees of order at most %d (%s): counterexamples (order, maximum degree, f) = %s" % (M, counts, hits),
          counts == known[:M] and hits == [(9, 3, 3)])


if __name__ == "__main__":
    check_H()
    check_family()
    check_trees(int(sys.argv[1]) if len(sys.argv) > 1 else 16)
    print("ALL PASS" if all(RESULTS) else "SOME FAIL")
    sys.exit(0 if all(RESULTS) else 1)
