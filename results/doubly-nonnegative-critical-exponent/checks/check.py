#!/usr/bin/env python3
"""Doubly nonnegative (DN) matrices of order k+1 with k distinct eigenvalues and a negative entry of A^t, t > k-2.
Standard library only. Exact integers and rational interval arithmetic; floats are used only for printing.
1. The integer matrix M of the paper (k = 4): A = M^2 and A^(5/2) = M^5. 2. The matrices S, S+I (k = 4). 3. T (k = 5).
4. One member of the family of the theorem for each k = 4,...,8, with the exponent k - 3/2."""
from fractions import Fraction as F
from math import isqrt, gcd
ok = True
def say(c, s):
    global ok; ok &= bool(c); print(("PASS " if c else "FAIL ") + s)
def mul(A, B): return [[sum(a*b for a, b in zip(r, c)) for c in zip(*B)] for r in A]
def mpow(A, e):
    R = A
    for _ in range(e-1): R = mul(R, A)
    return R
def charpoly(A):                       # Faddeev-LeVerrier, highest degree first
    n = len(A); c = [F(1)]; M = [[F(0)]*n for _ in range(n)]
    for k in range(1, n+1):
        M = [[sum(F(A[i][l])*M[l][j] for l in range(n)) + (c[-1] if i == j else 0) for j in range(n)] for i in range(n)]
        AM = mul(A, M); c.append(-sum(AM[i][i] for i in range(n))/k)
    return c
def val(p, x):
    s = F(0)
    for a in p: s = s*x + a
    return s
def divmod_(a, b):
    a = a[:]; q = []
    while len(a) >= len(b):
        f = a[0]/b[0]; q.append(f)
        for i in range(len(b)): a[i] -= f*b[i]
        a.pop(0)
    while a and a[0] == 0: a.pop(0)
    return q, a
def der(p): n = len(p)-1; return [a*(n-i) for i, a in enumerate(p[:-1])]
def minpoly(A):                        # squarefree part of charpoly = minimal polynomial (A symmetric)
    p = charpoly(A); a, b = p, der(p)
    while b: a, b = b, divmod_(a, b)[1]
    return divmod_(p, [x/a[0] for x in a])[0]
def roots(m, A):                       # rational intervals [lo,hi] with all deg(m) roots, all >= 0, else None
    d = len(m)-1; U = F(max(sum(map(abs, r)) for r in A)+1); z = []
    if m[-1] == 0: z = [(F(0), F(0))]; m = m[:-1]
    N = 64
    while N < 2**22:
        pts = [U*j/N + F(1, 10**9) for j in range(N+1)]; s = [val(m, x) > 0 for x in pts]
        iv = [(pts[j], pts[j+1]) for j in range(N) if s[j] != s[j+1]]
        if len(iv)+len(z) == d: break
        N *= 4
    else: return None
    for lo, hi in iv:
        s = val(m, lo) > 0
        for _ in range(170):
            c = (lo+hi)/2; c = F(round(c*2**200), 2**200)
            if (val(m, c) > 0) == s: lo = c
            else: hi = c
        z.append((lo, hi))
    return sorted(z)
def imul(a, b): p = [x*y for x in a for y in b]; return min(p), max(p)
def ieval(p, I):
    s = (F(0), F(0))
    for a in p: s = imul(s, I); s = (s[0]+a, s[1]+a)
    return s
def isqrt_(I):
    S = 2**200
    return F(isqrt(int(I[0]*S*S)), S), F(isqrt(int(I[1]*S*S))+1, S)
def entry_half(A, twice_t, x, y):      # interval for (A^(twice_t/2))_{xy}: sum_i lam_i^t * m_i(A)_{xy}/m'(lam_i)
    m = minpoly(A); R = roots(m, A)
    if R is None: return None
    d = len(m)-1; P = [[[F(i == j) for j in range(len(A))] for i in range(len(A))]]
    for _ in range(d-1): P.append(mul(P[-1], A))
    a = [Q[x][y] for Q in P]           # (A^j)_{xy}
    # m_i(z) = sum_j h_j(lam_i) z^j, h_{d-1}=1, h_{j-1}=lam h_j + m_j ; as a polynomial in lam: sum_j a_j h_j(lam)
    coef = [F(0)]*d
    for j in range(d):                 # h_j(lam) = m[0] lam^{d-1-j}+...+m[d-1-j]
        for e in range(d-j): coef[d-1-(d-1-j-e)] += a[j]*m[e]
    tot = (F(0), F(0)); dm = der(m)
    for I in R:
        if I == (0, 0): continue
        w = ieval(coef, I); q = ieval(dm, I); assert q[0]*q[1] > 0
        w = imul(w, (1/q[1], 1/q[0])); s = isqrt_(I)
        for _ in range(twice_t): w = imul(w, s)
        tot = (tot[0]+w[0], tot[1]+w[1])
    return d, R, tot
