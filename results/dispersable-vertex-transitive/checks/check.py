#!/usr/bin/env python3
"""Exact checks for the paper. Standard library only. Run: python3 -I checks/check.py (under 1 minute)."""
import itertools, json, math, os
from math import comb
HERE = os.path.dirname(os.path.abspath(__file__))

def matchings(p):
    if not p: yield []; return
    for r in matchings(p[1:]): yield r
    for k in range(1, len(p)):
        for x in matchings(p[1:k]):
            for y in matchings(p[k+1:]): yield [(p[0], p[k])] + x + y

def lemma1():
    cnt, mx = 0, -10**9
    for N in range(3, 12):
        for M in matchings(list(range(N))):
            if not M: continue
            S = {frozenset(e) for e in M}
            l = sum((b-a) % N in (1, N-1) for a, b in M); u = N - 2*len(M)
            br = sum(frozenset(((i+1) % N, (j-1) % N)) not in S for a, b in M for i, j in ((a, b), (b, a)))
            assert br <= 3*l + 5*u; cnt += 1; mx = max(mx, br - 3*l - 5*u)
    print(f"Lemma 7: {cnt} noncrossing matchings, 3 <= N <= 11, broken <= 3l+5u, max difference {mx}")

def distances(adj, s):
    d = {s: 0}; q = [s]
    for x in q:
        for y in adj[x]:
            if y not in d: d[y] = d[x] + 1; q.append(y)
    return d

def girth(adj):
    best = 10**9
    for s in range(len(adj)):
        d, par, q = {s: 0}, {s: -1}, [s]
        for x in q:
            for y in adj[x]:
                if y not in d: d[y] = d[x]+1; par[y] = x; q.append(y)
                elif par[x] != y: best = min(best, d[x]+d[y]+1)
    return best

def reversing_involution(adj, u, v):
    """An automorphism f with f(f(x)) = x and f(u) = v, or None. Complete backtracking search."""
    n = len(adj); f = [-1]*n; order = list(distances(adj, u)); assert len(order) == n
    def put(x, y, tr):
        for a, b in {(x, y), (y, x)}:
            if f[a] == -1: f[a] = b; tr.append(a)
            elif f[a] != b: return False
        return all((z in adj[a]) == (f[z] in adj[f[a]]) for a in {x, y} for z in range(n) if f[z] != -1)
    def go():
        x = next((x for x in order if f[x] == -1), None)
        if x is None: return True
        p = next(p for p in adj[x] if f[p] != -1)
        for y in adj[f[p]]:
            if f[y] == -1:
                tr = []
                if put(x, y, tr) and go(): return True
                for a in tr: f[a] = -1
        return False
    return f if put(u, v, []) and go() else None

def is_automorphism(adj, f):
    return sorted(f) == list(range(len(adj))) and all({f[y] for y in adj[x]} == adj[f[x]] for x in range(len(adj)))

def refine(adj, s):
    n = len(adj); c = [int(v != s) for v in range(n)]
    while True:
        k = [(c[v], tuple(sorted(c[w] for w in adj[v]))) for v in range(n)]
        d = {x: i for i, x in enumerate(sorted(set(k)))}
        if len(d) == len(set(c)): return len(d)
        c = [d[x] for x in k]

def twin_free(adj): return len({frozenset(a) for a in adj}) == len(adj)

def h40():
    mul = lambda x, y: ((x[0] + pow(2, x[1], 5)*y[0]) % 5, (x[1]+y[1]) % 8)
    V = [(a, i) for i in range(8) for a in range(5)]; ix = {v: k for k, v in enumerate(V)}; e = (0, 0)
    S = {(0, 1), (1, 1), (3, 3)}; S |= {next(y for y in V if mul(x, y) == e) for x in S}
    assert S == {(0, 1), (1, 1), (3, 3), (0, 7), (2, 7), (4, 5)}
    adj = [{ix[mul(g, s)] for s in S} for g in V]
    assert all(len(a) == 6 and x not in a and all(x in adj[y] for y in a) for x, a in enumerate(adj))
    assert all((V[x][1]+V[y][1]) % 2 == 1 for x in range(40) for y in adj[x])
    assert len(distances(adj, 0)) == 40 and twin_free(adj)
    for g in V: assert is_automorphism(adj, [ix[mul(g, v)] for v in V])
    assert refine(adj, 0) == 40
    for g in V:
        if g[1] % 2: assert mul(g, g) != e
    assert all(reversing_involution(adj, 0, s) is None for s in adj[0])
    print("H_40: 40 vertices, 6-regular, bipartite, connected, twin-free, vertex-transitive, trivial vertex stabiliser, no involution reverses an edge")

def holt():
    adj = [set() for _ in range(27)]
    for x in range(9):
        for y in range(3):
            for s in (1, -1):
                a, b = 3*x+y, 3*((4*x+s) % 9)+(y-1) % 3; adj[a].add(b); adj[b].add(a)
    shift = [3*((x+pow(4, -y, 9)*1) % 9)+y for x in range(9) for y in range(3)]
    turn = [3*x+(y+1) % 3 for x in range(9) for y in range(3)]
    assert is_automorphism(adj, shift) and is_automorphism(adj, turn)
    orb = [0]
    for x in orb:
        for f in (shift, turn):
            if f[x] not in orb: orb.append(f[x])
    assert len(orb) == 27 and all(len(a) == 4 for a in adj) and twin_free(adj)
    dc = [{27+b for b in a} for a in adj] + [set(a) for a in adj]; assert len(distances(dc, 0)) == 54
    assert all(reversing_involution(dc, 0, b) is None for b in dc[0])
    print("Holt graph: 27 vertices, 4-regular, twin-free, vertex-transitive, H x K_2 connected and no involution of it reverses an edge")

