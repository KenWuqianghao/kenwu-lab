# Posets in which all incomparable elements have average heights almost one apart

The *average height* h(x) of an element x of a finite poset P is its mean position in a uniform random linear extension. Let η(P) be the minimum of |h(x) − h(y)| over all incomparable pairs. Kahn and Saks (1984) proved that η(P) < 1 if P is not a chain, and used this to prove that each finite poset that is not a chain has a pair x, y with 3/11 ≤ Pr(x<y) ≤ 8/11. The survey of Chan and Pak ([arXiv:2311.02743v2](https://arxiv.org/abs/2311.02743v2)) attributes this statement to Saks (1985):

> Conjecture 13.5. For every poset P that is not a chain, we have η(P) ≤ ϑ.

Here ϑ = ¼·∏(1 − 2^−k)^−1 = 0.8656….

**Result.** The conjecture is false, and no constant below 1 is correct.

- **11 elements.** Take 1, …, 11 with 1<3, 1<4, 1<6, 2<5, 2<6, 3<5, 4<7, 5<7, 5<8, 6<10, 6<11, 7<9, 7<10, 8<11, 9<11. This poset has 750 linear extensions and η = 653/750 = 0.8707. By an exhaustive computation, no poset with at most 10 elements is a counterexample.
- **Two chains.** A_1<…<A_M and B_1<…<B_M with B_1<A_2<B_8 and A_(M−7)<B_(M−1)<A_M give η → 335/374 = 0.8957.
- **Main theorem.** sup η(P) = 1, and the supremum is not attained. So the absolute constant γ that Brightwell, Felsner and Trotter (1995, p. 334) asked about does not exist.

**What a computer checks.** The 11-element poset, the limits of the two-chain family and of a three-chain family (0.9787), and single steps of the main proof. The main theorem has a written proof, and no program checks it. Its posets are too large for a computer. The largest gap that we computed for a finite poset is 0.9716 (three chains, 900 elements).

Not yet reviewed by experts. Saks (1985) and Kahn-Saks (1984) were not read; the statements come from the survey and from Brightwell, Felsner and Trotter.

[Read the paper](paper/paper.pdf) · [LaTeX source](paper/paper.tex)

## Abstract

Let h(x) be the mean position of x in a uniform random linear extension of a finite poset P, and let η(P) be the minimum of |h(x)−h(y)| over incomparable pairs. Kahn and Saks (1984) proved that η(P)<1 if P is not a chain. The survey of Chan and Pak states a conjecture of Saks (1985): η(P) ≤ ϑ = 0.8656…. We show that this is false. A counterexample with 11 elements has 750 linear extensions and the value 653/750. By an exhaustive computation, no poset with at most 10 elements is a counterexample. Two long chains with four relations between them give values that tend to 335/374, and, by a computer-assisted argument, three long chains with 16 relations give values that tend to 0.9787…. The main result is that sup η(P) = 1. So no constant below 1 can replace ϑ, and the absolute constant γ that Brightwell, Felsner and Trotter (1995) asked about does not exist. The proof of the main result is a written proof that uses no computation. It uses a union of long chains with different densities, and a small number of very sparse chains that adjust the means. The posets in this proof are too large for a computer; the largest gap that we computed for a finite poset is 0.9716. This work has not yet been reviewed by experts. The computations, the proofs and the text were produced by AI models (from Anthropic), working under the author's direction.

## Check it

From this folder, with Python 3.9 or later and no packages:

```sh
python3 -I checks/check.py     # about 4 seconds, exact integers and fractions
bash checks/ci.sh              # the same, compared with the expected output
```

The last line of `check.py` must be `PASS`. [checks/README.md](checks/README.md) explains each step and the optional large computations.

## Credits

Conjecture: M. Saks ([doi:10.1007/BF00333138](https://doi.org/10.1007/BF00333138)), as stated by S. H. Chan and I. Pak ([doi:10.4171/EMSS/97](https://doi.org/10.4171/EMSS/97)). The bound η < 1: J. Kahn and M. Saks ([doi:10.1007/BF00565647](https://doi.org/10.1007/BF00565647)). The question on γ: G. Brightwell, S. Felsner and W. T. Trotter ([doi:10.1007/BF01110378](https://doi.org/10.1007/BF01110378)). Apache-2.0 for the code (see the repository's LICENSE); [THIRD_PARTY.md](THIRD_PARTY.md) lists the third-party material.

## Cite

```bibtex
@misc{WuPosetAverageHeightGap2026,
  author       = {Wu, Qianghao},
  title        = {{Posets in which all incomparable elements have average heights almost one apart}},
  year         = {2026},
  howpublished = {\url{https://github.com/KenWuqianghao/kenwu-lab/tree/main/results/poset-average-height-gap}}
}
```

Archived on Zenodo: [doi:10.5281/zenodo.25221196](https://doi.org/10.5281/zenodo.25221196)
