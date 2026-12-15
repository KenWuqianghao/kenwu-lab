# Numbers in the paper and their sources

| Number in the paper | Value | Source |
|---|---|---|
| Terms of the polynomials Imm_w(LU), n = 3, 4, 5 | 12, 216, 11796 | `checks/expected/check.txt`, step (2) |
| Permutations with G_w = det(A∘S_w) | 6 of 6, 22 of 24, 88 of 120 | step (3) |
| Cases in the proof of Corollary 2 | 32 = 16 submatrices × 2 | step (4) |
| Number of determinants in (c) | 36 for order 4; 310 for order 5 | 2·16 + 4; 2·100 + 4·25 + 10 (hand) |
| Rows of Table 1 | 13 symmetry classes, 24 permutations | step (7), read from `paper.tex` |
| Rows of Table 2 | 22 classes, 61 permutations | `checks/make_tables.py`; 71 indecomposable permutations of order 5, minus the 10 of T_5 |
| Determinants of A_1, A_2 | (−2, 8, 0, 6), (0, 0, −2, 1) | step (6) |
| TN zero-one matrices of order 4; matrices that detect each example | 2011; 1 | step (6) |
| Random tests | counts in `checks/expected/stress.txt` | `checks/stress.py` (not used in the paper) |
| Citing works of the 2001 paper | 15 | Semantic Scholar API, 2026-12-14 (titles read) |
| Bibliographic data | — | Crossref records, 2026-12-14; pages 45-52 of Lakshmibai-Sandhya: not in the Crossref record |
