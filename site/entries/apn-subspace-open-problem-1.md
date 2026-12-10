---
title: An APN function on F_256 that maps a 5-flat onto a 5-flat
date: 2026-12-10
tags: maths
status: Audited
summary: A 20-term quadratic APN polynomial on F_256 maps the 5-flat {32, ..., 63} onto the 5-flat span{8, 22, 36, 70, 128}, so the answer to Open Problem 1 of Rodríguez-Aldama, Šehović, Pasalic and Kudin is no.
---
F on F_{2^n} is APN if each derivative F(x+a) + F(x), a ≠ 0, is 2-to-1. A k-flat is a k-dimensional affine subspace. R. Rodríguez-Aldama, A. Šehović, E. Pasalic and S. Kudin, "On different notions related to APN mappings", arXiv:2609.22394v3 (2026), Definition 3.1: "F breaks a flat A of F_{2^n} if F(A) is not a flat ... If F breaks all k-dimensional flats, F is said to be k-breaking." Section 3.1:

> Open Problem 1. For n ≥ 7, is every APN function F over F_{2^n} k-breaking for ⌊n/2⌋+1 ≤ k ≤ n−1?

The answer is no for n = 8, k = 5. Let F_256 = F_2[z]/(z⁸ + z⁴ + z³ + z² + 1), with byte b standing for the sum of b_i z^i. Let F(x) be the sum of z^k x^e over these 20 pairs (k, e):

234, 192; 160, 160; 79, 136; 155, 130; 150, 128; 247, 96; 229, 80; 3, 72; 89, 68; 87, 66; 204, 40; 189, 36; 99, 34; 98, 32; 143, 20; 75, 18; 165, 12; 140, 9; 215, 5; 94, 1.

F is APN. A = {32, ..., 63} = 32 + span{1, 2, 4, 8, 16} is a 5-flat. F maps A one-to-one onto span{8, 22, 36, 70, 128}, also a 5-flat. So F is not 5-breaking.

By construction, the 17 quadratic terms are EA-equivalent to a function in the Yu, Wang and Li list of quadratic APN functions. The verifiers did not check this. The other three terms are a linear part L. Without L the image of A has 31 points. So this answers the problem as written, "every APN function", and not a version up to EA equivalence. The paper's Remark 3.1 notes that k-breaking is not EA-invariant.

Two independent AI verifiers, one Opus and one Fable model run, re-ran this certificate and a second one in table form with their own field code and agreed. For this page we re-checked the polynomial with a separate short script.

Prior art. In the GitHub project the-omega-institute/trureturing, issue #14556 and PR #14613 (merged 2026-10-08) refuted the v2 form, Conjecture 3.1, at n = 4, k = 3. The paper's Example 3.2 covers n = 6, and v3 added "n ≥ 7". We searched arXiv, GitHub, Zenodo and the web and found no answer for n ≥ 7. We did not check forward citations, a journal version, or the full texts of the papers that list 8-bit APN functions. So it is not confirmed that no known function already shows this.

*Code: available on request.*