def gq():
    P = [frozenset(c) for c in itertools.combinations(range(6), 2)]
    L = [frozenset(c) for c in itertools.combinations(P, 3) if len(frozenset().union(*c)) == 6]
    assert len(P) == len(L) == 15
    adj = [{15+j for j in range(15) if P[i] in L[j]} for i in range(15)] + [{i for i in range(15) if P[i] in L[j]} for j in range(15)]
    assert all(len(a) == 3 for a in adj) and girth(adj) == 8 and len(distances(adj, 0)) == 30
    ip, il = {p: i for i, p in enumerate(P)}, {l: 15+j for j, l in enumerate(L)}; gens = []
    for s in ((1, 0, 2, 3, 4, 5), (1, 2, 3, 4, 5, 0)):
        mv = lambda p: frozenset(s[x] for x in p)
        gens.append([ip[mv(p)] for p in P] + [il[frozenset(mv(p) for p in l)] for l in L])
    gens.append(reversing_involution(adj, 0, min(adj[0])))
    orb = [0]
    for x in orb:
        for f in gens:
            if f[x] not in orb: orb.append(f[x])
    assert all(is_automorphism(adj, f) for f in gens) and len(orb) == 30
    G = [set(range(15, 30))-adj[i] for i in range(15)] + [set(range(15))-adj[i] for i in range(15, 30)]
    assert all(len(a) == 12 for a in G) and all(is_automorphism(G, f) for f in gens)
    print("GQ(2,2): incidence graph cubic, girth 8, 30 vertices, vertex-transitive; its bipartite complement is 12-regular and vertex-transitive")

def cross(e, f): return e[0] < f[0] < e[1] < f[1] or f[0] < e[0] < f[1] < e[1]

def k33333():
    n, cand = 15, []
    def rec(left, ch, hit):
        if len(hit) > 6: return
        if not left: cand.append((ch, hit)); return
        a = left[0]
        for b, c in itertools.combinations(left[1:], 2):
            rec([v for v in left[1:] if v != b and v != c], ch+[(a, b, c)], hit | {(a+b) % n, (a+c) % n, (b+c) % n})
    rec(list(range(n)), [], frozenset())
    reps = {min(tuple(sorted(tuple(sorted((s*v+r) % n for v in f)) for f in ch)) for s in (1, -1) for r in range(n)) for ch, _ in cand}
    tests = 0
    for ch in sorted(reps):
        part = {v: i for i, f in enumerate(ch) for v in f}
        hit = {(a+b) % n for f in ch for a, b in itertools.combinations(f, 2)}
        for extra in itertools.combinations([c for c in range(n) if c not in hit], 6-len(hit)):
            T = hit | set(extra); tests += 1
            E = [(i, j) for i, j in itertools.combinations(range(n), 2) if (i+j) % n in T and part[i] != part[j]]
            assert len(E) == 27
            bad = [{j for j, f in enumerate(E) if f != e and (set(e) & set(f) or cross(e, f))} for e in E]
            def colour(col):
                free = [i for i in range(27) if i not in col]
                if not free: return True
                opt = {i: [c for c in range(4) if all(col.get(j) != c for j in bad[i])] for i in free}
                i = min(free, key=lambda i: (len(opt[i]), -len(bad[i]))); used = max(col.values(), default=-1)
                return any(c <= used+1 and colour({**col, i: c}) for c in opt[i])
            assert not colour({})
    print(f"K_(3,3,3,3,3): {len(cand)} partitions into triangles with at most 6 sums, {len(reps)} up to symmetry, {tests} residual graphs, none has 4 pages")
    pages = json.load(open(os.path.join(HERE, "layout14.json"))); assert len(pages) == 14
    E = [tuple(sorted(e)) for p in pages for e in p]; assert len(E) == len(set(E)) == 90
    for p in pages:
        assert len({v for e in p for v in e}) == 2*len(p)
        assert not any(cross(sorted(e), sorted(f)) for e, f in itertools.combinations(p, 2))
    non = [set(range(15)) - {v for e in E if i in e for v in e} | {i} for i in range(15)]
    assert all(len(a) == 3 and all(non[j] == a for j in a) for a in non)
    print("K_(3,3,3,3,3): explicit embedding with 14 pages is correct")

def constants():
    for k in range(0, 2000):
        n = 24*(k+1)**2                      # times r
        assert n >= 8*(5*k+3) and n > (5*k+3)*(2*k+1)
    k0 = next(k for k in range(1, 200) if 3*2**(2*k-1) > comb(k+8, 8)**2)
    print(f"Constants: Theorem 1 conditions for k < 2000; growth argument: k = {k0}, girth > {4*k0} is sufficient")

if __name__ == "__main__":
    lemma1(); h40(); holt(); gq(); k33333(); constants(); print("PASS")
