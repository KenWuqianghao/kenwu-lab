# Checks

- `check.py` (standard library, exact, a few seconds): Lemma 7 for all noncrossing matchings with 3 to 11 points; the facts about H_40, the Holt graph and the incidence graph of GQ(2,2); all computed steps for K_(3,3,3,3,3) (the search, and the embedding in `layout14.json`); the constants of Theorems 1 and 6.
- `enum.cpp`: `enum 15 8 b0 b1` lists the layouts of Section "The example with 30 vertices" for b = b0..b1. It takes one set T from each orbit. The last number must be 0.
- `second.cpp`: `second 15 b 8` repeats case b with another search order. The weighted count must be the number of layouts of `enum.cpp`, and `girth>=8` must be 0.
- `ci.sh`: runs all of this and compares with `expected/`. Without an argument it does b = 0..4. With `full` it does b = 0..6.

The second program took 3 min 22 s for b = 5 and 3 min 53 s for b = 6 on a Steam Deck with other jobs running.

Not checked by a program: the proofs by hand of Theorems 1, 3 and 6 and the reductions in Lemma 11 and Section 7.
