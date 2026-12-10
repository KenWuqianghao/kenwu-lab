---
title: The minimum rank of strict powers of a tree is not monotone
date: 2026-12-10
tags: maths
status: Audited
summary: An 11-vertex tree T has mr(T^(2)) = 5 and mr(T^(3)) = 6, and a 7-vertex tree has mr 4 for both powers, so AIM 2006 Conjecture 0.29 is false.
---

The source is the AIM workshop report "Spectra of families of matrices described by graphs, digraphs, and sign patterns" (Palo Alto, October 2006). It is not a refereed paper. Definition 0.18 joins u and v in G^j "if and only if there is a walk of length j from u to v". Then:

> "Conjecture 0.29. If T ≠ K_{1,n−1}, then mr(T^3) ≤ mr(T^2) − 1."

> "Question 0.30. Is it the case that for each tree T ≠ K_{1,n−1}, the sequence mr(T^j) decreases strictly until it hits its limit of 2?"

The walks have length exactly j (the strict power T^(j)). The report's Theorem 0.22 is true only under this reading. As printed, Conjecture 0.29 already fails for P4, where both powers have mr 2, so the intended statement must exclude that limit. Our trees are far above it.

DeAlba et al., Electron. J. Linear Algebra 23 (2012) 151-163, write in their closing discussion (p. 162): "It may be interesting to investigate the monotonicity, or lack thereof, of the sequence mr(T^(k)) when T ≠ S_n is a tree."

## The certificates

T7 has edges 4-0, 0-5, 5-1, 1-6, 6-2, 6-3. For j = 1 to 4, mr(T7^(j)) = 5, 4, 4, 2. T7^(2) is a paw plus a path P3, with zero forcing number Z = 3 and a rank-4 clique-cover matrix. Its edges are 0-1, 1-2, 1-3, 2-3, 4-5, 5-6. The set {0, 2, 4} forces: 0→1, 4→5, 5→6, 1→3. No set of 2 vertices forces. T7^(3) is K3,4 minus the edges 4-2 and 4-3, with Z = 3. The set {0, 2, 5} forces: 2→6, 0→4, 4→1, 5→3. No set of 2 vertices forces. So both powers have mr ≥ 7 − 3 = 4. The Gram matrix of 0..3 = e1..e4, 4 = (1,1,0,0), 5 = (1,−1,1,1), 6 = (1,−1,−1,−1) has its pattern and rank 4. So Conjecture 0.29 fails, and the answer to Question 0.30 is no.

T11 has edges 0-1, 1-2, 2-3, 2-4, 0-5, 5-6, 6-7, 6-8, 0-9, 9-10, and mr(T11) = 7. T11^(2) is the star 0-{2,6,10} plus the triangles {1,5,9}, {1,3,4} and {5,7,8}. Clique blocks plus the star matrix give rank 5, and Z = 6, so mr = 5. For T11^(3), the set {0, 1, 3, 5, 7} forces and no set of 4 vertices forces, so Z = 5 and mr ≥ 11 − 5 = 6. Its adjacency matrix has rank 6. The rank goes up, so the sequence is not monotone. This answers the 2012 remark.

## How it was checked

Our scripts use exact rational arithmetic and the bound M ≤ Z. Two independent AI verifiers, one Opus and one Fable model run, wrote their own code and agreed on both trees. Opus confirmed mr(T11^(3)) ≥ 6 and Fable confirmed equality.

## Limits and prior art

11 vertices is not proved minimal. We did not study the usual power (distance at most j). Semantic Scholar, Crossref, arXiv, GitHub and local indexes of AI-generated results gave no earlier disproof. We did not check Google Scholar, MathSciNet, zbMATH, OpenAlex or theses.

*Code: available on request.*
