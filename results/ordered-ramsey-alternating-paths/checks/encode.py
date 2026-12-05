"""CNF encoding of: a 2-colouring of K_n (vertices 0..n-1) with
  no colour-1 (red) increasing C_a^mon and no colour-2 (blue) increasing P_b^alt.
Variable e(i,j), i<j, is TRUE iff edge ij is red (colour 1).

Red C_a^mon: vertices v1<...<va, edges v_t v_{t+1} red and v1 va red.
  M[k](s,v) (k>=2, s<v): implied by a red increasing path s=v1<...<vk=v.
Blue P_b^alt: x0<...<x_{b-1}, path x0,x_{b-1},x1,x_{b-2},...; as a sequence p0<p1 and each
  p_{t+1} strictly between p_{t-1} and p_t ("nested path").
  L[k](u,v) (u!=v): implied by a blue nested path with k vertices whose last two are u, v.
"""
import itertools, sys

class Enc:
    def __init__(self, n, a, b):
        self.n, self.a, self.b = n, a, b
        self.nv = 0
        self.E = {}
        for i in range(n):
            for j in range(i + 1, n):
                self.E[(i, j)] = self.new()
        self.clauses = []
        self.build()

    def new(self):
        self.nv += 1
        return self.nv

    def e(self, i, j):
        return self.E[(i, j)] if i < j else self.E[(j, i)]

    def build(self):
        n, a, b, C = self.n, self.a, self.b, self.clauses
        e = self.e
        # red monotone cycle
        if a == 2:
            raise ValueError("a>=3")
        M = {}
        for s in range(n):
            for v in range(s + 1, n):
                M[(2, s, v)] = e(s, v)  # M_2 is the edge itself
        for k in range(3, a + 1):
            for s in range(n):
                for v in range(s + k - 1, n):
                    x = self.new(); M[(k, s, v)] = x
                    for u in range(s + k - 2, v):
                        # M_{k-1}(s,u) & red(u,v) -> M_k(s,v)
                        C.append([-M[(k - 1, s, u)], -e(u, v), x])
        for s in range(n):
            for v in range(s + a - 1, n):
                C.append([-M[(a, s, v)], -e(s, v)])
        # blue nested path
        L = {}
        for u in range(n):
            for v in range(u + 1, n):
                L[(2, u, v)] = -e(u, v)  # blue edge u<v
        for k in range(3, b + 1):
            for (kk, u, v), lit in list(L.items()):
                if kk != k - 1:
                    continue
                lo, hi = min(u, v), max(u, v)
                for w in range(lo + 1, hi):
                    key = (k, v, w)
                    if key not in L:
                        L[key] = self.new()
                    C.append([-lit, e(v, w), L[key]])
        if b == 2:
            for u in range(n):
                for v in range(u + 1, n):
                    C.append([e(u, v)])
        else:
            for (kk, u, v), lit in L.items():
                if kk == b:
                    C.append([-lit])

    def dimacs(self, extra=()):
        out = [f"p cnf {self.nv} {len(self.clauses) + len(extra)}"]
        for c in itertools.chain(self.clauses, extra):
            out.append(" ".join(map(str, c)) + " 0")
        return "\n".join(out) + "\n"

    def decode(self, model):
        pos = set(l for l in model if l > 0)
        n = self.n
        col = [[None] * n for _ in range(n)]
        for (i, j), x in self.E.items():
            c = 'R' if x in pos else 'B'
            col[i][j] = col[j][i] = c
        return col

if __name__ == "__main__":
    n, a, b = map(int, sys.argv[1:4])
    en = Enc(n, a, b)
    sys.stdout.write(en.dimacs())
