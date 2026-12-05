# Numbers in the paper and their sources

| Number in the paper | Value | Source |
|---|---|---|
| Circle, smallest eigenvalues | −0.254172 (λ = 0.1, 12 points), −4.88964e-5 (λ = 1, 40), −6.13336e-18 (λ = 4, 64) | `data/expected_gram.txt` (`circle` lines); the same values as `verify-fable/VERIFY-fable.md` (−0.2541725, −4.889635e-5, −6.1333e-18) |
| Sphere S², smallest eigenvalues | as for the circle (λ = 0.1, 1, 4; 12, 40, 64 points) | `data/expected_gram.txt` (`sphere` lines) |
| Tetrahedron surface | −0.328338 (λ = 1), −0.114516 (λ = 4), −0.0433672 (λ = 10); 30 points, step 0.12 | `data/expected_gram.txt`; same as VERIFY-fable.md (−0.3283, −0.1145, −0.0434) |
| Pillow, 9 points | −0.0638414 for λ = 10², 10⁴, 10⁶ | `data/expected_gram.txt`; VERIFY-2.md reports the ratio w'Gw/w'w = −0.0638 for λ = 100 (v2_cert.py) |
| Control, Euclidean line | +4.46811e-9 (λ = 1), +0.0468616 (λ = 8); 12 points, step 0.25 | `data/expected_gram.txt`; VERIFY-fable.md (+4.47e-9, +0.0469) |
| Series identity | 400 terms, 60 digits, error < 1e-40; λ = 0.1, 1, 5; s, t in {−2, −0.5, 0, 0.3, 1.7} | `data/expected_series.txt`, `checks/check_series.py` |
| Interval precision | 60 digits (eigenvectors), 80 digits (intervals) | `checks/check_gram.py` |
| Prior-art search (Section 7) | OpenAlex: 112 citing works 2023–2026, 4 keyword searches; arXiv API: 17 queries | `gaussian-kernel/PRIOR_ART-2.md`, sections 1 and 2 (not published with this result) |
| COLT 2016 pages | 1647–1650 | PMLR page proceedings.mlr.press/v49/feragen16.html |
| Li 2024 | Bull. LMS 56 (2024), no. 1, 263–273, doi:10.1112/blms.12928 | arXiv abstract page of 2303.06558 (journal reference) |
| Gneiting 2013 | Bernoulli 19 (2013), no. 4, 1327–1349, doi:10.3150/12-BEJSP06 | Crossref record of the DOI; header of arXiv:1111.7077v5 |
| Wood 1995 | Statist. Probab. Lett. 24 (1995), no. 2, 157–164, doi:10.1016/0167-7152(94)00162-2 | Crossref record (no abstract); reference list of arXiv:1111.7077v5 |
| Huang, Zhang, Robeson 2011 | Math. Geosci. 43 (2011), 721–733, doi:10.1007/s11004-011-9344-7 | Crossref record (no abstract) |
| Da Costa, Mostajeran, Ortega 2023 | GSI 2023, LNCS, 426–435, doi:10.1007/978-3-031-38271-0_42 | Crossref record |
| Da Costa, Mostajeran, Ortega, Said 2025 | SIAM J. Math. Data Sci. 7 (2025), no. 2, 752–776, doi:10.1137/23M1613566 | Crossref record |
| He 2026 | Zenodo preprint, published 2026-12-03, doi:10.5281/zenodo.24802470 | Zenodo API record 24802470 and its PDF |
| Buescu et al. | Z. Anal. Anwend. 37 (2018), 1–24, doi:10.4171/ZAA/1599 | arXiv abstract page of 1802.07092 |
| Verifiers | three AI verifiers (two Claude Opus, one Claude Fable), all "HOLDS"; then one AI referee (Claude Fable) on the final text, 5 December 2026, "PUBLISHABLE", no fatal issue | source `VERIFY.md`, `VERIFY-1.md`, `VERIFY-2.md`, `verify-fable/VERIFY-fable.md`, `gaussian-kernel/FINAL-READ-fable.md` (not published with this result) |

