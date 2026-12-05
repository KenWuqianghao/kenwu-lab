# The geodesic Gaussian kernel is not positive definite on any closed Riemannian manifold of positive dimension, for any bandwidth

Kernel methods compare data points with a kernel, and the kernel must be *positive definite*: every matrix of kernel values on finitely many points must have no negative eigenvalue. On ordinary space the Gaussian kernel exp(−λ|x−y|²) has this property for every bandwidth λ. For data on a curved surface or manifold, a natural choice replaces |x−y| by the geodesic distance d(x,y), the length of the shortest path on the surface. It is known since 2015 that this geodesic Gaussian kernel cannot be positive definite for *all* λ unless the space is flat. For a single λ, it was known to fail on these closed manifolds:

- the circle (Wood 1995; Gneiting 2013, Theorem 8(d));
- every sphere (Gneiting 2013, Example 1);
- every space that contains a round circle isometrically (Da Costa, Mostajeran and Ortega 2023);
- every closed manifold that is not simply connected (S. Li 2024);
- every compact symmetric space (Da Costa, Mostajeran, Ortega and Said 2025).

No result that we found covers the other closed manifolds, for example a sphere with a generic metric.

**Result.** On every closed Riemannian manifold of dimension at least 1, and for every λ > 0, the geodesic Gaussian kernel is not positive definite. The same holds on every closed triangle mesh with its intrinsic distance.

The key step is a general fact. Take any set with a symmetric distance-like function d ≥ 0. If exp(−λd²) is positive definite for one λ, then every curve that measures distance correctly near each of its points (|s−t| for nearby parameters) measures it correctly everywhere. On a closed manifold, a geodesic that runs forever would then reach points at unbounded distance, which is impossible in a compact space. For the circle, the result follows from Gneiting's Theorem 8(d) (2013), which rests on Devinatz (1959); here the argument works for curves in any space.

On a complete connected manifold, the same fact shows that one admissible λ forces every geodesic to be minimizing forever, so the manifold must be diffeomorphic to ℝⁿ.

What this adds: the closed manifolds that are simply connected, are not symmetric spaces, and contain no known isometric circle; the general fact about curves; and the results for complete manifolds and for triangle meshes. We did not find these statements in the sources we searched. The paper lists the sources that we did not check (MathSciNet, Google Scholar, some paywalled papers, two books). The proof is short, and the result may be known to experts. For the noncompact hyperbolic plane, see the preprint of Z. He (Zenodo, 2026); this result makes no claim about noncompact spaces.

Computer-assisted; not yet reviewed by experts. (The proofs are by hand; the scripts check the conclusion on explicit finite samples and one identity of the proof. Three AI verifiers read the proof text before the final wording corrections. One AI referee read the final text on 5 December 2026 and found no fatal issue; the corrections from that read were applied afterwards.)

[Read the paper](paper/paper.pdf) · [LaTeX source](paper/paper.tex)

## Abstract

Let (M,g) be a closed Riemannian manifold of dimension at least 1, with geodesic distance d. We show that for every λ > 0 the Gaussian kernel exp(−λ d(x,y)²) is not positive definite on M. Special cases were known: the circle (Wood 1995; Gneiting 2013), every sphere (Gneiting 2013), every space that contains an isometric copy of the circle (Da Costa, Mostajeran and Ortega 2023), every closed manifold that is not simply connected (S. Li 2024), and every compact symmetric space (Da Costa, Mostajeran, Ortega and Said 2025). The closed manifolds that these results do not cover are the simply connected ones that are not symmetric spaces and contain no known isometric circle, for example S² with a generic metric. The proof uses one fact about an arbitrary set X with a symmetric function d ≥ 0: if exp(−λd²) is positive definite on X for one λ > 0, then each curve c: I → X that is isometric near each of its points is isometric on the whole interval I. For the circle, the result follows from Gneiting's Theorem 8(d) on analytic functions, which rests on Devinatz (1959); here a feature map gives the analyticity argument for curves in X. The same fact gives the result for each closed polyhedral surface (a closed triangle mesh with its intrinsic distance) and for each bounded space that contains a locally isometric line. On a complete connected Riemannian manifold with one admissible λ, each geodesic minimizes length between any two of its points, and each exponential map is a diffeomorphism. We did not find the general statements in the sources we searched; the proof is short, and the result may be known to experts. This work has not yet been reviewed by experts. The computations, the proofs and the text were produced by AI models (from Anthropic and OpenAI), working under the author's direction.

## Check it

From this folder, with Python 3.13 (`pip install -r checks/requirements.txt`):

```sh
bash checks/ci.sh        # both scripts, and a comparison with data/expected_*.txt
```

The last line must be `ci.sh: all checks passed`. The run took 24 s (with the install of mpmath) on a Steam Deck (AMD Custom APU 0932, Python 3.13.18, mpmath 1.3.0). [checks/README.md](checks/README.md) says what each script checks.

## Credits

The question comes from N. Da Costa, C. Mostajeran and J.-P. Ortega (GSI 2023, arXiv:2302.10623) and S. Li (Bull. LMS 56 (2024) 263–273), after the work of A. Feragen, F. Lauze and S. Hauberg (CVPR 2015) and the COLT 2016 open problem of A. Feragen and S. Hauberg. Known special cases: A. T. A. Wood (Statist. Probab. Lett. 24 (1995) 157–164; not read, cited after Gneiting), T. Gneiting (Bernoulli 19 (2013) 1327–1349, Theorem 8(d) and Example 1), C. Huang, H. Zhang and S. M. Robeson (Math. Geosci. 43 (2011) 721–733; not read, cited after Gneiting), Da Costa, Mostajeran and Ortega (Theorem 3, Corollary 3), S. Li (Main Theorem), and N. Da Costa, C. Mostajeran, J.-P. Ortega and S. Said (SIAM J. Math. Data Sci. 7 (2025) 752–776, Proposition 5.1). Other sources are listed in the paper. Code: Apache-2.0 (see the repository's LICENSE). Paper: CC BY 4.0.

## Cite

```bibtex
@misc{WuGeodesicGaussianKernel_2026,
  author       = {Wu, Qianghao},
  title        = {{The geodesic Gaussian kernel is not positive definite on any closed Riemannian manifold of positive dimension, for any bandwidth}},
  year         = {2026},
  howpublished = {\url{https://github.com/KenWuqianghao/kenwu-lab/tree/main/results/geodesic-gaussian-kernel-closed-manifolds}}
}
```

Archived on Zenodo: [doi:10.5281/zenodo.24853700](https://doi.org/10.5281/zenodo.24853700)
