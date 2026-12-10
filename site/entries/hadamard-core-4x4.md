---
title: The 12 test matrices of Crans, Fallat and Johnson decide the 4x4 Hadamard core
date: 2026-12-10
tags: maths
status: Audited
summary: A computer-assisted proof of Conjecture 6.1 of Crans, Fallat and Johnson (2001): 168 of the 170 coefficients of det(A∘B) have exact nonnegative decompositions, and the other 2 equal one expression with 19 positive terms.
---
A matrix is totally nonnegative (TN) if all its minors are at least 0. The Hadamard core is the set of TN matrices A such that the entrywise product A∘B is TN for every TN matrix B. Crans, Fallat and Johnson, "The Hadamard core of the totally nonnegative matrices", Linear Algebra Appl. 328 (2001) 203–222, p. 221, wrote:

> "Conjecture 6.1. Let A be a 4-by-4 totally nonnegative matrix. Then A is in the Hadamard core if and only if A ∘ Vi, A ∘ ViT, are totally nonnegative matrices, for i = 1, 2, ..., 6."

The rows of the test matrices are V1 = [1100; 1111; 1111; 1111], V2 = [1110; 1111; 1111; 1111], V3 = [1110; 1110; 1111; 1111], V4 = [1100; 1110; 1111; 1111], V5 = [1100; 1111; 1111; 0011] and V6 = [1100; 1100; 1111; 1111]. Fallat and Johnson's book (2011, p. 176–177) says that no characterization of the 4x4 Hadamard core is known. We find that the conjecture is true.

"Only if" holds because each Vi is TN. For "if", let A be TN and pass the 12 tests.

1. Each 3x3 condition of the paper's Theorem 3.4 is a submatrix of a test product. So only det(A∘B) is left.
2. Each of the 2,011 TN 0/1 matrices S of size 4 is a test, the all-ones matrix, has a zero p-by-q block with p + q ≥ 5 (1851 matrices, det(A∘S) = 0), or is block triangular (147 matrices, a product of two smaller minors). So det(A∘S) ≥ 0.
3. Write a totally positive B as L·D·U with 12 positive bidiagonal weights in L and U. Here L = E₄₃E₃₂E₂₁E₄₃E₃₂E₄₃, where E_ij is the identity plus one weight in position (i, j), and U uses the transposed factors in the reverse order. D factors out of the determinant. Then det(A∘(LU)) has 170 monomials in these weights.
4. 168 coefficients are exact nonnegative combinations of the det(A∘S) and of products of two smaller minors. The other 2 both equal c* = det A + det A[12|12]·det A[34|34] − det A[12|34]·det A[34|12], which has 19 terms, all positive, in the Whitney weights of A. Density of totally positive matrices completes the proof.

The 168 decompositions are in a certificate file. There is no human-readable write-up of these identities yet.

All steps use exact arithmetic. Two independent AI verifiers, one Opus and one Fable model run, re-ran the proof with their own code and agreed. Each checked the 168 decompositions as polynomial identities in the 16 entries of A.

Dwelle's Purdue PhD thesis (2007) proved the case where A has a zero on the tridiagonal part. We read only its abstract. We did not read Johnson, Smith and Tsatsomeros, "Matrix Positivity" (2020), which cites the paper, or MathSciNet. We searched the citers on OpenCitations and Semantic Scholar, arXiv, the web, GitHub and MathOverflow.

*Code: available on request.*
