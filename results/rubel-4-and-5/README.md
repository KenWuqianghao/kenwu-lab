# Explicit solutions of Rubel(4) and Rubel(5)

Problem 4.27 of Hayman's list (L. A. Rubel) asks: if a real polynomial p of degree n has n distinct rational roots, is there always a non-zero t such that p − t also has n distinct rational roots? E. Crane and G. S. Kopp (LMS Newsletter 492, 2021) answered **no** for even n ≥ 8 and gave explicit examples of degrees 6 and 7. They asked for explicit examples of degrees 4 and 5: "A challenge: Can you solve Rubel(4) or Rubel(5)?"

**Result.** For real t, the polynomial

- x(x − 1)(x − 2)(x − 4) − t (degree 4), and
- x(x² − 4)(x² − 25) − t (degree 5)

splits into linear factors over the rationals only when t = 0. So these two polynomials solve Rubel(4) and Rubel(5). For degree 4, a counterexample would give six points of almost equal height on an elliptic curve of rank 2; a height argument, a 2-descent by hand and a finite search exclude them. For degree 5, the discriminant of p − t gives a point on an elliptic curve of rank 0; this is the degree-5 analogue of the argument of Crane and Kopp for degree 7.

Computer-assisted; not yet reviewed by experts. (The proofs are by hand, with finite computations for C1 to C3 and for the local conditions of the descent. Two AI verifiers checked both proofs. After their reports, the wording of the degree-5 descent step was changed, and that text was not read again by a verifier.)

[Read the paper](paper/paper.pdf) · [LaTeX source](paper/paper.tex)

## Check it

From this folder, with Python 3.13 (`pip install -r checks/requirements.txt`):

```sh
bash checks/ci.sh        # three scripts, and a comparison with data/expected_*.txt
```

The last line must be `ci.sh: all checks passed`. The three scripts took less than 5 s on an Apple M1 Pro (Python 3.13.18, SymPy 1.14.0). [checks/README.md](checks/README.md) says what each script checks.

## Credits

The question is from L. A. Rubel, Problem 4.27 in W. K. Hayman and E. F. Lingham, *Research Problems in Function Theory* ([arXiv:1809.07200](https://arxiv.org/abs/1809.07200)). The problem Rubel(n) and the challenge are from E. Crane and G. S. Kopp, [*Rubel's problem: from Hayman's list to the Chabauty method*](https://www.lms.ac.uk/sites/lms.ac.uk/files/files/NLMS_492_for_web.pdf), LMS Newsletter 492 (2021); the proof for degree 5 follows their argument for degree 7. Apache-2.0 (see the repository's LICENSE).

## Cite

```bibtex
@misc{WuRubel45_2026,
  author       = {Wu, Qianghao},
  title        = {{Explicit solutions of Rubel(4) and Rubel(5)}},
  year         = {2026},
  howpublished = {\url{https://github.com/KenWuqianghao/kenwu-lab/tree/main/results/rubel-4-and-5}}
}
```

Archived on Zenodo: [doi:10.5281/zenodo.24802122](https://doi.org/10.5281/zenodo.24802122)
