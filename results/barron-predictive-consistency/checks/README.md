# Checking guide

Run from the result folder: `bash checks/ci.sh`. It runs the scripts below and compares their output with `data/expected_*.txt` (each number within 1 %).

| Script | What it checks |
|---|---|
| `check_identity.py` (parts A, B, C) | Exact rational arithmetic, all samples enumerated. A: the mixture formula of Theorem 1 with the R-part, on 4161 samples; chain rule. B: the identity L̄/L_N = K/(N ε) on 40 random models. C: the bounds of Theorem 3 (the paper's positive result) on 1659 cases; the largest ratio risk/bound is 0.354 (general) and 0.119 (atom). |
| `check_exact_bound.py` | Exact rational lower bound of the risk at n_j for the prior of Theorem 1, with the R-part and the later groups included: at least 0.2725 for j = 3 (k = 4000, n = 3997) and 1.0347 for j = 4 (k = 12000, n = 11996). |
| `check_spikes.py` | Floating point, R-part included: the largest risk near n_j is 0.42, 1.16, 2.60, 4.31 for j = 1, 2, 3, 4 with k = 300, 900, 4000, 20000. Illustration only: these k are not the k of the proof. |
| `check_window.py` | Monte Carlo (seed 5): a member of one group of the Theorem 4(a) construction, with a = 1/2, reaches its threshold in 50–64 % of 200 runs for k = 6, 9, 12, 14. Illustration only. |

`check_identity.py`, `check_exact_bound.py`, `check_spikes.py` are checks of the paper's formulas and bounds. They do not prove the theorems: the proofs are in the paper.
