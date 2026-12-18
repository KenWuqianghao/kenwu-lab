# Critical exponents and the number of distinct eigenvalues of doubly nonnegative matrices

Let A be a symmetric positive semidefinite matrix with entries ≥ 0. Its powers A^t with integer t ≥ 1 have entries ≥ 0, but a power with non-integer t can have a negative entry. The critical exponent of A is the least m such that A^t has entries ≥ 0 for all t ≥ m. C. R. Johnson, B. Lins and O. Walch wrote in 2011 ([arXiv:1008.3568](https://arxiv.org/abs/1008.3568), Section 5, before Theorem 5.3):

> This suggests the following conjecture: for an n-by-n doubly nonnegative matrix with k distinct eigenvalues, the critical exponent may be at most k − 2.

The statement has no number in the paper, and its wording is hedged. It is true for k = 3 (their Theorem 5.3) and for n = k (Guillot, Khare and Rajaratnam, 2013).

**Result.**

- **The bound k−2 is false for all n > k ≥ 4.** For each t between k−2 and k−1 there is a positive definite example of order k+1.
- **For matrices of order k+1 with k distinct eigenvalues the supremum of the critical exponents is exactly k−1.**

**The example for k = 4.** Take A = M² with

```
M = [  2   1  12   2  -2 ]
    [  1   2   2  12  -2 ]
    [ 12   2  92  -8  42 ]
    [  2  12  -8  92  42 ]
    [ -2  -2  42  42 285 ]
```

M is positive semidefinite with the four distinct eigenvalues 0, 101 and 186 ± √13281. All entries of A = M² are at least 12. But A^(5/2) = M⁵ has the entry −1436831 in position (1,2), and 5/2 > k−2 = 2.

We do not know whether the supremum over all orders n is larger than k−1. This question is open.

Computer-assisted; not yet reviewed by experts. The proof is by hand; a program checks the examples with exact arithmetic.

[Read the paper](paper/paper.pdf) · [LaTeX source](paper/paper.tex)

## Abstract

A doubly nonnegative matrix is a symmetric positive semidefinite matrix with nonnegative entries. Johnson, Lins and Walch (2011) showed that for such a matrix A with at most three distinct eigenvalues, A^t is doubly nonnegative for all t ≥ 1. They suggested that for k distinct eigenvalues the critical exponent may be at most k−2. We show that this bound is false for every k ≥ 4: for every t with k−2 < t < k−1 there is a positive definite matrix A of order k+1 with nonnegative entries and exactly k distinct eigenvalues such that A^t has a negative entry. With a theorem of Guillot, Khare and Rajaratnam it follows that the supremum of the critical exponents of the matrices of order k+1 with k distinct eigenvalues is exactly k−1 for k ≥ 4. For k = 4 we give a 5×5 example that can be checked with integer arithmetic. This work has not yet been reviewed by experts. The computations, the proofs and the text were produced by AI models (from Anthropic), working under the author's direction.

## Check it

From this folder, with Python 3.9 or later and no packages:

```sh
python3 -I checks/check.py     # about 1 second, exact arithmetic
bash checks/ci.sh
```

The last line of `check.py` must be `PASS`. [checks/README.md](checks/README.md) explains each step.

## Credits

The critical exponent, the suggested bound and the case k = 3: C. R. Johnson, B. Lins and O. Walch ([doi:10.1016/j.laa.2010.08.046](https://doi.org/10.1016/j.laa.2010.08.046)). The critical exponent n−2 for order n: D. Guillot, A. Khare and B. Rajaratnam ([doi:10.1016/j.laa.2013.06.031](https://doi.org/10.1016/j.laa.2013.06.031)). Apache-2.0 (see the repository's LICENSE); [THIRD_PARTY.md](THIRD_PARTY.md) lists the third-party material.

## Cite

```bibtex
@misc{WuDoublyNonnegativeCriticalExponent2026,
  author       = {Wu, Qianghao},
  title        = {{Critical exponents and the number of distinct eigenvalues of doubly nonnegative matrices}},
  year         = {2026},
  howpublished = {\url{https://github.com/KenWuqianghao/kenwu-lab/tree/main/results/doubly-nonnegative-critical-exponent}}
}
```

Archived on Zenodo: [doi:10.5281/zenodo.25370169](https://doi.org/10.5281/zenodo.25370169)
