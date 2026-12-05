# Checking guide

Run from the result folder: `bash checks/ci.sh`. It installs the pinned packages of `checks/requirements.txt`, runs the two scripts below, and compares their output with `data/expected_*.txt` (same text; integers equal; numbers in e-notation within a factor of 10). Each script also stops with an error if one of its own assertions fails.

| Script | Paper | What it checks |
|---|---|---|
| `check_steps.py` (SymPy, python-flint; exact) | Lemmas 4, 6, 7, 8, 10, 13 | A: the top Laurent coefficients of (R) give (T), for a polynomial F of bidegree (m, m) with symbolic coefficients, m = 1..6. B: the derivative of (R) at the fixed point ζ = it is 2r(F_Z + F_W/t²), m = 1..4. C: the forms of degree D invariant under (s, t) → (t, 2t − s) are the multiples of (s − t)^D, D = 1..30 (exact rank over Q). D: the polynomial solutions of the mode equations have dimension (m+1)², m = 1, 2, 3. E: the map on Larmor centres is the mirror image in the normal line (circle and line). F: (ZW)^k and ((Z − W)/2i)^k satisfy (R) on circles about 0 and on the real axis, k = 1..3. |
| `numeric_tables.py` (NumPy; floating point) | Section 8 | A control that the proof does not use. For a short arc of a test curve, the dimension of the space of F of bidegree ≤ (m, m) that satisfy (R) at 480 sample pairs: m + 1 for the circle and the line, 1 for the ellipse and the parabola (m = 1..4, r = 0.3, 0.9, 3). The script asserts these dimensions and a gap of more than 10⁶ between the nonzero and the zero singular values. |

The scripts check the algebraic identities of the proof. The analytic and topological steps are proved by hand in the paper.
