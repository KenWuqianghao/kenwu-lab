# Changelog

Each result is versioned on its own and tagged `<slug>-vN`.

## regular-graph-designs-block-size-two v1 (2026-12-29)

- Among all (m+1)-regular simple graphs on 2m vertices, K_{m−1,m+1} with a Hamilton cycle on the larger part is the only graph with the most spanning trees, also after x copies of the complete graph are added, for every integer x ≥ 0. It is also the only best one for the average variance (A-criterion). Cakiroglu credits this conjecture to Bagchi and Cheng (1993), a paper that we could not read. For each m and all large x it already followed from a theorem of Saegusa (2008); the new part is every x ≥ 0.
- Zenodo: [10.5281/zenodo.25756300](https://doi.org/10.5281/zenodo.25756300)

## edge-labelling-rotation-systems v1 (2026-12-28)

- Two conjectures of Korzhik on Archdeacon's problem list (2003) are false: a one-face embedding of K_6 does not come from a labelling of the edges, and it refutes both (with “maximal” read as maximum genus). For connected graphs with n vertices and average degree at least 14, less than ½(44/45)^n of the maximum genus embeddings come from a labelling. If the maximum degree is 3, every embedding does.
- Zenodo: [10.5281/zenodo.25727027](https://doi.org/10.5281/zenodo.25727027)

## equidistant-dimension-counterexamples v1 (2026-12-28)

- Two conjectures of González, Hernando and Mora (2021) are false. A graph with 13 vertices has metric dimension 3, equidistant dimension 3 and doubly resolving number 7, so ψ ≤ dim + eqdim fails; the gap is unbounded, and the coefficient 2 in the proved bound ψ ≤ dim + 2 eqdim cannot be made smaller. A tree with 9 vertices has equidistant dimension 6, and the path with 9 vertices has 5, so paths do not maximize the equidistant dimension of trees.
- Zenodo: [10.5281/zenodo.25726973](https://doi.org/10.5281/zenodo.25726973)

## reflection-complexity-ratio v1 (2026-12-18)

- Every real L in [1/2, 1] is the limit of r(n)/C(n) for a recurrent aperiodic binary sequence, which answers the two points that Z. He's refutation of Conjecture 35 of Blažek, Dvořáková and Pelantová left open; for the characteristic sequence of the triangular numbers C(n) = ⌊(n+1)²/4⌋ + 2, r(n) = ⌊(n²+2n+15)/6⌋ and the limit is 2/3; every rational L also occurs for a 5-automatic sequence. The first two results are proved in Lean.
- Zenodo: [10.5281/zenodo.25370276](https://doi.org/10.5281/zenodo.25370276)

## hadamard-core-zero-one-tests v1 (2026-12-18)

- A proof of Conjecture 6.1 of Crans, Fallat and Johnson (2001): twelve zero-one matrices decide the Hadamard core of the 4-by-4 totally nonnegative matrices. The proof expands det(A∘B) in Kazhdan-Lusztig immanants. It also gives finite zero-one test sets for all m-by-n matrices with min(m,n) ≤ 5, and a sharper Oppenheim inequality. A Lean 4 proof checks the conjecture.
- Zenodo: [10.5281/zenodo.25370232](https://doi.org/10.5281/zenodo.25370232)

## doubly-nonnegative-critical-exponent v1 (2026-12-18)

- Johnson, Lins and Walch (2011) suggested that a positive semidefinite matrix with nonnegative entries and k distinct eigenvalues has critical exponent at most k−2. This is false for every k ≥ 4. For matrices of order k+1 the supremum is exactly k−1. A 5×5 integer matrix A = M² with A^(5/2) = M⁵ shows the case k = 4.
- Zenodo: [10.5281/zenodo.25370169](https://doi.org/10.5281/zenodo.25370169)

## nilpotent-lie-commuting-pairs v1 (2026-12-18)

- Mann's Question L (1999) asks if the number of commuting pairs in a finite nilpotent Lie algebra L is always divisible by |L|. The answer is no for every characteristic p: there are examples of class p+2, the smallest with 7 dimensions over F_2 and 2368 = 18.5·128 pairs. For class at most p+1 the answer is yes, so the bound is sharp for every p.
- Zenodo: [10.5281/zenodo.25370132](https://doi.org/10.5281/zenodo.25370132)

## dispersable-vertex-transitive v1 (2026-12-18)

- Two conjectures on book embeddings whose pages are matchings are false: bipartite vertex-transitive graphs do not always need only Δ pages, and nonbipartite ones do not always need only Δ+1. In both classes the number of extra pages is unbounded (proof by hand, with a small computed check). Small examples: a 12-regular bipartite graph with 30 vertices, and K_{3,3,3,3,3}, which needs 14 pages.
- Zenodo: [10.5281/zenodo.25368639](https://doi.org/10.5281/zenodo.25368639)

## graph-deficiency-quadratic v1 (2026-12-18)

- The conjecture of Bouchard, Hertz and Desaulniers (2009) that the deficiency of a graph is at most its number of vertices is false: the McGee graph with one extra vertex joined to everything has 25 vertices and deficiency at least 27. The cyclic version (Asratian, Casselgren and Petrosyan, 2019) and the bipartite case are also false. For sparse graphs of order N the maximum is (1/4+o(1))N², and (1/8+o(1))N² for bipartite graphs.
- Zenodo: [10.5281/zenodo.25368484](https://doi.org/10.5281/zenodo.25368484)

## oriented-spanners-line v1 (2026-12-18)

- Buchin, Kalb, Li and Rehs (2024) conjectured that points on a line always have a one-page plane oriented spanner with dilation at most 1+Φ ≈ 2.618. Ten points refute this: the minimum dilation is 46/17 ≈ 2.706. The worst case is at least 3 and at most 3+Φ ≈ 4.618; the known range was 2.618 to 5.
- Zenodo: [10.5281/zenodo.25368430](https://doi.org/10.5281/zenodo.25368430)

## tang-distinct-partition-pairs v1 (2026-12-18)

- Tang (2025) conjectured that the number Q_2(n) of partition pairs of n into distinct parts satisfies a congruence modulo 16 for every prime p ≥ 5, p ≢ 1 (mod 12), and proved it for p ≤ 103. A proof for all primes: the congruence holds modulo 16, 64 or 1024 (p ≡ 5, 7, 11 mod 12) with the multiplier c_p ≡ −1/p. The proof is by hand; a program checks the identity for p ≤ 103.
- Zenodo: [10.5281/zenodo.25368013](https://doi.org/10.5281/zenodo.25368013)

## poset-average-height-gap v1 (2026-12-15)

- A conjecture of Saks (1985), as stated in the survey of Chan and Pak, says that each finite poset that is not a chain has two incomparable elements whose average heights differ by at most 0.8656…. It is false: an 11-element poset with 750 linear extensions has minimum 653/750. A written proof shows that the supremum of the minimum is 1, so the constant γ of Brightwell, Felsner and Trotter (1995) does not exist.
- Zenodo: [10.5281/zenodo.25221196](https://doi.org/10.5281/zenodo.25221196)

## ordered-ramsey-alternating-paths v1 (2026-12-05)

- R_ord(C_4^mon, P_8^alt) = 25, R_ord(C_7^mon, P_6^alt) = 33, R_ord(C_5^mon, P_7^alt) = 27 and R_ord(K_3, P_10^alt) = 23, four cells of Table 9 of Bašić et al. that had only lower bounds, each equal to the value of their Conjecture 4.13; the upper bounds are DRAT-checked SAT computations, and a Lean proof checks the conjectured lower bound for all a, b and the row b = 3.
- Zenodo: [10.5281/zenodo.24854835](https://doi.org/10.5281/zenodo.24854835)

## geodesic-gaussian-kernel-closed-manifolds v1 (2026-12-05)

- For every closed Riemannian manifold of dimension at least 1 and every lambda > 0, the Gaussian kernel exp(-lambda d^2) of the geodesic distance is not positive definite; this extends known cases (circle, spheres, spaces with an isometric circle, non-simply-connected closed manifolds, compact symmetric spaces) to all closed manifolds, via a fact on locally isometric curves that also covers closed triangle meshes.
- Zenodo: [10.5281/zenodo.24853700](https://doi.org/10.5281/zenodo.24853700)

## magnetic-billiards-polynomial-integrals v1 (2026-12-05)

- If a planar magnetic billiard with a constant nonzero field has a non-constant integral polynomial in the velocity, each C^1 boundary arc lies on a circle or a line, and a bounded domain bounded by Jordan curves is a disk or a round annulus, for every field strength. Bhandari (2026, preprint) proved the strong-field case for smooth boundaries; this result adds the weak and intermediate fields and piecewise C^1 boundaries, and answers the question stated in the 2018 survey of Bolsinov, Matveev, Miranda and Tabachnikov.
- Zenodo: [10.5281/zenodo.24852274](https://doi.org/10.5281/zenodo.24852274)

## rubel-4-and-5 v1 (2026-12-03)

- The polynomials x(x-1)(x-2)(x-4) and x(x^2-4)(x^2-25) have distinct rational roots, and no non-zero shift p - t splits over the rationals; this answers the challenge of Crane and Kopp (2021) to solve Rubel(4) and Rubel(5), from Rubel's Problem 4.27 in Hayman's list.
- Zenodo: [10.5281/zenodo.24802122](https://doi.org/10.5281/zenodo.24802122)

## half-integral-configuration-lp v2 (2026-12-02)

- For every d and every k there is a restricted assignment instance P for which no point of the configuration LP at the LP makespan has all entries in multiples of 1/d, and one for which every point uses more than k machines for some job; this refutes Conjecture 10 of Encz, Mastrolilli and Vercesi. Lean checks these statements.
- Zenodo: [10.5281/zenodo.24753325](https://doi.org/10.5281/zenodo.24753325)

## barron-predictive-consistency v1 (2026-12-02)

- The Bayes predictive density of a prior with the Kullback–Leibler property can have individual risk that does not converge to zero, so the answer to Barron's 1987 question (Problem 3.20) is no; with a uniform lower bound on the density ratios the risk does converge to zero, at rate n^-1/2 when the true density has positive prior mass.
- Zenodo: [10.5281/zenodo.24753323](https://doi.org/10.5281/zenodo.24753323)

## round-number-300-hitters v1 (2026-11-30)

- On MLB 2009-2025, 47 batter-seasons end at .300 and 20 at .299 (one-sided p = 0.00065, but a placebo threshold fails the pre-registered rule); the no-walk and hit claims for .299 hitters in their last plate appearance do not replicate, while pinch-hit substitution at .300 is present (30.0% vs 5.7%, post hoc).
- Zenodo: [10.5281/zenodo.24691352](https://doi.org/10.5281/zenodo.24691352)

## mlb-birth-month-cutoff-change v1 (2026-11-30)

- Among US-born major leaguers who debuted before 25, the Aug-Oct over May-Jul birth ratio falls from 1.46 (born 1976-92, July 31 youth cutoff) to 1.00 (born 1996-2001, April 30 cutoff; OR 1.46, one-sided Fisher p = 0.0079, pre-registered), but the fall starts with players born from 1992 and is not significant with a debut limit of 24.
- Zenodo: [10.5281/zenodo.24691341](https://doi.org/10.5281/zenodo.24691341)

## j0159-periodic-quasar-forecast v1 (2026-11-30)

- A pre-registered test on 2448 ZTF points from 2018 to 2025 refutes the published 741-day sinusoid of the binary-black-hole candidate quasar SDSS J0159+0105 (fitted amplitude T = -0.59 against a predicted 1, p < 2e-4), but post hoc, with the period-fit error of the CRTS data included, a weaker persistent 741-day signal is not excluded, and ZTF gives no evidence for it either.
- Zenodo: [10.5281/zenodo.24691300](https://doi.org/10.5281/zenodo.24691300)

## j0252-periodic-quasar-forecast v1 (2026-11-30)

- ZTF r-band data from 2020 to 2025 run in anti-phase with the 1466-day continuation of the best-fit bursty circumbinary model of the periodic quasar J0252 (T = -0.66 against a predicted 1), but after a calibration for the detection limit and excess noise the pre-registered threshold is not reached (p = 0.01 to 0.04), so the forecast is disfavoured, not refuted.
- Zenodo: [10.5281/zenodo.24691272](https://doi.org/10.5281/zenodo.24691272)

## roller-coaster-odd-sum v1 (2026-11-30)

- The Odd Sum conjecture of Ahmed and Snevily fails at n = 17: no permutation of {1,…,17} with odd mirror sums reaches tmax(17) = 798783, by an exact search with two programs, and Lean checks the value of the witness and the logical step.
- Zenodo: [10.5281/zenodo.24691229](https://doi.org/10.5281/zenodo.24691229)

## ivar-1901-harvard-plates v1 (2026-11-30)

- A pre-registered search of public Harvard plate scans finds candidate images of the near-Earth asteroid (1627) Ivar on all four measurable Arequipa plates of 1901 Jul 18 to Sep 22, 28 years before its 1929 discovery.
- Zenodo: [10.5281/zenodo.24691138](https://doi.org/10.5281/zenodo.24691138)

## almagest-virgo-uranus v1 (2026-11-30)

- A pre-registered position test of Hertzog's proposal that Almagest Virgo 17 is Uranus seen by Hipparchus is inconclusive: Uranus fits at an ordinary catalogue error (56th percentile) and the usual star 76 Vir at a large but not exceptional one (88th percentile).
- Zenodo: [10.5281/zenodo.24691086](https://doi.org/10.5281/zenodo.24691086)

## colt-hadamard-boosting-gap v1 (2026-11-27)

- Conjecture 2 of Nie, Warmuth, Vishwanathan and Zhang (COLT 2013) is false for the Sylvester Hadamard matrix of order 16: at t = 6 a ±1 matrix of value 0 has best value −3/7 < −1/3; Lean checks the disproof from the definitions.
- Zenodo: [10.5281/zenodo.24613532](https://doi.org/10.5281/zenodo.24613532)

## half-integral-configuration-lp v1 (2026-11-27)

- Conjecture 10 of Encz, Mastrolilli and Vercesi is false: a restricted assignment instance with 12 machines, 20 jobs and LP(P) = 3 has no half-integral point in CLP(P, LP(P)), by a count modulo 3; Lean checks the disproof from the definitions.
- Zenodo: [10.5281/zenodo.24600794](https://doi.org/10.5281/zenodo.24600794)

## ganymed-1898-harvard-plates v1 (2026-11-27)

- A pre-registered search of public Harvard plate scans finds the near-Earth asteroid (1036) Ganymed on plates of 1898-1899, 26 years before its 1924 discovery; a weaker signal of the Jupiter Trojan (624) Hektor on Heidelberg plates of 1901 is a candidate only.
- Zenodo: [10.5281/zenodo.24600765](https://doi.org/10.5281/zenodo.24600765)

## applause-site-time-errors v1 (2026-11-27)

- Four APPLAUSE DR4 site records have longitude and latitude exchanged, and the Vatican archive times are local sidereal time stored as UT, which puts 40.8% of its exposures in daylight.
- Zenodo: [10.5281/zenodo.24585269](https://doi.org/10.5281/zenodo.24585269)

## pell-automatic-repetition-threshold v1 (2026-11-27)

- The repetition threshold of the binary Pell-automatic sequences is 7/3; this settles the Pell case of a remark of Allouche, Rampersad and Shallit, with a 4-state squarefree Pell automaton that Walnut and a second decision procedure check.
- Zenodo: [10.5281/zenodo.24580907](https://doi.org/10.5281/zenodo.24580907)

## matching-number-minimal-spectral v1 (2026-11-27)

- Hou and Tan's Construction 9 gives no tree of order 2k for k ≥ 3, so their question whether every spectrally minimal graph with matching number k lies in T'_{n,k} has a negative answer at the boundary n = 2k; Lean checks the degree count, and the range n ≥ 2k+1 stays open.
- Zenodo: [10.5281/zenodo.24580879](https://doi.org/10.5281/zenodo.24580879)

## square-plus-product-divisors v1 (2026-11-27)

- The sum of σ0(N − k²) over 1 ≤ k < √N is divisible by 4 for every N ≡ 6 (mod 8); this proves Conjecture 7 of Jirattikansakul et al. (N = 16n + 6) with an elementary proof by involutions, and Lean checks it.
- Zenodo: [10.5281/zenodo.24580854](https://doi.org/10.5281/zenodo.24580854)

## rationality-ngram-random-placebo v1 (2026-11-27)

- In a pre-registered placebo test on Google Books English, random word pairs matched in frequency, part of speech and fiction skew show the 1980 turn of the rationality/intuition word ratio as often as the original words (p = 0.126), so the test does not show that the turn is specific to these words beyond their register.
- Zenodo: [10.5281/zenodo.24580831](https://doi.org/10.5281/zenodo.24580831)

## chess-opening-zipf-lichess v1 (2026-11-27)

- On 44.8 million Lichess games the pooled opening-weight exponent is 2.09, as Blasius and Tönjes predicted, but their finite-size laws fail: alpha_d crosses 2 at depth 7.4, not about 18.
- Zenodo: [10.5281/zenodo.24580807](https://doi.org/10.5281/zenodo.24580807)

## rich-words-five-letters v1 (2026-11-27)

- A morphism π from 9 letters to 5 letters makes π(u_9) rich with critical exponent E*(u_9) ≈ 2.0592854, so the repetition threshold of 5-ary rich words is at most E*(u_9).
- Zenodo: [10.5281/zenodo.24580785](https://doi.org/10.5281/zenodo.24580785)

## earth-rotation-quake-forecast v1 (2026-11-27)

- ComCat lists 66 M≥7 earthquakes in 2018-2022, 1.04 times the 1900-2017 rate, so a pre-registered score of the 2017 Bilham-Bendick Earth-rotation forecast (+25-30%) is inconclusive; a held-out test of its five-year lag gives no support but has only 17% power.
- Zenodo: [10.5281/zenodo.24580744](https://doi.org/10.5281/zenodo.24580744)

## lunar-phase-us-precipitation v1 (2026-11-27)

- A reported lunar-phase signal in US daily precipitation (Cerveny et al. 2010) does not replicate in held-out 2009-2026 data; in 1895-2008 its national statistic is not significant under a null that keeps the correlation between stations, and its station rate is at the 0.05 boundary.
- Zenodo: [10.5281/zenodo.24580728](https://doi.org/10.5281/zenodo.24580728)

## personal-best-quitting-lichess v1 (2026-11-27)

- On Lichess blitz 2013-2015, the jump in quitting at a new personal-best rating is +0.51 pp (95% CI -0.38 to +1.39); the 4.5 pp that Anderson and Green found on FICS is outside the interval, and the same method detects the round-number effect.
- Zenodo: [10.5281/zenodo.24580717](https://doi.org/10.5281/zenodo.24580717)

## ztf-periodic-quasars-holdout v1 (2026-11-27)

- The sinusoids of the 86 ZTF periodic-quasar candidates of Chen et al. (2024), frozen on DR11 data, do not predict the next 3.6 years of ZTF data better than red noise or than unselected quasars; none of the three named candidates is confirmed.
- Zenodo: [10.5281/zenodo.24580702](https://doi.org/10.5281/zenodo.24580702)

## morse-link-2adic-conjecture v1 (2026-11-27)

- Gao and Gu's Conjecture 4.12 on the 2-adic valuations of weighted Morse link numbers is false for k = 2, and Lean checks it; the failure comes from n = 3, and the version for n ≥ 4 stays open.
- Zenodo: [10.5281/zenodo.24579593](https://doi.org/10.5281/zenodo.24579593)

## ternary-legendre-pair-35 v1 (2026-11-25)

- A ternary Legendre pair of length 35 exists; this settles one of the two smallest open cases of a conjecture of Kotsireas, Liu and Winterhof, and Lean checks it.
- Zenodo: [10.5281/zenodo.24531165](https://doi.org/10.5281/zenodo.24531165)

## metcalf-ma-time-error v4 (2026-11-25)

- The DASCH times of Metcalf's 1905-1913 plates read his local mean time as sidereal time. At the corrected times, a faint source is at Pluto's position on four plates.
- Zenodo: [10.5281/zenodo.24523190](https://doi.org/10.5281/zenodo.24523190)
