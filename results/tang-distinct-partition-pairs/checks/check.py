#!/usr/bin/env python3
"""Computational support for the paper. Standard library only, exact integers.

Run from the result folder:  python3 -I checks/check.py
The last line must be PASS. The proof of the theorem does not use this program,
except part 5, which is used only in the second proof of Lemma 2 (Remark 3).

Q[n] = Q_2(n) = coefficient of q^n in prod (1+q^m)^2.  R[n] = coefficient in the inverse.
a(12n+1) = Q[n],  b(12n-1) = R[n]  (coefficients of g and 1/g in powers of q^(1/12)).
"""
M = 20000          # Q[n], R[n] for n < M


def ok(cond, msg):
    if not cond:
        raise SystemExit("FAIL " + msg)
    print("ok   " + msg)


def pentagonal(k):
    """Nonconstant terms (exponent, sign) of prod (1-q^(km)), exponent < M."""
    out, m = [], 1
    while k * m * (3 * m - 1) // 2 < M:
        s = -1 if m % 2 else 1
        out += [(e, s) for e in (k * m * (3 * m - 1) // 2, k * m * (3 * m + 1) // 2) if e < M]
        m += 1
    return out


def quotient(num, den, start):
    """start * prod(1-q^(num m)) / prod(1-q^(den m)) modulo q^M."""
    up, dn = pentagonal(num), pentagonal(den)
    c = list(start)
    for e, s in up:
        for i in range(e, M):
            c[i] += s * start[i - e]
    for i in range(M):
        x = c[i]
        for e, s in dn:
            if e > i:
                break
            x -= s * c[i - e]
        c[i] = x
    return c


def mul(x, y, n):
    z = [0] * n
    for i, u in enumerate(x[:n]):
        if u:
            for j, v in enumerate(y[:n - i]):
                z[i + j] += u * v
    return z


def power(x, e, n):
    r = [1] + [0] * (n - 1)
    for _ in range(e):
        r = mul(r, x, n)
    return r


def v2(x):
    return 10**9 if x == 0 else (x & -x).bit_length() - 1


ONE = [1] + [0] * (M - 1)
Q = quotient(2, 1, quotient(2, 1, ONE))
R = quotient(1, 2, quotient(1, 2, ONE))
direct = [1] + [0] * 99
for part in range(1, 100):
    for _ in range(2):
        for i in range(99, part - 1, -1):
            direct[i] += direct[i - part]
ok(direct == Q[:100] and mul(Q, R, 400) == [1] + [0] * 399, "Q_2(n) agrees with the product for n < 100; R is the inverse series")


def a(N):
    return Q[(N - 1) // 12] if N > 0 and N % 12 == 1 else 0


def b(N):
    return R[(N + 1) // 12] if N >= -1 and N % 12 == 11 else 0


primes = [p for p in range(5, 400) if all(p % i for i in range(2, int(p**.5) + 1))]
TANG = [(5, 3, 4), (7, 9, 6), (11, 93, 10), (13, 1, 1), (17, 15, 5), (19, 101, 7), (23, 89, 11), (29, 11, 4), (31, 33, 6),
        (37, 1, 1), (41, 7, 5), (43, 125, 7), (47, 305, 11), (53, 3, 4), (59, 1805, 11), (61, 1, 1), (67, 149, 8),
        (71, 5769, 13), (73, 1, 1), (79, 17, 6), (83, 37, 10), (89, 23, 6), (97, 1, 1), (101, 3, 4), (103, 41, 6)]

# 1. The identity of Theorem 1 and its Fricke dual, for the 25 primes 5 <= p <= 103.
ok([p for p, _, _ in TANG] == [p for p in primes if p <= 103], "Tang's set S contains each prime 5 <= p <= 103 once")
exponent = {}
for p, _, _ in TANG:
    r0 = p % 12
    d = (p - r0) // 12
    n = 120
    s = [p * a(p * N) + (a(N // p) if N % p == 0 else 0) for N in range(r0, r0 + 12 * n, 12)]
    phi = mul(s, power(R, r0, n), n)
    t = [0] + power(Q, 12, n - 1)
    rest, tj, r = phi, [1] + [0] * (n - 1), []
    for j in range(d + 1):
        r.append(rest[j])
        rest = [x - r[j] * y for x, y in zip(rest, tj)]
        tj = mul(tj, t, n)
    assert not any(rest), p
    assert r[d] == 2**(p - 1) and all(v2(x) >= 12 * j + r0 - 1 for j, x in enumerate(r)), p
    assert r[0] == p * Q[(p * r0 - 1) // 12] + (p == r0), p
    exponent[p] = min(map(v2, r))
    # q^d * Psi = (sum of s*(m) q^m) * D^r0, compared with sum r_j 2^(-12j) t^(-j), both multiplied by 2^(12d)
    dual = [p * b(p * N) + (b(N // p) if N % p == 0 else 0) for N in range(-p, -p + 12 * n, 12)]
    right = [2**(12 * d + r0 - 1) * x for x in mul(dual, power(Q, r0, n), n)]
    left, inv12, dj = [0] * n, power(R, 12, n), [1] + [0] * (n - 1)
    for j in range(d + 1):
        for i in range(n - (d - j)):
            left[i + d - j] += r[j] * 2**(12 * (d - j)) * dj[i]
        dj = mul(dj, inv12, n)
    assert left == right, p
ok(True, "Theorem 1 (identity, divisibility of r_j, r_d, r_0) and equation (6), 120 coefficients, all primes 5 <= p <= 103")

# 2. Tang's 25 triples (p, c_p, m).
ok(all((p * c + 1) % 2**m == 0 for p, c, m in TANG), "p*c_p = -1 mod 2^m for the 25 triples of Tang's Theorem 1.6")
ok(all(exponent[p] == m for p, _, m in TANG), "min v_2(r_j) = m for the 25 triples")
larger = [p for p, _, m in TANG if m > p % 12 - 1]
ok(larger == [13, 17, 19, 23, 37, 41, 43, 47, 59, 61, 67, 71, 73, 89, 97], "m > p'-1 exactly for p = " + ", ".join(map(str, larger)))

# 3. Corollary 1 directly, all primes 5 <= p < 200 with p != 1 mod 12.
count = 0
for p in primes:
    e = p % 12 - 1
    if p < 200 and e:
        c, s = pow(-p, -1, 2**e), (p * p - 1) // 12
        for n in range((M - 1 - s) // p + 1):
            assert (Q[p * n + s] - (c * Q[n // p] if n % p == 0 else 0)) % 2**e == 0, (p, n)
            count += 1
ok(count > 0, f"Corollary 1 for all primes 5 <= p < 200, p != 1 mod 12 ({count} coefficients)")

# 4. Corollary 2 (Conjectures 6.2 and 6.3 of Baruah, Das, Saikia, Sarma), EO_u(2n) = Q[n].
count = 0
for p in (7, 11, 19, 23, 31, 43, 47, 59, 67, 71):
    lam = p * p + 3 * p + 3
    for k in (0, 1):
        for rr in range(1, p):
            for x in range(p**(2 * k + 1) * rr + (p**(2 * k + 2) - 1) // 12, M, p**(2 * k + 2)):
                assert Q[x] % 64 == 0
                count += 1
        for n, x in enumerate(range((p**(2 * k) - 1) // 12, M, p**(2 * k))):
            assert (Q[x] - lam**k * Q[n]) % 64 == 0
            count += 1
ok(count > 0, f"Corollary 2 for ten primes, k <= 1 ({count} values)")

# 5. The matrix identity (4) and the exponent E of Remark 3.
def mm(x, y):
    return (x[0] * y[0] + x[1] * y[2], x[0] * y[1] + x[1] * y[3], x[2] * y[0] + x[3] * y[2], x[2] * y[1] + x[3] * y[3])


for p in primes:
    image = set()
    for j in range(1, p):
        k = pow(-288 * j, -1, p)
        gamma = ((288 * j * k + 1) // p, 12 * j, 24 * k, p)
        assert gamma[0] * p - 288 * j * k == 1
        assert mm(mm(gamma, (0, -1, 2, 0)), (1, 12 * k, 0, p)) == (24 * j, -1, 2 * p, 0)
        image.add(k)
    assert image == set(range(1, p))
ok(True, "matrix identity (4) for all primes 5 <= p < 400 and all j")


def E(x):
    A, B, C, D = x
    return (-(A + D) * C // 2 + B * D * (C * C // 2 + 1) + 3 * C * D // 2) % 12


classes = [(A, B, C, D) for A in range(24) for B in range(24) for C in range(0, 24, 2) for D in range(24) if (A * D - B * C) % 24 == 1]
for x in classes:
    e = E(x)
    assert all(E(tuple(x[i] + 24 * (i == h) for i in range(4))) == e for h in range(4))
    assert E(mm(x, (1, 1, 0, 1))) == (e + 1) % 12 and E(mm(x, (1, -1, 0, 1))) == (e - 1) % 12
    assert E(mm(x, (1, -1, 2, -1))) == e == E(mm(x, (-1, 1, -2, 1))) == E(tuple(-u for u in x))
    assert x[1] % 12 or x[2] or e == 0
ok(len(classes) == 3072 and E((1, 0, 0, 1)) == 0, "the four properties of E on the 3072 classes modulo 24")
print("PASS")
