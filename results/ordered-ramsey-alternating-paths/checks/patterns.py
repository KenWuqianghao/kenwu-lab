"""Brute-force pattern search, written from the definitions of arXiv:2604.16188, Section 1.

A colouring of K_n (vertices 0 < 1 < ... < n-1) is a symmetric n x n list `red`, where red[i][j] is True when
the edge ij has colour 1 (red, the colour of C_a^mon or K_a) and False when it has colour 2 (blue, the colour
of P_b^alt). A copy is an increasing embedding: vertex t of the pattern goes to x[t] with x[0] < x[1] < ...
Only the edges of the pattern are constrained (copies need not be induced).
"""
import itertools


def f413(a, b):
    """The conjectured value ceil((a - 1/2)(b - 1)) of Conjecture 4.13."""
    return ((2 * a - 1) * (b - 1) + 1) // 2


def alt_order(b):
    """The vertex sequence (0, b-1, 1, b-2, 2, ...) of P_b^alt; it ends at floor(b/2)."""
    lo, hi, seq = 0, b - 1, []
    while lo <= hi:
        seq.append(lo)
        lo += 1
        if lo <= hi:
            seq.append(hi)
            hi -= 1
    assert sorted(seq) == list(range(b)) and seq[-1] == b // 2
    return seq


def alt_edges(b):
    s = alt_order(b)
    return [(s[t], s[t + 1]) for t in range(b - 1)]


def mon_cycle_edges(a):
    """Edges {t, t+1} and {0, a-1} of C_a^mon (a >= 3)."""
    return [(t, t + 1) for t in range(a - 1)] + [(0, a - 1)]


def find_copy(red, edges, k, colour):
    """First increasing k-tuple x with red[x[i]][x[j]] == colour for every pattern edge ij, else None."""
    n = len(red)
    for x in itertools.combinations(range(n), k):
        if all(red[x[i]][x[j]] == colour for i, j in edges):
            return x
    return None


def red_mon_cycle(red, a):
    return find_copy(red, mon_cycle_edges(a), a, True)


def red_clique(red, a):
    return find_copy(red, list(itertools.combinations(range(a), 2)), a, True)


def blue_alt_path(red, b):
    return find_copy(red, alt_edges(b), b, False)
