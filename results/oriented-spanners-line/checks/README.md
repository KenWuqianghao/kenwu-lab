# Checking guide

Run the commands from the result folder.

| Command | What it checks | Time (one Steam Deck core) |
|---|---|---|
| `python3 -I checks/check.py` | the points below | about 5 s |
| `python3 -I checks/check.py --long` | the same, Lemma 3 also for k = 7, and 40000 random sets | about 1 min |
| `bash checks/ci.sh` | the first command, and that the numbers occur in `paper/paper.tex` | about 5 s |

`check.py` (standard library, exact integer and rational arithmetic):

1. All 1430 maximal graphs with a baseline on the 10-point set: the minimum dilation is 46/17. The dilation is computed from the definition, for all pairs of points. The same for the second 10-point set (469/167).
2. Lemma 3 for k = 2, ..., 6: each maximal graph on 2k points has a point whose closed walks all cover the three intervals.
3. Theorem 2: the algorithm on 4000 sets with at most 22 points. The invariants (I1) and (I2) are checked after each step. The output must be a maximal one-page plane graph with dilation at most 3+Φ. One more set shows that the algorithm can give 4.6178.

Not checked by a program: the proofs, and the two facts that the paper takes from Buchin et al. (Lemmas 7 and 8 in arXiv:2306.17097v5).
