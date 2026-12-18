# Partition pairs into distinct parts modulo powers of 2: a proof of a conjecture of Tang

Let Q₂(n) be the number of pairs of partitions of n into distinct parts: ∑ Q₂(n) qⁿ = ∏ (1+qᵐ)². D. Tang ([Contrib. Discrete Math. 20 (2) (2025)](https://doi.org/10.55016/ojs/cdm.v20i2.77692)) proved, for each prime 5 ≤ p ≤ 103 with a constant c_p and a modulus 2^m,

∑ Q₂(pn + (p²−1)/12) qⁿ ≡ c_p ∑ Q₂(n) q^{pn} (mod 2^m),

asked whether there is a formula for c_p, and stated (Section 5):

> Conjecture 5.2. Let p ≥ 5 be a prime number such that p ≢ 1 (mod 12). Then (5.3) ∑ Q₂(pn + (p²−1)/12) qⁿ ≡ c_p ∑ Q₂(n) q^{pn} (mod 16), where c_p is an odd positive integer depending on p.

**Result.**

- **The conjecture is true.** For every prime p ≥ 5 the congruence holds modulo 2^{p′−1}, where p′ is the residue of p modulo 12, for each c_p with p·c_p ≡ −1. The modulus is 16, 64 or 1024 for p ≡ 5, 7 or 11 (mod 12).
- **The formula for c_p** is c_p ≡ −1/p modulo 2^{p′−1}.
- **The source is an exact identity.** With g = η(2τ)²/η(τ)² and t = g¹², the operator p·a(pN) + a(N/p) on the coefficients of g gives g^{p′}·R(t), where R is a polynomial whose coefficient of tʲ is divisible by 2^{12j+p′−1}.
- As a consequence, Conjectures 6.1-6.3 of Baruah, Das, Saikia and Sarma ([arXiv:2609.37920](https://arxiv.org/abs/2609.37920)) on the Andrews–Uncu function are true.

**What was known.** Tang's Theorem 1.6 gives the 25 primes p ≤ 103. Modulo 4 the result is due to C. Ray ([doi:10.1142/S1793042123500288](https://doi.org/10.1142/S1793042123500288)). The method is that of Newman, Atkin, and Garvan and Morrow; we did not read Newman's 1959 paper, which can contain the identity as a special case. We do not claim that 2^{p′−1} is the best modulus: for 10 primes p ≤ 103 with p ≢ 1 (mod 12), Tang's modulus is larger. For p ≡ 1 (mod 12) the modulus 2^{p′−1} is 1, so the statement gives no information there.

Computer-assisted; not yet reviewed by experts. The proof is by hand and cites three standard facts (the eta transformation, the Gordon–Hughes–Newman theorem, and the constancy of modular functions of weight 0 without poles). A program checks the identity for p ≤ 103 and the congruences on 20000 coefficients.

[Read the paper](paper/paper.pdf) · [LaTeX source](paper/paper.tex)

## Abstract

Let Q_2(n) be the number of partition pairs of n into distinct parts. Tang (2025) proved that Σ Q_2(pn+(p²−1)/12) qⁿ ≡ c_p Σ Q_2(n) q^{pn} (mod 2^m) for 25 triples (p, c_p, m) with 5 ≤ p ≤ 103, asked for a formula for c_p, and conjectured the congruence modulo 16 for every prime p ≥ 5 with p ≢ 1 (mod 12). We prove this conjecture. More precisely, if p′ ∈ {1, 5, 7, 11} is the residue of p modulo 12, then the congruence holds modulo 2^{p′−1} for every integer c_p with p c_p ≡ −1 (mod 2^{p′−1}). The proof is an exact identity: a Hecke-type operator applied to η(2τ)²/η(τ)² gives the p′-th power of this function times a polynomial in the Hauptmodul η(2τ)²⁴/η(τ)²⁴ of Γ₀(2), and the Fricke involution controls the powers of 2 in its coefficients. The method is that of Newman, Atkin, and Garvan and Morrow. As a consequence, Conjectures 6.1–6.3 of Baruah, Das, Saikia and Sarma (2026) on the Andrews–Uncu function EO_u(n) hold for all primes p ≡ 3 (mod 4), p > 3. This work has not been reviewed by experts. The proofs, the computations and the text were produced by AI models (from Anthropic), working under the author's direction.

## Check it

From this folder, with Python 3.8 or later and no packages:

```sh
python3 -I checks/check.py     # about 5 seconds, exact integer arithmetic
bash checks/ci.sh
```

The last line of `check.py` must be `PASS`. [checks/README.md](checks/README.md) explains each step.

## Credits

The conjecture, the question on c_p and the 25 primes p ≤ 103: D. Tang. The case modulo 4: C. Ray. Conjectures 6.1-6.3: N. D. Baruah, H. Das, M. P. Saikia and A. Sarma. The method: M. Newman, A. O. L. Atkin, F. G. Garvan and C. Morrow. Apache-2.0 (see the repository's LICENSE); [THIRD_PARTY.md](THIRD_PARTY.md) lists the third-party material.

## Cite

```bibtex
@misc{WuTangDistinctPartitionPairs2026,
  author       = {Wu, Qianghao},
  title        = {{Partition pairs into distinct parts modulo powers of 2: a proof of a conjecture of Tang}},
  year         = {2026},
  howpublished = {\url{https://github.com/KenWuqianghao/kenwu-lab/tree/main/results/tang-distinct-partition-pairs}}
}
```

Archived on Zenodo: [doi:10.5281/zenodo.25368013](https://doi.org/10.5281/zenodo.25368013)
