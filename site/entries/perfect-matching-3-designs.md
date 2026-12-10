---
title: A 3-design of perfect matchings of K16 answers a question of Bamberg and Klawuhn
date: 2026-12-10
tags: maths
status: Audited
summary: 26 orbits of PSL(2,7) ≀ S2 give 135,135 perfect matchings of K16 that contain every set of 3 disjoint edges exactly 63 times, a non-trivial (5,1,1,1)-factorisation.
---

J. Bamberg and L. Klawuhn, "On the association scheme of perfect matchings and their designs", arXiv:2507.00813 (2025), Algebraic Combinatorics 9(3) (2026) 789-809, list open questions in Section 6. Question (3) is:

> "(3) Can we construct any non-trivial (n − 3, 1, 1, 1)-factorisation?"

By their Definition 4.1, a set D of perfect matchings of K2n is such a factorisation if every set of 3 pairwise disjoint edges lies in the same number c > 0 of members of D. So D is a 3-design of perfect matchings. The paper does not define "non-trivial". We read it as "D is not the set of all perfect matchings", as in Klawuhn's thesis (Paderborn 2026). Kiermaier and Klawuhn (arXiv:2608.14437, Section 7) write: "No constructions of nontrivial t-designs with t ≥ 3 are currently known."

## The certificate

The points are 0 to 15. G = PSL(2,7) ≀ S2 has order 56,448. Three generators act on {0..7} as x → x+1, x → −1/x and x → 4x on GF(7) ∪ {∞ = 7}. The fourth swaps i and i+8. As image lists of 0..15:

```
1 2 3 4 5 6 0 7 8 9 10 11 12 13 14 15
7 6 3 2 5 4 1 0 8 9 10 11 12 13 14 15
0 4 1 5 2 6 3 7 8 9 10 11 12 13 14 15
8 9 10 11 12 13 14 15 0 1 2 3 4 5 6 7
```

D is the union of the G-orbits of these 26 perfect matchings:

```
0-1 2-3 4-5 6-7 8-9 10-11 12-14 13-15   0-1 2-3 4-5 6-7 8-9 10-12 11-13 14-15
0-1 2-3 4-5 6-7 8-9 10-13 11-12 14-15   0-1 2-3 4-6 5-7 8-9 10-11 12-14 13-15
0-1 2-3 4-6 5-7 8-9 10-12 11-14 13-15   0-1 2-3 4-6 5-7 8-9 10-13 11-15 12-14
0-1 2-3 4-8 5-9 6-10 7-15 11-12 13-14   0-1 2-3 4-8 5-9 6-10 7-15 11-13 12-14
0-1 2-4 3-5 6-7 8-9 10-12 11-14 13-15   0-1 2-4 3-5 6-7 8-9 10-13 11-12 14-15
0-1 2-4 3-5 6-7 8-9 10-13 11-15 12-14   0-1 2-4 3-6 5-7 8-9 10-13 11-12 14-15
0-1 2-4 3-8 5-9 6-10 7-12 11-14 13-15   0-1 2-4 3-8 5-9 6-10 7-13 11-14 12-15
0-1 2-4 3-8 5-9 6-10 7-13 11-15 12-14   0-1 2-5 3-4 6-7 8-9 10-13 11-15 12-14
0-1 2-5 3-8 4-9 6-11 7-15 10-14 12-13   0-1 2-6 3-8 4-9 5-11 7-12 10-13 14-15
0-1 2-6 3-8 4-9 5-11 7-12 10-14 13-15   0-1 2-8 3-9 4-10 5-11 6-12 7-15 13-14
0-1 2-8 3-9 4-11 5-10 6-15 7-12 13-14   0-1 2-8 3-9 4-11 5-12 6-10 7-14 13-15
0-8 1-9 2-10 3-11 4-12 5-13 6-14 7-15   0-8 1-9 2-10 3-11 4-12 5-13 6-15 7-14
0-8 1-9 2-10 3-11 4-13 5-15 6-12 7-14   0-8 1-9 2-11 3-10 4-15 5-14 6-13 7-12
```

|D| = 135,135, which is 1/15 of the 2,027,025 perfect matchings of K16. Each of the 120,120 sets of 3 disjoint edges lies in exactly 63 members of D. A second example uses 2^4:A7 (order 40,320) acting on F2^4. It has 9 orbits, |D| = 154,440 and index 72.

## How it was checked

A Kramer-Mesner search with CP-SAT found D. Exact counting confirms both designs. Two independent AI verifiers, one Opus and one Fable model run, expanded D from the generators with their own code. Both counted all 120,120 triples, got 63 and 72 everywhere, and confirmed the group orders.

## Limits and prior art

The answer depends on the reading of "non-trivial". The index-1 case (|D| = 2,145 at n = 8) is still open. Searches of arXiv, GitHub and local indexes of AI-generated results found no earlier t ≥ 3 design. Alspach and Heinrich (1990) note that designs with repeated matchings exist, but Definition 4.1 needs a set. We did not check Google Scholar, MathSciNet, zbMATH, three citing works in full, or unpublished Kramer-Mesner work at Bayreuth.

*Code: available on request.*
