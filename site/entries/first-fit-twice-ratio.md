---
title: First Fit run twice can use 7/5 of the optimal number of bins
date: 2026-12-10
tags: maths, optimization
status: Audited
summary: With bin size 18 and the list [1, 3, 5, 6, 4, 7, 10, 9] packed twice, k-times First Fit uses 7 bins where 5 are enough, so the conjectured ratio 1.375 fails for k = 2.
---
In k-times bin packing, each item of a list D must go into k different bins. The algorithm FF_k runs First Fit over D, k times in a row. Each copy goes into the earliest bin where it fits and that holds no copy of the same item. Baghel, Ravsky and Segal-Halevi, "k-times bin packing and its application to fair electricity distribution", SAGT 2024 (full version arXiv:2311.16742), and arXiv:2605.12812 v1, Section 5.1, wrote:

> "Based on the example for which we have achieved a ratio of 1.375 and the simulation of the algorithm on different datasets, we conjecture that for k > 1 the absolute approximation ratio for FFk is 1.375."

It is an unlabelled "we conjecture". Section 8.1 of arXiv:2605.12812 tests it as FF_k ≤ 1.375·OPT.

Take bin size 18, D = [1, 3, 5, 6, 4, 7, 10, 9] and k = 2. FF_2 makes 7 bins:

[1, 3, 5, 6], [4, 7, 1, 3], [10, 5], [9, 6], [4, 7], [10], [9]

Five full bins hold both copies of each item, each copy in a different bin:

{5, 4, 9}, {3, 6, 9}, {1, 7, 10}, {1, 7, 10}, {3, 5, 6, 4}

The total size is 90 = 5 × 18, so OPT = 5, and 7/5 = 1.4 > 1.375. In the second pass, the 1 and the 3 fill the bin that holds 4 and 7, so the second copies of 4 and 7 open a new bin.

The check is exact. Two independent AI verifiers, one Opus and one Fable model run, wrote their own FF_k code. Each reproduced the paper's 1.375 example (11 bins against 8), then confirmed the certificate. They agreed.

The case k ≥ 3 is open. Short searches found at most 4/3 for k = 3 and 5/4 for k = 4. For large OPT we computed a family (bin size 1000, sizes 136, 355, 494, 506, 509, each t times, listed in this order: all items of size 136 first, then 355, 494, 506 and 509) with FF_2 > 1.375·OPT for each t from 5 to 120, and FF_2 = (79/56)·OPT when 14 divides t. This is computed, not proved for all t. In 200,000 random lists that pack perfectly, like the paper's simulations, the Fable run found no ratio above 1.375. Section 9 of arXiv:2605.12812 calls 1.375 a "conjectured lower bound".

We did not read the SAGT proceedings text. We checked the arXiv versions, the Semantic Scholar citers, the web and GitHub, but not Google Scholar. The follow-up arXiv:2607.10731 treats only First Fit Decreasing.

*Code: available on request.*
