# Checks

Run the commands from the result folder. The Python scripts use only the standard library (Python 3.9 or
later; [requirements.txt](requirements.txt) lists no packages). Colour 1 (red) is the colour of C_a^mon, colour 2
(blue) the colour of P_b^alt.

| Command | What it checks | Time |
|---|---|---|
| `python3 -B checks/check_lower.py` | The four colourings of `lower_bounds.json` (level words, paper Section 2): no red C_a^mon, no blue P_b^alt, and for a = 3 no red K_3, by brute force over all increasing tuples. Controls: a blue P_{b-1}^alt and, for a ≥ 4, a red C_{a-1}^mon are found. The words equal the construction of the Lean proof. Output = [expected/lower.txt](expected/lower.txt). | 3 s |
| `python3 -B checks/validate_encoding.py` | `encode.py` against the brute-force search of `patterns.py` on 4000 random colourings (n ≤ 11, 3 ≤ a ≤ 7, 3 ≤ b ≤ 10). Output = [expected/encoding.txt](expected/encoding.txt). | 2 s |
| `python3 -B checks/encode.py n a b \| sha256sum` | The CNF of one cell; the hashes of the four new cells and of the test cell (4,7,21) are in [cnf_sha256.txt](cnf_sha256.txt). | < 1 s each |
| `bash checks/build_tools.sh` | Clones and builds Kissat 4.0.1 (commit `43f02cf3e992cb44653b35e5cb26f93281552ae0`) and drat-trim (commit `2e3b2dc0ecf938addbd779d42877b6ed69d9a985`). Needs git, make and a C compiler (`CC`). | 2 min |
| `bash checks/certify.sh a b n` | CNF, its hash, Kissat with a binary DRAT proof, drat-trim. Exit 0 only for `s UNSATISFIABLE` and `s VERIFIED`. The proof is written to `$WORK` and deleted at the end. | see below |
| `bash checks/ci.sh` | All of the above, the four stored logs, and `certify.sh 4 7 21`. | 5 min |
| `FULL=1 bash checks/ci.sh` | Also reruns `certify.sh` on the four new cells, in parallel. Needs about 3.5 GB of disk. | about 1 h (longest cell: 52 min here) |

## Certification logs

[logs/](logs/) holds the output of `certify.sh` for the four new cells, from runs on a Steam Deck (AMD Zen 2,
Linux) on 2026-12-05, one core per cell, four cells in parallel, with Kissat and drat-trim built from the pinned
commits. The DRAT proofs are not stored: they are 0.5 to 1.3 GB each, over the 20 MB file limit of the
repository. Each log records the proof's size and sha256. With the same build, the proofs of an independent
earlier run had the same sizes (checked for (4,7,21) and for the monotone-cycle cells that both runs made);
not confirmed for other compilers.

| Cell (a, b, n) | Kissat | proof bytes | drat-trim |
|---|---|---|---|
| (4, 8, 25) | UNSAT, 1002 s | 545265550 | `s VERIFIED`, 601 s |
| (7, 6, 33) | UNSAT, 856 s | 589375609 | `s VERIFIED`, 262 s |
| (5, 7, 27) | UNSAT, 2144 s | 1277763842 | `s VERIFIED`, 953 s |
| (3, 10, 23) | UNSAT, 1289 s | 716080728 | `s VERIFIED`, 1064 s |

## What the checks do not prove

The encoder is checked against brute force on random small colourings and on the known cell (4,7), but it is not
formally verified. drat-trim checks only the step from the CNF to unsatisfiability. The Lean proof in
[../lean/Solution.lean](../lean/Solution.lean) covers the lower bounds for all a, b and the row b = 3; it does not
cover the four upper bounds.
