"""Order 81 (solver-based, not part of check.py).  Needs OR-Tools (CP-SAT).  Usage: python order81.py
T = path P_80 = v_1..v_80 plus one leaf at v_j, j = 2..40 (v_j and v_{81-j} give the same tree).
Model from the distances and the definition, without the degree rule of Lemma 5: a set A inside one colour class
such that each pair of A has an equidistant vertex outside A.  Is |A| >= 16 possible?  INFEASIBLE in both colour
classes means eqdim(T) >= 81 - 15 = 66, but eqdim(P_81) <= 65 by the explicit set below."""
import time
from multiprocessing import Pool
from itertools import combinations
import ortools
from ortools.sat.python import cp_model
AP_FREE = [1, 2, 4, 5, 10, 11, 13, 14, 28, 29, 31, 32, 37, 38, 40, 41]
assert len(AP_FREE) == 16 and not any(2 * b == a + c for a, b, c in combinations(AP_FREE, 3))
def distances(N):
    out = []
    for s in range(len(N)):
        D = {s: 0}; q = [s]
        for x in q:
            for y in N[x]:
                if y not in D: D[y] = D[x] + 1; q.append(y)
        out.append(D)
    return out
def status(d, X, size):
    m = cp_model.CpModel(); a = {v: m.NewBoolVar(str(v)) for v in X}
    for x, y in combinations(X, 2):
        E = [w for w in range(len(d)) if d[x][w] == d[y][w]]
        if all(w in a for w in E): m.AddBoolOr([a[v].Not() for v in [x, y] + E])
    m.Add(sum(a.values()) >= size)
    s = cp_model.CpSolver(); s.parameters.num_workers = 1; s.parameters.max_time_in_seconds = 300
    return s.StatusName(s.Solve(m))
def test(j):
    N = [[] for _ in range(81)]
    for u, v in [(i, i + 1) for i in range(79)] + [(j - 1, 80)]: N[u].append(v); N[v].append(u)
    d = distances(N)
    return j, [status(d, [v for v in range(81) if d[0][v] % 2 == p], 16) for p in (0, 1)]
if __name__ == "__main__":
    print("OR-Tools", ortools.__version__); t0 = time.time(); hits = []
    with Pool(3) as pool:
        for j, st in pool.imap(test, range(2, 41)):
            decided = st == ["INFEASIBLE"] * 2 or "OPTIMAL" in st or "FEASIBLE" in st
            assert decided, (j, st)          # a time-out (UNKNOWN) stops the program
            if st == ["INFEASIBLE"] * 2: hits.append(j)
            print("j = %d  %s  %.0f s" % (j, st, time.time() - t0), flush=True)
    want = [4, 5, 12, 13, 14, 15, 22, 23] + list(range(30, 41))
    print("counterexamples exactly for j =", hits, "count", len(hits)); print("PASS" if hits == want else "FAIL")
