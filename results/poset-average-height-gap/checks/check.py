#!/usr/bin/env python3
"""Exact checks for the paper on the average-height gap of posets. Standard library, integers and fractions only.

h(x) = mean position of x in a uniform random linear extension; eta(P) = min |h(x)-h(y)| over incomparable x, y.
The last line is PASS if every check passed. The proof of Theorem 3 does not depend on this program."""
from fractions import Fraction as Fr
from itertools import product

results = []
def report(ok, text):
    results.append(bool(ok)); print("ok  " if ok else "FAIL", text)

# ---------------------------------------------------------------- general posets, by order ideals
def heights(pred):
    """pred[x] = some predecessors of x, all with smaller labels. Returns (e, [e*h(x)], strict down-sets as bit masks)."""
    n = len(pred); down = [0]*n
    for x in range(n):
        for y in pred[x]:
            assert y < x
            down[x] |= down[y] | 1 << y
    add = lambda S: [x for x in range(n) if not S >> x & 1 and not down[x] & ~S]
    level = [{0: 1}]
    for _ in range(n):
        nxt = {}
        for S, c in level[-1].items():
            for x in add(S): nxt[S | 1 << x] = nxt.get(S | 1 << x, 0)+c
        level.append(nxt)
    up = {(1 << n)-1: 1}; H = [0]*n
    for k in range(n-1, -1, -1):
        new = {}
        for S, c in level[k].items():
            new[S] = 0
            for x in add(S):
                t = up[S | 1 << x]; new[S] += t; H[x] += (k+1)*c*t
        up = new
    e = up[0]
    assert e == level[n][(1 << n)-1] and sum(H) == e*n*(n+1)//2
    return e, H, down

def eta(pred):
    e, H, down = heights(pred); n = len(pred)
    return e, min(Fr(abs(H[x]-H[y]), e) for x in range(n) for y in range(x) if not down[x] >> y & 1), H

# ---------------------------------------------------------------- unions of chains with cross relations
def chain_heights(m, rel):
    """Chains with m[c] elements; (p,i,q,j) in rel means: element i of chain p < element j of chain q.
    Returns e and the lists e*h for each chain."""
    d = len(m); st = [1]*d
    for c in range(d-2, -1, -1): st[c] = st[c+1]*(m[c+1]+1)
    V = list(product(*(range(x+1) for x in m))); n = len(V)
    ok = [all(v[q] < j or v[p] >= i for p, i, q, j in rel) for v in V]
    N = [0]*n; U = [0]*n; N[0] = 1
    for s in range(1, n):
        if ok[s]: N[s] = sum(N[s-st[c]] for c in range(d) if V[s][c])
    U[n-1] = 1; W = [[0]*(x+1) for x in m]
    for s in range(n-1, -1, -1):
        if not ok[s]: continue
        if s < n-1: U[s] = sum(U[s+st[c]] for c in range(d) if V[s][c] < m[c])
        w = N[s]*U[s]
        for c in range(d): W[c][V[s][c]] += w
    e = U[0]; out = []
    for c in range(d):
        t = 0; out.append([])
        for k in range(m[c]): t += W[c][k]; out[-1].append(t)      # position of element k+1 = number of prefixes with at most k elements of chain c
    t = sum(m)
    assert e == N[n-1] and sum(map(sum, out)) == e*t*(t+1)//2
    return e, out

def chain_eta(m, rel):
    """The smallest successive difference of all heights. Comparable elements differ by at least 1, so this is eta if it is below 1."""
    e, h = chain_heights(m, rel); a = sorted(x for c in h for x in c); g = min(y-x for x, y in zip(a, a[1:]))
    assert 0 < g < e
    return Fr(g, e), e, h

def tip(rate, rel):
    """Independent Poisson processes with these rates, conditioned on the relations. Exact mean of each point up to the last one in a relation."""
    d = len(rate); cap = [0]*d
    for p, i, q, j in rel: cap[p] = max(cap[p], i); cap[q] = max(cap[q], j)
    V = list(product(*(range(x+1) for x in cap))); tot = {}; mv = {}
    for v in V:
        act = [c for c in range(d) if v[c] < cap[c]]; tot[v] = sum(Fr(rate[c]) for c in act)
        mv[v] = [(v[:c]+(v[c]+1,)+v[c+1:], Fr(rate[c])) for c in act
                 if all(q != c or j != v[c]+1 or v[p] >= i for p, i, q, j in rel)]
    suc = {}
    for v in reversed(V): suc[v] = Fr(1) if v == tuple(cap) else sum((r*suc[w] for w, r in mv[v]), Fr(0))/tot[v]
    P = {v: Fr(0) for v in V}; zero = (0,)*d; P[zero] = Fr(1); W = [[Fr(0)]*(x+1) for x in cap]
    for v in V:
        if v == tuple(cap) or not P[v]: continue
        hold = P[v]*suc[v]/tot[v]
        for c in range(d): W[c][v[c]] += hold
        for w, r in mv[v]: P[w] += P[v]*r/tot[v]
    out = []
    for c in range(d):
        t = Fr(0); out.append([])
        for k in range(cap[c]): t += W[c][k]; out[-1].append(t/suc[zero])
    return out, suc[zero]

