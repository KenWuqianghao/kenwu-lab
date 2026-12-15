# Checking guide

Run every command from the result folder. All scripts use only the Python standard library and exact integers.

| Command | What it checks | Time (one Steam Deck core) |
|---|---|---|
| `python3 -I checks/check.py` | Every computed step of the proof (below) | about 6 s |
| `python3 -I checks/make_tables.py` | Writes `paper/table5.tex` from `certificate.json` | < 1 s |
| `python3 -I checks/stress.py` | Random exact tests of the theorem and of Corollary 3; not part of the proof | about 5 s |
| `bash checks/ci.sh` | All of the above, compared with `checks/expected/` | about 20 s |

`lean/Solution.lean` is a separate check of order 4 (README of the result folder). It shares no code with `check.py`.

## Steps of `check.py`

1. The integers P(v, w) = P_{v,w}(1) for n ≤ 5, from the Kazhdan-Lusztig recursion. The proof needs only that the matrix P is unitriangular with nonnegative entries, and steps 2 to 5.
2. Imm_w is ≥ 0 on TN matrices. The program puts x = L·U, with L and U products of elementary bidiagonal matrices with symbolic weights, and checks that each coefficient of Imm_w(LU) is positive. Each totally positive matrix is D·L·U with a positive diagonal D and positive weights, and these matrices are dense in the TN matrices.
3. G_w(A) = det(A∘S_w) for the w without a value P(v, w) > 1, and S_w is TN.
4. Order 4: the 32 conditions of size 3 and the four determinants of size 4 are minors of the products A∘V_i, A∘V_i^T. Eight of the twelve tests are sufficient.
5. Orders 3, 4 and 5: each G_w is a nonnegative combination of the test determinants, immanants of A, and products of factors of complementary submatrices.
6. Four integer matrices show that no test determinant of size 4 can be dropped. Of the 2011 TN zero-one matrices B of order 4, exactly one detects each of them.
7. Table 1, read from `paper/paper.tex`, agrees with the factors G_w, and its classes cover the 24 permutations.

## `certificate.json`

Each entry is one identity: `multiple`·G_w(A) = Σ c·term, for one w of each symmetry class. Terms:

- `S1100/1111/1111/0011`: det(A∘S), S given by its rows.
- `I1324`: Imm_1324(A).
- `G21[23|34]G21`: G_21 of the submatrix with rows 2, 3 and columns 3, 4, times G_21 of the complementary submatrix. `I` in place of `G` means the immanant. G_21 and I12 are 2-by-2 determinants; G_12 is the diagonal product.

`S_w`, the symmetries and the notation are defined in the paper.
