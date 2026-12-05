# Third-party material

No third-party source code, data or figures are copied into this folder.

- The definitions, the two conjectures and the table values are from N. Bašić, I. Damnjanović, D. Stevanović and
  I. Stošić, arXiv:2604.16188. Short passages are quoted in the paper with citation.
- One sentence of G. Kucheriya, J. Petr and J. Yan, arXiv:2611.08375, is quoted in the paper with citation.
- The lower-bound colouring is a blow-up of C_{2a-1}, as in D. Gerloski's note (GitHub,
  DylanGerloski/ordered-ramsey-K3-P9alt, commit 3c4e9b4, 2026-11-28), a public source of such a colouring.
  For even b the two colourings are equal; for odd b the class sizes differ. We found ours independently
  (unpublished work of 2026-11-25). No file of that repository is copied.
- `checks/build_tools.sh` downloads and builds, at run time, [Kissat](https://github.com/arminbiere/kissat)
  4.0.1 (MIT licence) and [drat-trim](https://github.com/marijnheule/drat-trim) (MIT-style licence). They
  are not redistributed here.
- `lean/` uses [Mathlib](https://github.com/leanprover-community/mathlib4) (Apache-2.0), which is not redistributed here.
- The scripts in `checks/` and the Lean files were written for this result.
