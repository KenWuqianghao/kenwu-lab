"""Certified negative quadratic forms x^T K x for K = [exp(-lam d(p_i, p_j)^2)] on finite samples.

For each case: find the eigenvector of the smallest eigenvalue of K (mpmath, 60 digits), round it
to a vector x with exact decimal (or integer) entries, and enclose x^T K x with interval arithmetic
(mpmath.iv, 80 digits). If the upper end of the enclosure is < 0, K is not positive semidefinite,
so the kernel exp(-lam d^2) is not positive definite on that space. The proofs in the paper do not
use these computations.
"""
import math
from fractions import Fraction as Fr

from mpmath import mp, iv, mpf, matrix, eigsy

mp.dps = 60
iv.dps = 80


def imin(a, b):
    return iv.mpf([min(a.a, b.a), min(a.b, b.b)])


def certify(name, lam, d_mp, d_iv, n, scale=10**12):
    """d_mp(i, j): distance in mp; d_iv(i, j): an interval that contains the distance."""
    K = matrix(n, n)
    for i in range(n):
        for j in range(n):
            K[i, j] = mp.exp(-mpf(lam) * d_mp(i, j) ** 2)
    E, Q = eigsy(K)
    k = min(range(n), key=lambda i: E[i])
    x = [int(mp.nint(Q[i, k] * scale)) for i in range(n)]
    L = iv.mpf(str(lam))
    q = iv.mpf(0)
    for i in range(n):
        for j in range(n):
            q += x[i] * x[j] * iv.exp(-L * d_iv(i, j) ** 2)
    q = q / (iv.mpf(sum(c * c for c in x)))          # Rayleigh quotient of the rounded vector
    neg = q.b < 0
    print(f"{name}: lam={lam} n={n} min_eig={mp.nstr(E[k], 6)} rayleigh_upper={mp.nstr(mpf(q.b), 6)} "
          f"certified_negative={'yes' if neg else 'NO'}")
    return neg


def circle(lam, n):
    """n equally spaced points on the circle of length 2*pi with its geodesic (arc) distance."""
    def d_mp(i, j):
        a = abs(i - j) * 2 * mp.pi / n
        return min(a, 2 * mp.pi - a)

    def d_iv(i, j):
        a = abs(i - j) * 2 * iv.pi / n
        return imin(a, 2 * iv.pi - a)
    return certify("circle", lam, d_mp, d_iv, n)


def sphere(lam, n):
    """n equally spaced points on a great circle of the unit sphere S^2 in a tilted plane.
    The geodesic distance is computed from 3D coordinates: d = atan2(|x cross y|, x . y)."""
    def pts(F):
        e1 = [F.mpf(1) / 3, F.mpf(2) / 3, F.mpf(2) / 3]
        e2 = [F.mpf(2) / 3, F.mpf(1) / 3, -F.mpf(2) / 3]
        return [[F.cos(2 * F.pi * i / n) * e1[k] + F.sin(2 * F.pi * i / n) * e2[k] for k in range(3)] for i in range(n)]

    def dist(F, P, i, j):
        if i == j:
            return F.mpf(0)
        x, y = P[i], P[j]
        cr = [x[1] * y[2] - x[2] * y[1], x[2] * y[0] - x[0] * y[2], x[0] * y[1] - x[1] * y[0]]
        return F.atan2(F.sqrt(sum(c ** 2 for c in cr)), sum(x[k] * y[k] for k in range(3)))
    Pm, Pi = pts(mp), pts(iv)
    return certify("sphere S^2 (great circle)", lam, lambda i, j: dist(mp, Pm, i, j), lambda i, j: dist(iv, Pi, i, j), n)


