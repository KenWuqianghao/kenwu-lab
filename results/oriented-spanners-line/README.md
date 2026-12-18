# One-page plane oriented spanners of points on a line

Take points on a line. Draw one-way edges as arcs above the line, with no crossings, and at most one direction for each pair. The oriented dilation compares, for each pair of points, the shortest closed walk through both points with the shortest triangle through both. Buchin, Kalb, Li and Rehs wrote in 2024 ([CCCG 2024 proceedings](https://cccg.ca/proceedings/2024/CCCG_2024_proceedings.pdf), Section 4):

> Based on this, we conjecture that 1 + Φ is a general upper bound on the dilation of the minimum spanner.

Here Φ = 1.618... is the golden ratio. The known bounds for the worst case were 1+Φ ≈ 2.618 and 5.

**Result.**

- **The conjecture is false.** For the ten points 0, 50, 51, 138, 139, 239, 240, 327, 328, 378 each such graph has dilation at least 46/17 ≈ 2.706, and one graph attains it.
- **The worst case is at least 3.** Take k intervals with the lengths sin(jπ/(k+1)), j = 1, ..., k, and very small gaps between them. The dilation is then at least 1 + 2cos(π/(k+1)), up to an error that goes to 0 with the gaps.
- **The worst case is at most 3+Φ ≈ 4.618.** A greedy algorithm with two correction rules gives such a graph for every set of points.

The exact worst case is open. Our numerical searches found no set above 3.

**Why ten points are enough.** Let the points be a1 < b1 < a2 < ... < b5. The proof shows that in each graph there is an index j for which all closed walks around a_j or around b_j must cover the intervals j−1, j and j+1. For the ten points above this costs at least 138/51, 239/88 or 276/101, and the smallest of these numbers is 46/17.

Computer-assisted; not yet reviewed by experts. The proofs are by hand; a program checks the example, the main lemma for small k, and the algorithm on random sets. A. Kalb's thesis (2026) says that work on this gap is in progress, so parallel results are possible.

[Read the paper](paper/paper.pdf) · [LaTeX source](paper/paper.tex)

## Abstract

Let t* be the supremum, over all finite sets of points on a line, of the minimum oriented dilation of a one-page plane oriented graph on the set. Buchin, Kalb, Li and Rehs (CCCG 2024) proved t* ≥ 1+Φ ≈ 2.618, where Φ is the golden ratio, and conjectured equality. The known upper bound is 5. We show that the conjecture is false: for the ten points 0, 50, 51, 138, 139, 239, 240, 327, 328, 378 the minimum dilation is 46/17 ≈ 2.706. We prove 3 ≤ t* ≤ 3+Φ ≈ 4.618. The lower bound uses intervals with the lengths sin(jπ/(k+1)), and the upper bound uses a greedy algorithm with two correction rules. This work has not yet been reviewed by experts. The computations, the proofs and the text were produced by AI models (from Anthropic), working under the author's direction.

## Check it

From this folder, with Python 3.9 or later and no packages:

```sh
python3 -I checks/check.py     # about 5 seconds, exact arithmetic
bash checks/ci.sh
```

The last line of `check.py` must be `PASS`. [checks/README.md](checks/README.md) explains each step.

## Credits

The conjecture and the lower bound 1+Φ: K. Buchin, A. Kalb, G. Li and C. Rehs. The definitions, the reduction to graphs with a baseline, and the greedy algorithm with the bound 5: K. Buchin, J. Gudmundsson, A. Kalb, A. Popov, C. Rehs, A. van Renssen and S. Wong ([doi:10.1007/s00453-025-01342-8](https://doi.org/10.1007/s00453-025-01342-8)). Apache-2.0 (see the repository's LICENSE); [THIRD_PARTY.md](THIRD_PARTY.md) lists the third-party material.

## Cite

```bibtex
@misc{WuOrientedSpannersLine2026,
  author       = {Wu, Qianghao},
  title        = {{One-page plane oriented spanners of points on a line}},
  year         = {2026},
  howpublished = {\url{https://github.com/KenWuqianghao/kenwu-lab/tree/main/results/oriented-spanners-line}}
}
```

Archived on Zenodo: [doi:10.5281/zenodo.25368430](https://doi.org/10.5281/zenodo.25368430)
