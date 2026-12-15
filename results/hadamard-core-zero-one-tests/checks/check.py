#!/usr/bin/env python3
"""Exact check of the finite computations in the paper (standard library only, integers only).

Permutations v of {1,...,n} are tuples of 0-based values. A "functional" is a dict v -> integer c_v; it stands for the
polynomial sum_v c_v x_{1,v(1)} ... x_{n,v(n)} in the entries of an n-by-n matrix x.

  (1) P(v,w) = P_{v,w}(1) for S_n, n = 2..5, from the Kazhdan-Lusztig recursion. P is unitriangular.
  (2) Imm_w, defined by x_v = sum_w P(v,w) Imm_w, has only positive coefficients in the weights of x = L U
      (bidiagonal factorization of a totally positive matrix with unit diagonal factor). So Imm_w >= 0 on TN matrices.
      This check does not use the theorem of Rhoades and Skandera.
  (3) The hull matrices S_w are TN, and G_w = det(A o S_w) for the w that the paper lists.
  (4) n = 4: the reduction to the tests V_i of Crans, Fallat and Johnson.
  (5) For n = 3, 4, 5 every G_w is a nonnegative combination of det(A o S_w), w in T_n, of immanants of A, and of products
      of G and Imm of smaller complementary submatrices (certificate.json).
  (6) Four 4x4 integer matrices show that no determinant of T_4 can be dropped. Each is detected by exactly one of the
      TN zero-one matrices of order 4.
  (7) Table 1 of the paper, read from paper/paper.tex.
Prints one line for each step and PASS or FAIL."""
import itertools, json, re, sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ok_all = True


def report(text, ok):
    global ok_all
    ok_all &= bool(ok)
    print(("ok    " if ok else "ERROR ") + text, flush=True)


def length(v): return sum(v[i] > v[j] for i in range(len(v)) for j in range(i + 1, len(v)))
def sign(v): return -1 if length(v) & 1 else 1
def name(v): return "".join(str(x + 1) for x in v)
def perm(s): return tuple(int(c) - 1 for c in s)
def swap(v, i): return v[:i] + (v[i + 1], v[i]) + v[i + 2:]
def perms(n): return sorted(itertools.permutations(range(n)), key=lambda v: (length(v), v))


def clean(f): return {v: c for v, c in f.items() if c}


def combine(terms):
    out = {}
    for c, f in terms:
        for v, d in f.items():
            out[v] = out.get(v, 0) + c * d
    return clean(out)


# ---------------------------------------------------------------- (1) Kazhdan-Lusztig polynomials
def padd(a, b, s=1, shift=0):
    r = a + [0] * max(0, len(b) + shift - len(a))
    for i, x in enumerate(b):
        r[i + shift] += s * x
    while r and r[-1] == 0:
        r.pop()
    return r


