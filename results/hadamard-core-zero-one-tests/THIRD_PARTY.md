# Third-party material

No third-party source code, data or figures are copied into this folder.

- The paper quotes Conjecture 6.1 and one question of A. S. Crans, S. M. Fallat and C. R. Johnson, *The Hadamard core of the totally nonnegative matrices*, Linear Algebra Appl. 328 (2001) 203-222, [doi:10.1016/S0024-3795(00)00337-2](https://doi.org/10.1016/S0024-3795(00)00337-2), with citation.
- The proof uses Proposition 2.2 of B. Rhoades and M. Skandera, *Kazhdan-Lusztig immanants and products of matrix minors*, J. Algebra 304 (2006) 793-811. `checks/check.py` checks the cases n ≤ 5 again by another method.
- The checks use only the Python standard library.
- `lean/Solution.lean` imports Mathlib v4.36.0 (Apache-2.0, https://github.com/leanprover-community/mathlib4). Mathlib is not copied here.
- The paper uses LaTeX with the packages listed in `paper/paper.tex`. They are not redistributed here.
