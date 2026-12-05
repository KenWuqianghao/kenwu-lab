# New exact values of small ordered Ramsey numbers of monotone cycles and triangles versus alternating paths

Colour the edges of a complete graph on the vertices 0 < 1 < … < n − 1 red and blue. The ordered Ramsey number
R_ord(G, H) is the smallest n such that every such colouring has a red copy of G or a blue copy of H, where a
copy must keep the order of the vertices. Here G is the monotone cycle C_a^mon (the path 0, 1, …, a − 1 closed by
the edge {0, a − 1}) or the triangle K_3, and H is the alternating path P_b^alt, which visits 0, b − 1, 1, b − 2, ….
Bašić, Damnjanović, Stevanović and Stošić ([arXiv:2604.16188](https://arxiv.org/abs/2604.16188), Conjecture 4.13)
conjectured R_ord(C_a^mon, P_b^alt) = ⌈(a − 1/2)(b − 1)⌉. Their Table 9 has only lower bounds for many cells.

**Result.** Four cells of Table 9 are now exact; each equals the conjectured value:

| | Table 9 | now |
|---|---|---|
| R_ord(C_4^mon, P_8^alt) | ⩾ 25 | 25 |
| R_ord(C_7^mon, P_6^alt) | ⩾ 33 | 33 |
| R_ord(C_5^mon, P_7^alt) | ⩾ 27 | 27 |
| R_ord(K_3, P_10^alt) = R_ord(C_3^mon, P_10^alt) | ⩾ 23 | 23 |

The lower bounds were known; the paper gives explicit colourings, checked by brute force. The upper bounds are
new: the SAT solver Kissat shows that no colouring of K_n avoids both patterns, and drat-trim checks its DRAT proof.
The last value is also a cell of the companion Conjecture 4.22 on R_ord(K_a, P_b^alt).

A Lean 4 proof (Mathlib, standard axioms only) checks the lower half of Conjecture 4.13 for all a ⩾ 3, b ⩾ 2 and
the row R_ord(C_a^mon, P_3^alt) = 2a − 1. Both were proved by hand by D. Gerloski (note of 2026-11-28), and
the lower half was also proved in Lean, with a different colouring, by J. Kim (Zenodo, 2026-11-28).

Computer-assisted; not yet reviewed by experts.

[Read the paper](paper/paper.pdf) · [LaTeX source](paper/paper.tex)

## Abstract

Bašić, Damnjanović, Stevanović and Stošić conjectured that the ordered Ramsey number of a monotone cycle versus an alternating path is R_ord(C_a^mon,P_b^alt)=⌈(a-1/2)(b-1)⌉ for all a≥3, b≥2 (their Conjecture 4.13), and they gave the value of R_ord(K_a,P_b^alt) in a second conjecture (their Conjecture 4.22). Their Table 9 gives only lower bounds for most cells with b≥5. We determine four of these cells: R_ord(C_4^mon,P_8^alt)=25, R_ord(C_7^mon,P_6^alt)=33, R_ord(C_5^mon,P_7^alt)=27 and R_ord(K_3,P_10^alt)=23. Each value equals the conjectured one. The lower bounds were known; we give explicit colourings and check them by brute force. The upper bounds are new: for each cell, the SAT solver Kissat shows that a CNF formula has no solution, and drat-trim checks the DRAT proof of this. Since C_3^mon=K_3, the last value is also the case a=3, b=10 of both conjectures. We also give a Lean 4 proof, from the definitions and with only the standard axioms, of the lower half of Conjecture 4.13 for all a,b and of the row b=3, R_ord(C_a^mon,P_3^alt)=2a-1. These two statements were proved by hand in a note of Gerloski of 28 November 2026, and the lower half was proved in Lean with a different colouring by Kim on the same day; the Lean proof here is an independent formal check. This work has not yet been reviewed by experts. The computations, the proofs and the text were produced by AI models (from Anthropic and OpenAI), working under the author's direction.

## Check it

From this folder, on Linux with Python 3.9 or later, git, make and a C compiler:

```sh
bash checks/ci.sh          # about 5 minutes
```

The last line must be `ci.sh passed in … s`. It checks the four colourings by brute force, checks the encoder
against brute force on 4000 random colourings, regenerates the four CNF formulas and compares their sha256 with
[checks/cnf_sha256.txt](checks/cnf_sha256.txt), checks the four stored certification logs, builds the pinned
Kissat and drat-trim, and certifies the known cell (4,7), n = 21. The DRAT proofs of the four new cells
(0.5 to 1.3 GB each) are too large to store. To rerun them:

```sh
FULL=1 bash checks/ci.sh   # about 1 h with 4 cores (52 min for the longest cell here), about 3.5 GB disk
```

The Lean proof, with [elan](https://github.com/leanprover/elan) and a Lean project on Mathlib tag v4.36.0
(Lean v4.36.0). Run it from the root of the Lean project, with the path to the file:

```sh
lake env lean lean/Solution.lean
```

It takes about 75 s after Mathlib is built (one Steam Deck, AMD Zen 2). It prints
`depends on axioms: [propext, Classical.choice, Quot.sound]` for `OrdRamsey.conj_4_13_lower` and
`OrdRamsey.conj_4_13_row3`. `lake comparator` with `lean/Challenge.lean` and `lean/comparator.json` checks that
the proof proves exactly the stated theorems. [checks/README.md](checks/README.md) lists each script and its run time.

## Credits

Definitions, conjectures and tables: N. Bašić, I. Damnjanović, D. Stevanović, I. Stošić,
[arXiv:2604.16188](https://arxiv.org/abs/2604.16188). Status of the conjectures on 5 November 2026: G. Kucheriya,
J. Petr, J. Yan, [arXiv:2611.08375](https://arxiv.org/abs/2611.08375). Hand proofs of the lower half and of the
rows b = 2, 3, 4, and further exact cells: D. Gerloski,
[note](https://github.com/DylanGerloski/ordered-ramsey-K3-P9alt/blob/3c4e9b42e3fc36c845278ad16b001e202138d544/note/ordered_ramsey_proofs.tex)
(2026-11-28). Lean proof of the lower half: J. Kim, [doi:10.5281/zenodo.24626509](https://doi.org/10.5281/zenodo.24626509).
Row b = 3 by hand: H. C. Jung, [doi:10.5281/zenodo.24789069](https://doi.org/10.5281/zenodo.24789069).
Tools: [Kissat](https://github.com/arminbiere/kissat), [drat-trim](https://github.com/marijnheule/drat-trim),
[Mathlib](https://github.com/leanprover-community/mathlib4). Apache-2.0 (see the repository's LICENSE).

## Cite

```bibtex
@misc{WuOrderedRamseyAltPaths2026,
  author       = {Wu, Qianghao},
  title        = {{New exact values of small ordered Ramsey numbers of monotone cycles and triangles versus alternating paths}},
  year         = {2026},
  howpublished = {\url{https://github.com/KenWuqianghao/kenwu-lab/tree/main/results/ordered-ramsey-alternating-paths}}
}
```

Archived on Zenodo: [doi:10.5281/zenodo.24854835](https://doi.org/10.5281/zenodo.24854835)
