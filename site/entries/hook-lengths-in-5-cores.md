---
title: Both inequalities of a 2026 conjecture on hook lengths in 5-cores fail
date: 2026-12-10
tags: maths
status: Audited
summary: The 5-cores of 93 have 382 hooks of length 1 and 384 of length 3, and the 5-cores of 793 have 9,732 hooks of length 3 and 9,746 of length 6, so both inequalities of Conjecture 1.5 fail.
---
A partition is a 5-core if none of its hook lengths is divisible by 5. N. D. Baruah, H. Das, P. J. Mahanta and M. P. Saikia, "Hook Length Biases in t-Core Partitions", arXiv:2603.10140 (2026), Section 1, write: "Let `a_{t,k}(n)` count the hooks with length k in all the t-core partitions of n." Then:

> Conjecture 1.5. For all n ≥ 0, we have `a_{5,1}(n) ≥ a_{5,3}(n) ≥ a_{5,6}(n)`.

The text is the same in v1 and v2 (2026-03-12), the latest version.

Both inequalities fail.

- n = 93 has 46 5-cores. Over them, `a_{5,1}(93) = 382` and `a_{5,3}(93) = 384`, so the left inequality fails.
- n = 793 has 396 5-cores. Over them, `a_{5,3}(793) = 9,732` and `a_{5,6}(793) = 9,746`, so the right inequality fails.

The 5-cores of n depend only on n, so anyone can rebuild them. A hook length is arm + leg + 1. The number of 5-cores of n is the sum over d dividing n+1 of (d/5)·(n+1)/d, with (d/5) the Legendre symbol (Garvan, Kim and Stanton). This gives 46 and 396. To list them, use the bijection of the same paper: 5-cores of n correspond to integer vectors (m₀, …, m₄) with sum 0 and (5/2)·(m₀² + ⋯ + m₄²) + (0·m₀ + 1·m₁ + ⋯ + 4·m₄) = n. A short search over these vectors gives exactly 46 and 396 solutions.

We built the 5-cores from the 5-runner abacus. The count agrees with the formula and with the generating function `∏ (1−q^(5j))^5 / (1−q^j)`. For n = 93, a brute force over all 82,010,177 partitions of 93 gave the same 46 partitions. All counts are exact. Two independent AI verifiers, one Opus and one Fable model run, re-ran both cases with their own code and agreed. They also reproduced four small values from the paper, so our reading of the definition is the paper's.

Up to n = 20,000 the left inequality fails at 162 values of n. The first are 93, 213 and 445. Up to n = 20,000 the right inequality fails at 11 values of n. We did not look for an infinite family.

We searched arXiv, Semantic Scholar and OpenAlex citations (none), GitHub, MathOverflow, Math StackExchange, Zenodo and the web, and found no earlier report. We did not check Google Scholar, MathSciNet or zbMATH. Apart from n = 93, the brute-force comparison with the abacus method covered every n ≤ 48. For n = 793, completeness rests on the abacus, the formula and the generating function, which agree.

*Code: available on request.*
