---
title: Xia's Conjecture 5.5 fails at r = 43, n = 5
date: 2026-12-10
tags: maths
status: Audited
summary: In F_43[T]/(m) with m = T¹⁰+2T⁹+36T⁸+36T⁷+41T⁶+39T⁵+5T⁴+37T³+19T²+7T+41, the element y = 42T⁹+3T⁸+36T⁷+21T⁶+35T⁵+26T⁴+18T³+37T²+39T+19 solves the system of Conjecture 5.5, but 43 does not divide 5.
---
B. Xia, "New necessary conditions for the existence of finite non-Desarguesian flag-transitive projective planes", arXiv:1707.05486v7 (2023), Section 5, also Eur. J. Combin. 110 (2023) 103687, states:

> Conjecture 5.5. For an odd prime r and integer n ⩾ 2, the system of equations `y^(1+r^n) − 2n = 0`, `Σ_{t=0}^{2n−1} y^((1+r^s)·r^t) = 0`, s = 0, 1, ..., n − 1 has a solution y ∈ F_{r^{2n}} if and only r divides n.

The sum over t is the trace of `y^(1+r^s)` to F_r. If r divides n, then 2n = 0 in F_r and y = 0 works. The other direction is false.

Take r = 43 and n = 5. Build F_{43¹⁰} as F_43[T]/(m) with

- m = T¹⁰ + 2T⁹ + 36T⁸ + 36T⁷ + 41T⁶ + 39T⁵ + 5T⁴ + 37T³ + 19T² + 7T + 41, irreducible over F_43;
- y = 42T⁹ + 3T⁸ + 36T⁷ + 21T⁶ + 35T⁵ + 26T⁴ + 18T³ + 37T² + 39T + 19.

Then `y^(1+43^5) = 10 = 2n`, and the five trace sums for s = 0, ..., 4 are 0. Our search found 40 solutions in this field, closed under y ↦ y⁴³ and y ↦ −y.

All arithmetic is exact. Our checker uses a Rabin irreducibility test and the literal integer exponents. The `galois` library confirmed these 40 solutions. Two independent AI verifiers, one Opus and one Fable model run, re-ran the check with their own code (Berlekamp and gcd tests, a Frobenius matrix for the traces) and agreed.

If r does not divide n, a solution needs n odd and r ≡ 3 (mod 4). Our search found no solution for the 63 open pairs with r^n < 43⁵, and for n = 5 and r ≤ 131 only r = 43 works. The verifiers checked only the certificate, not this search.

We searched arXiv versions v1 to v7 (the conjecture is new in v7), citing works, Zenodo, GitHub and the web. The one citing paper, arXiv:2511.13613, does not mention the conjecture. Two Zenodo records by D. Goel (2026-11-23) treat Xia's Conjectures 5.2 and 5.4 only. We did not read the journal text, so the label there is not confirmed. We did not check Google Scholar, MathSciNet or zbMATH.

*Code: available on request.*