Sentences in quotation marks in the paper are copied from: arXiv:2302.10623v1 Section 4; arXiv:2303.06558v1 Section 1.3; arXiv:2310.19270v2 p. 2; arXiv:2006.10160v6 Section 2.1; arXiv:1111.7077v5 Section 4.4 (before Theorem 8) and Section 4.5 (before Example 1). The places of the other cited statements: arXiv:1411.0296 Theorems 1 and 2; arXiv:1412.0265v2 Theorem 6.2; arXiv:2310.19270v2 Proposition 5.1 and Section 6; arXiv:1802.07092v1 Theorems 3.13 and 3.20; arXiv:2610.01910v1 Section IV.C and Algorithm 3.

Every reference in the paper was opened in this run, except the full texts of Wood 1995 and Huang–Zhang–Robeson 2011 (paywall; only their Crossref records were opened, and the paper says so): arXiv abstract pages (title, authors, journal reference, DOI) for all arXiv items, the full arXiv text for all of them (from the source cache `colt-open/cache/` or downloaded again into `tmp/refs/`), and the PMLR page for the COLT paper. Krein, Lukacs, Bochner and textbook facts of Riemannian geometry are named in the paper without a bibliography entry, because no source for them was opened.

# Credits added from PRIOR_ART-2 (2026-12-05)

Each credit was checked again in this revision against the source named in the last column.

| Credit in the paper | Place in the paper | Source opened |
|---|---|---|
| Circle: Gneiting 2013, Theorem 8(d) (analytic, not 2π-periodic ⇒ not in Ψ1); part (d) "rests on a result in Devinatz (1959)" | Section 1 list; Remark 2.2; Section 5 "Circle and spheres" | arXiv:1111.7077v5, Section 4.4 (full text) |
| Circle: Wood 1995 | Section 1 list; Section 5 | Not read (paywall). Cited after Gneiting 2013 (Theorem 8(b) "due to Wood (1995)") and Li 2024 Section 1.3; metadata from Crossref |
| All spheres S^d: Gneiting 2013, Example 1 (α = 2; result independent of c; Ψd nonincreasing in d) | Section 1 list; Section 5 | arXiv:1111.7077v5, Section 4.5 and Section 3 (full text) |
| S²: Huang, Zhang, Robeson 2011 | Section 1 list ("according to [Gneiting]"); Section 5 | Not read (paywall; Crossref and Semantic Scholar have no abstract; the open-access link in Semantic Scholar returned no file). Gneiting 2013 Section 4.5: "supplement and complete results of Huang, Zhang and Robeson (2011) in the case d = 2" |
| Spaces with an isometric circle: Da Costa–Mostajeran–Ortega 2023, Theorem 3 and Corollary 3 | Section 1 list; Section 5 | arXiv:2302.10623v1 (full text) |
| Closed, not simply connected: Li 2024, Main Theorem (and Corollary 1.5, Theorem 1.4) | Section 1 list; Section 5 | arXiv:2303.06558v1 (full text) |
| Compact symmetric spaces: Da Costa–Mostajeran–Ortega–Said 2025, Proposition 5.1 (Lemma 5.3; "compact" = "of compact type") | Section 1 list; Section 5 | arXiv:2310.19270v2 (full text); journal numbering not checked |
| For the circle, the result of step (a) follows from Gneiting's Theorem 8(d); the arXiv text has no proof of part (d), and we did not read one | Remark 2.2; Section 1 "Contribution"; abstract | arXiv:1111.7077v5, Section 4.4 |
| Noncompact hyperbolic plane: He 2026 (not claimed by us; proof not checked) | Section 1 "What is not claimed"; Section 5 "Noncompact spaces" | Zenodo record 10.5281/zenodo.24802470 (API metadata, description) and its PDF |
| Contribution limited to: simply connected, non-symmetric closed manifolds with no known isometric circle; Theorem 1 for general X; Corollaries 3 and 4 | Section 1 "Contribution"; abstract; README | `gaussian-kernel/PRIOR_ART-2.md`, "Verdict" and "Not covered" |
| Sources not checked: MathSciNet, Google Scholar, Semantic Scholar keyword search, paywalled full texts, Gneiting supplement, Devinatz 1959, books of Sasvári and Berg–Christensen–Ressel, theses | Section 7 "Sources that we did not check" | `gaussian-kernel/PRIOR_ART-2.md`, "Not checked" |

