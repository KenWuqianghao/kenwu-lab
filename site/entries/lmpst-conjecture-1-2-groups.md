---
title: Class-2 2-groups refute a conjecture on zeros of characters
date: 2026-12-10
tags: maths
status: Audited
summary: A class-2 group of order 1024 fails property H2 and one of order 2^15 fails H3, so both parts of Conjecture 1 of Lewis, Morotti, Pacifici, Sanus and Tong-Viet are false.
---

Lewis, Morotti, Pacifici, Sanus and Tong-Viet, arXiv:2409.14811 (2024), Algebr. Represent. Theory 28 (2025) 395-406, say that a finite group G satisfies H_k "if there exists a set C of conjugacy classes of G such that |C| ≤ k and every non-linear irreducible character of G vanishes on at least one class in C". Then:

> "Conjecture 1. Let G be a group. Then the following conclusions hold. (a) G satisfies H_3. (b) If G is solvable, then G satisfies H_2."

We quote arXiv v1. We did not read the journal text.

## The certificate

Let G_n have generators a_1, ..., a_n with a_i² = 1, where each commutator [a_i, a_j] is central of order 2 and the commutators are independent. G_n has class 2 and order 2^(n + n(n−1)/2), with G/Z(G) = F2^n and G' = Z(G).

- G_4 has order 1024, 184 classes and 168 non-linear irreducible characters. No pair of classes meets the zero set of all 168. G_4 is a 2-group, so it is solvable, and (b) is false.
- G_5 has order 32,768 and fails H3, so (a) is false.

Proof for all n ≥ 4. Let ψ be irreducible with central character λ, and put ω(x̄, ȳ) = λ([x, y]) on F2^n. Then ψ(g) ≠ 0 exactly when ḡ is in the radical of ω. Any k ≤ n − 2 classes have images that span a subspace U of dimension at most n − 2. Take independent linear forms f1, f2 that vanish on U. Then ω = f1 ∧ f2 is non-zero, its radical contains U, and its characters are non-linear and non-zero on all k classes. So G_n fails H_(n−2), and no fixed k works, even for 2-groups.

## How it was checked

Our script checks the group, every class pair of G_4 and every 3-dimensional subspace of F2^5, with exact arithmetic. Two independent AI verifiers, one Opus and one Fable model run, wrote their own code without the lemma above. Each computed an exact character table of G_4 from its own model of the group. For G_5, Opus used the tables of all 1023 quotients of order 64, and Fable used 155 explicit 2-dimensional representations. Both agreed.

## Limits and prior art

No theorem of the paper is contradicted: G_n satisfies H_(n−1). The smallest solvable group that fails H2 is not known. Velmurugan (arXiv:2505.10509) restates the conjecture as open. Searches of arXiv, GitHub and local indexes of AI-generated results found no earlier counterexample. We did not read the citing J. Algebra paper of Akhlaghi, Aziziheris and Madanha, and we did not check OpenAlex, Google Scholar, MathSciNet or zbMATH.

*Code: available on request.*
