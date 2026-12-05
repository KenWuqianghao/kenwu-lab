"""Step (a) of the proof of Theorem 1: the feature vector v(t) in l^2 with entries
v_n(t) = exp(-lam t^2) (2 lam)^(n/2) t^n / sqrt(n!), n >= 0, satisfies
<v(s), v(t)> = exp(-lam (s - t)^2) and |v(t)| = 1.
The script sums the first N = 400 terms at 60 digits and checks both identities to 1e-40,
and checks the tail bound used for the truncation. The paper proves the identities by hand.
"""
from mpmath import mp, mpf, factorial, sqrt, exp

mp.dps = 60
N, TOL = 400, mpf(10) ** -40


def v(lam, t):
    return [exp(-lam * t * t) * (2 * lam) ** (mpf(n) / 2) * t ** n / sqrt(factorial(n)) for n in range(N)]


ok = True
for lam in ("0.1", "1", "5"):
    lam = mpf(lam)
    ts = [mpf(x) for x in ("-2", "-0.5", "0", "0.3", "1.7")]
    V = {t: v(lam, t) for t in ts}
    err_ip = max(abs(sum(a * b for a, b in zip(V[s], V[t])) - exp(-lam * (s - t) ** 2)) for s in ts for t in ts)
    err_norm = max(abs(sum(a * a for a in V[t]) - 1) for t in ts)
    # tail: sum_{n>=N} (2 lam t^2)^n / n! <= 2 (2 lam t^2)^N / N!  when 2 lam t^2 <= N/2
    x = 2 * lam * max(t * t for t in ts)
    tail = 2 * x ** N / factorial(N)
    good = err_ip < TOL and err_norm < TOL and tail < TOL
    ok &= good
    print(f"series lam={mp.nstr(lam, 3)}: {len(ts)}x{len(ts)} pairs, N={N}, "
          f"inner product and norm identities hold to 1e-40: {'yes' if good else 'NO'}")
print("check_series:", "all identities hold" if ok else "FAILED")
raise SystemExit(0 if ok else 1)
