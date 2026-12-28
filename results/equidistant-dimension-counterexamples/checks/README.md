# Checking guide

Run the commands from the result folder. The paper gives program names relative to `checks/`.

| Command | What it checks | Time (Steam Deck) |
|---|---|---|
| `python3 -I checks/check.py` | the 13-vertex graph, both families, the lemma on trees, T_9, order 27, all trees of order at most 16 | about 15 s, 3 processes |
| `python3 -I checks/check.py 18` | the same, all trees of order at most 18 | about 2 min |
| `bash checks/ci.sh` | `check.py`, and orders 27 and 81 by `search/order81.cpp` with the output `search/order81-exact.log` | about 20 s |

Optional searches; `ci.sh` does not run them. The first lines of each C++ file give the command, and the output is in the `.log` file with the same name.

| Program | Needs | What it does |
|---|---|---|
| `search/order81.py` | OR-Tools 9.15 | order 81 again, with the CP-SAT solver |
| `search/trees.cpp` | nauty | all trees of order 4 to 18 |
| `search/small.cpp` | nauty | Conjecture 18 for all connected graphs of order 3 to 10 |
| `search/partial.cpp` | nauty | Conjecture 18 for order 11 (at most 18 edges) and order 12 (at most 17 edges) |

Not checked by a program: the proofs for all n and all m. The programs test both families for finitely many values.
