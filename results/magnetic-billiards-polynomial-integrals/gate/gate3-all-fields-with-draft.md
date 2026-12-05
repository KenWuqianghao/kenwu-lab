# VALUE gate 3: magnetic billiard, every field, piecewise smooth boundary (2026-12-01)

## Verdict: ACCEPTED (value PASS, chance PASS), with one required change to the statement

Disclosure: third gate on related statements. Gates 1 and 2 rejected for chance. The new evidence is `PROOF.md` (draft 1).
The gate read the draft line by line and recomputed its formulas by hand. The gate ran no computer algebra and no new
prior-art search (time limit 8 minutes).

## Two-sentence description
A charged particle moves in a flat box of any shape in a uniform magnetic field and bounces off the wall; the round box has
an extra conserved quantity that is polynomial in the velocity. Is the round box the only one, at every field strength?

## Required change: statement (c) is false as written
Counterexample: a disk minus a closed arc of a concentric circle (a slit). It is bounded and connected, its boundary is a
finite union of C^1 arcs, and F = |Z - c|^2 is a polynomial integral, because reflection at each arc of a circle about c
keeps |Z - c|. It is not a disk and not an annulus. The draft sentence "a closed boundary of concentric circle arcs has no
corners" has no proof for slit ends. Correction: require that the boundary is a finite disjoint union of piecewise smooth
simple closed curves (the 2016 setting). Then each curve lies on one circle and is the full circle. Parts (a), (b) are not
affected.

## Value: PASS
- Basis `history`: survey arXiv:1804.03737 sect. 4.2.1 (Bolsinov, Matveev, Miranda, Tabachnikov), "this remains an open
  problem"; work by two groups (Bialy-Mironov(-Shalom); Bhandari). Quotes are in the gate 1 and gate 2 files.
- Routine corollary of Bhandari 2609.18937? No. The draft does not use his global step (turning number, deg Q_m = m, roots
  inside Omega) and does not use the centre-space theory of Bialy-Mironov-Shalom. It uses a local pole count on the compact
  model of the complexified arc. It covers the weak and the intermediate field, non-convex domains and corners, which his
  Theorem 1.1 excludes. It also makes Bialy-Mironov Remark 1 void: bm16.txt lines 94-100, "it is not clear to us if it is
  really necessary". If correct, it replaces Corollary 1.6 of 2016, the 2020 strong-field result and Bhandari's theorem.
- Against: no downstream user found; the 2025 survey of Bialy-Mironov does not list the question. A proof of 50 lines for a
  statement called "out of reach" two times has a high prior of error. Not confirmed: that no 2026 paper has the same proof.

## Chance: PASS (gate estimate about 0.4 for a correct full proof in 10 hours)
Steps recomputed by the gate, no gap found:
- Step 1. Mode equations d_z a_{k-1} + d_w a_{k+1} + i beta k a_k = 0 are correct; both inductions are correct; the a_j are
  polynomials (flat Killing-tensor argument). F on centres is then a polynomial with no hypothesis on Larmor circles.
  Definition 1.1 gives continuous coefficients (bm16.txt lines 84-93): sufficient, in the sense of distributions.
- Step 2. (R), (T), (N) recomputed: correct, including the sign of the r^2 Q' term.
- Step 3. dF = 0 on the parallel curve recomputed: correct.
- Step 4. Orders in (i), (ii) recomputed: correct. (ii-1): leading-form identity and the unipotent matrix [[0,1],[-1,2]]
  with invariant form s - t are correct; this case replaces the "deg Q_m < m cascade" of gate 2. (ii-2): the terms m z P and
  m w Q dominate because deg_W P_{m-1} <= m and deg_Z Q_{m-1} <= m; the result a/b = -1 is correct.
- Step 5. Residue argument is correct (the residue on the right cannot be 0).
- Step 6. Line and circle centre maps recomputed (shift 2 sqrt(r^2 - Y^2); cos(alpha/2) = (R^2 + rho^2 - r^2)/(2 R rho)).
Examples agree: disk F = ZW gives u = -z/w; half plane F = Im Z gives u = 1.

Points that the gate did not close (work for the sprint, not known gaps):
1. Step 3: the offset of {F = const} is algebraic, and the analytic subarc lies on one irreducible curve. Standard; write it.
2. Step 2: analyticity of the arc "away from finitely many points". A C^1 arc can join pieces at zeros of Q; Step 6 then
   needs one sentence that concentric C^1-joined pieces lie on one circle.
3. Step 6: the identity on centres holds first on an open set only; state the analytic continuation.
4. Definition 1.1: confirm that condition 1 is on the unit tangent bundle (lines 80-84 not read by the gate).
5. Independent check with computer algebra of (T), (N), and case (ii-1); a numeric test on a non-round table.
6. Prior art: arXiv listing and citers of 2609.18937 not checked.

## Strongest argument against the target
The proof is short and the problem was called hard by its authors. The gate found one false sentence in 50 lines (the slit),
so other errors can exist. The gate check was by hand in minutes. Acceptance is for a verification sprint, not for a record.

Outbox equivalent: {"next": "accepted", "value": {"basis": "history"}}
