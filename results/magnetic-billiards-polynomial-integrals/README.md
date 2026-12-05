# Magnetic billiards with a polynomial integral: every field strength

A charged particle moves in a flat region of the plane under a uniform magnetic field. Between bounces it moves on circles of a fixed radius (Larmor circles), and at the wall it bounces like light from a mirror. In a round table there is an extra conserved quantity, polynomial in the velocity: the squared distance from the centre of the table to the centre of the particle's current Larmor circle. This quantity is a polynomial in the velocity. Are there other tables with a conserved quantity of this kind?

M. Bialy and A. E. Mironov (2016) answered "no" for convex tables and weak fields, except possibly at finitely many field strengths. The survey of A. Bolsinov, V. S. Matveev, E. Miranda and S. Tabachnikov (2018, Section 4.2.1) writes: "It is plausible that the result holds for every value of the strength of the magnetic field, but this remains an open problem." D. Bhandari (2026, preprint) proved the strong-field case: for a smooth simple closed boundary and a Larmor radius below half the maximal tubular radius of the boundary, only the disk has a conserved quantity of this kind. A. Glutsyuk (2023) still calls the magnetic version of the problem "an open conjecture", and two surveys of 2025 and 2026 write that the only known integrable magnetic billiard is the circular one.

**Result.** For every field strength: if the magnetic billiard in a connected open set has a polynomial integral that is not constant, then each C¹ arc of the boundary (on which the reflection law holds) lies on a circle or on a line, and all of them lie on concentric circles or all on parallel lines. A bounded domain whose boundary is a finite disjoint union of piecewise C¹ Jordan curves is then a disk or a round annulus. So the finite set of exceptional field strengths left by Bialy and Mironov is empty, and the extra requirement in Remark 1 of Bialy and Mironov is not needed.

**What this adds to Bhandari's theorem.** (1) The weak and intermediate fields (Larmor radius at least half the tubular radius). (2) Boundaries that are only piecewise C¹, with corners and several boundary curves; as in Bhandari's theorem, no convexity is assumed. (3) The reduction to a polynomial on Larmor centres (Lemma 4) needs no full Larmor circle in the domain and only continuous coefficients. Bialy, Mironov and Shalom (2020, Remark 2) conjecture that full circles can be replaced by arcs in their Theorem 2.4; For a polynomial integral that is invariant on the full unit tangent bundle of the domain, Lemma 4 gives the consequence by another route; it does not prove their conjecture. We did not find these three items in the sources that we searched; Section 9 of the paper lists the sources and the sources not checked (for example, MathSciNet, Google Scholar and paywalled journal versions).

The proof uses the reflection identities and the compact algebraic model of Bhandari, and a local pole analysis: if both complexified coordinates of the boundary curve have poles of the same order, the top homogeneous part of the integral is invariant under a unipotent linear map. So it is a power of a linear form, and the arc is a segment. This step makes the argument local on the boundary.

