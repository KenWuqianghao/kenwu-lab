# Checking guide

The main theorem (sup η = 1) has a written proof in the paper. No program here checks it. The programs check the finite statements and single steps.

Run the first two commands from the result folder.

| Command | What it checks | Time (one Steam Deck core) |
|---|---|---|
| `python3 -I checks/check.py` | The list below, exact integers and fractions, standard library only | about 4 s |
| `bash checks/ci.sh` | The same, compared with `checks/expected/check.txt` | about 4 s |

## Steps of `check.py`

1. The poset with 11 elements: 750 linear extensions, all heights, η = 653/750. The poset with 32 elements. An upper bound for ϑ.
2. Two chains: the probability of the bottom relations, all limits and differences of the paper, and η for M = 20, 80, 160 (printed; `ci.sh` compares them with the expected output).
3. Three chains: the limit 9507679/9713650 from an exact recursion, and η for M = 20, 40 (printed in the same way).
4. A small poset with all three relation types of the main proof: exact mean labels against the formula "tip means at both ends, affine between them".
5. The schedule lemma and the distance lemma for five pairs (w, R).

## `large/` (optional, not part of CI)

Run these in `checks/large`. The outputs of our runs are in the `.txt` files.

| Commands | Output | Time |
|---|---|---|
| `c++ -O3 -std=c++17 chains.cpp -o chains.bin`, then `python3 chains.py two 20 80 160 320 640 1280`, `python3 chains.py three 20 40 80 120 200 300`, `python3 chains.py clock 9 15 21 31 41 61` | `chains.txt`: exact η for long chains (counts modulo many primes, then the Chinese remainder theorem) | about 1 min |
| `g++ -O3 -std=c++17 enum.cpp -o enum.bin`, then `./enum.bin N` for N = 2, …, 10 | `enum.txt`: maximum of η over all posets with N elements. In the last level of a run the posets are not reduced to isomorphism types, so the count in a run for N is the number of types only for smaller sizes | about 35 s for N = 10 |
| `python3 frozen_clock.py` (needs numpy 2.0 or later) | `frozen_clock.txt`: floating-point test of the choice of the clocks | about 40 s |
