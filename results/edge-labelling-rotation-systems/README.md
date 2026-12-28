# Most maximum genus embeddings do not come from an edge labelling

Label the edges of a graph G with 1, …, m. At each vertex, read the edges in the cyclic order of increasing labels. This is a *rotation system*: it gives an embedding of G in an orientable surface. V. Korzhik conjectured on D. Archdeacon's problem list (page “Are Rotations Determined by Edge Labelings?”, 2003):

> Conjecture: Every rotation of G inducing at most |V| faces is induced by an edge-labeling of its edges.

> Conjecture: Every rotation of G corresponding to a maximal embedding of G is determined by an edge-labeling of its edges.

The page does not define “maximal embedding”. We read it as *maximum genus* (the smallest number of faces); the paper also treats three other readings.

**Result.** Both are false. This rotation system of K_6 has one face, and no edge labelling induces it:

| Vertex | Cyclic order of the neighbours |
|---|---|
| 0 | 5 2 1 3 4 |
| 1 | 4 2 3 0 5 |
| 2 | 4 5 0 3 1 |
| 3 | 2 1 5 4 0 |
| 4 | 3 2 5 0 1 |
| 5 | 0 2 4 3 1 |

- K_n has a counterexample to the second conjecture for each n ≥ 6.
- In a connected simple graph with n vertices and average degree at least 14, less than ½(44/45)^n of the maximum genus rotation systems come from a labelling.
- If the maximum degree of a simple graph is 3, every rotation system comes from a labelling.

**Why it is true.** Draw an arc from each edge to the next edge in the rotation at each vertex. A labelling exists if and only if one arc can be deleted at each vertex so that no directed cycle remains. The K_6 system has six directed cycles that share no arc, and their arcs are at only five vertices. So five deletions cannot destroy all six cycles.

Computer-assisted; not reviewed by experts. The results above have proofs by hand. The computer gives the exact counts for K_5 and K_6 and the searches in small graphs.

[Read the paper](paper/paper.pdf) · [LaTeX source](paper/paper.tex)

## Abstract

Label the edges of a graph with 1,…,m and read the edges at each vertex in the cyclic order of increasing labels. This gives a rotation system, that is, an embedding in an orientable surface. Two conjectures of Korzhik on Archdeacon's problem list (2003) say that every rotation system with at most |V| faces, and every rotation system of a maximal embedding, arises in this way. The list does not define “maximal”; we read it as “maximum genus”, that is, the smallest number of faces. Both conjectures are false. An embedding of K_6 with one face is a counterexample to both, with a proof of a few lines. It is also one if “maximal” means at most two faces, or locally maximum genus, and an embedding of K_5 in the torus is one if it means minimum genus. With our reading there are counterexamples to the second conjecture on K_n for each n ≥ 6. For large dense graphs almost all embeddings of these two kinds are counterexamples: in a connected simple graph with n vertices and average degree at least 14, the proportion of maximum genus rotation systems that come from a labelling is less than ½(44/45)^n. The same bound holds for the rotation systems with at most n faces. For K_n the proportion is exp(−(½+o(1))n² log n) or less. In the other direction, each rotation system of a simple graph with maximum degree 3 comes from a labelling. This work has not been reviewed by experts. The computations, the proofs and the text were produced by AI models, working under the author's direction.

## Check it

From this folder, with Python 3.9 or later and no packages:

```sh
python3 -I checks/check.py     # a few seconds
```

The last line must be `ALL PASS`. `bash checks/ci.sh` also repeats the counts and the searches (packages in `checks/requirements.txt`). [checks/README.md](checks/README.md) explains the programs.

## Credits

The conjectures are by V. Korzhik, from D. Archdeacon's *Problems in topological graph theory*. Y. Burman and D. Zvonkine ([arXiv:0810.3892](https://arxiv.org/abs/0810.3892)) use the same construction and note that not every embedding comes from it. S. Tsujie and R. Uchiumi ([arXiv:2211.05422](https://arxiv.org/abs/2211.05422)) prove that a graph with a one-face embedding has one that comes from an edge ordering. Apache-2.0 (see the repository's LICENSE); [THIRD_PARTY.md](THIRD_PARTY.md) lists the third-party material.

## Cite

```bibtex
@misc{WuEdgeLabellingRotation2026,
  author       = {Wu, Qianghao},
  title        = {{Most maximum genus embeddings do not come from an edge labelling}},
  year         = {2026},
  howpublished = {\url{https://github.com/KenWuqianghao/kenwu-lab/tree/main/results/edge-labelling-rotation-systems}}
}
```

Archived on Zenodo: [doi:10.5281/zenodo.25727027](https://doi.org/10.5281/zenodo.25727027)
