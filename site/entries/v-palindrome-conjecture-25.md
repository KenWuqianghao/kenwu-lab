---
title: The number 4999999999999999 refutes Conjecture 25 on v-palindromes
date: 2026-12-10
tags: maths
status: Audited
summary: n = 4999999999999999 reverses to 2 · 4999999999999997, and 4999999999999997 is prime, so v(rev(n)) = 2 + 4999999999999997 = n, against Conjecture 25, which says only 49 does this.
---
Write n as p₁^e₁ ⋯ p_s^e_s · q₁ ⋯ q_t with distinct primes and each e_i ≥ 2. Then v(n) is the sum of all p_i + e_i plus the sum of all q_j. r₁₀(n) reverses the decimal digits of n. C. Bispels, M. Boran, S. J. Miller, E. Sosis and D. Tsai, "v-Palindromes: An Analogy to the Palindromes", arXiv:2405.05267 (2024), Section 6.1, state:

> Conjecture 25. The only positive integer n such that n ≠ r₁₀(n) and n = v(r(n)) is 49.

The same text is Conjecture 6.3 in PUMP J. Undergrad. Res. 7 (2024).

The statement is false. Take n = 4999999999999999 = 5 · 10¹⁵ − 1.

- r₁₀(n) = 9999999999999994 = 2 · 4999999999999997.
- 4999999999999997 is prime. Pratt certificate: 4999999999999997 − 1 = 2² · 1249999999999999 (witness 2), and 1249999999999999 − 1 = 2 · 3 · 13² · 29 · 1667 · 4999 · 5101 (witness 3).
- So v(r₁₀(n)) = 2 + 4999999999999997 = n, and n ≠ r₁₀(n).

A computer-assisted argument, not published here, also indicates that all solutions are n = 5 · 10^k − 1 with k ≥ 1 and 5 · 10^k − 3 prime; k = 1 gives 49. Below 10³⁰⁰, k = 1, 15, 41, 64, 131, 138, 192, 287 (OEIS A103003). One step uses a finite carry automaton for all digit counts and has no hand proof. Readers cannot check this part from the note; the disproof does not depend on it.

We proved primality by deterministic Miller-Rabin, Pratt certificates and trial division up to 70,710,678. Two independent AI verifiers, one Opus and one Fable model run, re-ran the check and the all-solutions argument with their own code and agreed. For k ≥ 41 the primality rests on ECPP certificates that are not published here and that no verifier re-checked. This list also does not affect the disproof.

Prior art. Math StackExchange question 3640225 (2020) asks which x satisfy x = sopfr(reverse(x)). It lists 4999999999999999 and the family 5 · 10^k − 1 with 5 · 10^k − 3 prime, for which sopfr and v agree. It does not mention Conjecture 25. arXiv:2307.00770 (Boran, Choi, Miller, Purice and Tsai), Theorem 1.2, uses the same identity v(r(p)) = p for primes p = 5 · 10^m − 1. Our n is composite (17737 · 281896600327), so that theorem does not cover it. We did not read Tsai's 2018 Sūgaku Seminar note, the origin of the conjecture, or check Google Scholar or zbMATH.

*Code: available on request.*
