# The deficiency of a graph can be quadratic in its order

Colour the edges of a graph G with integers so that edges at a common vertex get different colours. The *deficiency* def(G) is the smallest total number of gaps in the colour sets at the vertices. In the *cyclic deficiency* def_c(G) ≤ def(G), the colours are residues modulo a free number t. Two conjectures:

> For every graph G, def(G) ≤ |V(G)|. (M. Bouchard, A. Hertz, G. Desaulniers, 2009, [doi:10.1007/s10878-007-9106-0](https://doi.org/10.1007/s10878-007-9106-0), as quoted in [arXiv:1608.00904](https://arxiv.org/abs/1608.00904), Conjecture 5.1)

> For any graph G, def_c(G) ≤ |V(G)|. (A. S. Asratian, C. J. Casselgren, P. A. Petrosyan, [arXiv:1711.04292](https://arxiv.org/abs/1711.04292), Conjecture 5.4)

**Result.** Both are false, also for bipartite graphs, and the failure is quadratic.

| Graph | Vertices | Bound |
|---|---|---|
| McGee graph + one vertex joined to all | 25 | def ≥ 27 |
| a cubic graph with 38 vertices + one vertex joined to all | 39 | def_c ≥ 47 |
| points and lines of PG(2,7), one new vertex joined to all points, one to all lines (bipartite) | 116 | def ≥ 508 |

A known family of bipartite graphs is also a family of counterexamples: take the points and lines of a projective plane of order q and join one new vertex to all lines. For q = 3 this is a graph of Erdős (1991). The paper that states the second conjecture studies the family in its Section 4.3. For every prime power q ≥ 9 it violates both conjectures, and its deficiency is about N²/16 or more.

Among the graphs with N vertices and at most N^(3/2) edges, the maximum of def and of def_c is (1/4 + o(1))N². For bipartite graphs it is (1/8 + o(1))N². The upper bounds hold for all graphs with o(N²) edges. If 1/4 is also correct for dense graphs is an open question.

**Why it is true.** Let x be joined to all vertices of a graph H with n vertices. The edges at x have n different colours c(v). Take any threshold θ and any edge uv of H with c(u) ≤ θ < c(v). The colour of uv is on one side of θ, so u or v has colours on both sides. So a matching of H between {c ≤ θ} and the other vertices gives as many vertices with a colour interval across θ. In the McGee graph the smallest maximum matchings for the sets of size 1, 2, ..., 23 have the sum 99, and 99 − 2·36 = 27 > 25.

Computer-assisted; not yet reviewed by experts. The proofs of the general theorems do not use a computer. The table for the McGee graph is computed from the 190050 vertex sets of size at most 6.

[Read the paper](paper/paper.pdf) · [LaTeX source](paper/paper.tex)

## Abstract

The deficiency def(G) of a graph G is the minimum number of pendant edges that must be attached to G so that the new graph has a proper edge colouring in which the colours at each vertex form an interval of integers. Bouchard, Hertz and Desaulniers (2009) conjectured that def(G) ≤ |V(G)| for every graph G. Asratian, Casselgren and Petrosyan (2019) conjectured the same for the smaller cyclic deficiency def_c(G). We show that both conjectures are false, also for bipartite graphs. A counterexample to the first conjecture has 25 vertices: the McGee graph and one new vertex joined to all its vertices. For large order the failure is quadratic. Among graphs with N vertices and at most N^{3/2} edges, the maximum of def and the maximum of def_c are both (1/4+o(1))N², and for bipartite graphs they are (1/8+o(1))N². The upper bounds hold for all graphs with o(N²) edges. The lower bound has a short proof: a vertex joined to all other vertices forces distinct colours, and matchings across cuts of a projective-plane graph force long colour intervals. A similar argument shows that a known family of bipartite graphs, which contains a graph of Erdős (1991) and is made from a projective plane of order q and one new vertex, gives counterexamples to both conjectures for all prime powers q ≥ 9. This work has not yet been reviewed by experts. The computations, the proofs and the text were produced by AI models (from Anthropic), working under the author's direction.

## Check it

From this folder, with Python 3.9 or later and no packages:

```sh
python3 -I checks/check.py     # less than one minute, exact integers
bash checks/ci.sh              # the same and the order-39 example; needs a C compiler
```

The last line of `check.py` must be `PASS`. [checks/README.md](checks/README.md) explains each step.

## Credits

The conjectures and the notions are from the papers above and from K. Giaro, M. Kubale and M. Małafiejski ([doi:10.1016/S0166-218X(99)00021-9](https://doi.org/10.1016/S0166-218X(99)00021-9)). The idea to join one vertex to many vertices is from earlier constructions: Hertz's graphs, and the graph of Erdős with its extensions by Asratian, Casselgren and Petrosyan (Section 4.3 of arXiv:1711.04292), which use projective planes. Apache-2.0 (see the repository's LICENSE); [THIRD_PARTY.md](THIRD_PARTY.md) lists the third-party material.

## Cite

```bibtex
@misc{WuGraphDeficiencyQuadratic2026,
  author       = {Wu, Qianghao},
  title        = {{The deficiency of a graph can be quadratic in its order}},
  year         = {2026},
  howpublished = {\url{https://github.com/KenWuqianghao/kenwu-lab/tree/main/results/graph-deficiency-quadratic}}
}
```

Archived on Zenodo: [doi:10.5281/zenodo.25368484](https://doi.org/10.5281/zenodo.25368484)
