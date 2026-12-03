# Checking guide

Run from the result folder: `bash checks/ci.sh`. It runs the scripts below and compares their output with `data/expected_*.txt` (same text, each number within 1 %). Each script also stops with an error if one of its own assertions fails.

| Script | Theorem | What it checks |
|---|---|---|
| `all.py` (standard library) | 1, Rubel(4) | The constants c1, c2, W and the bound 9e < 45.86. C1: all points of E with H(X) ≤ 78 (181 exact square tests), and their names as mG1 + nG2. C2: the canonical heights of G1, G2 and G1 + G2 from X(2⁹P), the regulator and the index bound. C3: the 1550 points with \|m\| ≤ 23, \|n\| ≤ 16; 12 pass the test, and they give the root set {−7, −3, 1, 9}. |
| `cert.py` (SymPy) | 2, Rubel(5) | The discriminant D(t) and the curve E′. For each squarefree d that divides b (and b″), a place where the quartic has no local point. The surviving classes are {1, 5} and {1, 5569}, so the rank is 0. The point counts #E′(F_p) for good p < 60 have gcd 2. |
| `descent_check.py` (standard library) | 2, Rubel(5) | An independent program for the same descent. Method 1: local images from explicit local points and Hilbert symbols at each bad place. Method 2: an exhaustive search of the quartics modulo p^k. Both give the survivors {1, 5} and {1, 5569}. |

The scripts check the finite computations. The rest of each proof is by hand, in the paper.

`cert.py` alone does not check itself: a verifier planted errors in it that left its printed result unchanged. `descent_check.py` and the hand argument are the controls.