# Verifier corrections and where the paper fixes them

The internal results index listed "5 wording corrections in RESULT.md" as open. They are F1–F5 below (RESULT.md, section "Wording corrections from the Fable verifier", which merges the six items of VERIFY-fable.md). The other verifiers' requests are V1-* (VERIFY-1.md) and V2-* (VERIFY-2.md).

| Id | Correction asked | Place in the paper |
|---|---|---|
| F1 | Theorem 1 holds for a set with a symmetric d ≥ 0 (no triangle inequality) and for any interval | Section 1, "Results": Theorem 1 is stated for a set with a symmetric d ≥ 0; Lemma 2.1 for any interval; Remark 2.1 lists what the proof does not use |
| F2 | Corollary 2 needs a C² (or C^{1,1}) metric and "connected", or d = ∞ and k = 0 between components; state the compact-space corollary as the main one | Corollary 2 states "smooth Riemannian metric" and the convention for components; proof of Corollary 2 uses one component; Remark 3.1 says that C² / C^{1,1} were not checked; Theorem 1(ii) is the compact-space statement, and Corollaries 2 and 4 are proved from it |
| F3 | Corollary 3: "every unit-speed geodesic R → M"; the cut locus is empty | Corollary 3 statement and its proof (first paragraph) |
| F4 | Corollary 4: "each edge is in exactly 2 triangles"; the line cannot run along an edge; the cone argument at a vertex | Corollary 4 statement; proof of Corollary 4, Step 1 (cannot run along an edge) and Step 2 (cone development, quadratic |z(t)|²) |
| F5 | Prior art from prior-art/NOTES.md; MathSciNet, Google Scholar, OpenAlex, MathOverflow not checked | Section 5 (Related work) and Section 7 (Search and limits; OpenAlex and MathOverflow were searched in round 2) |
| F6 (VERIFY-fable item 5) | "PD" means positive semidefinite Gram matrices; the strict sense is also answered | Remark 2.1 |
| V1-1 | Corollary 3: treat the same direction with r ≠ s and the vector 0 | Proof of Corollary 3, second paragraph (d(p, exp_p v) = |v|, the case r = 0) |
| V1-2 | Corollary 4: accumulation of edge crossings (limit point; flat disc; cone with convex quadratic distance) | Proof of Corollary 4, Step 2 |
| V1-3 | "crosses edges transversally or stays off vertices": replace "or" by "and" | Proof of Corollary 4, end of Step 2 ("avoids V, and crosses edges transversally") |
| V1-4 | Folded edge: subdivide at the midpoint; a triangle glued to itself is permitted; triangulate nonconvex faces; non-manifold vertices are harmless | Corollary 4 statement ("the two sides can belong to one triangle"); proof of Corollary 4, "Reductions" |
| V1-5 | Local isometry in the global metric d (paths that leave the ball are long) | Proof of Corollary 4, Step 3 |
| V1-6 | "Complete" and "connected" are necessary in Corollary 3 (R² minus a point) | Remark 3.2 |
| V1-7 | Dimension 0 and "without boundary" excluded; M nonempty | Corollary 2 statement (nonempty, n ≥ 1); Remark 3.1; sentence after the proof of Corollary 4 |
| V2-1 | Buescu–Paixão–Oliveira: Theorem 3.20 is about class S_n, the analytic analogue is Theorem 3.13 for a complex domain; say "related", not "this is the lemma" | Section 5, "Propagation of regularity" |
| V2-2 | The "Question" is a paraphrase of the suggestion in Da Costa et al. Section 4 and Li Section 1.3, not a quote | Section 1, "History" (quotes, and "Neither source states it as a formal question; the wording above is ours") |
| V2-3 | Do not claim: circle embedding question, Li's quantitative question, COLT 2016 conjectures | Section 1, "What is not claimed"; Section 4, "Fixed samples, and practice" |
| V2-4 | Feragen–Lauze–Hauberg assume all λ; do not call Theorem 1 "stronger" | Section 1, "History" and "What is not claimed" |
| V2-5 | Borovitskiy et al.: cite the passage and state the difference | Section 4, "Fixed samples, and practice" |
| V2-6 | Da Costa et al. 2310.19270: compact case is a special case of Corollary 2; hyperbolic cases mean Corollary 3 must not be read as existence | Section 1, "Results" (paragraph after Corollary 4); Remark 3.2 |
| V2-7 | pillow.py positive rows look like failed controls; use the v2_cert.py certificate | `checks/check_gram.py` (pillow certificate for λ = 10², 10⁴, 10⁶); Table 1; pillow.py is not used |
| V2-8 | arXiv:2610.01910 (meshes) assumes a threshold length scale; target of Corollary 4 | Section 4, "Fixed samples, and practice" |

