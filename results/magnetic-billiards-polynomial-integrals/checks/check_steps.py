"""Exact checks of the algebra in the paper (SymPy and python-flint).

Run from the result folder: python3 checks/check_steps.py
Each part stops with an AssertionError if a check fails.
Notation as in the paper: Z = z + r*zeta, W = w + r/zeta are the Larmor centre and its conjugate,
u = t^2 is the square of the unit tangent, and reflection at the boundary is zeta -> -u/zeta.
"""
import flint
import sympy as sp

z, w, r, u, ze, t = sp.symbols('z w r u zeta t')
x0, th, rho = sp.symbols('x0 theta rho', real=True)


def generic_F(m):
    """F(Z, W) = sum c_ab Z^a W^b with independent symbols c_ab, 0 <= a, b <= m."""
    c = {(a, b): sp.Symbol(f'c{a}_{b}') for a in range(m + 1) for b in range(m + 1)}
    return c, (lambda Z, W: sum(c[a, b] * Z**a * W**b for a in range(m + 1) for b in range(m + 1)))


# Part A, Lemma 7 (T): the zeta^m coefficients of the two sides of (R) are r^m P(w) u^0 and (-1)^m r^m u^(-m) Q(z),
# where P(W) is the coefficient of Z^m and Q(Z) the coefficient of W^m in F.
for m in range(1, 7):
    c, F = generic_F(m)
    lhs = sp.Poly(sp.expand(F(z + r * ze, w + r / ze) * ze**m), ze)
    rhs = sp.Poly(sp.expand(F(z - r * u / ze, w - r * ze / u) * ze**m * u**m), ze)
    P = sum(c[m, b] * w**b for b in range(m + 1))
    Q = sum(c[a, m] * z**a for a in range(m + 1))
    top_l = sp.expand(lhs.coeff_monomial(ze**(2 * m)) - r**m * P)
    top_r = sp.expand(rhs.coeff_monomial(ze**(2 * m)) - (-1)**m * r**m * Q)
    assert lhs.degree() == 2 * m and rhs.degree() == 2 * m and top_l == 0 and top_r == 0
    print(f'A (T): top Laurent coefficients of (R) for generic F of bidegree ({m},{m}): ok')

# Part B, Lemma 8: d/dzeta of (R) at the fixed point zeta = i t of zeta -> -u/zeta (u = t^2)
# is 2 r (F_Z + F_W / t^2) at the centre G = z + i r t.
for m in range(1, 5):
    c, F = generic_F(m)
    Zs, Ws = sp.symbols('Zs Ws')
    diff = sp.diff(F(z + r * ze, w + r / ze) - F(z - r * u / ze, w - r * ze / u), ze)
    at = sp.expand(diff.subs(u, t**2).subs(ze, sp.I * t))
    FZ = sp.diff(F(Zs, Ws), Zs).subs({Zs: z + sp.I * r * t, Ws: w - sp.I * r / t})
    FW = sp.diff(F(Zs, Ws), Ws).subs({Zs: z + sp.I * r * t, Ws: w - sp.I * r / t})
    assert sp.simplify(at - 2 * r * (FZ + FW / t**2)) == 0
    print(f'B: derivative of (R) at zeta = i t is 2 r (F_Z + F_W / t^2), bidegree ({m},{m}): ok')

# Part C, Lemma 10 (case a = b): a binary form phi of degree D with phi(s,t) = phi(t, 2t - s) is a multiple of (s - t)^D.
# The kernel of phi -> phi(s,1) - phi(1, 2 - s) on forms of degree D has dimension 1 and contains (s - t)^D.
for D in range(1, 31):
    M = flint.fmpq_mat(D + 1, D + 1)
    for j in range(D + 1):
        e = flint.fmpq_poly([0] * j + [1]) - flint.fmpq_poly([2, -1])**(D - j)   # s^j t^(D-j) at t = 1, minus its image
        for i in range(D + 1):
            M[i, j] = e[i]
    assert M.rank() == D
    v = flint.fmpq_poly([-1, 1])**D
    assert all(sum((M[i, j] * v[j] for j in range(D + 1)), flint.fmpq(0)) == 0 for i in range(D + 1))
print('C: invariant forms of (s,t) -> (t, 2t-s) of degree D are multiples of (s-t)^D, D = 1..30: ok')


# Part D, Lemma 4: polynomial solutions of the mode equations. With a_k = i^k b_k and beta = 1 the equations are
# d_z b_{k-1} - d_w b_{k+1} - k b_k = 0. Count solutions with deg <= K in (z, w); the paper predicts (m+1)^2 for K >= 2m,
# the dimension of the space of polynomials F of bidegree <= (m, m).
def dim(m, K):
    idx = {(k, a, b): i for i, (k, a, b) in enumerate((k, a, b) for k in range(-m, m + 1)
                                                     for a in range(K + 1) for b in range(K + 1 - a))}
    rows = []
    for k in range(-m - 1, m + 2):
        for a in range(K + 1):
            for b in range(K + 1 - a):
                row = {}
                if (k - 1, a + 1, b) in idx:
                    row[idx[k - 1, a + 1, b]] = a + 1
                if (k + 1, a, b + 1) in idx:
                    row[idx[k + 1, a, b + 1]] = -(b + 1)
                if (k, a, b) in idx:
                    row[idx[k, a, b]] = -k
                rows.append(row)
    M = flint.fmpq_mat(len(rows), len(idx))
    for i, ro in enumerate(rows):
        for j, v in ro.items():
            M[i, j] += v
    return len(idx) - M.rank()


for m in (1, 2, 3):
    dims = [dim(m, K) for K in range(2 * m, 2 * m + 4)]
    assert dims == [(m + 1)**2] * 4
    print(f'D: m = {m}: solution dimensions for K = 2m..2m+3: {dims} (expected {(m + 1)**2})')

# Part E, Section 6: the reflection map on centres, Z -> z - u conj(Z - z), is the mirror image in the normal line at z.
# Circle |z| = rho, z = rho e^{i theta}, u = -e^{2 i theta}: image e^{2 i theta} conj(Z). Line Im z = 0, u = 1: image 2 x0 - conj(Z).
X, Y = sp.symbols('X Y', real=True)
Zc = X + sp.I * Y
zc = rho * sp.exp(sp.I * th)
img = zc - (-sp.exp(2 * sp.I * th)) * sp.conjugate(Zc - zc)
assert sp.simplify(sp.expand(img - sp.exp(2 * sp.I * th) * sp.conjugate(Zc))) == 0
img_line = x0 - 1 * sp.conjugate(Zc - x0)
assert sp.simplify(img_line - (2 * x0 - sp.conjugate(Zc))) == 0
print('E: centre map = mirror image in the normal line (circle and line): ok')

# Part F, sharpness: F = Z W (circle about 0, u = -z/w) and F = (Z - W)/(2i) (real axis, u = 1) satisfy (R) identically.
for k in range(1, 4):
    Fc = lambda Z, W: (Z * W)**k
    e = sp.simplify(sp.expand((Fc(z + r * ze, w + r / ze) - Fc(z - r * u / ze, w - r * ze / u)).subs(u, -z / w)))
    assert e == 0
    Fl = lambda Z, W: ((Z - W) / (2 * sp.I))**k
    e = sp.simplify(sp.expand((Fl(z + r * ze, w + r / ze) - Fl(z - r * u / ze, w - r * ze / u)).subs(u, 1)))
    assert e == 0
print('F: (ZW)^k on circles about 0 and ((Z-W)/2i)^k on the real axis satisfy (R), k = 1..3: ok')
