# Counterexamples to two conjectures on the equidistant dimension of graphs

In a connected graph G, a set of vertices is *resolving* if the distances to it identify each vertex. It is *doubly resolving* if for each two vertices x, y the difference d(u,x) − d(u,y) is not the same for all u in the set. It is a *distance-equalizer set* if each two vertices outside it have the same distance to some vertex of the set. The smallest sizes are dim(G), ψ(G) and eqdim(G). A. González, C. Hernando and M. Mora ([arXiv:2107.10805](https://arxiv.org/abs/2107.10805), [doi:10.1007/s40840-022-01295-z](https://doi.org/10.1007/s40840-022-01295-z)) conjectured:

> Conjecture 18. For every graph G, it holds that ψ(G) ≤ dim(G) + eqdim(G).

> Conjecture 14. If T is a tree of order n, then eqdim(T) ≤ eqdim(P_n).

(In the journal version these are Conjectures 2 and 1.)

**Result.** Both are false.

| Conjecture | Counterexample | Values |
|---|---|---|
| 18 | a graph with 13 vertices and 18 edges | dim = 3, eqdim = 3, ψ = 7 |
| 14 | the path v1…v8 plus one leaf at v4 | eqdim = 6; the path with 9 vertices has 5 |

- Conjecture 18 has a counterexample of each order n ≥ 13. In a second family ψ − dim − eqdim has no upper bound. The authors proved ψ ≤ dim + 2 eqdim; the coefficient 2 cannot be made smaller, also if an additive constant is permitted.
- For Conjecture 14 there are more counterexamples with 27 and 81 vertices. We do not know an infinite family.

**The 13-vertex graph.** Edges: 0-3, 0-10, 0-11, 0-12, 1-5, 1-10, 1-11, 1-12, 2-11, 3-7, 3-8, 3-11, 4-11, 5-6, 5-9, 5-11, 6-12, 9-12. The set {4, 8, 9} is resolving, and {0, 3, 11} is a distance-equalizer set. A doubly resolving set must contain the leaves 2, 4, 7, 8, one of 1, 5, 10, and two of 0, 6, 9, 12.

Computer-assisted; not reviewed by experts. The two counterexamples and the infinite families have proofs by hand. For the 13-vertex graph the proof gives dim ≤ 3, eqdim ≤ 3 and ψ ≥ 7, and the computer gives the equalities. The computer also gives the statements on orders 27 and 81 and the searches of small orders.

[Read the paper](paper/paper.pdf) · [LaTeX source](paper/paper.tex)

## Abstract

Let dim(G), eqdim(G) and ψ(G) be the minimum sizes of a resolving set, a distance-equalizer set and a doubly resolving set of a connected graph G. González, Hernando and Mora proved that ψ(G) ≤ dim(G) + 2 eqdim(G) and conjectured that ψ(G) ≤ dim(G) + eqdim(G). We show that this conjecture is false. A graph with 13 vertices has dim = eqdim = 3 and ψ = 7, and there is a counterexample of each order n ≥ 13. For a second family, ψ − dim − eqdim is unbounded, and the coefficient 2 of eqdim in the proved bound cannot be made smaller, also if an additive constant is permitted. The same authors conjectured that eqdim(T) ≤ eqdim(P_n) for each tree T of order n. This is also false: the path with 8 vertices plus one leaf at its fourth vertex has eqdim = 6, and eqdim(P_9) = 5. We describe the distance-equalizer sets of trees, and we give more counterexamples of orders 27 and 81 by exhaustive search. This work has not been reviewed by experts. The computations, the proofs and the text were produced by AI models, working under the author's direction.

## Check it

From this folder, with Python 3.9 or later and no packages:

```sh
python3 -I checks/check.py     # less than one minute, exact integers
bash checks/ci.sh              # the same and order 81; needs a C++ compiler
```

The last line of `check.py` must be `ALL PASS`. [checks/README.md](checks/README.md) explains each program.

## Credits

The notions, the conjectures and the bound ψ ≤ dim + 2 eqdim are from the paper of González, Hernando and Mora. For adjacent vertices, the lower bound for ψ (Lemma 1) is a theorem of J. Kratica, V. Kovačević-Vujčić and M. Čangalović ([arXiv:2310.06071](https://arxiv.org/abs/2310.06071)). Apache-2.0 (see the repository's LICENSE); [THIRD_PARTY.md](THIRD_PARTY.md) lists the third-party material.

## Cite

```bibtex
@misc{WuEquidistantDimension2026,
  author       = {Wu, Qianghao},
  title        = {{Counterexamples to two conjectures on the equidistant dimension of graphs}},
  year         = {2026},
  howpublished = {\url{https://github.com/KenWuqianghao/kenwu-lab/tree/main/results/equidistant-dimension-counterexamples}}
}
```

Archived on Zenodo: [doi:10.5281/zenodo.25726973](https://doi.org/10.5281/zenodo.25726973)
