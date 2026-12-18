# Checking guide

Run the commands from the result folder.

| Command | What it checks | Time (one Steam Deck core) |
|---|---|---|
| `python3 -I checks/check.py` | all numbers of the paper except the order-39 example | about 5 s |
| `bash checks/ci.sh` | the same, the table of the cubic graph with 38 vertices, and that the numbers occur in `paper/paper.tex` | about 20 s |

`check.py` (standard library, exact integers and fractions):

1. It builds the McGee graph, enumerates the 190050 sets C with at most 6 vertices, and computes the table ν_1, ..., ν_12 from the components of H − C. It compares the table with direct maximum matchings on 3000 random cuts. It checks that `data/mcgee_cone_44.txt` is a proper colouring of the cone with deficiency 44.
2. It builds PG(2,q) for q = 2, 3, 5, 7, 11 and checks that two points have exactly one common neighbour. It checks the inequalities in the proofs of Lemmas 8 and 9 for all set sizes (q ≤ 13), the explicit bounds after Theorem 1, the inequality for the number of crossing vertices in Theorem 1(c) (q = 3, 4, 5, 7, 8, 9, all sizes, and 18 random colourings), and the dynamic programme for the bipartite graph of order 116.
3. It builds the colouring of the proof of Theorem 2 (general graphs) for 60 random graphs and checks the bound at each vertex. It checks the cost identity of the bipartite case.

`separators.c` computes the table ν_k by enumeration of all sets C with at most 8 of the 38 vertices.

Data: `mcgee_cone_44.txt` has one line `u v colour` for each edge (vertex 24 is the new vertex). `cubic38.txt` has `n m` and then one edge in each line. A random local search found both.

Not checked by a program: the proofs, and the asymptotic statements.
