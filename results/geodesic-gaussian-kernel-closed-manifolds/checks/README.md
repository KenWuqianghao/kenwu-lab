# Checking guide

Run from the result folder: `bash checks/ci.sh`. It installs `mpmath` (pinned in `requirements.txt`), runs the two scripts below, and compares their output with `data/expected_*.txt` (same text, each number within 1 %). Each script also exits with code 1 if one of its checks fails.

| Script | What it checks |
|---|---|
| `check_series.py` | Step (a) of the proof of Theorem 1: the vector v(t) with entries e^(−λt²)(2λ)^(n/2) tⁿ/√(n!) satisfies ⟨v(s),v(t)⟩ = e^(−λ(s−t)²) and ‖v(t)‖ = 1. 400 terms at 60 digits, error below 1e-40, for λ = 0.1, 1, 5 and s, t in {−2, −0.5, 0, 0.3, 1.7}, with a bound on the rest of the series. |
| `check_gram.py` | Certified negative Gram matrices of exp(−λd²): circle of length 2π (λ = 0.1, 1, 4 with 12, 40, 64 points), a great circle of the unit sphere S² with the distance computed from 3D coordinates (same λ and points), the surface of the regular tetrahedron with edge 1 (30 points on a straight line, λ = 1, 4, 10), and the pillow (flat torus modulo x ↦ −x; 9 points near a cone point, λ = 10², 10⁴, 10⁶). For each case the eigenvector of the smallest eigenvalue (60 digits) is rounded to an exact rational vector x, and x^T K x / x^T x is enclosed with interval arithmetic (80 digits); a negative upper end proves that the matrix is not positive semidefinite. Positive control: 12 points on the Euclidean line, λ = 1 and 8, smallest eigenvalue positive. |

The scripts do not prove the theorems: the proofs are in the paper. A negative Gram matrix for one λ says nothing about other values of λ.
