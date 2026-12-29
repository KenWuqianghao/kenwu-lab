# Regular graph designs with block size two: on a conjecture credited to Bagchi and Cheng

Take the complete bipartite graph with parts of size m−1 and m+1, and add a Hamilton cycle on the larger part. Call this graph G₀. It has 2m vertices and is (m+1)-regular.

**Result.** Let m ≥ 2 and let x ≥ 0 be an integer. Add x copies of the complete graph K_{2m} to each (m+1)-regular simple graph on 2m vertices. Then G₀ is the only graph

- with the largest number of spanning trees (*D-best*), and
- with the smallest trace of the pseudo-inverse of the Laplacian matrix (*A-best*).

In statistics, the graph describes an experiment that compares 2m treatments in blocks of size two. A-best means the smallest average variance of a comparison. “Best” means best among the regular graph designs with the same parameters, not among all designs.

**What was known.** S. A. Cakiroglu states this as Conjecture 1 and credits it to Bagchi and Cheng (1993). We could not get the 1993 paper, so we do not know what it proves. For each m and all sufficiently large x, the result follows from a theorem of T. Saegusa (2008) on trace-minimal graphs. So the conjecture was already settled if “best” means best for all large x, which is one reading of Cakiroglu's paper. New here: every integer x ≥ 0, including x = 0. We found no earlier proof of this.

**How it is proved.**

| m | Method |
|---|---|
| 2, 3, 4 | by hand |
| 5, 6, 7 | all graphs, exact polynomials |
| 8 to 125 | enumeration with exact integers and interval arithmetic |
| ≥ 121 | by hand |

Computer-assisted; not reviewed by experts.

[Read the paper](paper/paper.pdf) · [LaTeX source](paper/paper.tex)

## Abstract

Let m ≥ 2 and let G₀ be the graph on 2m vertices that consists of the complete bipartite graph K_{m−1,m+1} and a Hamilton cycle on the larger part. We prove that, for each integer x ≥ 0, G₀ is the unique best graph among all (m+1)-regular simple graphs G on 2m vertices in two senses: after x copies of K_{2m} are added to G, the number of spanning trees is largest, and the trace of the pseudo-inverse of the Laplacian matrix is smallest, only for G = G₀. In the language of block designs, G₀ gives the unique D-best and the unique A-best regular graph design with block size 2 for its parameters. This proves, for every integer x ≥ 0, Conjecture 1 of a paper of Cakiroglu, which credits it to Bagchi and Cheng (1993). For fixed m and all sufficiently large x the statement follows from a theorem of Saegusa (2008) on trace-minimal graphs. So the conjecture was already settled if “best” means best for all large x; the new part is that the statement holds for every integer x ≥ 0. The proof is by hand for m ≤ 4 and for m ≥ 121. For m = 5, 6, 7 all graphs are listed and compared exactly. For 8 ≤ m ≤ 125 the proof uses a computer enumeration with exact integers and interval arithmetic. This work has not been reviewed by experts. The computations, the proofs and the text were produced by AI models, working under the author's direction.

## Check it

From this folder, with Python 3.12 or 3.13 and network for the packages in `checks/requirements.txt`:

```sh
bash checks/ci.sh     # about one minute
```

The last line must be `ci.sh: all checks passed`. This covers all computer cases except m = 7. The case m = 7 needs `geng` of nauty and about 6 minutes; its recorded output is `checks/out/m7.txt`. [checks/README.md](checks/README.md) explains the programs.

## Credits

The conjecture is quoted from S. A. Cakiroglu ([arXiv:1502.05287](https://arxiv.org/abs/1502.05287)), who credits S. Bagchi and C.-S. Cheng. The case of large x is a consequence of T. Saegusa ([doi:10.1016/j.disc.2007.08.097](https://doi.org/10.1016/j.disc.2007.08.097)), whose proof also contains Proposition 3 of the paper. Apache-2.0 (see the repository's LICENSE); [THIRD_PARTY.md](THIRD_PARTY.md) lists the third-party material.

## Cite

```bibtex
@misc{WuRegularGraphDesigns2026,
  author       = {Wu, Qianghao},
  title        = {{Regular graph designs with block size two: on a conjecture credited to Bagchi and Cheng}},
  year         = {2026},
  howpublished = {\url{https://github.com/KenWuqianghao/kenwu-lab/tree/main/results/regular-graph-designs-block-size-two}}
}
```

Archived on Zenodo: [doi:10.5281/zenodo.25756300](https://doi.org/10.5281/zenodo.25756300)
