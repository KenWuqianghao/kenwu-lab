# Checking guide

Run from the result folder: `bash checks/ci.sh`. It runs the scripts below and compares their output with `data/expected_*.txt` (each number within 1 %).

| Script | What it checks |
|---|---|
| `check_identity.py` (parts A, B, C) | A, exact rationals: the mixture formula of Theorem 1 with the R-part, on 4161 samples of a small model. A, floating point: the risks and the chain rule (tolerance 1e-10). B, exact rationals: the identity L̄/L_N = K/(N ε) on 40 random models and samples. C, floating point: the bounds of Theorem 3 (the paper's positive result) on 1659 cases, with all samples enumerated (tolerance 1e-10); the largest ratio risk/bound is 0.354 (general) and 0.119 (atom). |
| `check_exact_bound.py` | Exact rational lower bound of the risk at n_j for the prior of Theorem 1, with the R-part and the later groups included: at least 0.2725 for j = 3 (k = 4000, n = 3997) and 1.0347 for j = 4 (k = 12000, n = 11996). |
| `check_spikes.py` | Floating point approximation of the largest risk near n_j: 0.42, 1.16, 2.60, 4.31 for j = 1, 2, 3, 4 with k = 300, 900, 4000, 20000. Earlier groups are set to 0, later groups to 1, and the R-part is cut after 60 terms. Illustration only: these k are not the k of the proof. |
| `check_window.py` | Monte Carlo (seed 5): a member of one group of the Theorem 4(a) construction, with a = 1/2, reaches its threshold in 50–64 % of 200 runs for k = 6, 9, 12, 14. Illustration only. |

The scripts do not prove the theorems: the proofs are in the paper.
