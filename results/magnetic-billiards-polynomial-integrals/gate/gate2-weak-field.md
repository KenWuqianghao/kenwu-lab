# VALUE: magnetic-billiard-weak-field (gate, 2026-12-01)

## Verdict: REJECTED (fails: chance)

- Value: PASS, narrow. Basis `history`. The target is exactly the statement that the survey names as open.
- Chance: FAIL. The full statement (piecewise smooth, every beta < min k) is below 1 in 10 after discount.
  The likely outcome is "smooth boundary only", which the earlier gate already classed as a routine corollary.

Disclosure: a broader version (every field strength) was rejected for chance minutes before this gate
(`../magnetic-billiard-all-fields/VALUE.md`). This target is a re-scoping of it.

## Two-sentence description
A charged particle moves in a flat convex box in a weak uniform magnetic field and bounces off the wall; the round box has an
extra conserved quantity that is polynomial in the velocity. Bialy and Mironov (2016) proved that no other box has one, except
possibly at finitely many field strengths: are those exceptions real?

## Is the re-scoping a real target?
Yes for the statement. The survey sentence cites only the 2016 paper, and the 2016 setting is weak field, convex, piecewise
smooth (bm16.txt lines 27-35, 251-264). The re-scoped statement is thus the literal survey statement, and the first target was
wider than the survey. The re-scoping removes strong-argument 3 of the first verdict (intermediate field). It does not remove
arguments 1, 2 and 5.

## Strongest argument against the target
1. Three steps must all succeed, and each has a risk that the gate cannot remove without doing the work.
   a. Foundation. arXiv:2609.18937 is one author, 2 months old, not refereed, with ChatGPT used to "test candidate arguments".
      It closes in about 20 pages a problem that Bialy-Mironov called "out of reach" two times. The gate read sections 6-8: the
      valuation algebra of Prop. 7.1 and 7.2 is consistent, GIVEN the identities (7.1), (7.2). The gate did not check the
      derivation of (7.1), (7.2) (sections 3-5).
   b. Transfer to weak field. His sections 3-5 use the strong-field centre-space theory of Bialy-Mironov-Shalom (his Theorem 3.1:
      F on "the annulus Omega_r"; Prop. 5.1 "By Theorem 1.1 of [4]"). He writes that the paper "does not address fields outside
      the strong-field regime". In the weak field the Larmor circle is larger than each osculating circle, and the 2016 paper
      gives F polynomial on Omega_r and F = const on gamma_{+r}, gamma_{-r} per arc. The Fourier identities and the bidegree
      bound (his Prop. 3.2) must be derived again there. This looks feasible. Not confirmed.
   c. Corners. Three places in his proof are global, not one:
      - Prop. 6.5 uses the integral of curvature = 2 pi on a smooth Jordan curve to get deg Q_m = m and all roots inside Omega.
      - Prop. 7.2 uses deg Q_m = m. With d = deg Q_m < m, the same valuation gives n = m + (m-d)a/b > m, so one-sided poles are
        excluded and each pole is simultaneous with a = b. Then in the next mode the term m z P_m(w) is no longer dominant,
        because deg P_{m-1} can be larger than d+1. The proposed attack says itself: "needs lower modes". This is an open
        cascade with no worked-out end. This is the only new mathematics in the target, and it has no known path.
      - Lemma 8.1 uses closedness ("0 = rho(L) - rho(0) = L cos delta") and a in Omega. On an arc the constant-angle condition
        gives a logarithmic spiral. This one is easy: a logarithmic spiral is not algebraic.
2. For a smooth convex closed boundary, step c is void: the index step applies as written. The part that can succeed is thus the
   transfer a+b only. The earlier gate called that "a routine corollary of his method", which he or Bialy-Mironov can write in
   days. The piecewise-smooth clause is what makes the target match the survey, and it is the part with the lowest chance.
3. Gate estimate: P(a) about 0.6, P(b | a) about 0.7, P(c | a, b) about 0.25 in 10 hours. Product about 0.1 before the usual
   discount for optimism. Rule: when in doubt, reject.
4. Value is narrow. Bialy and Mironov's own 2025 survey (arXiv:2510.03790, section 9.4, open problems on magnetic billiards)
   lists two problems and this statement is not one of them. No downstream result uses the removal of a finite exceptional set.

## Pages opened by the gate (with quotes)
- arXiv:1605.03372 (bm16.txt). Setting, lines 27-35: "magnetic billiard inside a convex domain Omega bounded by simple piece-wise
  smooth closed curve ... every smooth piece gamma of the boundary of Omega satisfies beta < min k". Theorem 1.2 and Prop. 1.4
  (lines 204-240) hold for each beta in the range: "F coincides with a polynomial on Omega_r", "for every smooth piece gamma ...
  F|gamma_{+-r} = const", "gamma itself is also algebraic". CHECKED: polynomial F and algebraic arcs hold for every beta < min k;
  the finite exceptional set enters only in Corollary 1.6. Line 276: "out of reach at present moment."
- arXiv:1804.03737 (cached, quote verified by the earlier gate, lines 736-739): "for all but finitely many values of the magnitude
  of the (constant) magnetic field. It is plausible that the result holds for every value of the strength of the magnetic field,
  but this remains an open problem." Authors Bolsinov, Matveev, Miranda, Tabachnikov: not the source authors.
- arXiv:2609.18937 (cached), sections 6-8 read. Quotes: "Since gamma is a positively oriented smooth Jordan curve, integral of
  kappa ds = 2 pi"; "Because deg Q_m = m, the right side of (7.1) has valuation -ma"; "Closedness gives 0 = rho(L) - rho(0) =
  L cos delta"; "it does not address fields outside the strong-field regime (1.2)".
- arXiv:2510.03790 (cached), section 9.4: "(1) Is it possible to state an analog of Theorem 15 for strong constant magnetic
  fields?" and "(2) ... new integrable examples". The exceptional-set question is absent.

## Prior art
One web search (2026-12-01): no paper found that removes the exceptional set in the weak field. Hits were the 2016, 2018, 2020
papers and the 2025 survey. arXiv listing and OpenAlex citers of 2609.18937 were NOT checked. Not confirmed: that Bhandari has no
weak-field follow-up in preparation.

## Value: PASS (narrow)
Reason: a survey by third-party authors names this exact statement as open, and two independent groups worked on the question
(Bialy-Mironov(-Shalom); Bhandari). Who is glad: the algebraic-billiards group; the polynomial Birkhoff conjecture for weak-field
magnetic billiards would be closed. What they do next: nothing concrete found. Against: close to "minor strengthening".

## Chance: FAIL
Reason: the only part of the attack that is new (corners, deg Q_m < m) has no worked-out path, and it stands on an unchecked
preprint plus a transfer that is not done. The likely outcome is the smooth case only, a routine corollary.

## Option for the owner
A cheap scout (about 1 hour, no permanent record) can decide step c on paper: assume (7.1), (7.2) and d < m, and test if the
lower-mode cascade closes for m = 2 and m = 3. If it closes, send the target to the gate again with that evidence.

Outbox equivalent: {"next": "rejected", "fails": "chance"}