def tip_pattern(rel, d, extra):
    """Rates 1: limits of the heights (d times the mean time), each chain extended by `extra` free points."""
    means, p = tip([1]*d, rel)
    return [[d*x for x in c]+[d*(c[-1]+k) for k in range(1, extra+1)] for c in means], p

# ---------------------------------------------------------------- 1. the counterexample with 11 elements
p = Fr(1)
for k in range(1, 61): p *= 1-Fr(1, 2**k)
theta_up = Fr(1, 4)/(p*(1-Fr(1, 2**60)))            # prod_{k>60}(1-2^-k) > 1-2^-60, so this is an upper bound
print(f"theta <= {float(theta_up):.10f}")
COVERS = [(1, 3), (1, 4), (1, 6), (2, 5), (2, 6), (3, 5), (4, 7), (5, 7), (5, 8), (6, 10), (6, 11), (7, 9), (7, 10), (8, 11), (9, 11)]
P11 = [[a-1 for a, b in COVERS if b == x] for x in range(1, 12)]
e, v, H = eta(P11)
print("e*h =", H)
report(H == [980, 1656, 2371, 3109, 3762, 4500, 5238, 5891, 6629, 7344, 8020] and sorted((12-b, 12-a) for a, b in COVERS) == COVERS, "11 elements: heights of the paper; x -> 12-x reverses the order")
report(e == 750 and v == Fr(653, 750) and v > theta_up, f"11 elements: e = {e}, eta = {v} = {float(v):.6f} > theta")
P32 = [[], [], [0], [0], [0, 1], [1, 2], [2, 3], [2, 4], [5], [6], [7], [8], [1, 9], [3, 10], [3, 4, 11], [4, 12], [13], [6, 14], [15], [6, 16],
       [7, 17], [7, 18], [19], [20], [10, 11, 21], [12, 14, 22], [23], [16, 17, 24], [17, 18, 25], [24, 25, 26], [19, 26, 27], [27, 28, 29]]
e, v, H = eta(P32)
report(e == 2387637526612 and v == Fr(2218974389496, e), f"32 elements: e = {e}, eta = {float(v):.6f}")

# ---------------------------------------------------------------- 2. the two-chain family
two = [(1, 1, 0, 2), (0, 2, 1, 8)]
dual2 = lambda M: two+[(1-q, M+1-j, 1-p, M+1-i) for p, i, q, j in two]
T, pr = tip_pattern(two, 2, 8)
A, B = T
report(pr == Fr(187, 256), f"two chains: the bottom relations have limit probability {pr}")
report(A[0] == Fr(420, 187) and all(A[k-1] == 2*k+Fr(92, 187) for k in range(2, 11)) and all(B[k-1] == 2*k-Fr(92, 187) for k in range(8, 17))
       and B[:8] == [Fr(501, 374), Fr(37, 11), Fr(2015, 374), Fr(126, 17), Fr(3529, 374), Fr(2143, 187), Fr(5043, 374), Fr(2900, 187)],
       "two chains: the limits a_k, b_k are the fractions of the paper")
order = [x for k in range(10) for x in (B[k], A[k])]; diff = [y-x for x, y in zip(order, order[1:])]
report(min(diff) == Fr(335, 374) == B[2]-A[1] and all(x == (Fr(190, 187) if i % 2 == 0 else Fr(184, 187)) for i, x in enumerate(diff[13:])),
       "two chains: smallest successive difference 335/374 = b_3 - a_2, then 184/187 and 190/187 alternate")
for M in (20, 80, 160):
    v, e, h = chain_eta([M, M], dual2(M)); print(f"     M = {M}: n = {2*M}, eta = {float(v):.6f}")
    if M == 80: good = v > theta_up
report(good, "two chains: eta > theta for M = 80")

