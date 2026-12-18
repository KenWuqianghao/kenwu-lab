# Checks

Run the commands from the result folder. The scripts use only the Python standard library (Python 3.9 or later;
[requirements.txt](requirements.txt) lists no packages).

| Command | What it checks | Time |
|---|---|---|
| `python3 -I checks/verify.py` | Brute-force counts with strings. Theorem 2: both closed forms, both sums and the version with M(n) and P(n), for 2 ≤ n ≤ 160, and the same values for the fixed point of 2 → 210, 1 → 10, 0 → 0. Theorem 1: Lemma 5 against a true prefix of length 5^9 for n ≤ 8, the bound 9n for the exceptional words, and r(n)/C(n) at n = 30, 100, 250 for five values of p. Theorem 3: the description of F_n against a true prefix for n = 1, 5, 12, 40, and C(n)/n, r(n)/C(n) at n = 100, 400, 1000 for five sequences. Output = [expected/verify.txt](expected/verify.txt). | about 20 s |
| `python3 -I checks/independent_check.py` | The same counts with other data structures (a word is the tuple of the positions of its 1s), up to n = 1000. Output = [expected/independent_check.txt](expected/independent_check.txt). | about 6 s |
| `python3 -I checks/paper_numbers.py` | The table and the listed values in `paper/paper.tex` are the numbers of `expected/`. | < 1 s |
| `bash checks/ci.sh` | All of the above. | about 30 s |

Times are CPU times on one Steam Deck (AMD Zen 2).

## What the checks do not prove

The scripts test finite values of n only. The proofs for all n are in the paper. The Lean proof in
[../lean/Solution.lean](../lean/Solution.lean) covers Theorem 1 (without the estimate of C(n)) and Theorem 2 (for n ≥ 2). It does not cover
Proposition 4, Theorem 3 and the remarks.
