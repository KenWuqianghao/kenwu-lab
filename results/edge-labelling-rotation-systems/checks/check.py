#!/usr/bin/env python3
"""Check of the counterexamples to Korzhik's two edge-labelling conjectures (Archdeacon's list, page labelrot).
Standard library only.  Usage: python3 check.py   -> prints PASS or FAIL lines, exit code 0 if all pass.

Conventions.  rot[v] = neighbours of v in cyclic order.  A labelling of the edges by 1..|E| induces rot when,
at each vertex, the cyclic order of increasing labels is rot[v].  Criterion (Lemma 5 of the paper): rot is induced
iff one can delete one arc e_i -> e_{i+1} from the directed cycle of each vertex (the "cut") so that the union of
the remaining arcs, a digraph D on the edge set, is acyclic."""
import itertools, sys

def E(u, v): return (u, v) if u < v else (v, u)

def faces(rot):
    nxt = {}
    for v, r in rot.items():
        for i, u in enumerate(r):
            nxt[(u, v)] = (v, r[(i + 1) % len(r)])
    seen, F = set(), []
    for d in nxt:
        if d in seen: continue
        f = []
        while d not in seen:
            seen.add(d); f.append(d); d = nxt[d]
        F.append(f)
    return F

def acyclic(succ):
    indeg = {x: 0 for x in succ}
    for x in succ:
        for y in succ[x]: indeg[y] += 1
    st = [x for x in succ if indeg[x] == 0]; n = 0
    while st:
        x = st.pop(); n += 1
        for y in succ[x]:
            indeg[y] -= 1
            if indeg[y] == 0: st.append(y)
    return n == len(succ)

def brute_force_cuts(rot):
    """Number of cut choices (all prod deg(v) of them, vertices of degree >= 3) that give an acyclic digraph."""
    vs = [v for v in rot if len(rot[v]) >= 3]
    edges = sorted({E(v, u) for v in rot for u in rot[v]})
    good = total = 0
    for cuts in itertools.product(*[range(len(rot[v])) for v in vs]):
        succ = {e: [] for e in edges}
        for v, c in zip(vs, cuts):
            r = rot[v]; d = len(r)
            for j in range(d - 1):
                succ[E(v, r[(c + j) % d])].append(E(v, r[(c + j + 1) % d]))
        total += 1; good += acyclic(succ)
    return good, total

def find_cuts(rot):
    """Backtracking version of the same test (prunes a partial choice that already has a cycle)."""
    vs = sorted([v for v in rot if len(rot[v]) >= 3], key=lambda v: -len(rot[v]))
    edges = sorted({E(v, u) for v in rot for u in rot[v]})
    succ = {e: [] for e in edges}; choice = {}
    def rec(k):
        if k == len(vs): return True
        v = vs[k]; r = rot[v]; d = len(r)
        for c in range(d):
            arcs = [(E(v, r[(c + j) % d]), E(v, r[(c + j + 1) % d])) for j in range(d - 1)]
            for a, b in arcs: succ[a].append(b)
            if acyclic(succ):
                choice[v] = c
                if rec(k + 1): return True
            for a, b in arcs: succ[a].pop()
        return False
    return dict(choice) if rec(0) else None

def labelling_from_cuts(rot, cuts):
    """Topological order of D -> labels; then verify directly that the labelling induces rot."""
    edges = sorted({E(v, u) for v in rot for u in rot[v]})
    succ = {e: [] for e in edges}
    for v, c in cuts.items():
        r = rot[v]; d = len(r)
        for j in range(d - 1): succ[E(v, r[(c + j) % d])].append(E(v, r[(c + j + 1) % d]))
    indeg = {x: 0 for x in succ}
    for x in succ:
        for y in succ[x]: indeg[y] += 1
    st = [x for x in succ if indeg[x] == 0]; lab = {}
    while st:
        x = st.pop(); lab[x] = len(lab) + 1
        for y in succ[x]:
            indeg[y] -= 1
            if indeg[y] == 0: st.append(y)
    return lab

def induces(lab, rot):
    for v, r in rot.items():
        order = sorted(r, key=lambda u: lab[E(u, v)])     # increasing labels
        i = order.index(r[0]); order = order[i:] + order[:i]
        if tuple(order) != tuple(r): return False
    return True

def restrict(rot, S):
    return {v: tuple(u for u in rot[v] if u in S) for v in S}

