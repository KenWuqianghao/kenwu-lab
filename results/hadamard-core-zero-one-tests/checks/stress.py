#!/usr/bin/env python3
"""Random exact tests of the statements (not part of the proof; a test of the statements against their definitions).

For n = 3, 4, 5 it makes random TN integer matrices A = L D U with small weights and many zeros, and sorts them by
condition (c) of Theorem 1. If (c) holds, A o B must be TN for random TN integer matrices B (all minors, exact), and the
inequality of Corollary 3 must hold. If (c) fails, the program builds the zero-one matrix S of the proof of (b) => (c),
and checks that S is TN and that A o S is not TN.
It also looks for pairs with det(A o B) < 0 when (c) fails, so that the test is able to fail."""
import itertools, random

T = {3: ("231", "312"), 4: ("2341", "4123", "2413", "3142"),
     5: ("23451", "51234", "23514", "41253", "24153", "31524", "25134", "31452", "45321", "54312")}


def hull(s):
    w = [int(c) for c in s]
    n = len(w)
    return [[int(any(w[k] >= j for k in range(i + 1)) and any(w[k] <= j for k in range(i, n))) for j in range(1, n + 1)]
            for i in range(n)]


def det(M):   # Bareiss, exact integers
    M, n, sg, prev = [r[:] for r in M], len(M), 1, 1
    for k in range(n - 1):
        if M[k][k] == 0:
            p = next((r for r in range(k + 1, n) if M[r][k]), None)
            if p is None:
                return 0
            M[k], M[p], sg = M[p], M[k], -sg
        for i in range(k + 1, n):
            for j in range(k + 1, n):
                M[i][j] = (M[i][j] * M[k][k] - M[i][k] * M[k][j]) // prev
        prev = M[k][k]
    return sg * M[-1][-1]


def had(A, B): return [[x * y for x, y in zip(r, s)] for r, s in zip(A, B)]
def sub(M, R, C): return [[M[i][j] for j in C] for i in R]


def is_tn(M):
    n = len(M)
    return all(det(sub(M, R, C)) >= 0 for k in range(1, n + 1)
               for R in itertools.combinations(range(n), k) for C in itertools.combinations(range(n), k))


def random_tn(n, rng):
    zero = rng.choice((0.2, 0.5, 0.7))
    weight = lambda: 0 if rng.random() < zero else rng.choice((1, 1, 1, 2, 3, 5))
    A = [[rng.choice((1, 1, 2, 3)) if i == j else 0 for j in range(n)] for i in range(n)]
    word = [i for s in range(1, n) for i in range(n - 1, s - 1, -1)]
    for i in word:                 # right factors I + t E_{i-1,i}
        t = weight()
        for r in range(n):
            A[r][i] += t * A[r][i - 1]
    for i in word:                 # left factors I + t E_{i,i-1}
        t = weight()
        A[i] = [x + t * y for x, y in zip(A[i], A[i - 1])]
    return A


def failing(A):
    n = len(A)
    for k in range(3, n + 1):
        for R in itertools.combinations(range(n), k):
            for C in itertools.combinations(range(n), k):
                for s in T[k]:
                    if det(had(sub(A, R, C), hull(s))) < 0:
                        return R, C, s
    return None


def extend(n, R, C, s):
    al = [max([t for t, r in enumerate(R) if r <= i], default=0) for i in range(n)]
    be = [max([t for t, c in enumerate(C) if c <= j], default=0) for j in range(n)]
    H = hull(s)
    return [[H[al[i]][be[j]] for j in range(n)] for i in range(n)]


def prod(xs):
    p = 1
    for x in xs:
        p *= x
    return p


ok = True
for n, trials, per in ((3, 600, 12), (4, 500, 12), (5, 150, 8)):
    rng = random.Random(n)
    inside = outside = pairs = negative = 0
    for _ in range(trials):
        A = random_tn(n, rng)
        f = failing(A)
        Bs = [random_tn(n, rng) for _ in range(per)]
        if f is None:
            inside += 1
            for B in Bs:
                M = had(A, B)
                pairs += 1
                ok &= is_tn(M)
                ok &= det(M) >= det(B) * prod(A[i][i] for i in range(n)) + det(A) * prod(B[i][n - 1 - i] for i in range(n))
        else:
            outside += 1
            S = extend(n, *f)
            ok &= is_tn(S) and not is_tn(had(A, S))
            negative += sum(not is_tn(had(A, B)) for B in Bs)
    print(f"n={n}: {inside} matrices pass (c): {pairs} products A o B, all TN and all satisfy Corollary 3; "
          f"{outside} fail (c): each has a TN zero-one S with A o S not TN, and {negative} random B with A o B not TN")
print("PASS" if ok else "FAIL")
raise SystemExit(not ok)
