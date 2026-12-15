# Checking guide

Run the commands from the result folder. Python 3.8 or later, no packages.

| Command | What it checks | Time (one Steam Deck core) |
|---|---|---|
| `python3 -I checks/check.py` | the points below | about 5 s |
| `bash checks/ci.sh` | the first command, and that the numbers occur in `paper/paper.tex` | about 5 s |

`check.py` uses exact integer arithmetic. It computes Q_2(n) for n < 20000 from the product formula and checks:

1. Theorem 1 for every prime 5 <= p <= 103: the identity (2) on 120 coefficients, r_d = 2^(p-1), 2^(12j+p'-1) divides r_j, the formula for r_0, and the Fricke side (equation (6)).
2. Tang's 25 triples (p, c_p, m): p c_p = -1 mod 2^m, and min v_2(r_j) = m.
3. Corollary 1 (Tang's congruence (1.18) modulo 2^(p'-1) with c_p = -1/p) for every prime 5 <= p < 200 with p != 1 mod 12, on all coefficients below 20000.
4. Corollary 2 (Conjectures 6.2 and 6.3 of Baruah, Das, Saikia and Sarma) for ten primes and k <= 1.
5. The matrix identity (4) and the bijection j -> j' for all primes 5 <= p < 400; the four properties of the function E of Remark 3 on the 3072 classes of Gamma_0(2) modulo 24.

The last line must be `PASS`. A failed check stops the program with a line that starts with `FAIL` or with an `AssertionError`.

Not checked by a program: the proofs (they are by hand), and Facts 1-3, which the paper cites from Koblitz, Apostol, Ono and Serre. Part 5 is used in the second proof of Lemma 2 (Remark 3) only.
