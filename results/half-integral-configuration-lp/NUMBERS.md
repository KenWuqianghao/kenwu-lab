# Numbers in the paper and their sources

Check outputs are the files in `checks/expected/` (each equal to a fresh run by
`bash checks/ci.sh`). "Lean" names a theorem of `lean/Solution.lean`.

| Number in the paper | Source |
|---|---|
| 12 machines, 20 jobs, sizes 1 (12 point jobs) and 3 (8 fillers) | `checks/instance.json`; `vcheck_main.txt` ("n=20 m=12"); Lean `P` with r = 2 |
| Each machine allows 5 jobs (3 points, 2 fillers); each job is allowed on 3 machines | `checks/instance.json` (`M`) |
| Total processing time 36 = 12 · 3 | `certificate.txt` steps 2 and 3; Lean `sum_p` |
| 36 ≤ 12T ≤ 24 for T ≤ 2, so LP(P*) = 3 | `certificate.txt` step 2 ("36 > m(T-1) = 24"); `vcheck_main.txt` ("CLP(P,T-1) feasible (exact simplex): False"); Lean `isLeast_q` |
| Value 1/3 on each configuration of load 3; 3 such configurations per machine | `checks/instance.json` (`x`, 36 entries of 1/3); `certificate.txt` step 1; Lean `full_is_opt`, `x0_mem` |
| 36 full configurations, each with 0 or 3 point jobs of copy 0 | `certificate.txt` step 4 |
| Σ w_j = 4, 2 · 4 = 8, not a multiple of 3 | `certificate.txt` step 5 |
| 10 configurations per machine at T = 3 | `vcheck_main.txt` |
| 2227 search nodes for P*, no half-integral point; control at T = 4 finds one | `vcheck_main.txt` ("search nodes: 2227", "control T=4: True") |
| IP(P*) = 4, gap 4/3 | `ip.txt` (makespan 4); no integral point at T = 3 by the main theorem |
| 2/3 · 4c fillers, integer for c = 3, so 8 fillers | arithmetic (paper, Section 3.1) |
| Second instance: 5 machines, 14 jobs, LP(P) = 14, the list p and the sets ℳ_j | `checks/instance_small.json`; `vcheck_small.txt` ("n=14 m=5 T=14") |
| 68 > 5 · 13 = 65 | `vcheck_small.txt` ("volume=68", "volume > m(T-1): True"); `small.txt` step 2 |
| 12 nonzero entries, values 1/3 and 2/3 | `checks/instance_small.json` (`x`); `ci.sh` checks both |
| 9, 74, 105, 49, 70 configurations at T = 14 | `vcheck_small.txt` |
| 155269 search nodes, no half-integral point | `vcheck_small.txt`; `small.txt` step 3 (second search) |
| 68 < 70 = 5 · 14 (volume not tight) | arithmetic |
| 400 random instances per seed; 282 and 281 with a half-integral point | `control1.txt`, `control2.txt` |
| Gap between 3/2 and 11/6 (restricted assignment); 3/2 and 1.749 (graph balancing) | the source PDF, pages 23:8 and 23:9 (statements of the source, with its references [1], [14], [15], [16], [27]) |
| Conjecture 10 on page 23:10; definitions on page 23:8; v1 of 17 Sep 2026 | the source PDF (arXiv:2609.19967v1) |
| Jansen-Rohwedder graph balancing preprint of 2 Nov 2018 | arXiv API record of 1811.00955 (published 2018-11-02) |
| Svensson, STOC 2011, pages 617-626 | Crossref record of doi:10.1145/1993636.1993718 |
| Family P_q: q(q+1) machines, (q+1)(2q−1) jobs, LP = q, q full configurations per machine, weight 1/q, makespan q + 1 | hand proof (paper, Section 4); Lean `isLeast_q`, `full_is_opt`, `ptsWeight_eq` (all q); `family.txt` (q = 2..6) |
| Union example: gap 3/2, 18 machines, 29 jobs | `family.txt` (last line); gap by Proposition 6 |
| Deletion: q−2 fillers, q(q−1)+1 remain, half-integral point | hand proof (Proposition 8); `salvage.txt` (q = 3..12) |
| Slack: T ≥ 4/3 · LP for q = 3; 4/3 · 1.749 > 2.3 > 11/6; 4/3 · 3/2 = 2 | hand proof (Proposition 7); `salvage.txt`; arithmetic |
| 10-job instance: LP = 14, IP = 15, 1022 subsets, 15308 machine lists; without jobs 1, 5, 6 and with M_0 = {1,4}: LP = 13, IP = 15 | `salvage.txt` |
| Lean: compiles in about 15 s; axioms propext, Quot.sound, Classical.choice for each of the three theorems | `lake env lean lean/Solution.lean` from the shared workspace (real 13.7 s and 16.6 s) |
| README times: 0.4 s, 1.6 s, 3 s, 8 s, 100 s, 2 min; comparator 90 to 115 s | measured runs on the Steam Deck (vcheck main 0.39 s, vcheck small 1.65 s, control 3.0 s, family 7.7 s, salvage 99 s, lean-compare 87 s and 113 s) |