def same_rotation(a, b):
    for v in a:
        r, s = tuple(a[v]), tuple(b[v])
        if len(r) != len(s): return False
        if r and not any(r == s[i:] + s[:i] for i in range(len(s))): return False
    return True

def check_packing(rot, cycles, unused):
    """Hand proof data: cycles = lists of edges.  Verify: consecutive edges e,f of a cycle share a vertex v at
    which f is the successor of e in rot[v] (so e -> f is an arc of the cycle of v); the cycles are pairwise
    arc-disjoint; no arc is at a vertex in `unused`."""
    used = set()
    for C in cycles:
        for e, f in zip(C, C[1:] + C[:1]):
            common = set(e) & set(f)
            if len(common) != 1: return False
            v = common.pop(); a = e[0] if e[1] == v else e[1]; b = f[0] if f[1] == v else f[1]
            r = rot[v]
            if r[(r.index(a) + 1) % len(r)] != b: return False
            arc = (v, a)
            if arc in used or v in unused: return False
            used.add(arc)
    nverts = len([v for v in rot if len(rot[v]) >= 3 and v not in unused])
    return len(cycles) > nverts

# ---------- the extension (Proposition 8) ----------
def insert_edge(rot, x, i, y, j):
    """New rotation with edge xy; y is put after position i of rot[x], x after position j of rot[y]."""
    new = dict(rot)
    new[x] = rot[x][:i + 1] + (y,) + rot[x][i + 1:]
    new[y] = rot[y][:j + 1] + (x,) + rot[y][j + 1:]
    return new

def add_with_faces(rot, x, y, target):
    for i in range(max(len(rot[x]), 1)):
        for j in range(max(len(rot[y]), 1)):
            new = insert_edge(rot, x, i, y, j)
            if len(faces(new)) == target: return new
    return None

def extend(rot, n_vertices, edges, tree_parent):
    """rot: one-face rotation of H.  tree_parent: for each new vertex w, a neighbour that is nearer to H (the
    spanning tree T outside H).  The remaining new edges R are split into paths of length 2 (plus one single edge
    for each component of R with an odd number of edges), and added as in the proof of Proposition 8.
    Returns (rotation of G, k = number of components of R with an odd number of edges)."""
    rot = dict(rot)
    assert len(faces(rot)) == 1
    old = set(rot)
    pending = dict(tree_parent)
    while pending:                                   # pendant edges: the number of faces stays 1
        for w, p in list(pending.items()):
            if p in rot:
                rot[w] = (); rot = insert_edge(rot, p, 0, w, -1); del pending[w]
                assert len(faces(rot)) == 1
    done = {E(v, u) for v in rot for u in rot[v]}
    R = [e for e in edges if E(*e) not in done]
    adj = {}
    for u, v in R:
        adj.setdefault(u, []).append(v); adj.setdefault(v, []).append(u)
    seen = set(); pairs = []; singles = []
    for root in sorted(adj):                         # split each component of R into paths of length 2
        if root in seen: continue
        order = []; par = {root: None}; stack = [root]; seen.add(root)
        while stack:
            x = stack.pop(); order.append(x)
            for y in adj[x]:
                if y not in seen: seen.add(y); par[y] = x; stack.append(y)
        own = {x: [] for x in order}                 # own[x] = edges assigned to x
        for x in order:
            for y in adj[x]:
                if par.get(x) != y and par.get(y) != x and x < y: own[x].append(y)
        for x in reversed(order):                    # children before parents
            if par[x] is not None:
                if len(own[x]) % 2: own[x].append(par[x])
                else: own[par[x]].append(x)
        for x in order:
            L = own[x]
            for t in range(0, len(L) - 1, 2): pairs.append((x, L[t], L[t + 1]))
            if len(L) % 2: singles.append((x, L[-1]))   # only possible at the root
    for v, a, b in pairs:                            # two edges with a common vertex: 1 -> 2 -> 1 faces
        r2 = insert_edge(rot, v, 0, a, 0)
        assert len(faces(r2)) == 2
        rot = add_with_faces(r2, v, b, 1)
        assert rot is not None, "Proposition 8 promises a position"
    for x, y in singles:                             # one more edge: the number of faces changes by 1
        f = len(faces(rot))
        r2 = add_with_faces(rot, x, y, f - 1)
        rot = r2 if r2 is not None else insert_edge(rot, x, 0, y, 0)
    return rot, len(singles)

ok = True
def report(name, cond, info=""):
    global ok
    ok = ok and bool(cond)
    print("%s  %s  %s" % ("PASS" if cond else "FAIL", name, info)); sys.stdout.flush()

