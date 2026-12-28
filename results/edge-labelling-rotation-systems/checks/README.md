# Checking guide

Run the commands from the result folder. The paper gives program names relative to `checks/`.

| Command | What it checks | Time (Steam Deck) |
|---|---|---|
| `python3 -I checks/check.py` | the K_5 and K_6 systems and their faces, the cycles in the proof, the extension to K_7, …, K_13, the bounds on six small graphs, the numbers in the proof of Theorem 2 | about 5 s |
| `python3 -I checks/computed/run.py` | the paragraph “Computed”: exact counts for K_5 and K_6, 839 small graphs, six 4-regular graphs, random samples for K_7, K_8, K_9 | about 1 min, 3 processes |
| `bash checks/ci.sh` | both, in a new virtual environment | about 1.5 min |

`computed/run.py` needs the packages in [requirements.txt](requirements.txt). It writes the output of the C++ programs to `computed/logs/`.

Not checked by a program: the proofs, and the theorem on average degree at least 14 on a real graph with that degree. 
`computed/second.cpp` repeats the search in the 839 small graphs with a different test (a direct search for a labelling). `ci.sh` does not run it; the output is in `computed/second.txt`.
