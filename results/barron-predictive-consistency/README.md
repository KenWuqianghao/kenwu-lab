# The individual Kullback–Leibler risk of the Bayes predictive density need not converge to zero: an answer to a 1987 question of Barron

A Bayesian predicts the next observation with the posterior mean density. Suppose that the prior gives positive mass to every Kullback–Leibler neighbourhood of the true density p₀. It is known since 1987 (Barron) that the prediction risk, *averaged over time*, goes to zero. Barron asked whether the risk at each single time goes to zero. The answer is **no**.

**Result.** There is a countable prior with the Kullback–Leibler property, and sample sizes n₁ < n₂ < …, such that along them, almost surely, the total variation distance between p₀ and the predictive density goes to 1, and the Kullback–Leibler divergence goes to infinity. The same holds when each density is bounded above and bounded away from 0. The construction uses linear subspaces over the field with two elements, on blocks of binary digits.

With a uniform lower bound p_θ ≥ ε p₀ (and the Kullback–Leibler property) the risk does go to zero, with the bound R_n ≤ √(2D_{n+1}/(ε(n+1))). A second construction shows that the almost-sure version still fails there, and that the exponent 1/2 cannot be improved.

A related question of Grünwald and Kotłowski (2011), for a true distribution that is an atom of the model, was answered by K. Kitamura on 7 November 2026 with the same mechanism, before this work; we make no claim on it and we cite it. The positive result and its limits answer no published question that we found.

Computer-assisted; not yet reviewed by experts. (The proofs are by hand; the scripts check parts of them. Two AI verifiers read the proof text before the final wording repairs; the final text was not read again by a verifier.)

[Read the paper](paper/paper.pdf) · [LaTeX source](paper/paper.tex)

## Check it

From this folder, with Python 3.13 (`pip install -r checks/requirements.txt`):

```sh
bash checks/ci.sh        # all four scripts, and a comparison with data/expected_*.txt
```

The last line must be `ci.sh: all checks passed`. The run took 38 s on an Apple M1 Pro (Python 3.13.18, NumPy 2.5.5). [checks/README.md](checks/README.md) says what each script checks.

## Credits

The question is from A. R. Barron (1987, Problem 3.20 in Cover and Gopinath, eds.; repeated in *Bayesian Statistics* 6, 1998). The mechanism is the same as in K. Kitamura's [Lean proof](https://github.com/KitaKen1/bayes-no-polynomial-rate-lean) for the related question of P. D. Grünwald and W. Kotłowski (COLT 2011), and the first steps of the proof of Theorem 4(b) adapt it. Other sources are listed in the paper. Apache-2.0 (see the repository's LICENSE).

## Cite

```bibtex
@misc{WuBarronPredictive_2026,
  author       = {Wu, Qianghao},
  title        = {{The individual Kullback--Leibler risk of the Bayes predictive density need not converge to zero: an answer to a 1987 question of Barron}},
  year         = {2026},
  howpublished = {\url{https://github.com/KenWuqianghao/kenwu-lab/tree/main/results/barron-predictive-consistency}}
}
```

Archived on Zenodo: [doi:10.5281/zenodo.24753323](https://doi.org/10.5281/zenodo.24753323)
