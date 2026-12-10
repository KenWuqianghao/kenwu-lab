---
title: A vertex of the Steiner polytope P_CM(5,4) that no {1,2} cost makes optimal
date: 2026-12-10
tags: maths, optimization
status: Audited
summary: The vertex x15 = x52 = x53 = x54 = 2/3, x25 = x14 = x43 = x32 = 1/3 of P_CM(5,4) equals 2/3·B + 1/3·P + 1/3·e25 for two feasible trees B and P, so none of the 1,024 {1,2} costs makes it optimal.
---
Bernardelli, Vercesi, Gualandi, Mastrolilli and Gambardella, "Lower bounds for the integrality gap of the bi-directed cut formulation of the Steiner Tree Problem", arXiv:2405.13773v4 (2025), Section 6, wrote (v3 has the same words; v1 and v2 state it in slightly different words):

> "we conjecture that our OTC procedure, without the restriction on connectedness and the bound on the number of edges, is exhaustive and, hence, every vertex of P_CM(n,t) can be obtained as an optimal solution of a {1,2}-cost instance."

P_CM(n,t) (eq. 15) has arc variables x_ij on the complete directed graph with n nodes, root 1 and terminals 1 to t. It has cut constraints, no flow into the root, in-flow at most 1, twice the in-flow at most the out-flow at Steiner nodes, and 0 ≤ x ≤ 1. An edge e = {i, j} with cost c_e adds c_e·(x_ij + x_ji).

In P_CM(5,4), node 5 is the Steiner node. Set x_15 = x_52 = x_53 = x_54 = 2/3, x_25 = x_14 = x_43 = x_32 = 1/3 and all other arcs to 0. This x is a vertex: 24 tight constraints have rank 20, the number of arcs. Let B be the star 1→5→{2,3,4} and P the path 1→4→3→2, both feasible integer points. Arc by arc, x = 2/3·B + 1/3·P + 1/3·e_25. So c·x = 2/3·c·B + 1/3·c·P + c_25/3, which is more than min(c·B, c·P) when c_25 > 0. No {1,2} cost makes x optimal, not even with a tie. Six of the 44 vertices of P_CM(5,4) fail in this way, one orbit under permutations of terminals 2, 3, 4. The count 44 agrees with Table 1 of the paper.

The check is exact over all 1,024 cost vectors. Two independent AI verifiers, one Opus and one Fable model run, built P_CM(5,4) with their own code, found 44 vertices, and confirmed the vertex, the identity and the 1,024 costs. They agreed.

The vertex is degenerate. It is optimal only when c_25 = 0, which the paper's Gap LP allows, so Table 1 counts it as optimal. Its integrality gap is 1, so it changes no gap result. The caption of Table 1 says that the CM polytope has no vertex that cannot be optimal for a metric cost, and Section 1 defines metric costs as positive between distinct nodes. Every cost with c_25 > 0 makes x non-optimal, so this vertex contradicts that caption. The count of 44 optimal vertices is correct for the Gap LP, which allows c_25 = 0. The conjecture is false as stated. The version for vertices that are optimal for some positive metric cost is open. We found no failure of it at n ≤ 5 or in samples at n = 6 and 7.

We checked arXiv v1 to v4, the Optimization Online copy, the one Semantic Scholar citer (arXiv:2511.05045), Crossref, the web and GitHub, but not Google Scholar.

*Code: available on request.*
