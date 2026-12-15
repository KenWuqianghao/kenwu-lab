#!/usr/bin/env python3
"""Second check with other data structures, for larger n. Standard library only.

  python3 -I checks/independent_check.py

A word of length n is the tuple of the positions of its 1s. A sequence is the sorted list of
the positions of its 1s. No string is built, and nothing is imported from verify.py."""
import sys
from bisect import bisect_left


def words(ones, start, stop, n):
    """Distinct windows [i, i+n) for start <= i < stop."""
    out = set()
    for i in range(start, stop):
        lo = bisect_left(ones, i)
        hi = bisect_left(ones, i + n, lo)
        out.add(tuple(t - i for t in ones[lo:hi]))
    return out


def count_classes(F, n):
    """Pairs {w, w^R} with w != w^R and both in F are counted once."""
    both = 0
    for w in F:
        v = tuple(n - 1 - t for t in reversed(w))
        if v != w and v in F:
            both += 1
    assert both % 2 == 0
    return len(F) - both // 2


ok = True
for n in (2, 3, 17, 250, 1000):
    tri = [k * (k + 1) // 2 for k in range(2 * n + 5)]
    F = words(tri, 0, tri[n + 2] + 1, n)
    C, r = len(F), count_classes(F, n)
    good = C == (n + 1) ** 2 // 4 + 2 and r == (n * n + 2 * n + 15) // 6
    ok &= good
    print(f"triangular, n = {n}: C = {C}, r = {r}, r/C = {r / C:.5f}, formulas {'agree' if good else 'DISAGREE'}")

# Theorem 1 with p = 2/3 (L = 2/3): position lists, built from the recursion X_{m+1} = X_m 0^q u 0^* X_m.
a, b = 2, 3
for n in (125, 1000):
    S, q, m = [0], 5, 0
    while q < n:
        m += 1
        e = (m + 1) * a // b - m * a // b
        piece = [0, m + 1] if e else [0, m + 1, m + 2]
        S = S + [2 * q + t for t in piece] + [4 * q + t for t in S]
        q *= 5
    F = words(S, -n, q + 1, n)
    for j in range(m + 1, n + 2):
        e = (j + 1) * a // b - j * a // b
        F |= words([0, j + 1] if e else [0, j + 1, j + 2], -n, j + 3, n)
    C, r = len(F), count_classes(F, n)
    print(f"p = 2/3, n = {n}: 2C/n^2 = {2 * C / n ** 2:.4f}, r/C = {r / C:.4f}")
print("PASS" if ok else "FAIL")
sys.exit(0 if ok else 1)
