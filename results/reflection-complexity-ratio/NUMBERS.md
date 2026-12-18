# Numbers and their sources

Each number in the paper and in `README.md`, with its source. "PDF text" is the text of the arXiv PDF, read in
December 2026.

| Number or statement | Where | Source |
|---|---|---|
| Conjecture 29: limit 1/2 or 1, for any sequence | paper §1 | arXiv:2406.09302v4, Section 3 (PDF text) |
| Conjecture 35: the same for aperiodic sequences | paper §1 | arXiv:2610.14637v1, Section 6.3 (PDF text) |
| (011)^ω has ratio 2/3 for n ≥ 3 | paper §1 | three factors 011, 110, 101 (extended periodically) of each length n ≥ 3 and two classes; the sequence is in Remark 40 of arXiv:2406.09302v4 |
| Lean disproof of the periodic form, merged 2026-12-08 | paper §1 | lean4human, PR 2 of ReflectionComplexityRatioLimit, `mergedAt` 2026-12-08T00:11:43Z |
| (233)^ω has limit 2/3; the conjecture for sequences closed under reversal with polynomial complexity | paper §1 | Dvořáková, Pelantová, Theory Comput. Syst. 70 (2026), article 35, Section 6 (open-access journal text, read 2026-12-15 by a verifier) |
| He: all rational values in (1/2,1); binary value 4/5; sentence on the open values | paper §1 | PDF of doi:10.5281/zenodo.25040258 (Theorem 1 and Section 3), read 2026-12-14; record created 2026-12-10T08:52:30Z |
| Note on the author's website, 10 December 2026, after He's record | paper §1 | pull request 40 of `KenWuqianghao/kenwu-lab`: opened 2026-12-10T03:35:40Z, merged 2026-12-10T23:20:10Z |
| Theorem 11, Corollary 26 of the first paper; Remark 37 of the second | paper §1 | PDF texts |
| P(n) log(P(n)+1)/C(n) → 0 for aperiodic sequences | paper, Proposition 4 | Shallit, arXiv:2606.08127v3, Theorem 4 (PDF text) |
| C(n) = ⌊(n+1)²/4⌋ + 2, r(n) = ⌊(n²+2n+15)/6⌋, n ≥ 2 | Theorem 2 | proof in §3; `lean/Solution.lean`: `complexity_tri`, `reflComplexity_tri`; brute force for n ≤ 160 and n = 250, 1000 |
| First values (1,1), (2,2), (4,3), (6,5), (8,6), (11,8), (14,10), (18,13), (22,15) | §3 | `checks/expected/verify.txt` |
| C(1000) = 250502, r(1000) = 167002 | §3 | `checks/expected/independent_check.txt` |
| M(n) = 2[n²/12] − ⌊n/3⌋ and the formula with M(n), P(n) | Remark 6 | proof there; brute force for 2 ≤ n ≤ 160 in `checks/verify.py` |
| Table 1 | §2 | `checks/expected/verify.txt`, lines `p = …`; `checks/paper_numbers.py` compares them |
| Table 2 | §4 | `checks/expected/verify.txt`, lines `s = …`; `checks/paper_numbers.py` compares them |
| At most 9n exceptional words | §2 | proof in §2; asserted in `checks/verify.py` for the lengths of Table 1 and n ≤ 8 |
| Journal data of the two Theory Comput. Syst. items | bibliography | Crossref records of 10.1007/s00224-025-10234-x and 10.1007/s00224-026-10278-7, read 2026-12-14 |
| Axioms of the six Lean theorems: `propext`, `Classical.choice`, `Quot.sound` | §5, README | `#print axioms` at the end of `lean/Solution.lean`, Lean v4.36.0, 2026-12-15 |
| `LEAN_AUDIT checked 402`, no other axioms in any declaration | this file | the audit command of `tools/lean_audit.py`, run with the same Lean and Mathlib build outside the lab workspace |
| Build time 63 s (96 s CPU) | README | one run on a Steam Deck that also ran other jobs |
