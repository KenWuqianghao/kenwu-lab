#!/usr/bin/env python3
"""Brute-force checks for the three constructions of the paper. Standard library only.

  python3 -I checks/verify.py

Words are 0/1 strings. Every count builds the set of factors and, for r(n), the set of
classes min(w, reversed w). Exit status 0 means that every check passed."""
import sys
from fractions import Fraction
from itertools import count
from math import isqrt


def classes(words):
    return len({min(w, w[::-1]) for w in words})


def windows(s, n):
    return {s[i:i + n] for i in range(len(s) - n + 1)}


def need(ok, text):
    if not ok:
        print("FAIL:", text)
        sys.exit(1)


# ---------------------------------------------------------------- Theorem 2: triangular numbers

def T(k):
    return k * (k + 1) // 2


def tri_prefix(length):
    s = bytearray(b"0" * length)
    for k in count():
        if T(k) >= length:
            return s.decode()
        s[T(k)] = ord("1")


def morphic_prefix(length):
    """Prefix of the fixed point of 2 -> 210, 1 -> 10, 0 -> 0."""
    w = "2"
    while len(w) < length:
        w = "".join({"2": "210", "1": "10", "0": "0"}[c] for c in w)
    return w[:length]


def check_triangular(nmax):
    """The prefix of length T(n+2)+n contains every factor of length n: a window that starts
    after T(n+1) has at most one 1, and those words occur around T(n) and in the next gap."""
    x = tri_prefix(T(nmax + 2) + nmax)
    y = morphic_prefix(len(x))
    need(y.replace("2", "1") == x, "the morphic sequence codes to x")
    table = []
    for n in range(nmax + 1):
        end = T(n + 2) + n
        F, G = windows(x[:end], n), windows(y[:end], n)
        C, r = len(F), classes(F)
        table.append((C, r))
        if n >= 2:
            pairs = sum(max(0, n - 2 - 3 * a) for a in range(n))
            need(C == n + 2 + sum(max(0, n - 2 - 2 * a) for a in range(n)), f"C({n}), sum")
            need(r == (n + 1) // 2 + 2 + pairs, f"r({n}), sum")
            need(C == (n + 1) ** 2 // 4 + 2, f"C({n}), closed form")
            need(r == (n * n + 2 * n + 15) // 6, f"r({n}), closed form")
            need((len(G), classes(G)) == (C, r), f"pure morphic sequence, n = {n}")
            m = n - 3
            M = sum(1 for a in range(n) for b in range(n) if 2 * a + b <= m and a + 2 * b <= m)
            P = 1 + n % 2 + n // 3
            if n >= 3:
                need(P == sum(w == w[::-1] for w in F), f"P({n})")
                need(1 + n + M == sum(w[::-1] in F for w in F), f"M({n})")
            need(2 * (C - r) == 1 + n + M - P, f"r({n}), version with M and P")
            need(M == 2 * ((n * n + 6) // 12) - n // 3, f"M({n}), closed form")
    print(f"Theorem 2: both formulas agree with brute force for 2 <= n <= {nmax}")
    print("  (C(n), r(n)) for n = 0..8:", " ".join(f"({c},{r})" for c, r in table[:9]))
    for n in (50, 100, nmax):
        c, r = table[n]
        print(f"  n = {n}: C = {c}, r = {r}, r/C = {r / c:.4f}")


# ---------------------------------------------------------------- Theorem 1: every L in [1/2, 1]

SQRT2 = ("sqrt(2)/2", lambda j: isqrt(j * j // 2))  # floor(j sqrt(2)/2), exactly


def e(p, j):
    """Bit j of the density-p sequence. p is a Fraction, or a pair (name, j -> floor(j p))."""
    f = p[1] if isinstance(p, tuple) else lambda i: i * p.numerator // p.denominator
    return f(j + 1) - f(j)


def u(p, j):
    return "1" + "0" * j + ("1" if e(p, j) else "11")


def X(p, m):
    w = "10000"
    for i in range(m):
        q = 5 ** (i + 1)
        w = w + "0" * q + u(p, i + 1).ljust(q, "0") + "0" * q + w
    return w


def family_factors(p, n):
    """All factors of length n by Lemma 5: from 0^n X_K 0^n and 0^n u_j 0^n, K < j.
    For the values of p used here, the words u_j that the loop below takes give all factors."""
    K = next(k for k in count() if 5 ** (k + 1) >= n)
    z = "0" * n
    F = windows(z + X(p, K) + z, n)
    main = set()
    for j in range(K + 1, n + K + 3):
        w = u(p, j)
        F |= windows(z + w + z, n)
        main |= {"0" * a + w + "0" * (n - a - len(w)) for a in range(n - len(w) + 1)}
    need(main <= F, "main words are factors")
    need(len(F) - len(main) <= 9 * n, f"at most 9n exceptional words, n = {n}")
    return F, main


def check_family(values, ns):
    for p in values:
        name = p[0] if isinstance(p, tuple) else str(p)
        real = 0.5 ** 0.5 if isinstance(p, tuple) else float(p)
        # Lemma 5 against a true prefix of the sequence. It needs each u_j with j <= n.
        prefix = X(p, 8)
        for n in range(1, 9):
            need(windows(prefix, n) == family_factors(p, n)[0], f"Lemma 5, p = {name}, n = {n}")
        row = []
        for n in ns:
            F, main = family_factors(p, n)
            C, r = len(F), classes(F)
            row.append(f"{r / C:.4f}")
        print(f"  p = {name:9s} L = {1 - real / 2:.4f}   r/C = " + "  ".join(row))


# ---------------------------------------------------------------- Theorem 3: automatic sequences

def automatic(s, rho, one_sided):
    """Letters, blocks and Z(i, K) of Section 4. one_sided is the variant for L = 1."""
    m = s + 2 * rho
    l = 2 * m + 3
    B = ["0" * l]
    for i in range(1, m + 1):
        last = m + 1 if i <= s or one_sided else (i + rho if i + rho <= m else i - rho)
        B.append("1" * i + "0" * (l - i - last) + "1" * last)
    need({len(b) for b in B} == {l}, "block lengths")

    def Z(i, K):
        w = [i]
        for _ in range(K):
            w = [c for a in w for c in ([a, 0, a + 1 if a < m else s + 1, 0, a] if a else [0] * 5)]
        return "".join(B[c] for c in w)
    return m, l, Z


def check_automatic(cases, ns):
    for s, rho, one_sided in cases:
        m, l, Z = automatic(s, rho, one_sided)

        def factors(n):
            K = next(k for k in count() if l * 5 ** k >= n)
            z = "0" * n
            return set().union(*(windows(z + Z(i, K) + z, n) for i in range(1, m + 1)))

        if m <= 5:  # the prefix Z(1, 6) contains Z(i, 1) with zeros on both sides for each i
            prefix = Z(1, 6)
            for n in (1, 5, 12, 40):
                need(windows(prefix, n) == factors(n), f"description of F_n, s = {s}, n = {n}")
        L = Fraction(1) if one_sided else 1 - Fraction(rho, m)
        row = []
        for n in ns:
            F = factors(n)
            row.append(f"{len(F) / n:.3f}, {classes(F) / len(F):.4f}")
        print(f"  s = {s}, rho = {rho}, L = {L}: " + " | ".join(row))


if __name__ == "__main__":
    check_triangular(160)
    ns = (30, 100, 250)
    print(f"Theorem 1: r(n)/C(n) at n = {ns}; Lemma 5 agrees with a true prefix for n <= 8")
    check_family([Fraction(0), Fraction(1, 3), Fraction(2, 3), SQRT2, Fraction(1)], ns)
    ns = (100, 400, 1000)
    print(f"Theorem 3: C(n)/n, r(n)/C(n) at n = {ns}")
    check_automatic([(0, 2, False), (1, 2, False), (2, 2, False), (4, 2, False), (0, 2, True)], ns)
    print("All checks passed")
