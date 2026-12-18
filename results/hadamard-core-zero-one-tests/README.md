# Zero-one test matrices for the Hadamard core of totally nonnegative matrices of order at most five

A matrix is *totally nonnegative* (TN) if all its minors are at least 0. The entrywise product A∘B of two TN matrices can fail to be TN. The *Hadamard core* is the set of TN matrices A for which A∘B is TN for every TN matrix B. Crans, Fallat and Johnson ([Linear Algebra Appl. 328 (2001) 203-222](https://doi.org/10.1016/S0024-3795(00)00337-2)) described the core for order 3 and wrote for order 4:

> Conjecture 6.1. Let A be a 4-by-4 totally nonnegative matrix. Then A is in the Hadamard core if and only if A ∘ V_i, A ∘ V_i^T, are totally nonnegative matrices, for i = 1, 2, ..., 6.

V1 = [1100; 1111; 1111; 1111], V2 = [1110; 1111; 1111; 1111], V3 = [1110; 1110; 1111; 1111], V4 = [1100; 1110; 1111; 1111], V5 = [1100; 1111; 1111; 0011], V6 = [1100; 1100; 1111; 1111].

**Result.** The conjecture is true. The same method gives a finite set of zero-one tests for each size m-by-n with min(m, n) ≤ 5. A TN matrix A is in the core if and only if det(A'∘S) ≥ 0 for

- each 3-by-3 submatrix A' and S = [110; 111; 111] or its transpose,
- each 4-by-4 submatrix A' and S = V4, V5 or their transposes,
- each 5-by-5 submatrix A' and ten explicit zero-one matrices S.

None of the four tests of size 4 can be dropped, and no other zero-one matrices can replace them. Example: A = [1110; 1220; 0121; 0122] is TN and passes all other tests, but det(A∘V5) = −2.

**Why it is true.** One identity does the work: det(A∘B) = Σ_w G_w(A)·Imm_w(B), a sum over all permutations w. Imm_w is the Kazhdan-Lusztig immanant, which is ≥ 0 on TN matrices (Rhoades and Skandera, 2006). G_w(A) is, for most w, the determinant of A∘S_w for a zero-one "staircase" matrix S_w. For order 4 the other factors are short sums of products of minors, in a table with 13 rows. The identity also gives det(A∘B) ≥ det B·Πa_ii + det A·Πb_(i,n+1−i) for A in the core, a sharper form of Oppenheim's inequality, for orders 2 to 5.

Computer-assisted; not yet reviewed by experts. A Lean 4 proof (Mathlib, standard axioms only) checks Conjecture 6.1, the sharper form with four determinants for order 4, and the order-3 theorem of the 2001 paper. The order-5 table (22 rows) is checked by a short program, not by Lean. If zero-one tests are sufficient for every order is an open question.

[Read the paper](paper/paper.pdf) · [LaTeX source](paper/paper.tex)

## Abstract

A real matrix is totally nonnegative (TN) if all its minors are nonnegative. The Hadamard core is the set of TN matrices A such that the entrywise product A∘B is TN for every TN matrix B. Crans, Fallat and Johnson (2001) conjectured that twelve zero-one matrices decide membership in the core for order 4 (their Conjecture 6.1), and they asked if a finite set of test matrices exists in general. We prove the conjecture, and we show that for each size m-by-n with min(m,n) ≤ 5 a finite set of TN zero-one test matrices decides the core. The proof uses one identity. The determinant det(A∘B) is a sum of n! products G_w(A) Imm_w(B), where Imm_w is the Kazhdan-Lusztig immanant of the permutation w. Rhoades and Skandera proved that Imm_w(B) ≥ 0 for TN B. For most w, the factor G_w(A) is the determinant of A∘S_w for an explicit zero-one matrix S_w, and the test matrices appear in this way. For order 4, all the remaining work is a table of 13 short identities, one for each symmetry class of the 24 factors. For order 5 there are 120 factors, and a table with 22 rows covers them up to symmetry and block decomposition. The test sets that we get are small: two determinants for each 3-by-3 submatrix, four for each 4-by-4 submatrix and ten for each 5-by-5 submatrix. None of the four can be dropped. A second consequence is a sharper form of Oppenheim's inequality for matrices in the core of order at most 5. A standard-library program checks all tables with exact integers. A Lean 4 proof with only the standard axioms checks Conjecture 6.1 and the sharper form with four determinants for order 4; it does not cover order 5. This work has not yet been reviewed by experts. The computations, the proofs and the text were produced by AI models (from Anthropic), working under the author's direction.

## Check it

From this folder, with Python 3.9 or later and no packages:

```sh
python3 -I checks/check.py     # a few seconds: every computed step of the proof, exact integers
bash checks/ci.sh              # about 20 seconds: the same, the table of the paper, and random exact tests of the theorem
```

The last line of `check.py` must be `PASS`. [checks/README.md](checks/README.md) explains each step.

The Lean proof needs [elan](https://github.com/leanprover/elan) and a Lean project on Mathlib tag v4.36.0 (Lean v4.36.0). Run it from the root of the Lean project, with the path to the file:

```sh
lake env lean lean/Solution.lean
```

It takes about 3 minutes after Mathlib is built (one Steam Deck, AMD Zen 2). It prints `depends on axioms: [propext, Classical.choice, Quot.sound]` for `cfj_conjecture_6_1`, `hadamardCore_four_iff` and `cfj_theorem_3_4`. `lake comparator` with `lean/Challenge.lean` and `lean/comparator.json` checks that the proof proves exactly the stated theorems. Read [lean/Challenge.lean](lean/Challenge.lean) for the statements.

## Credits

Conjecture, the Hadamard core and the order-3 theorem: A. S. Crans, S. M. Fallat and C. R. Johnson ([doi:10.1016/S0024-3795(00)00337-2](https://doi.org/10.1016/S0024-3795(00)00337-2)). Immanants and their positivity: B. Rhoades and M. Skandera ([doi:10.1016/j.jalgebra.2005.07.017](https://doi.org/10.1016/j.jalgebra.2005.07.017)), with results of M. Haiman and J. R. Stembridge. Lean library: [Mathlib](https://github.com/leanprover-community/mathlib4). Apache-2.0 (see the repository's LICENSE); [THIRD_PARTY.md](THIRD_PARTY.md) lists the third-party material.

## Cite

```bibtex
@misc{WuHadamardCoreZeroOneTests2026,
  author       = {Wu, Qianghao},
  title        = {{Zero-one test matrices for the Hadamard core of totally nonnegative matrices of order at most five}},
  year         = {2026},
  howpublished = {\url{https://github.com/KenWuqianghao/kenwu-lab/tree/main/results/hadamard-core-zero-one-tests}}
}
```

Archived on Zenodo: [doi:10.5281/zenodo.25370232](https://doi.org/10.5281/zenodo.25370232)