K6 = {0: (5, 2, 1, 3, 4), 1: (4, 2, 3, 0, 5), 2: (4, 5, 0, 3, 1), 3: (2, 1, 5, 4, 0), 4: (3, 2, 5, 0, 1), 5: (0, 2, 4, 3, 1)}
K6_CYCLES = [[(0,1),(0,3),(2,3),(1,3)], [(0,1),(1,5),(0,5),(0,2)], [(0,3),(0,4),(1,4),(3,4)],
             [(2,4),(4,5),(3,5),(3,4)], [(0,4),(0,5),(2,5),(4,5)], [(1,2),(1,3),(3,5),(1,5),(1,4)]]
K5 = {0: (1, 2, 3, 4), 1: (0, 2, 4, 3), 2: (0, 4, 1, 3), 3: (0, 2, 1, 4), 4: (0, 3, 1, 2)}
K5_CYCLES = [[(0,2),(0,3),(2,3)], [(0,3),(0,4),(3,4)], [(1,2),(1,4),(2,4)], [(1,3),(3,4),(1,4)],
             [(0,1),(0,2),(2,4),(0,4)], [(0,1),(1,2),(2,3),(1,3)]]
K6E = {0: (1, 2, 4, 5), 1: (0, 2, 3, 4, 5), 2: (0, 1, 3, 5, 4), 3: (1, 5, 2, 4), 4: (0, 3, 2, 5, 1), 5: (0, 4, 2, 1, 3)}

def is_rotation_of(rot, edges):
    return sorted({E(v, u) for v in rot for u in rot[v]}) == sorted(E(*e) for e in edges) and \
        all(len(set(rot[v])) == len(rot[v]) and all(v in rot[u] for u in rot[v]) for v in rot)

Kn = lambda n: list(itertools.combinations(range(n), 2))

# 1. K_6, one face
report("K6: rotation system of K_6", is_rotation_of(K6, Kn(6)))
F = faces(K6); report("K6: one face (genus 5 = maximum genus)", len(F) == 1 and len(F[0]) == 30, "faces=%d" % len(F))
g, t = brute_force_cuts(K6); report("K6: no cut choice is acyclic (exhaustive)", g == 0 and t == 5 ** 6, "%d of %d acyclic" % (g, t))
report("K6: backtracking test agrees", find_cuts(K6) is None)
report("K6: hand proof, 6 arc-disjoint cycles with no arc at vertex 2", check_packing(K6, K6_CYCLES, {2}))
# 2. K_5, five faces (Conjecture 1; Conjecture 2 for minimum genus: genus 1, and K_5 is not planar)
report("K5: rotation system of K_5", is_rotation_of(K5, Kn(5)))
report("K5: five faces = |V|, so genus 1 (torus)", len(faces(K5)) == 5 and 5 - 10 + 5 == 2 - 2 * 1)
g, t = brute_force_cuts(K5); report("K5: no cut choice is acyclic (exhaustive)", g == 0 and t == 4 ** 5, "%d of %d acyclic" % (g, t))
report("K5: hand proof, 6 arc-disjoint cycles at 5 vertices", check_packing(K5, K5_CYCLES, set()))
# 3. K_6 minus the edge 03, two faces (maximum genus 4, Betti number 9)
report("K6-e: rotation system of K_6 minus edge 03", is_rotation_of(K6E, [e for e in Kn(6) if e != (0, 3)]))
report("K6-e: two faces (the minimum, Betti number 9 is odd)", len(faces(K6E)) == 2)
g, t = brute_force_cuts(K6E); report("K6-e: no cut choice is acyclic (exhaustive)", g == 0 and t == 5 ** 4 * 4 ** 2, "%d of %d acyclic" % (g, t))
# 4. positive control: the test finds a labelling when one exists
ctrl = {v: tuple(u for u in range(6) if u != v) for v in range(6)}      # induced by the lexicographic labelling
c = find_cuts(ctrl); lab = labelling_from_cuts(ctrl, c) if c else None
report("control: a rotation of K_6 from a labelling is found induced, and the labelling induces it", c is not None and induces(lab, ctrl))
K4 = Kn(4); cnt = 0; good = 0
for p in itertools.product(*[[(a, b, c2), (a, c2, b)] for a, b, c2 in [(1, 2, 3), (0, 2, 3), (0, 1, 3), (0, 1, 2)]]):
    rot = dict(enumerate(p)); c = find_cuts(rot); cnt += 1
    good += c is not None and induces(labelling_from_cuts(rot, c), rot)
