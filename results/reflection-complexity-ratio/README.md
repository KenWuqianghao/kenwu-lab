# Every number in [1/2,1] is a limit of the ratio of reflection complexity to factor complexity

A factor of an infinite sequence is a block of consecutive terms. C(n) counts the distinct factors of length n.
r(n) counts them again when a word and its reversal count as one. So r(n)/C(n) is between 1/2 and 1.
Blažek, Dvořáková and Pelantová ([arXiv:2610.14637](https://arxiv.org/abs/2610.14637), Conjecture 35) conjectured, after
Allouche, Campbell, Li, Shallit and Stipulanti ([arXiv:2406.09302](https://arxiv.org/abs/2406.09302), Conjecture 29):

> If u is an aperiodic sequence such that L := lim r(n)/C(n) exists, then L = 1/2 or L = 1.

Z. He refuted this on 10 December 2026 ([doi:10.5281/zenodo.25040258](https://doi.org/10.5281/zenodo.25040258)): every
rational L in (1/2, 1) occurs, over an alphabet that depends on L, and 4/5 occurs over a binary alphabet. Independently,
a note of the author with a counterexample was public in [PR #40](https://github.com/KenWuqianghao/kenwu-lab/pull/40) on the
same day (pull request opened 03:35 UTC; the record of Z. He was created 08:52 UTC). The work of Z. He left
open which other values occur over a binary alphabet and if irrational limits occur.

**Results.**

1. For every real L in [1/2, 1] there is a **recurrent** aperiodic **binary** sequence with r(n)/C(n) → L.
2. Let t = 1101001000100001⋯ have a 1 exactly at the triangular numbers (OEIS A010054). For n ≥ 2,
   C(n) = ⌊(n+1)²/4⌋ + 2 and r(n) = ⌊(n²+2n+15)/6⌋. So r(n)/C(n) → 2/3.
3. For every rational L in [1/2, 1] there is a recurrent aperiodic binary sequence that is 5-automatic, with
   C(n) = O(n) and r(n)/C(n) → L.

For uniformly recurrent sequences the conjecture is true; this follows from known theorems (paper, Proposition 4).

Results 1 and 2 and the negation of Conjecture 35 are proved in Lean 4 (Mathlib, standard axioms only). Result 3 has a proof in the paper only.
Not yet reviewed by experts.

[Read the paper](paper/paper.pdf) · [LaTeX source](paper/paper.tex)

## Abstract

For an infinite sequence x over a finite alphabet, let C(n) be the number of distinct factors of length n, and let r(n) be the number of these factors when a word and its reversal count as one. Always 1/2 ≤ r(n)/C(n) ≤ 1. Blažek, Dvořáková and Pelantová (2026, Conjecture 35), after Allouche, Campbell, Li, Shallit and Stipulanti (2024, Conjecture 29), conjectured that for an aperiodic sequence the limit of r(n)/C(n), if it exists, is 1/2 or 1. This was refuted on 10 December 2026, independently, by Z. He (Zenodo) and in a note of the author. In the work of Z. He, every rational number in (1/2,1) is a limit, over an alphabet that depends on the number, and 4/5 is a limit over a binary alphabet. That work left open which other values occur over a binary alphabet and if irrational limits occur. We prove that every real number L∈[1/2,1] is the limit of r(n)/C(n) for a recurrent aperiodic binary sequence. So every value between 1/2 and 1 occurs, also for recurrent sequences. For uniformly recurrent sequences, the conjecture follows from known theorems. We also give an explicit example with exact formulas: for the characteristic sequence of the triangular numbers, C(n)=⌊(n+1)²/4⌋+2 and r(n)=⌊(n²+2n+15)/6⌋ for n≥2, and the limit is 2/3. This sequence is a coding of a fixed point of a morphism. Finally, every rational number in [1/2,1] is the limit for a recurrent aperiodic binary sequence that is 5-automatic and has C(n)=O(n). The limits in the first two theorems and the formulas of the second one are proved in Lean 4 with Mathlib. This work has not yet been reviewed by experts. The computations, the proofs and the text were produced by AI models (from Anthropic), working under the author's direction.

## Check it

From this folder, with Python 3.9 or later:

```sh
bash checks/ci.sh          # about 30 seconds
```

The last line must be `ci.sh: all checks passed`. It counts all factors and all classes by brute force for the
sequences of the three results, with two independent scripts, and compares the output with `checks/expected/`.
[checks/README.md](checks/README.md) lists each script.

The Lean proof, with [elan](https://github.com/leanprover/elan) and a Lean project on Mathlib tag v4.36.0
(Lean v4.36.0). Run it from the root of the Lean project, with the path to the file:

```sh
lake env lean lean/Solution.lean
```

It took 63 s (96 s CPU) on one Steam Deck with a built Mathlib. It prints `depends on axioms: [propext, Classical.choice, Quot.sound]` for
the theorems `every_limit`, `tri_not_eventuallyPeriodic`, `complexity_tri`, `reflComplexity_tri`, `tri_ratio_tendsto` and
`not_conjecture35`. `lake comparator` with `lean/Challenge.lean` and `lean/comparator.json` checks that the proof
proves exactly the stated theorems.

## Credits

Definition of r(n) and Conjecture 29: J.-P. Allouche, J. M. Campbell, S. Li, J. Shallit, M. Stipulanti,
[arXiv:2406.09302](https://arxiv.org/abs/2406.09302). Conjecture 35: A. Blažek, L. Dvořáková, E. Pelantová,
[arXiv:2610.14637](https://arxiv.org/abs/2610.14637). Refutation of Conjecture 35 and all rational limits: Z. He,
[doi:10.5281/zenodo.25040258](https://doi.org/10.5281/zenodo.25040258). Periodic counterexample (233)^ω to Conjecture 29: L. Dvořáková, E. Pelantová,
[doi:10.1007/s00224-026-10278-7](https://doi.org/10.1007/s00224-026-10278-7), Section 6. Disproof of Conjecture 29 with (011)^ω, in Lean: lean4human,
[ReflectionComplexityRatioLimit](https://github.com/lean4human/L4H-20261207-231816-C93B-ReflectionComplexityRatioLimit), pull request 2.
Bound for the number of palindromes: J. Shallit, [arXiv:2606.08127](https://arxiv.org/abs/2606.08127).
Apache-2.0 (see the repository's LICENSE).

## Cite

```bibtex
@misc{WuReflectionRatio2026,
  author       = {Wu, Qianghao},
  title        = {{Every number in [1/2,1] is a limit of the ratio of reflection complexity to factor complexity}},
  year         = {2026},
  howpublished = {\url{https://github.com/KenWuqianghao/kenwu-lab/tree/main/results/reflection-complexity-ratio}}
}
```

Archived on Zenodo: [doi:10.5281/zenodo.25370276](https://doi.org/10.5281/zenodo.25370276)
