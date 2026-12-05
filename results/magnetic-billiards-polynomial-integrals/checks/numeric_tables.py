"""Floating-point control (not used by the proof).

For a short arc of a test curve, compute the dimension of the space of polynomials F of bidegree <= (m, m) that satisfy
the reflection identity (R) at 60 points of the arc and 8 directions per point. The theorem predicts m + 1
(polynomials in |Z|^2, or in Im Z) for the circle and the line, and 1 (constants only) for the ellipse and the parabola.
A singular value s counts as zero when s < 1e-13 * s_max.
Run from the result folder: python3 checks/numeric_tables.py
"""
import numpy as np


def kern(zt, m, r, n=60):
    S = abs(zt(0.7)[0]) + r + 1                    # scale of the monomials
    rng = np.random.default_rng(1)
    rows = []
    for th in rng.uniform(0.1, 1.4, n):            # a short local arc only
        z, t = zt(th)
        u = t * t
        for ph in rng.uniform(0, 6.28, 8):
            ze = np.exp(1j * ph)
            Z, W = z + r * ze, np.conj(z) + r / ze
            Z2, W2 = z - r * u / ze, np.conj(z) - r * ze / u
            rows.append([(Z**a * W**b - Z2**a * W2**b) / S**(a + b) for a in range(m + 1) for b in range(m + 1)])
    s = np.linalg.svd(np.array(rows), compute_uv=False) / 1.0
    s = s / s[0]
    zero = s < 1e-13
    return int(zero.sum()), s[~zero].min(), (s[zero].max() if zero.any() else 0.0)


def ell(a, b):
    return lambda th: (a * np.cos(th) + 1j * b * np.sin(th),
                       (lambda d: d / abs(d))(-a * np.sin(th) + 1j * b * np.cos(th)))


cases = {'circle': ell(1, 1), 'ellipse': ell(1.3, 1), 'line': lambda th: (th + 0j, 1 + 0j),
         'parabola': lambda th: (th + 1j * th**2, (1 + 2j * th) / abs(1 + 2j * th))}
expected = {'circle': lambda m: m + 1, 'line': lambda m: m + 1, 'ellipse': lambda m: 1, 'parabola': lambda m: 1}
small_nonzero, large_zero = 1.0, 0.0
for name, c in cases.items():
    for r in (0.3, 0.9, 3.0):
        res = [kern(c, m, r) for m in (1, 2, 3, 4)]
        dims = [d for d, _, _ in res]
        assert dims == [expected[name](m) for m in (1, 2, 3, 4)], (name, r, dims)
        small_nonzero = min(small_nonzero, min(x for _, x, _ in res))
        large_zero = max(large_zero, max(y for _, _, y in res))
        print(f'{name} r {r} kernel dimensions for m = 1..4: {dims}')
assert small_nonzero > 1e6 * large_zero
print(f'gap: smallest nonzero relative singular value {small_nonzero:.0e}, largest zero one {large_zero:.0e}')