report("control: all 16 rotations of K_4 are induced (labelling built and verified)", good == 16 and cnt == 16)
# 5. extension to K_n
for n in range(7, 14):
    tree = {w: 0 for w in range(6, n)}
    rot, k = extend(K6, n, Kn(n), tree)
    f = len(faces(rot)); betti = (n - 1) * (n - 2) // 2
    want = 1 if betti % 2 == 0 else 2
    cond = is_rotation_of(rot, Kn(n)) and f == want and same_rotation(restrict(rot, set(range(6))), K6)
    extra = ""
    if n == 7:
        cond = cond and find_cuts(rot) is None; extra = ", direct cut test: not induced"
    report("K%d: extension has %d face(s), Betti number %d, contains the K_6 rotation" % (n, want, betti), cond, "faces=%d k=%d%s" % (f, k, extra))
# 6. K_6 plus two vertices of degree 2 (w=6 on 0,1; w'=7 on 3,4): Proposition 8 gives only 3 faces, search gives 1
edges = Kn(6) + [(0, 6), (1, 6), (3, 7), (4, 7)]
rot, k = extend(K6, 8, edges, {6: 0, 7: 3})
found = None
for i0, i1, i3, i4 in itertools.product(range(5), repeat=4):
    r = dict(K6); r[6] = (); r[7] = ()
    r = insert_edge(r, 0, i0, 6, -1); r = insert_edge(r, 1, i1, 6, 0); r = insert_edge(r, 3, i3, 7, -1); r = insert_edge(r, 4, i4, 7, 0)
    if len(faces(r)) == 1: found = r; break
report("K6 + two ears: k = 2 in Proposition 8, but a one-face extension exists (search)", k == 2 and found is not None and
       same_rotation(restrict(found, set(range(6))), K6) and is_rotation_of(found, edges), "bound of Proposition 8: %d faces" % (k + 1))
# 7. Lemma 12 of the paper: N-cycles s with s*alpha an N-cycle, for one alpha of each even cycle type
def cyc(p):
    seen = set(); out = []
    for i in range(len(p)):
        if i not in seen:
            k = 0
            while i not in seen: seen.add(i); i = p[i]; k += 1
            out.append(k)
    return tuple(sorted(out))
from math import factorial, lgamma, log
from fractions import Fraction
good = True
for N in range(1, 8):
    cycles = []
    for t in itertools.permutations(range(1, N)):
        o = (0,) + t; p = [0] * N
        for i in range(N): p[o[i]] = o[(i + 1) % N]
        cycles.append(tuple(p))
    types = {}
    for p in itertools.permutations(range(N)): types.setdefault(cyc(p), p)
    for ty, al in types.items():
        if (N - len(ty)) % 2 == 0:
            cnt = sum(len(cyc(tuple(s[al[i]] for i in range(N)))) == 1 for s in cycles)
            good = good and cnt >= Fraction(2 * factorial(N - 1), N + 2)
report("Lemma 12: products of two N-cycles, all even cycle types, N <= 7", good)
# 8. Theorem 4 and Lemmas 9, 10, 11 on small graphs: every rotation system is listed
def rotations(edges):
    adj = {}
    for u, v in edges: adj.setdefault(u, []).append(v); adj.setdefault(v, []).append(u)
    vs = sorted(adj)
    for t in itertools.product(*[[(adj[v][0],) + p for p in itertools.permutations(adj[v][1:])] for v in vs]): yield dict(zip(vs, t))
def line_nb(edges): return [sum(1 << j for j, f in enumerate(edges) if j != i and set(e) & set(f)) for i, e in enumerate(edges)]
def count_a0(edges):
    """acyclic orientations of the line graph with edge 0 as the only source; inclusion-exclusion on the set T of sinks"""
    nb = line_nb(edges); m = len(edges); A = {1: 1}
    for S in range(3, 1 << m, 2):
        R = S ^ 1; T = R; tot = 0
        while T:
            els = [i for i in range(m) if T >> i & 1]
            if all(not nb[i] & T and nb[i] & S & ~T for i in els): tot -= (-1) ** len(els) * A[S ^ T]
            T = (T - 1) & R
        A[S] = tot
    return A[(1 << m) - 1]
