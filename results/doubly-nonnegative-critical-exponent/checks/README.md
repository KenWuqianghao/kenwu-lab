# Checking guide

Run the commands from the result folder.

| Command | What it checks | Time (one Steam Deck core) |
|---|---|---|
| `python3 -I checks/check.py` | the points below | about 1 s |
| `bash checks/ci.sh` | the same, and that the numbers occur in `paper/paper.tex` | about 1 s |

`check.py` (standard library; exact integers and rational interval arithmetic):

1. The integer matrix M (k = 4): characteristic polynomial, entries of M^2, entry (1,2) of M^5. The same for M + I.
2. The matrix S of the paper and S + I (k = 4), exponent 5/2.
3. A matrix of order 6 (k = 5), exponent 7/2. It is not printed in the paper.
4. One matrix A_eps of the proof (positive semidefinite, before the shift by eta I) for each k = 4, ..., 8, exponent k - 3/2.

For parts 2 to 4 the program isolates the roots of the minimal polynomial in rational intervals, so the number of distinct eigenvalues and the sign of the entry are exact results.

Not checked by a program: the proof for all k and all t, and the theorem of Guillot, Khare and Rajaratnam.
