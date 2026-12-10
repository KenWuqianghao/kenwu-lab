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

P has ties among its spanning trees. The copy below moves each point by less than 2·10⁻⁵ (integer coordinates, scale 10⁸, points in the lexicographic order of their lattice coordinates). It has a unique EMST, so c is its only bipartite colouring. In this copy c is red at indices 3, 5, 7, 8, 13, 14, 15, 16, 17, 18, 20, 22, 24, the tips are 1, 8, 26, and the quotient is 1.500856.

```
(-199999000, 346411162) (-149999000, 433013702) (-149999000, 259808621) (-100001000, 346411162) (-99999000, 173206081) (-50001000, 259808621) (-49999000, 86603540) (-1000, 173206081) (-200001000, -346409162) (-149999000, -259808621) (-99999000, -173204081) (-49999000, -86601540) (1000, -155) (49999000, 86603540) (-99999268, -346409162) (-50001000, -259806621) (-1000, -173204081) (49999000, -86601540) (99999000, -155) (149999000, 86603540) (200001000, 1000) (250001000, 86601540) (300001000, 1000) (350000268, 86601540) (400001000, 1000) (450001000, 86603231) (500001000, -1000)
```

## How it was checked

Our script runs Kruskal on exact integer squared distances and compares the sums with rigorous interval arithmetic. Two independent AI verifiers, one Opus and one Fable model run, checked both instances with their own code and agreed.

## Limits and prior art

We did not read the WALCOM 2026 version or the four citing works that OpenAlex lists, and we did not check Google Scholar. Semantic Scholar lists one citing paper, on a different question. Searches of arXiv, GitHub and local indexes of AI-generated results found no counterexample. We do not know if 27 points is the minimum.

*Code: available on request.*