def count_nbc(edges):
    """spanning trees of the line graph that contain no broken circuit"""
    m = len(edges); L = [(i, j) for i in range(m) for j in range(i + 1, m) if set(edges[i]) & set(edges[j])]; n = 0
    def joined(T, a, b):
        c = {a}; grow = True
        while grow: grow = [y for x, z in T for y in (x, z) if (x in c) != (z in c) and y not in c]; c.update(grow)
        return b in c
    for T in itertools.combinations(L, m - 1):
        if all(joined(T, 0, i) for i in range(1, m)): n += not any(f not in T and joined([g for g in T if g > f], *f) for f in L)
    return n
def lemma11(edges, deg):
    tot = Fraction(0)
    for ch in itertools.product((0, 1), repeat=len(edges) - 1):
        k = dict.fromkeys(deg, 0); k[edges[0][0]] = k[edges[0][1]] = 1
        for e, c in zip(edges[1:], ch): k[e[c]] += 1
        if min(k.values()):
            t = Fraction(1)
            for v in deg: t *= Fraction(factorial(deg[v] - 1), factorial(k[v] - 1))
            tot += t
    return tot
SMALL = {"K4": Kn(4), "K4+pendant": Kn(4) + [(0, 4)], "W4": [(0, i) for i in range(1, 5)] + [(1, 2), (2, 3), (3, 4), (1, 4)],
         "K33": [(i, j) for i in range(3) for j in range(3, 6)], "K5-e": Kn(5)[1:], "K5": Kn(5)}
for name, ed in SMALL.items():
    deg = {v: sum(v in e for e in ed) for v in {v for e in ed for v in e}}; n, m = len(deg), len(ed)
    total = nI = 0; hist = {}
    for r in rotations(ed): total += 1; nI += find_cuts(r) is not None; f = len(faces(r)); hist[f] = hist.get(f, 0) + 1
    M = hist[min(hist)]; a0, up = count_a0(ed), lemma11(ed, deg)
    b1 = 2 ** (m - 1) * total * 2.718281828459045 ** (-n * lgamma((m + 1) / n)); b2 = total * (4 / (2 * m / n + 8)) ** n
    good = nI <= a0 <= up <= b1 * (1 + 1e-9) and M >= b2 * (1 - 1e-9) and (m > 6 or count_nbc(ed) == a0)
    report("Theorem 4 and Lemmas 9-11 on " + name, good, "I=%d <= a0=%d <= %.0f <= %.0f; M=%d >= %.1f%s" % (nI, a0, up, b1, M, b2, "; Lemma 10 direct" if m <= 6 else ""))
# 9. Lemma 13, every connected spanning subgraph H of K_4, W_4 and K_5-e and every even set S at every vertex
def one_face(ed): return sum(len(faces(r)) == 1 for r in rotations(ed))
def spans(ed, n):
    c = {0}
    while True:
        new = {y for e in ed for y in e if set(e) & c} - c
        if not new: return len(c) == n
        c |= new
cases = 0; good = True
for name in ("K4", "W4", "K5-e"):
    ed = SMALL[name]; n = max(map(max, ed)) + 1; memo = {}
    N1 = lambda s: memo.setdefault(s, one_face(s)) if s not in memo else memo[s]
    for s in range(n - 1, len(ed) - 1):
        for H in itertools.combinations(ed, s):
            if not spans(H, n) or N1(H) == 0: continue
            d = {v: sum(v in e for e in H) for v in range(n)}
            for v in range(n):
                rest = [e for e in ed if e not in H and v in e]
                for S in [c for z in range(2, len(rest) + 1, 2) for c in itertools.combinations(rest, z)]:
                    N, prod = d[v] + len(S), 1
                    for e in S: prod *= d[e[0] + e[1] - v]
                    good = good and N1(tuple(sorted(H + S))) >= N1(H) * Fraction(factorial(N - 1), factorial(d[v] - 1)) * Fraction(2, N + 2) * prod; cases += 1
report("Lemma 13 on subgraphs of K4, W4, K5-e", good and cases > 0, "%d cases" % cases)
# 10. numbers of the main theorem
report("q(14) = 44/45", Fraction(2 ** 7 * 22, 4 * factorial(6)) == Fraction(44, 45))
lq = lambda D: D / 2 * log(2) + log((D + 8) / 4) - lgamma(D / 2)
report("q decreases on 14, 14.1, ..., 200 and q(13) > 1", all(lq(14 + i / 10) > lq(14.1 + i / 10) for i in range(1860)) and lq(13) > 0)
print("ALL PASS" if ok else "SOME FAIL")
sys.exit(0 if ok else 1)
