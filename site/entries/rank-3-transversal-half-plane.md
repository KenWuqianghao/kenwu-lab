---
title: An explicit rank-3 transversal matroid without the half-plane property
date: 2026-12-10
tags: maths
status: Audited
summary: An 11-element rank-3 transversal matroid fails the half-plane property, because its basis polynomial along x + t·1 is 153t³ + 531t² − 852t + 296, which has a negative discriminant.
---
A matroid has the half-plane property if its basis polynomial, the sum over all bases B of the product of the x_e with e in B, has no zero when every x_e has a positive real part. Choe, Oxley, Sokal and Wagner, "Homogeneous multivariate polynomials with the half-plane property", Adv. Appl. Math. 32 (2004), arXiv:math/0202034, Section 13.6, wrote:

> "Conjecture 13.16 All rank-3 transversal matroids have the half-plane property."

Sokal announced in 2005 that this is false (arXiv:math/0503607, footnote): "I have found a class of rank-3 transversal matroids that lack the half-plane property, and plan to publish them elsewhere." We found no published example. We give an explicit one, not a new disproof.

The matroid is C_{4,4,4;2} of Section 10.4 of the paper: triangle corners 0, 1, 2, the lines {0,1,3,4}, {0,2,5,6}, {1,2,7,8} and the free points 9, 10. The sets E ∖ {1,2,7,8}, E ∖ {0,2,5,6} and E ∖ {0,1,3,4} present it as a transversal matroid. Its 153 bases are all 3-sets except the 12 inside a line.

Put x = 11 on the corners, −3 on the six side points and 0 on the free points, and let v be all ones. Then B(x + tv) = 153t³ + 531t² − 852t + 296, with discriminant −18,265,726,800. So a root t0 has Im t0 > 0. The point w = −i(x + t0·v) has Re w_e = Im t0 > 0 for each e, and B(w) = (−i)³·B(x + t0·v) = 0.

A second witness uses x = 14, −3, 0 and v = 2 on the free points, 1 elsewhere: 252t³ + 1338t² − 585t + 62, discriminant −6,296,110,668. At that x the Rayleigh difference Δ_{9,10}B is −399, which also excludes stability (Brändén, Adv. Math. 216 (2007), Thm 5.6).

All checks are exact. Two independent AI verifiers, one Opus and one Fable model run, rebuilt the matroid with their own code and agreed. Both confirmed the second witness and −399. The Fable run found the witness with v all ones. Our script checks all three certificates.

The explicit transversal examples without the property that we found in print have rank 4 (Choe and Wagner, 2006) and rank 6 (Alexandersson and Jal, arXiv:2410.00127). We searched the citers of the 2004 and 2005 papers, arXiv, the web and GitHub, but not MathSciNet, Google Scholar or Sokal's publication list. The paper's random tests of C_{4,4,4;4}, which contains this matroid, found no failure. We did not verify that this matroid is minimal.

*Code: available on request.*
