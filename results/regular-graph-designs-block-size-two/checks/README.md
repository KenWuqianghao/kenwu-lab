# Checks for "Regular graph designs with block size two"
Needs Python 3.12, `python-flint` 0.9.0, `pynauty` 2.8.8.1, `numpy`, and `g++` or the Python package `ziglang`.

- `python check.py [processes]`: everything except m = 7, about 30 s with 3 processes. The last line is `ALL PASS`.
- `GENG=/path/to/geng PY=python ./m7.sh`: all 3459386 graphs for m = 7, 386 s with 3 processes. Needs `geng` of nauty 2.9.3.
- `python tests/test_real.py ...`, `python tests/cross.py a 8 9 10 11 12 13`, `python tests/cross.py b` (after `check.py`): tests, not part of the proof.

| File | Content |
|---|---|
| `hand.py` | constants of the hand proof, exact rationals |
| `small_exact.py`, `data/*.g6` | all graphs for m = 4, 5, 6 (complements, made with `geng -d(m-2) -D(m-2) 2m`) |
| `need_arb.py` | the function N(D), ball arithmetic; writes `tab/` |
| `enum.cpp` | layers 1 and 2, integers |
| `layer3.py` | arguments E, P, W for the 43 configurations |
| `direct8.py` | argument G, all graphs for 9 configurations |
| `run_range.py` | runs the four programs above for 8 <= m <= 125 |
| `out/` | stored output |

In the program output, `B` and `A` (or `b` and `a`) are the miss numbers on L and on S.