def kl_basis(n):
    """w -> {v: coefficient list of P_{v,w}(q)} for v <= w, by the recursion C'_u C'_s = C'_{us} + sum mu(z,u) C'_z."""
    order = perms(n)
    basis = {order[0]: {order[0]: [1]}}
    for w in order[1:]:
        i = next(i for i in range(n - 1) if w[i] > w[i + 1])
        u = swap(w, i)
        bu, row = basis[u], {}
        for v in bu:
            lo, hi = sorted((v, swap(v, i)), key=length)
            row[lo] = padd(list(bu.get(lo, [])), bu.get(hi, []), 1, 1)
            row[hi] = list(row[lo])
        for z in bu:
            d = length(u) - length(z)
            if z != u and z[i] > z[i + 1] and d % 2 == 1 and len(bu[z]) - 1 == (d - 1) // 2:
                for v, p in basis[z].items():
                    row[v] = padd(row[v], p, -bu[z][-1], (length(w) - length(z)) // 2)
        basis[w] = {v: p for v, p in row.items() if p}
    return basis


KL = {n: kl_basis(n) for n in range(1, 6)}
P1 = {n: {w: {v: sum(p) for v, p in row.items()} for w, row in KL[n].items()} for n in KL}
G = {n: {w: {v: sign(v) * p for v, p in row.items()} for w, row in P1[n].items()} for n in P1}


def immanants(n):
    """Imm_w as functionals: solve x_v = sum_w P(v,w) Imm_w from the longest w down."""
    out = {}
    for v in reversed(perms(n)):
        out[v] = combine([(1, {v: 1})] + [(-P1[n][w][v], out[w]) for w in out if v in P1[n][w]])
    return out


IMM = {n: immanants(n) for n in KL}
for n in range(2, 6):
    tri = all(row[w] == 1 and all(length(v) < length(w) for v in row if v != w) and min(row.values()) > 0
              for w, row in P1[n].items())
    bad = [w for w, row in P1[n].items() if max(row.values()) > 1]
    report(f"(1) n={n}: P(v,w) is unitriangular with entries >= 0; {len(bad)} of {len(P1[n])} columns have an entry > 1", tri)


# ---------------------------------------------------------------- (2) positivity on TN matrices
def mono_mul(f, g):
    out = {}
    for a, c in f.items():
        for b, d in g.items():
            m = tuple(x + y for x, y in zip(a, b))
            out[m] = out.get(m, 0) + c * d
    return out


def whitney(n):
    """x = L U, L = (E_n ... E_2)(E_n ... E_3)...(E_n), U = transposed factors in reverse order, one weight each."""
    word = [i for start in range(1, n) for i in range(n - 1, start - 1, -1)]
    nw = 2 * len(word)
    one = {(0,) * nw: 1}
    M = [[dict(one) if i == j else {} for j in range(n)] for i in range(n)]

    def times_elementary(M, i, j, k):   # M (I + t_k E_ij): column j gains t_k times column i
        e = tuple(int(t == k) for t in range(nw))
        for r in range(n):
            for m, c in M[r][i].items():
                m2 = tuple(x + y for x, y in zip(m, e))
                M[r][j][m2] = M[r][j].get(m2, 0) + c
    for k, i in enumerate(word):
        times_elementary(M, i, i - 1, k)
    for k, i in enumerate(reversed(word)):
        times_elementary(M, i - 1, i, len(word) + k)
    return M, len(word)


def monomial_values(n, M):
    """b_v as a polynomial for each v, with shared prefixes."""
    vals = {(): {(0,) * len(next(iter(M[0][0]))): 1}}
    for i in range(n):
        vals = {v + (j,): mono_mul(f, M[i][j]) for v, f in vals.items() for j in range(n) if j not in v}
    return vals


for n in range(2, 6):
    M, nw = whitney(n)
    vals = monomial_values(n, M)
    least, count = None, 0
    imm = {}
    for v in reversed(perms(n)):
        f = vals[v]
        for w in imm:
            p = P1[n][w].get(v)
            if p:
                for m, c in imm[w].items():
                    f[m] = f.get(m, 0) - p * c
        imm[v] = f = {m: c for m, c in f.items() if c}
        least = min([c for c in f.values()] + ([least] if least is not None else []))
        count += len(f)
    report(f"(2) n={n}: the {len(imm)} polynomials Imm_w(LU) in {2 * nw} weights have {count} terms, least coefficient {least}", least > 0)


# ---------------------------------------------------------------- (3) hull matrices
def hull(w):
    n = len(w)
    return tuple("".join("1" if any(w[k] >= j for k in range(i + 1)) and any(w[k] <= j for k in range(i, n)) else "0"
                         for j in range(n)) for i in range(n))


def det_had(S):
    """The functional A -> det(A o S)."""
    n = len(S)
    return {v: sign(v) for v in itertools.permutations(range(n)) if all(S[i][v[i]] == "1" for i in range(n))}


def det(M):
    if len(M) == 1:
        return M[0][0]
    return sum((-1) ** j * M[0][j] * det([r[:j] + r[j + 1:] for r in M[1:]]) for j in range(len(M)) if M[0][j])


def is_tn(S):
    M = [[int(c) for c in r] for r in S]
    n = len(M)
    return all(det([[M[i][j] for j in C] for i in R]) >= 0 for k in range(1, n + 1)
               for R in itertools.combinations(range(n), k) for C in itertools.combinations(range(n), k))


SINGULAR = {n: [w for w in P1[n] if max(P1[n][w].values()) > 1] for n in P1}
for n in range(2, 6):
    smooth = [w for w in G[n] if w not in SINGULAR[n]]
    report(f"(3) n={n}: for {len(smooth)} of {len(G[n])} permutations w, G_w = det(A o S_w) and S_w is TN",
           all(G[n][w] == det_had(hull(w)) and is_tn(hull(w)) for w in smooth))
    contains = lambda w, p: any(all((w[c[a]] < w[c[b]]) == (p[a] < p[b]) for a in range(4) for b in range(a))
                                for c in itertools.combinations(range(n), 4))
    report(f"(3) n={n}: these w are the ones that avoid the patterns 3412 and 4231",
           all((w in SINGULAR[n]) == (contains(w, (3, 4, 1, 2)) or contains(w, (4, 2, 3, 1))) for w in G[n]))

# ---------------------------------------------------------------- notation of certificate.json
def sub(n, R, C, f, g):
    """Functional f(A[R|C]) * g(A[R^c|C^c])."""
    Rc, Cc = [i for i in range(n) if i not in R], [j for j in range(n) if j not in C]
    out = {}
    for u, c in f.items():
        for v, d in g.items():
            s = [0] * n
            for a, i in enumerate(R):
                s[i] = C[u[a]]
            for a, i in enumerate(Rc):
                s[i] = Cc[v[a]]
            out[tuple(s)] = out.get(tuple(s), 0) + c * d
    return out


report("(3) block factorization G_w(A) = G_u(A_1) G_u'(A_2) for n <= 5, each w and each k with w({1..k}) = {1..k}",
       all(G[n][w] == sub(n, tuple(range(k)), tuple(range(k)), G[k][w[:k]], G[n - k][tuple(x - k for x in w[k:])])
           for n in range(2, 6) for w in G[n] for k in range(1, n) if max(w[:k]) < k))


def atom(a):
    kind, w = a[0], perm(a[1:])
    return {"G": G, "I": IMM}[kind][len(w)][w]


def term(n, t):
    """Terms: "I53142" (Imm_w of A), "S11000/11100/..." (det(A o S), S must be TN),
    "G21[12|34]G231" (f of A[12|34] times g of the complementary submatrix)."""
    if t[0] == "S":
        S = tuple(t[1:].split("/"))
        assert is_tn(S), t
        return det_had(S)
    if "[" not in t:
        assert t[0] == "I" and len(t) == n + 1, t
        return atom(t)
    left, rest = t.split("[")
    idx, right = rest.split("]")
    R, C = (perm(s) for s in idx.split("|"))
    assert len(left) - 1 == len(R) == len(C) and 0 < len(R) < n, t
    return sub(n, R, C, atom(left), atom(right))


def inverse(w): return tuple(w.index(i) for i in range(len(w)))
def rotate(w): return tuple(len(w) - 1 - x for x in reversed(w))
def orbit(w): return {w, inverse(w), rotate(w), rotate(inverse(w))}


# ---------------------------------------------------------------- (4) n = 4 and the tests of the 2001 paper
V = [("1100", "1111", "1111", "1111"), ("1110", "1111", "1111", "1111"), ("1110", "1110", "1111", "1111"),
     ("1100", "1110", "1111", "1111"), ("1100", "1111", "1111", "0011"), ("1100", "1100", "1111", "1111")]
tr = lambda S: tuple("".join(r[j] for r in S) for j in range(len(S)))
TESTS = V + [tr(S) for S in V]
W = ("110", "111", "111")
covered = all(any(tuple("".join(S[i][j] for j in C) for i in R) == X for S in TESTS)
              for R in itertools.combinations(range(4), 3) for C in itertools.combinations(range(4), 3) for X in (W, tr(W)))
report("(4) each 3x3 condition (16 submatrices, W and W^T) is a submatrix of a test product", covered)
J4 = ("1111",) * 4


def splits(S):
    """S has a zero block that makes A o S block triangular."""
    n = len(S)
    return any(all(S[i][j] == "0" for i in range(k) for j in range(k, n)) or
               all(S[i][j] == "0" for i in range(k, n) for j in range(k)) for k in range(1, n))


kinds = [("test" if hull(w) in TESTS else "J" if hull(w) == J4 else "block" if splits(hull(w)) else "?") for w in G[4] if w not in SINGULAR[4]]
eight = [V[1], V[3], V[4], V[5]] + [tr(V[i]) for i in (1, 3, 4, 5)]
report("(4) the same holds with the eight tests V_2, V_4, V_5, V_6 and their transposes",
       all(any(tuple("".join(S[i][j] for j in C) for i in R) == X for S in eight)
           for R in itertools.combinations(range(4), 3) for C in itertools.combinations(range(4), 3) for X in (W, tr(W)))
       and all(hull(perm(s)) in eight for s in ("2341", "4123", "2413", "3142")))
report(f"(4) the 22 hull matrices of size 4: {kinds.count('test')} tests, {kinds.count('J')} J, {kinds.count('block')} block triangular", "?" not in kinds)

# ---------------------------------------------------------------- (5) all G_w from few determinants
cert = json.loads((HERE / "certificate.json").read_text())
GENERATORS = {4: ("2341", "4123", "2413", "3142"),
              5: ("23451", "23514", "24153", "25134", "31452", "31524", "41253", "51234", "45321", "54312")}
GENERATORS[3] = ("231", "312")
for n in (3, 4, 5):
    key = f"n{n}"
    # the symmetries A -> A^T and A -> J A J carry G_w to G_{w^-1} and G_{w0 w w0}, and the same for Imm_w
    sym = all(F[inverse(w)] == {inverse(v): c for v, c in F[w].items()} and
              F[rotate(w)] == {rotate(v): c for v, c in F[w].items()} for F in (G[n], IMM[n]) for w in F)
    shapes = {"/".join(hull(perm(s))) for s in GENERATORS[n]}
    good = all(G[n][perm(s)] == det_had(hull(perm(s))) and is_tn(hull(perm(s))) for s in GENERATORS[n])
    cov = {perm(s) for s in GENERATORS[n]}
    good &= all(inverse(w) in cov and rotate(w) in cov for w in cov)
    for e in cert[key]:
        w = perm(e["w"])
        good &= all(isinstance(c, int) and c > 0 for c, _ in e["terms"]) and {t[1:] for _, t in e["terms"] if t[0] == "S"} <= shapes
        good &= combine((c, term(n, t)) for c, t in e["terms"]) == combine([(e["multiple"], G[n][w])])
        cov |= orbit(w)
    report(f"(5) n={n}: every G_w follows from {len(GENERATORS[n])} determinants det(A o S), immanants of A and smaller "
           f"submatrices: {len(cert[key])} identities", good and sym and cov == set(G[n]))

g4231 = combine([(1, {v: sign(v) for v in perms(4)}), (1, term(4, "G21[12|12]G21")), (-1, term(4, "G21[12|34]G21"))])
report("(5) G_4231 = det A + [12|12][34|34] - [12|34][34|12]", g4231 == G[4][perm("4231")])

# ---------------------------------------------------------------- (6) no determinant of T_4 can be dropped
def minors_ok(M, conds):
    return all(det([[M[i][j] * int(S[a][b]) for b, j in enumerate(C)] for a, i in enumerate(R)]) >= 0 for R, C, S in conds)


def subsets(n, k): return list(itertools.combinations(range(n), k))


def conditions(n):
    """All conditions of Theorem 1 (c) for an n-by-n matrix: TN, and the determinants of T_k."""
    tn = [(R, C, ("1" * k,) * k) for k in range(1, n + 1) for R in subsets(n, k) for C in subsets(n, k)]
    return tn + [(R, C, hull(perm(s))) for k in range(3, n) for s in GENERATORS[k] for R in subsets(n, k) for C in subsets(n, k)]


full = tuple(range(4))
EXAMPLES = {"2413": [[1, 1, 1, 0], [1, 2, 2, 0], [0, 1, 2, 1], [0, 1, 2, 2]],
            "2341": [[1, 1, 1, 0], [1, 2, 3, 1], [0, 1, 4, 5], [0, 0, 2, 8]]}
EXAMPLES.update({name(inverse(perm(s))): [list(r) for r in zip(*M)] for s, M in list(EXAMPLES.items())})
for s in GENERATORS[4]:
    M = EXAMPLES[s]
    d = {t: det([[M[i][j] * int(hull(perm(t))[i][j]) for j in full] for i in full]) for t in GENERATORS[4]}
    report(f"(6) {M}: TN, passes the 3x3 conditions, determinants {d}",
           minors_ok(M, conditions(4)) and [t for t in d if d[t] < 0] == [s])
BITS = list(itertools.product("01", repeat=4))
TN01 = [S for S in itertools.product(map("".join, BITS), repeat=4)
        if not any(S[a][d] == S[b][c] == "1" and "0" in (S[a][c], S[b][d])
                   for a, b in subsets(4, 2) for c, d in subsets(4, 2)) and is_tn(S)]
for s in GENERATORS[4]:
    hits = [S for S in TN01 if not minors_ok(EXAMPLES[s], [(R, C, [[S[i][j] for j in C] for i in R])
                                                           for k in range(1, 5) for R in subsets(4, k) for C in subsets(4, k)])]
    report(f"(6) example for {s}: of the {len(TN01)} TN zero-one matrices B of order 4, only S_{s} gives a product that is not TN",
           hits == [hull(perm(s))])


# ---------------------------------------------------------------- (7) Table 1 of the paper
class Poly(dict):
    """Polynomial in the entries of A: sorted tuple of (row, column) -> integer."""
    def __add__(self, o): return Poly(combine([(1, self), (1, o)]))
    def __sub__(self, o): return Poly(combine([(1, self), (-1, o)]))

    def __mul__(self, o):
        out = {}
        for a, c in self.items():
            for b, d in o.items():
                k = tuple(sorted(a + b))
                out[k] = out.get(k, 0) + c * d
        return Poly(clean(out))


def on(f, R, C):
    """The functional f on the submatrix A[R|C], with 1-based digit strings R and C."""
    return Poly({tuple(sorted((int(R[i]), int(C[v[i]])) for i in range(len(v)))): c for v, c in f.items()})


def minor(R, C): return on({v: sign(v) for v in perms(len(R))}, R, C)
def entry(i, j): return Poly({((i, j),): 1})


def factor(tok):
    for pat, f in ((r"a_\{(\d)(\d)\}", lambda i, j: entry(int(i), int(j))),
                   (r"\[(\d+)\|(\d+)\]", minor),
                   (r"G_\{(\d+)\}\(A\[(\d+)\|(\d+)\]\)", lambda w, R, C: on(G[len(w)][perm(w)], R, C)),
                   (r"D_\{(\d+)\}", lambda w: on(det_had(hull(perm(w))), "1234", "1234")),
                   (r"\\Imm_\{(\d+)\}\(A\)", lambda w: on(IMM[4][perm(w)], "1234", "1234")),
                   (r"\\det A", lambda: minor("1234", "1234")), (r"2", lambda: Poly({(): 2}))):
        m = re.match(pat, tok)
        if m:
            return f(*m.groups()), tok[m.end():]
    raise ValueError(tok)


def evaluate(s):
    total, s = Poly(), "+" + s.replace("\\,", "").strip()
    while s:
        op, s = s[0], s[1:].strip()
        assert op in "+-"
        value = Poly({(): 1})
        while s and s[0] not in "+-":
            f, s = factor(s)
            value, s = value * f, s.strip()
        total = total + value if op == "+" else total - value
    return total


source = (HERE.parent / "paper" / "paper.tex").read_text()
block = source[:source.index(r"\label{tab:four}")].split(r"\midrule")[-1].split(r"\bottomrule")[0]
rows = [[c.strip().strip("$") for c in r.split("&")] for r in block.strip().split(r"\\") if r.strip()]
good, seen = True, []
for w, orb, rhs in rows:
    orb = {perm(x) for x in re.findall(r"\d{4}", orb)}
    good &= orb == orbit(perm(w)) and all(evaluate(e) == on(G[4][perm(w)], "1234", "1234") for e in rhs.split("="))
    seen += orb
report(f"(7) Table 1 of the paper: {len(rows)} rows are identities, and their classes are a partition of the 24 permutations",
       good and sorted(seen) == sorted(G[4]))
print("PASS" if ok_all else "FAIL")
sys.exit(0 if ok_all else 1)