# ---------------------------------------------------------------- 3. the three-chain family
three = [(0, 1, 2, 1), (0, 1, 1, 9), (1, 1, 2, 3), (1, 1, 0, 7), (2, 1, 0, 4), (2, 1, 1, 4), (1, 2, 2, 12), (1, 3, 2, 13)]
dual3 = lambda M: three+[(2-q, M+1-j, 2-p, M+1-i) for p, i, q, j in three]
T, pr = tip_pattern(three, 3, 16)
order = [T[c][k] for k in range(22) for c in range(3)]; diff = [y-x for x, y in zip(order, order[1:])]      # A_1, B_1, C_1, A_2, ...
report(pr == Fr(4856825, 13436928) and min(diff) == diff[2] == Fr(9507679, 9713650), f"three chains: smallest successive difference {min(diff)} = {float(min(diff)):.6f} = a_2 - c_1")
report(all(diff[i:i+3] == diff[39:42] for i in range(39, 63, 3)) and sum(diff[39:42]) == 3, "three chains: from b_14 - a_14 on, three differences repeat: "+", ".join(map(str, diff[39:42])))
for M in (20, 40):
    v, e, h = chain_eta([M]*3, dual3(M)); print(f"     M = {M}: n = {3*M}, eta = {float(v):.6f}")
report(v > Fr(9, 10), "three chains: eta > 0.9 for M = 40")

# ---------------------------------------------------------------- 4. a small poset with all relation types of Theorem 3 (test of the limit lemma and of the lemma on all means)
R, LL, q = 3, 2, 3                                # F rate 3, X_1 and X_2 rate 1, Z rate 1/2; f1 < x1, f1 < x2, x1 < z1 < f3
rel = [(0, 1, 1, 1), (0, 1, 2, 1), (1, 1, 3, 1), (3, 1, 0, q)]
T, pr = tip([3, 1, 1, Fr(1, 2)], rel)
report(T == [[Fr(2, 11), Fr(27413, 36729), Fr(48148, 36729)], [Fr(2428, 5247)], [Fr(13, 11)], [Fr(31054, 36729)]], "clock poset: exact means of the tip")
worst = []
for M in (9, 15, 21):
    m = [3*M-1, M, M, (M+1)//2]; sw = (0, 2, 1, 3)
    v, e, h = chain_eta(m, rel+[(sw[b], m[sw[b]]+1-j, sw[a], m[sw[a]]+1-i) for a, i, b, j in rel]); n = sum(m)
    err = Fr(0)
    for c in range(4):
        first = T[c]; last = [M-x for x in T[sw[c]]]; s, t = len(first), m[c]+1-len(last)     # anchors s and t
        for k in range(1, m[c]+1):
            want = first[k-1] if k <= s else last[m[c]-k] if k >= t else first[-1]+(last[-1]-first[-1])*Fr(k-s, t-s)
            err = max(err, abs(Fr(M*h[c][k-1], e*(n+1))-want))
    worst.append(M*err); print(f"     M = {M}: n = {n}, eta = {float(v):.6f}, M * (largest error of the affine formula) = {float(M*err):.4f}")
report(max(worst) < Fr(2, 3), "clock poset: the mean labels are the tip means at both ends and affine between them, with error below 2/(3M)")

# ---------------------------------------------------------------- 5. the schedule and the distances of the nominal times
good = True
for w, R in ((2, 2), (2, 9), (3, 7), (5, 20), (8, 11)):
    r = (w+1)*R; u = Fr(1, (w+5)*R); site = [Fr(j, R)+(a+3)*u for j in range(R) for a in range(w)]
    left = sorted(site, reverse=True); tau = Fr(0); steps = 0; a = []
    while left:
        while left and left[0]-1 > tau-Fr(1, R): a.append(tau+1-left.pop(0))
        steps += 1; tau -= Fr(1, R+len(a))
    good &= len(a) == w*R and all(0 <= x < Fr(1, R) for x in a) and -tau <= 1+Fr(1, R) and steps <= 2*r
    good &= sorted(1-s for s in site) == sorted(site)
    for m in range(R+1):
        times = sorted([Fr(j, R) for j in range(R+1)]+site+[Fr(k, R)+Fr(3, 2)*u for k in range(min(m, R))])
        good &= min(y-x for x, y in zip(times, times[1:])) >= u
report(good, "schedule lemma and distance lemma: five pairs (w, R), exact fractions")
print("PASS" if all(results) else "FAIL")
raise SystemExit(0 if all(results) else 1)
