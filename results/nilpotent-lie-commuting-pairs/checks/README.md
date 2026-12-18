# Checking guide

Run the commands from the result folder.

| Command | What it checks | Time (one Steam Deck core) |
|---|---|---|
| `python3 -I checks/check.py` | the points below | about 20 s |
| `bash checks/ci.sh` | the same, and that the numbers occur in `paper/paper.tex` | about 20 s |

`check.py` (standard library, exact arithmetic):

1. The algebra of dimension 7 over F_2, with the brackets of the paper: Jacobi identity, class 4, and 2368 commuting pairs by a direct count.
2. The algebras of Theorem 1 for q = p = 2, 3, 5, 7: Jacobi identity on all triples of basis elements and class p + 2. For p = 2, 3: the quotient by a direct count and by the dual sum of Lemma 3.
3. Theorem 2: the dual sum is an integer for the free nilpotent algebras of class p + 1 (p = 2 with 3 generators, p = 3 with 2 generators) and for random central quotients.
4. The proof of Theorem 2, for random elements of three algebras with p = 2, 3: E_x respects the bracket; E_x E_y − E_K(x,y) maps L into L_(p+1) and kills L_2; for random functionals f, the equivalence (2), the orbit size |V||L:W|, that it is a multiple of |L : R_f|, and that the orbit is closed under random E_x.
5. All nilpotent Lie algebras over F_2 of dimension at most 6 (as iterated central extensions, with repeats): the quotient is always an integer. So 7 is the smallest dimension over F_2.

Not checked by a program: the proofs, and the cases p ≥ 5 of the counts.
