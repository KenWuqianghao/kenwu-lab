# Vertex-transitive graphs that are not dispersable or nearly dispersable

Put the vertices of a graph on a circle and draw the edges as chords. Partition the edges into *pages*: each page is a matching, and its chords do not cross. The least number of pages is mbt(G). It is at least the maximum degree Δ. A graph is *dispersable* if mbt = Δ and *nearly dispersable* if mbt = Δ+1.

Two statements from the literature:

- Alam, Bekos, Gronemann, Kaufmann and Pupyrev ([arXiv:1803.10030](https://arxiv.org/abs/1803.10030)): "it is natural to ask whether vertex-transitive regular bipartite graphs are dispersable." Later papers ([arXiv:2109.10163](https://arxiv.org/abs/2109.10163), [arXiv:2404.19200](https://arxiv.org/abs/2404.19200)) cite this as a conjecture of the journal version (2021, with V. Dujmović), which we did not read.
- Kainen, Joslin and Overbay ([arXiv:2109.10163](https://arxiv.org/abs/2109.10163); J. Graph Algorithms Appl. 28 (2024), [doi:10.7155/jgaa.v28i1.2941](https://doi.org/10.7155/jgaa.v28i1.2941)): "we conjecture here that nonbipartite, vertex-transitive graphs are nearly dispersable."

**Result.** Both are false, and no bound Δ + constant can replace them.

| Graph | Vertices | Δ | Result | Proof |
|---|---|---|---|---|
| K_q × K_q (direct product) | q² | (q−1)² | mbt − Δ ≥ (q−36)/45 | by hand |
| blow-up H₄₀[n], bipartite | 40n | 6n | mbt − Δ ≥ √(n/960) − 1 | by hand, plus a small check of H₄₀ |
| points and lines of GQ(2,2), adjacent if *not* incident, bipartite | 30 | 12 | mbt ≥ 13 | enumeration, two programs |
| K_(3,3,3,3,3) | 15 | 12 | mbt = 14 | short search |
| K_(m,m) minus a cubic graph of girth > 92, bipartite | 2m | m−3 | mbt > Δ | by hand |

**Why it is true.** Let s be the step to the next vertex on the circle. If a dense graph has few extra pages, then for almost all pairs x ~ y also s(x) ~ s⁻¹(y), because a page consists of long runs of parallel chords. So s is almost a symmetry of a special type. In K_q × K_q this forces s(s(x)) = x for some x, which is impossible. In a blow-up of a connected, bipartite, twin-free graph H it forces an automorphism of H of order two that reverses an edge. The graph H₄₀ is a Cayley graph of a group of order 40 and has no such automorphism.

Computer-assisted; not yet reviewed by experts. All examples are dense. The question for vertex-transitive graphs of fixed degree is open.

[Read the paper](paper/paper.pdf) · [LaTeX source](paper/paper.tex)

## Abstract

A matching book embedding of a graph puts its vertices on a circle and partitions its edges into pages. Each page is a matching without crossing chords. The least number of pages is mbt(G), and mbt(G) ≥ Δ(G). Alam et al. (2018) asked if each regular bipartite vertex-transitive graph has mbt = Δ, and later papers cite this statement as a conjecture. Kainen, Joslin and Overbay conjectured that each nonbipartite vertex-transitive graph has mbt = Δ+1. We show that both statements are false, and that mbt − Δ is unbounded in both classes. For the direct product K_q × K_q we prove mbt − Δ ≥ (q−36)/45. For bipartite graphs we replace each vertex of a fixed 40-vertex graph by n independent vertices, and we prove mbt − Δ ≥ √(n/960) − 1. The same bound, with another constant, holds for blow-ups of each twin-free regular graph that satisfies a symmetry condition. For a connected bipartite graph the condition is that no automorphism of order two reverses an edge. We also give small examples: the graph that joins each point of the generalized quadrangle of order (2,2) to each line that does not contain it (30 vertices, bipartite, 12-regular) is not dispersable, by an exact enumeration with two programs, and mbt(K_{3,3,3,3,3}) = 14 = Δ+2. This work has not yet been reviewed by experts. The computations, the proofs and the text were produced by AI models (from Anthropic), working under the author's direction.

## Check it

From this folder, with Python 3.9 or later and no packages:

```sh
python3 -I checks/check.py     # a few seconds: all small facts, and K_(3,3,3,3,3)
bash checks/ci.sh              # adds the enumeration for the 30-vertex graph, cases b = 0..4 (needs a C++17 compiler)
bash checks/ci.sh full         # the same with all cases b = 0..6
```

The last line of `check.py` must be `PASS`. [checks/README.md](checks/README.md) explains each step.

## Credits

Questions: the authors above. The subject is from F. Bernhart and P. C. Kainen (1979). The Holt graph is from D. F. Holt (1981). Apache-2.0 (see the repository's LICENSE); [THIRD_PARTY.md](THIRD_PARTY.md) lists the third-party material.

## Cite

```bibtex
@misc{WuDispersableVertexTransitive2026,
  author       = {Wu, Qianghao},
  title        = {{Vertex-transitive graphs that are not dispersable or nearly dispersable}},
  year         = {2026},
  howpublished = {\url{https://github.com/KenWuqianghao/kenwu-lab/tree/main/results/dispersable-vertex-transitive}}
}
```

Archived on Zenodo: [doi:10.5281/zenodo.25368639](https://doi.org/10.5281/zenodo.25368639)