def dn_check(A, twice_t, k, name, x=0, y=1):
    n = len(A); say(all(A[i][j] == A[j][i] and A[i][j] >= 0 for i in range(n) for j in range(n)), f"{name}: symmetric, entries >= 0, order {n}")
    r = entry_half(A, twice_t, x, y); say(r and r[0] == k, f"{name}: PSD with exactly {k} distinct eigenvalues " + str([round(float(i[0]), 5) for i in r[1]]))
    say(r[2][1] < 0, f"{name}: (A^({twice_t}/2))_12 in [{float(r[2][0]):.12g}, {float(r[2][1]):.12g}] < 0, exponent {twice_t/2} > k-2 = {k-2}")
def plus(A, c): return [[a + (c if i == j else 0) for j, a in enumerate(r)] for i, r in enumerate(A)]

# 1. Integer certificate, k = 4, n = 5: A = M^2, A^(5/2) = M^5
M = [[2,1,12,2,-2],[1,2,2,12,-2],[12,2,92,-8,42],[2,12,-8,92,42],[-2,-2,42,42,285]]
p = charpoly(M); q = [F(1), F(-473), F(58887), F(-101*21315), 0, 0]
say(p == q, "M: charpoly x^2 (x-101)(x^2-372x+21315), so M is PSD with 4 distinct eigenvalues 0, 101, 186 +- sqrt(13281)")
A = mpow(M, 2); say(min(map(min, A)) >= 0, f"A = M^2 is an integer matrix with entries >= 0 (smallest {min(map(min, A))})")
v = mpow(M, 5)[0][1]; say(v == -1436831, f"(A^(5/2))_12 = (M^5)_12 = {v} < 0")
M1 = plus(M, 1); A1 = mpow(M1, 2); v = mpow(M1, 5)[0][1]
say(min(map(min, A1)) >= 0 and v < 0, f"positive definite: A = (M+I)^2 >= 0, 4 distinct eigenvalues, (A^(5/2))_12 = ((M+I)^5)_12 = {v} < 0")
# 2. small entries, k = 4 and + I
S = [[2,1,10,0,0],[1,2,0,10,0],[10,0,100,0,50],[0,10,0,100,50],[0,0,50,50,75]]
dn_check(S, 5, 4, "S (k=4)"); dn_check(plus(S, 1), 5, 4, "S + I (k=4, positive definite)")
# 3. k = 5, n = 6
T = [[4,0,3,0,0,0],[0,4,3,0,0,24],[3,3,12,24,0,0],[0,0,24,96,96,0],[0,0,0,96,480,288],[0,24,0,0,288,360]]
dn_check(T, 7, 5, "T (k=5)")
# 4. the family of the theorem, B = tridiagonal, A = [[e^2 R^T B^-1 R, e R^T],[e R, B]], k = N+1, exponent k - 3/2
def solve(B, b):
    n = len(B); a = [[F(x) for x in B[i]]+[F(b[i])] for i in range(n)]
    for i in range(n):
        a[i] = [x/a[i][i] for x in a[i]]
        for j in range(n):
            if j != i: f = a[j][i]; a[j] = [x-f*y for x, y in zip(a[j], a[i])]
    return [r[-1] for r in a]
def family(N, s, e):
    B = [[F(0)]*N for _ in range(N)]
    for i in range(N): B[i][i] = F(3)
    for i in range(N-1): B[i][i+1] = B[i+1][i] = F(1)
    r1 = [F(i == 0) for i in range(N)]; r2 = [F(i == N-1) for i in range(N)]
    if N % 2 == 0:
        B[0][0] = B[0][1] = B[1][0] = s
        u = solve(B, r1); r2[0] = -u[N-1]/u[0]
    R = [r1, r2]; X = [solve(B, r) for r in R]
    C = [[e*e*sum(a*b for a, b in zip(R[i], X[j])) for j in range(2)] for i in range(2)]
    return [C[i]+[e*a for a in R[i]] for i in range(2)]+[[e*R[0][i], e*R[1][i]]+B[i] for i in range(N)]
for k in (4, 5, 6, 7, 8): dn_check(family(k-1, F(1, 10**4), F(1, 10**5)), 2*k-3, k, f"family k={k}")
print("PASS" if ok else "FAIL")
raise SystemExit(0 if ok else 1)
