---
title: An aperiodic sequence with reflection complexity ratio 2/3
date: 2026-12-10
tags: maths
status: Audited
summary: The 0/1 sequence of the triangular numbers (OEIS A010054) has C(n) = ⌊(n+1)²/4⌋ + 2 and r(n) = n²/6 + O(n), so r(n)/C(n) tends to 2/3, against Conjecture 35 of Blažek, Dvořáková and Pelantová.
---
C(n) counts the distinct blocks of length n in an infinite sequence. r(n) counts them again when a block and its reversal count as one. A. Blažek, L. Dvořáková and E. Pelantová, "Generalized reflection complexity", arXiv:2610.14637 (2026), Section 6.3, state:

> Conjecture 35. If u is an aperiodic sequence such that L := lim r(n)/C(n) exists, then L = 1/2 or L = 1.

It is the aperiodic case of Conjecture 29 of J.-P. Allouche, J. M. Campbell, S. Li, J. Shallit and M. Stipulanti, "The reflection complexity of sequences over finite alphabets", arXiv:2406.09302 (2024), Theory Comput. Syst. 69 (2025).

Let x_i = 1 if i = k(k+1)/2 for some k ≥ 0, else 0. So x = 1101001000100001⋯. The gaps between the 1s are 0, 1, 2, 3, …, so x is not eventually periodic. We prove:

- C(n) = ⌊(n+1)²/4⌋ + 2 for n ≥ 2.
- r(n) = C(n) − (1 + n + M(n) − P(n))/2 for n ≥ 4. M(n) counts pairs (a, b) of non-negative integers with 2a + b ≤ n − 3 and a + 2b ≤ n − 3. P(n) = 1 + (n mod 2) + ⌊n/3⌋.

M(n) counts lattice points in a quadrilateral of area (n−3)²/6. So r(n) = n²/6 + O(n), C(n) = n²/4 + O(n), and the ratio tends to 2/3. The key fact: each gap length occurs once, so a block with three or more 1s has gaps k, k+1 in order, and its reversal is never a block. Sample values: C(2000) = 1,001,002 and r(2000) = 667,335.

The full proof of the two formulas is not in this note. A script compares both formulas with a brute-force count for 2 ≤ n ≤ 300. Two independent AI verifiers, one Opus and one Fable model run, checked each step of the proof, re-ran the counts with their own code up to n = 400 and at n = 2000, and agreed.

x is not recurrent: the block 11 occurs once. The conjecture is proved for primitive morphic sequences and for reversal-closed languages. A recurrent counterexample is still open for us.

Prior art. The literal Conjecture 29 also covers eventually periodic sequences. The lean4human repository ReflectionComplexityRatioLimit (PR #2, merged 2026-12-08) disproved that form with (011)^ω, the example of Remark 40 of the 2024 paper. For the aperiodic form we searched arXiv, Semantic Scholar citations, GitHub, MathOverflow, Math StackExchange, Zenodo and the web, and found nothing. We did not check Google Scholar, zbMATH or the journal text.

*Code: available on request.*