Computer-assisted; not yet reviewed by experts. (The proof is by hand; exact scripts check its algebraic identities. Five AI verifiers found the proof correct in its drafts, and one more AI referee read the final text of the paper on 5 December 2026 and found no error in the proof. The target was accepted as an exception to the project's selection rules; see [Gate record](#gate-record).)

[Read the paper](paper/paper.pdf) · [LaTeX source](paper/paper.tex)

## Abstract

Bialy and Mironov (2016) proved that a non-circular magnetic Birkhoff billiard in the plane, in a constant magnetic field, has no integral polynomial in the velocity for all but finitely many values of the field strength. The survey of Bolsinov, Matveev, Miranda and Tabachnikov (2018) states that the case of every field strength remains an open problem. Bhandari (2026, preprint) proved the strong-field case: for a C^∞ simple closed boundary and a Larmor radius below half the maximal tubular radius of the boundary, only the disk has such an integral. We prove: if the magnetic billiard in a constant nonzero field in a connected open set of the plane has a non-constant polynomial integral, then each C¹ arc of the boundary on which the reflection law holds lies on a circle or on a line, and all these arcs lie on concentric circles or all on parallel lines. In particular, a bounded domain whose boundary is a finite disjoint union of piecewise C¹ Jordan curves is a disk or a round annulus. This adds to the theorem of Bhandari the weak and intermediate fields and boundaries that are only piecewise C¹; as in his theorem, no convexity is assumed. The reduction to a polynomial on Larmor centres uses no full Larmor circle in the domain; this is related to a conjecture of Bialy, Mironov and Shalom (2020, Remark 2). The proof uses the reflection identities and the compact algebraic model of Bhandari, and a local pole analysis: at a common pole of equal order of the complexified boundary coordinates, the top homogeneous part of the integral is invariant under a unipotent map, and the arc is a segment. The proof is by hand; short exact computer-algebra scripts check its algebraic identities. This work has not yet been reviewed by experts. The computations, the proofs and the text were produced by AI models (from Anthropic and OpenAI), working under the author's direction.

## Check it

From this folder, with Python 3.13:

```sh
bash checks/ci.sh        # installs checks/requirements.txt, runs both scripts, compares with data/expected_*.txt
```

The last line must be `ci.sh: all checks passed`. The run took about 30 s on a Steam Deck, with the package installation (Python 3.13.18, SymPy 1.14.0, python-flint 0.9.0, NumPy 2.5.5). [checks/README.md](checks/README.md) says what each script checks. The scripts check the algebraic identities in exact arithmetic, but only for selected degrees (for example, part A checks m = 1 to 6). The identities for general degree, and the analytic and topological steps, rest on the proof by hand.

## Gate record

The project selects targets with a gate that judges value and the chance of success before work starts. The owner decided to publish the gate record with this result. The three gate files are in [gate/](gate/).

| Gate | Statement judged | Value | Chance | Verdict |
|---|---|---|---|---|
| 1 ([gate1-all-fields.md](gate/gate1-all-fields.md)) | every field strength | pass, narrow | fail (below 1 in 10) | rejected |
| 2 ([gate2-weak-field.md](gate/gate2-weak-field.md)) | narrowed: weak field, piecewise smooth convex boundary | pass, narrow | fail (about 0.1 before discount) | rejected |
| 3 ([gate3-all-fields-with-draft.md](gate/gate3-all-fields-with-draft.md)) | every field strength, with an early draft of the proof | pass | pass (about 0.4) | accepted, with one correction |

- Gate 2 ran on a narrowed statement after gate 1 rejected the target. The project rules do not permit this. An early draft of the proof was written while gate 2 ran.
- Gate 3 judged the early draft. It found that part (c) of that draft was false for a disk with a concentric circular slit, and it required the hypothesis that the boundary is a union of Jordan curves. That correction is in the theorem.
- Gates 1 and 2 rejected the target for chance. The owner (Qianghao Wu) accepted the target as an exception, for this proof only, on 1 December 2026.
- The gates were run by AI models. The value judgements in the gate files are those of the gates. They are not reviewed.

## Credits

The question is from Bialy and Mironov, *Algebraic non-integrability of magnetic billiards*, J. Phys. A 49 (2016) 455101 ([arXiv:1605.03372](https://arxiv.org/abs/1605.03372)), and from Bolsinov, Matveev, Miranda and Tabachnikov, *Open problems, questions and challenges in finite-dimensional integrable systems*, Phil. Trans. R. Soc. A 376 (2018) 20170430 ([arXiv:1804.03737](https://arxiv.org/abs/1804.03737)). The polynomial on Larmor centres and its constancy on parallel curves are from Bialy and Mironov (2016). The reflection identities, the compact algebraic model, the one-sided pole case and the m-fold-root step are from D. Bhandari, *Polynomial rigidity of strong-field magnetic billiards* ([arXiv:2609.18937](https://arxiv.org/abs/2609.18937)); Section 7 of the paper lists each item. The strong-field case for smooth boundaries is Theorem 1.1 of Bhandari. The arc conjecture is from Bialy, Mironov and Shalom, *Magnetic billiards: non-integrability for strong magnetic field; Gutkin type examples*, J. Geom. Phys. 154 (2020) 103716 ([arXiv:2001.02119](https://arxiv.org/abs/2001.02119)), Remark 2. Later statements of the problem: A. Glutsyuk ([arXiv:2301.00464](https://arxiv.org/abs/2301.00464), Section 1.7), Bialy and Mironov ([arXiv:2510.03790](https://arxiv.org/abs/2510.03790), Sections 7 and 9.4) and Albach et al. ([arXiv:2602.12896](https://arxiv.org/abs/2602.12896), Question 1). Apache-2.0 for the code (see the repository's LICENSE).

## Cite

```bibtex
@misc{WuMagneticBilliards_2026,
  author       = {Wu, Qianghao},
  title        = {{Magnetic billiards with a polynomial integral: every field strength}},
  year         = {2026},
  howpublished = {\url{https://github.com/KenWuqianghao/kenwu-lab/tree/main/results/magnetic-billiards-polynomial-integrals}}
}
```

Archived on Zenodo: [doi:10.5281/zenodo.24852274](https://doi.org/10.5281/zenodo.24852274)