def tetrahedron(lams, n=30, h="0.12"):
    """Surface of the regular tetrahedron with edge 1 (a closed triangle mesh with 4 faces), as the
    quotient R^2 / G, G = {x -> x + 2w, x -> 2v - x : v, w in the triangular lattice of side 1}.
    d([x],[y]) = min over g in G of |x - g y|. Sample: n points with step h on a straight line.
    Window |a|, |b| <= 9 for v = a(1,0) + b(1/2, sqrt3/2): all sample points have |x| < 4, and
    outside the window |v|^2 = a^2 + ab + b^2 >= 50, so |x - g y| >= 2|v| - 8 > 6 there; the
    assertion below checks that each sample distance is < 6, so the window holds the minimum."""
    x0, al, R = ("0.31", "0.17"), "0.4", 9
    hf = float(h)

    def point(F, i):
        t = F.mpf(h) * i
        return (F.mpf(x0[0]) + t * F.cos(F.mpf(al)), F.mpf(x0[1]) + t * F.sin(F.mpf(al)))

    def cands(i, j):  # float prefilter: keep group elements within 1e-6 of the float minimum
        px, py = 0.31 + hf * i * math.cos(0.4), 0.17 + hf * i * math.sin(0.4)
        qx, qy = 0.31 + hf * j * math.cos(0.4), 0.17 + hf * j * math.sin(0.4)
        L = [((px - 2 * (a + b / 2) - sg * qx) ** 2 + (py - b * math.sqrt(3) - sg * qy) ** 2, a, b, sg)
             for a in range(-R, R + 1) for b in range(-R, R + 1) for sg in (1, -1)]
        m = min(L)[0]
        return [(a, b, sg) for (dd, a, b, sg) in L if dd <= m + 1e-6]

    def dist(F, mn, i, j):
        p, q = point(F, i), point(F, j)
        best = None
        for (a, b, sg) in cands(i, j):
            gx = 2 * (a + F.mpf(b) / 2) + sg * q[0]
            gy = b * F.sqrt(F.mpf(3)) + sg * q[1]
            dd = (p[0] - gx) ** 2 + (p[1] - gy) ** 2
            best = dd if best is None else mn(best, dd)
        return F.sqrt(best)
    Dm = {(i, j): dist(mp, min, i, j) for i in range(n) for j in range(n)}
    Di = {(i, j): dist(iv, imin, i, j) for i in range(n) for j in range(n)}
    assert max(Dm.values()) < 6 and all(mp.hypot(*point(mp, i)) < 4 for i in range(n))
    ok = True
    for lam in lams:
        ok &= certify("tetrahedron surface (straight line)", lam, lambda i, j: Dm[i, j], lambda i, j: Di[i, j], n)
    return ok


def pillow(lams):
    """Pillow = flat torus R^2/Z^2 modulo x -> -x (a sphere with a flat metric and 4 cone points of angle pi).
    Nine points (r/25, r(k-4)/40), k = 0..8, near the cone point 0, with r = 10/sqrt(lam) (an exact rational
    for the lam below). Distances squared are exact rationals. The cone neighbourhood is scale invariant, so the
    matrix, and the certificate, are the same for each lam: one negative sample gives one for each larger lam."""
    def t(a):
        a %= 1
        return min(a, 1 - a)

    def d2(x, y):
        return min(t(x[0] - s * y[0]) ** 2 + t(x[1] - s * y[1]) ** 2 for s in (1, -1))
    ok = True
    for lam in lams:
        r = Fr(10, math.isqrt(lam))
        assert r * r * lam == 100
        P = [(Fr(1, 25) * r, Fr(k - 4, 40) * r) for k in range(9)]
        D2 = [[d2(x, y) for y in P] for x in P]
        ok &= certify("pillow, 9 points near a cone point", lam,
                      lambda i, j: mp.sqrt(mpf(D2[i][j].numerator) / D2[i][j].denominator),
                      lambda i, j: iv.sqrt(iv.mpf(D2[i][j].numerator) / D2[i][j].denominator), 9, scale=1000)
    return ok


def control_line(lam, n=12, h="0.25"):
    """Positive control: points on the Euclidean line, where exp(-lam d^2) is positive definite."""
    K = matrix(n, n)
    for i in range(n):
        for j in range(n):
            K[i, j] = mp.exp(-mpf(lam) * (abs(i - j) * mpf(h)) ** 2)
    m = min(eigsy(K, eigvals_only=True))
    print(f"control, Euclidean line: lam={lam} n={n} min_eig={mp.nstr(m, 6)} positive={'yes' if m > 0 else 'NO'}")
    return m > 0


if __name__ == "__main__":
    ok = True
    for lam, n in (("0.1", 12), ("1", 40), ("4", 64)):
        ok &= circle(lam, n)
    for lam, n in (("0.1", 12), ("1", 40), ("4", 64)):
        ok &= sphere(lam, n)
    ok &= tetrahedron(("1", "4", "10"))
    ok &= pillow((100, 10000, 1000000))
    for lam in ("1", "8"):
        ok &= control_line(lam)
    print("check_gram:", "all certificates hold" if ok else "FAILED")
    raise SystemExit(0 if ok else 1)