None of these corrections changes a statement. One AI referee read the corrected text on 5 December 2026 (next section).

# Final read fixes

One AI referee (Claude Fable) read the final text on 5 December 2026 (`gaussian-kernel/FINAL-READ-fable.md`, not published with this result). Verdict: PUBLISHABLE, no fatal issue, eight fixable issues. The fixes below use the referee's replacement text. No verifier read the text again after these fixes.

| Issue | Correction | Place |
|---|---|---|
| 1 | The ellipsoid is not an uncovered case (it contains an isometric circle, so Da Costa–Mostajeran–Ortega 2023, Corollary 3, covers it). The ellipsoid example is removed; "S² with a generic metric" stays, with "we found no result that gives an isometric circle in it" | Abstract (paper, README, `result.json`); Section 1 "Contribution"; README first paragraph after the list |
| 2 | Corollary 4, Step 1: count directions for each finite sequence of sides, not of faces (two faces can share more than one side) | Proof of Corollary 4, Step 1 |
| 3 | A fixed sample shows only that the sample must depend on λ; the number of points need not grow (pillow: 9 points for each λ ≥ 100) | Section 4, "Fixed samples, and practice", first two sentences |
| 4 | For the circle, the result follows from Gneiting's Theorem 8(d); the proof idea is not claimed to be the same (no proof of part (d) was read) | Abstract (paper, README, `result.json`); Section 1 "Contribution"; Remark 2.2 (first and last sentence); README "key step" paragraph |
| 5 | Pillow certificate holds for each λ ≥ 100, with the points scaled by 10λ^{-1/2} | Section 6, paragraph after the verifier paragraph |
| 6 | Corollary 4 statement: "each side is glued to exactly one other side (the two sides can belong to one triangle)" | Corollary 4 statement |
| 7 | Typo "exp(-lambdad^2)" → "exp(-lambda d^2)" | `result.json`, "abstract" |
| 8 | Proof of Corollary 3: "(trivially for v=0)" added | Proof of Corollary 3, second paragraph |

The sentences about verification also changed: Section 6 and the README now say that one AI referee read the final text on 5 December 2026, found no fatal issue, and that the corrections from that read were applied afterwards.

# Clean rerun (2026-12-05, after the final read fixes)

Copy of `release/` in `gaussian-kernel/tmp/final-fix/geodesic-gaussian-kernel-closed-manifolds`, new venv (`uv venv --seed -p 3.13`, CPython 3.13.18), `bash checks/ci.sh`, 18 s:

```
ok: data/expected_series.txt
ok: data/expected_gram.txt
ci.sh: all checks passed
```

`PYTHONDONTWRITEBYTECODE=1 python3 lab/tools/check_result.py <copy>`: `ok: 1 result(s)`. The PDF was built again with Tectonic: 10 pages. To keep 10 pages, the top and bottom margins changed from 1 in to 0.9 in, and the space between bibliography items was set to 0.

# Clean rerun (2026-12-05, after the PRIOR_ART-2 revision)

Copy of `release/` in `gaussian-kernel/tmp/geodesic-gaussian-kernel-closed-manifolds`, new venv (`uv venv --seed -p 3.13`, CPython 3.13.18), `bash checks/ci.sh`, 21 s:

```
ok: data/expected_series.txt
ok: data/expected_gram.txt
ci.sh: all checks passed
```

`PYTHONDONTWRITEBYTECODE=1 python3 lab/tools/check_result.py <copy>`: `ok: 1 result(s)`.
