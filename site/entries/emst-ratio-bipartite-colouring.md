---
title: A bipartite colouring is not a 1.5-approximation of the maximum EMST ratio
date: 2026-12-10
tags: maths, optimization
status: Audited
summary: On 27 triangular-lattice points the bipartite colouring has EMST ratio (24+√3)/26 and colouring the 3 arm tips gives (23+2√61)/26, which is 1.50087 times larger.
---

A. Jabal Ameli, F. Motiei and M. Saghafian, "On the MST-ratio: Theoretical Bounds and Complexity of Finding the Maximum", arXiv:2409.11079v3 (2025), Section 3, state:

> "Conjecture 2. For every point set in R2, the EMST-ratio for any bipartite coloring is a (1.5)-approximation for the maximum EMST-ratio."

For red points R and blue points B, the EMST ratio is (|EMST(R)| + |EMST(B)|) / |EMST(R ∪ B)|. A bipartite colouring takes one Euclidean minimum spanning tree and colours it so that every tree edge joins red and blue.

## The certificate

Map the lattice point (a, b) to (a + b/2, b√3/2). Let the arm A be {(i, 0) : 0 ≤ i ≤ 5} ∪ {(i, 1) : −1 ≤ i ≤ 4}, and let f(a, b) = (1 − a − b, a), a rotation by 120°. P = A ∪ f(A) ∪ f²(A) has 27 points: three zigzag arms joined at a unit triangle. |EMST(P)| = 26.

- The bipartite colouring c has red = {(−3,4), (−2,3), (−1,2), (0,−4), (0,1), (1,−4), (1,−3), (1,−2), (1,−1), (1,0), (2,0), (3,0), (4,0)}. The sum is 24 + √3, a ratio of 0.98969.
- Colour only the 3 arm tips (5,0), (−4,5) and (0,−4) red. They are pairwise √61 apart, so the sum is 23 + 2√61, a ratio of 1.48540.

The quotient is 1.50087 > 1.5. Exactly, 2(23 + 2√61) > 3(24 + √3) is 4√61 − 3√3 > 26, and squaring twice gives 273² = 74,529 > 3·156² = 73,008.

P has ties among its spanning trees. A copy with each point moved by less than 2·10⁻⁵ to integer coordinates (scale 10⁸) has a unique EMST, so c is its only bipartite colouring. Its quotient is 1.500856. For arm lengths l = 5 to 40 the quotient is (6l − 7 + 2√(3l² − 3l + 1)) / (6l − 6 + √3), which tends to 1 + 1/√3 ≈ 1.577.

## How it was checked

Our script runs Kruskal on exact integer squared distances and compares the sums with rigorous interval arithmetic. Two independent AI verifiers, one Opus and one Fable model run, checked both instances with their own code and agreed.

## Limits and prior art

We did not read the WALCOM 2026 version or the four citing works that OpenAlex lists, and we did not check Google Scholar. Semantic Scholar lists one citing paper, on a different question. Searches of arXiv, GitHub and local indexes of AI-generated results found no counterexample. We do not know if 27 points is the minimum.

*Code: available on request.*
