# Commuting pairs in finite nilpotent Lie algebras

In a finite group G, the number of ordered pairs (u, v) with uv = vu is k(G)·|G|, so it is a multiple of |G|. For a finite Lie algebra L, let cm(L) be the number of ordered pairs with [u, v] = 0. A. Mann asked in 1999 ([doi:10.1017/S1446788700002068](https://doi.org/10.1017/S1446788700002068), p. 374):

> Question L. Is it true that in all finite nilpotent Lie algebras the above quotient [cm(L)/|L|] is an integer?

**Result.**

- **No, in every characteristic p.** For each power q of p there is an algebra over F_q of dimension 2p+3 and nilpotency class p+2 with cm(L)/|L| = q^(2p−1) + q³ + 2q² − 2q − 2 + 1/q.
- **Yes, if the class is at most p+1**, for every finite nilpotent Lie ring of p-power order. So p+2 is the smallest possible class of a counterexample, for every p. Mann reports the case "class at most p" from the Master's thesis of B. Szegedy.

**The smallest example of the family.** Basis e1, ..., e7 over F_2, with

[e1,e2] = e4, [e1,e3] = e5, [e1,e6] = e7, [e2,e5] = e6, [e3,e4] = e6, [e4,e5] = e7,

and all other brackets of basis elements 0. It has 2368 = 18.5·128 commuting pairs. A complete enumeration shows that no nilpotent Lie algebra over F_2 of dimension 6 or less is a counterexample.

**Why class p+1 is the border.** The truncated exponentials E_x = Σ_(i<p) (ad x)^i / i! are automorphisms of L if the class is at most p+1. With some central automorphisms they form a p-group that acts on the dual of L. The quotient cm(L)/|L| is the sum of |O|/|L : R_f| over the orbits O, where R_f is the radical of the form f([u,v]). Each orbit has at least |L : R_f| elements, and both numbers are powers of p, so each summand is an integer.

Computer-assisted; not yet reviewed by experts. The proofs are by hand; a program checks the examples and tests the steps of the proof. We did not see Szegedy's thesis, so we do not know if it contains more than Mann reports.

[Read the paper](paper/paper.pdf) · [LaTeX source](paper/paper.tex)

## Abstract

Let cm(L) be the number of ordered commuting pairs in a finite Lie algebra L. A. Mann (1999, Question L) asked if cm(L)/|L| is an integer for every finite nilpotent Lie algebra L, as it is for finite groups. We show that the answer is no in every characteristic. For each power q of a prime p we give a nilpotent Lie algebra over F_q with dimension 2p+3 and nilpotency class p+2 for which the quotient is 1/q modulo 1. For q = 2 the algebra has dimension 7 and the quotient is 18.5. We also show that the quotient is an integer if the class is at most p+1, for all finite nilpotent Lie rings of p-power order. So the class p+2 of the examples is the smallest possible class for every p. Mann reports that B. Szegedy proved the positive answer for class at most p in his Master's thesis, which we have not seen. This work has not yet been reviewed by experts. The computations, the proofs and the text were produced by AI models (from Anthropic), working under the author's direction.

## Check it

From this folder, with Python 3.9 or later and no packages:

```sh
python3 -I checks/check.py     # about 20 seconds, exact arithmetic
bash checks/ci.sh
```

The last line of `check.py` must be `PASS`. [checks/README.md](checks/README.md) explains each step.

## Credits

Question L: A. Mann. The case of class at most p: B. Szegedy, as reported by Mann. The orbit method for p-groups and Lie rings of class less than p: see E. A. O'Brien and C. Voll ([doi:10.1090/tran/6276](https://doi.org/10.1090/tran/6276)). Apache-2.0 (see the repository's LICENSE); [THIRD_PARTY.md](THIRD_PARTY.md) lists the third-party material.

## Cite

```bibtex
@misc{WuNilpotentLieCommutingPairs2026,
  author       = {Wu, Qianghao},
  title        = {{Commuting pairs in finite nilpotent Lie algebras}},
  year         = {2026},
  howpublished = {\url{https://github.com/KenWuqianghao/kenwu-lab/tree/main/results/nilpotent-lie-commuting-pairs}}
}
```

Archived on Zenodo: [doi:10.5281/zenodo.25370132](https://doi.org/10.5281/zenodo.25370132)
