---
title: The answer to Candy Nim Question 10.2 is no
date: 2026-12-10
tags: maths, games
status: Audited
summary: For G = [12, 20, 24] the value is V(G) = 38, the only split of 12 is 4 + 8, and V([4, 8, 20, 24]) = 36, so no split of the smallest pile keeps the value.
---
Candy Nim is Nim in which each player also collects as many candies (stones) as possible. Winning comes before candies. In a P-position the winner, Windsor, must make winning Nim moves, and the loser, Luca, chooses her moves to collect candies. The value V(G) is Luca's candies minus Windsor's candies under optimal play.

Mani, Nelakanti, Rubinstein-Salzedo and Tholen, "P play in Candy Nim", Games of No Chance 6 (MSRI Publ. 71, 2025), pp. 405–431, p. 430, wrote:

> "Question 10.2. Suppose G = [a, b, c] with a < b < c. Then for some j > 1, do there exist a1, ..., aj with a = a1 + ··· + aj = a1 ⊕ ··· ⊕ aj such that the game H = [a1, a2, ..., aj, b, c] satisfies V(H) ≥ V(G)?"

The same authors stated it as Conjecture 7.2 of arXiv:1805.07019v1 (2018). We read it with each part positive, G a P-position, and a not a power of 2. With zero parts the answer is trivially yes. When a is a power of 2, no split exists.

Take G = [12, 20, 24]. Then 12 ⊕ 20 ⊕ 24 = 0 and V(G) = 38. In binary 12 = 1100, so the only split is 12 = 4 + 8. For H = [4, 8, 20, 24], V(H) = 36 < 38. The paper's Remark 10.3 showed only that one fixed split can lose (V([31, 42, 53]) = 96, against 94 after a split). Here no split works.

The values are exact minimax computations. Our solver reproduces the paper's values V([1, 5, 16, 20]) = 28, V([1, 2, 4, 7]) = 8, V([3, 4, 7]) = 6 and V([31, 42, 53]) = 96. Two independent AI verifiers, one Opus and one Fable model run, wrote their own solvers and got 38 and 36. The Opus run also got these values with the authors' program (CandyNimAmount.py, github.com/nmani2/candynim). The Fable run found that [12, 20, 24] is the only counterexample with c ≤ 40. The Opus run found [24, 40, 48] and [24, 41, 49] with c ≤ 56.

One counterexample shows only that the general statement fails. The case a = 2ᵏ − 1, which extends the paper's Proposition 10.1 for a = 3, is not settled. We checked arXiv (v1 only), the authors' repository (no change since 2019), the one OpenAlex citer (on another topic) and GitHub. MathOverflow and Math StackExchange have no post on Candy Nim. We did not check Google Scholar or zbMATH.

*Code: available on request.*
