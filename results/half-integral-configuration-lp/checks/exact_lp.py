"""Configurations (eq. 8 of the source), exact feasibility of CLP(P,T) and exact point check."""
from fractions import Fraction as Fr


def configs(p, M, m, T):
    """All C subset [n] with sum_{j in C} p_{j,i} <= T, p_{j,i}=inf if i not in M_j."""
    out = []
    for i in range(m):
        allowed = [j for j in range(len(p)) if i in M[j]]
        cs = []
        def rec(k, cur, load):
            if k == len(allowed):
                cs.append(frozenset(cur)); return
            rec(k + 1, cur, load)
            j = allowed[k]
            if load + p[j] <= T:
                cur.append(j); rec(k + 1, cur, load + p[j]); cur.pop()
        rec(0, [], 0)
        out.append(cs)
    return out

def lp_feasible_exact(p, M, m, T, cfg):
    """Exact feasibility of CLP(P,T) by Fraction simplex phase 1 (Bland's rule)."""
    n = len(p)
    cols = [(i, C) for i in range(m) for C in cfg[i]]
    rows = m + n
    A = [[Fr(0)] * len(cols) for _ in range(rows)]
    for k, (i, C) in enumerate(cols):
        A[i][k] = Fr(1)
        for j in C: A[m + j][k] = Fr(1)
    b = [Fr(1)] * rows
    # phase 1 with artificials as initial basis
    N = len(cols)
    tab = [A[r] + [Fr(1) if r == s else Fr(0) for s in range(rows)] + [b[r]] for r in range(rows)]
    basis = [N + r for r in range(rows)]
    # objective: minimize sum artificials -> reduced costs
    z = [Fr(0)] * (N + rows + 1)
    for r in range(rows):
        for k in range(N + rows + 1): z[k] -= tab[r][k]
    for r in range(rows): z[N + r] = Fr(0)
    while True:
        enter = next((k for k in range(N + rows) if z[k] < 0), None)
        if enter is None: break
        best, leave = None, None
        for r in range(rows):
            if tab[r][enter] > 0:
                ratio = tab[r][-1] / tab[r][enter]
                if best is None or ratio < best or (ratio == best and basis[r] < basis[leave]):
                    best, leave = ratio, r
        assert leave is not None
        piv = tab[leave][enter]
        tab[leave] = [v / piv for v in tab[leave]]
        for r in range(rows):
            if r != leave and tab[r][enter] != 0:
                f = tab[r][enter]; tab[r] = [a - f * c for a, c in zip(tab[r], tab[leave])]
        f = z[enter]; z = [a - f * c for a, c in zip(z, tab[leave])]
        basis[leave] = enter
    return -z[-1] == 0  # optimal sum of artificials is 0

def check_point(p, M, m, T, x):
    n = len(p)
    mach = [Fr(0)] * m; job = [Fr(0)] * n
    for i, C, v in x:
        v = Fr(v); assert v >= 0
        assert len(set(C)) == len(C)
        assert all(i in M[j] for j in C), "job not allowed"
        assert sum(p[j] for j in C) <= T, "load"
        mach[i] += v
        for j in C: job[j] += v
    assert mach == [Fr(1)] * m and job == [Fr(1)] * n
    return True
