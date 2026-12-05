# Numbers in the paper and their sources

Inputs: `VERIFY-final-fable.md` (final verify of draft 5, verdict HOLDS) and `PRIOR_ART-2.md` (second prior-art search, 2026-12-05). Both are applied below. The prior-art statements in the paper (Sections 1, 7 and 9), in `README.md` and in `result.json` follow `PRIOR_ART-2.md`.

| Number in the paper | Value | Source |
|---|---|---|
| Check A: degrees m of (T) | m = 1..6 | `data/expected_check_steps.txt` lines 1-6 |
| Check B: degrees m | m = 1..4 | `data/expected_check_steps.txt` lines 7-10 |
| Check C: degrees D of invariant binary forms | D = 1..30, kernel dimension 1 | `data/expected_check_steps.txt` line 11 |
| Check D: solution dimensions (m+1)² | 4, 9, 16 for m = 1, 2, 3; K = 2m..2m+3 | `data/expected_check_steps.txt` lines 12-14 |
| Check F: powers k | k = 1..3 | `data/expected_check_steps.txt` line 16 |
| Numeric control: sample pairs | 480 (60 points × 8 directions) | `checks/numeric_tables.py` (`n=60`, 8 directions) |
| Numeric control: kernel dimensions | m + 1 (circle, line), 1 (ellipse, parabola), m = 1..4, r = 0.3, 0.9, 3 | `data/expected_numeric_tables.txt` lines 1-12 |
| Numeric control: ellipse semi-axes, parabola | 1.3 and 1; y = x² | `checks/numeric_tables.py` (`ell(1.3,1)`, parabola `th + 1j*th**2`) |
| Numeric control: gap | smallest nonzero relative singular value 4e-07, largest zero one 2e-16 | `data/expected_numeric_tables.txt` line 13 |
| Verifiers | five AI verifiers, all "HOLDS"; four read drafts 3/4, one read draft 5 | source `VERIFY.md`, `VERIFY-fable.md`, `VERIFY-opus.md`, `verify-fable2/VERIFY-fable2.md`, `verify-opus2/VERIFY-opus2.md`, `../VERIFY-final-fable.md`; the reports are not published |
| Verifier counterexample search | 5 non-circular curves, 6 values of r, total degree ≤ 8, and ≤ 12 for the ellipse and the parabola (exact rank mod p); least squares m ≤ 2 and one run for m = 3 | `verify-fable2/VERIFY-fable2.md` ("Counterexample attempts"); `VERIFY-opus.md` (v5: m = 1, 2; one run for m = 3); corrected after `../FINAL-READ-fable.md` F2 |
| Final read of this text | one AI referee, 5 December 2026, verdict PUBLISHABLE, no FATAL issue, 8 FIXABLE (write) issues | `../FINAL-READ-fable.md`; the report is not published |
| Prior-art search list and "Not checked" list (Section 9) | OpenAlex citers of 9 works (6 cited in the paper + 3 related), arXiv API, Semantic Scholar citations, zbMATH Open, Stack Exchange, GitHub, Zenodo, Hexagon, Palomar (from 2026-12-03); not checked: MathSciNet, Google Scholar, Semantic Scholar keyword search (HTTP 429), journal versions of 1605.03372 and 2001.02119 and other paywalled texts, full texts in Russian, theses (Vocke 2021), Palomar before 2026-12-03, Hexagon full text, GitHub outside default branches | `../PRIOR_ART-2.md`, sections "Queries" 1-8 and "Not checked" |
| Bhandari numbers | Theorem 1.1, Prop. 4.2, (3.7), Sect. 5 (Props. 5.1, 5.4, 5.5), Prop. 6.5, Prop. 7.1, Prop. 7.2, Lemma 8.1; v2 of 19 Oct 2026; r < r0(γ)/2 | checked by the writer in the text of the arXiv:2609.18937v2 PDF (`pdftotext` of the cached PDF, sha256 3461a680…5c57) |
| Bialy–Mironov numbers | Definition 1.1, Example 1, (1), Theorem 1.2, Corollary 1.3, Proposition 1.4, Corollary 1.6, Remark 1 | checked by the writer in the text of arXiv:1605.03372v1 |
| Survey section | 4.2.1, quote word for word; reference [17] = Bialy–Mironov 2016 | checked by the writer in the text of arXiv:1804.03737v2 (lines 736-739) and by the final verifier in its TeX source |
| Bibliographic data (volumes, pages, DOIs) | as in the reference list | Crossref API records and arXiv API records, read by the writer on 2026-12-05; arXiv DOI of 2609.18937 resolves to its abstract page |
| Gate numbers in README | gate 1 below 1 in 10; gate 2 about 0.1 before discount; gate 3 about 0.4 | `gate/gate1-all-fields.md`, `gate/gate2-weak-field.md`, `gate/gate3-all-fields-with-draft.md` |

## Issues of the final verify (`VERIFY-final-fable.md`, all FIXABLE (write)) and where the paper fixes them

| Issue | Fix in the paper |
|---|---|
| W1: old draft-4 text in case (ii-2); (N) still in Step 2 | Proposition 11, last paragraph: the case b ≠ a is excluded with (T) only, for all m. (N) is not stated; Section 4 says "we use only (R) and (T)". |
| W2: old sentence "k = 1 or −1" in Step 5 | Lemma 12: only k = −1, from the residues at the pole of case (i). |
| W3: how the cases combine; Jordan curve as a finite union of C¹ arcs | Paragraph after Lemma 12 ("Fix one pole p ..."). Theorem 2(c) states that each Jordan curve is the union of finitely many arcs of the family and their end points; the proof of (c) uses that each closure lies on the closed circle or line. |
| W4: "smooth point" in Definition 1.1; continuity; non-constant | Section 2, paragraph after Definition 1, with the replacement text of the verifier. The theorem is stated for a family of C¹ arcs. |
| W5: regularity argument in Step 1 | Proof of Lemma 4 (measure dx dy dφ, distributions, Δ^N a = 0, decomposition with holomorphic h_i). The decomposition is written in z̄ powers with holomorphic h_i, the same argument as the verifier's text with z and w exchanged. |
| W6: "tangent of the reduced curve" | Proof of Lemma 9: irreducible factor h, h_Z G′ + h_W conj(G′) = 0, u = −h_W/h_Z. Deviation: the reason that h_Z is not identically 0 is that h_Z = h_W = 0 at infinitely many points would make them singular points of the irreducible curve h = 0. The verifier's reason ("conj G would be constant") is not used. |
| W7: why α/π is irrational for a dense set; last step | Proof of Lemma 13(1): α is analytic and not constant, so α/π is rational for at most countably many R; then ∂_θ F = i(Z F_Z − W F_W) vanishes on an open set, hence everywhere. |
| W8: scope sentence | Corollary 3 (convex domain with piecewise smooth boundary: disk for every β) and Section 9, first item (polynomial in the velocity; outer billiards, non-constant fields not covered). |
| W9: Bhandari numbers; draft title line | Section 7 and Section 1: the numbers were checked against the arXiv:2609.18937v2 PDF (see the table above). The title line of the draft is not in the paper. |

## Final read fixes (`FINAL-READ-fable.md`, 2026-12-05, all FIXABLE (write))

The replacement text of the referee is used word for word, except where the table says otherwise.

| Issue | Place of the fix |
|---|---|
| F1: continuity on the union; Φ real | Theorem 2, statement; Section 2, paragraph after Definition 1. Also Section 9, item "Regularity" (same wording, for consistency; not in the referee's text). |
| F2: verifier paragraph; search numbers | Section 8, last paragraph. Additions: "on 5 December 2026"; the last sentence is kept and now names the reports of the verifiers and of the referee. README, status paragraph (adds "on 5 December 2026 and found no error in the proof"). |
| F3: setting of BMS20 Definition 2.2 | Section 1, third item of the contribution list; README, "What this adds", item (3). |
| F4: smooth closed boundary with no corner | Proof of Corollary 3. |
| F5: citation of Proposition 11(i) | Proof of Lemma 12, first sentence. |
| F6: Ω_r of BM16 | Section 7, second item. |
| F7: lemma numbers and sign in comments | `checks/check_steps.py`, comments of parts A, B (number and sign), C, D. Code and outputs are unchanged. |
| F8: h_Z(G, conj G) not identically 0 | Proof of Lemma 9. |
| Note (1): run time | README, "Check it": "about 30 s". |
| Page count | The fixes made the paper 11 pages. The reference list is now in `\small` type; the paper is 10 pages. |

## Other changes against draft 5

- The paper rewrites draft 5 for readers. The steps and the formulas are the same. The curve G = z + irt is written with its derivative G′ = (1 − rκ)t; the circle conclusion of Lemma 12 uses d/ds[(z − c)(w − c̄)] = 0 in place of an angle argument; the proof of (c) uses the connectedness of each Jordan curve in place of "neighbouring arcs share a point". These are not new claims.
- `checks/check_steps.py` differs from the source script: (T) is checked for m = 1..6 (was 2..5), the next-to-top identity (N) is no longer checked (the proof does not use it), and parts B, E and F are new. `checks/numeric_tables.py` prints the kernel dimensions without the per-case singular values, asserts the expected dimensions, and prints one line with the gap.

## Credits added after `PRIOR_ART-2.md`

Each quote and number below was checked by the writer in the full text cached by the prior-art search (`../tmp/pdf/<id>.txt`, from the arXiv PDF) on 2026-12-05. Version data are from the arXiv API on 2026-12-05.

| Credit in the paper | Where | Source |
|---|---|---|
| Bhandari proved the strong-field case: C^∞ simple closed boundary, coefficients C^∞ up to the boundary, 0 < r < r0(γ)/2, no convexity; Theorem 2(c) and Corollary 3 are his result in that range | Abstract; Section 1 ("The strong field"); Section 7, first item; README; result.json summary | arXiv:2609.18937v2 (19 Oct 2026), abstract, Theorem 1.1, (1.3) (`a_kl ∈ C^∞(Ω+)`); `PRIOR_ART-2.md` verdict and credit list |
| Contribution stated against Bhandari: r ≥ r0(γ)/2 (weak and intermediate fields); piecewise C^1 boundary, corners, several curves, continuous coefficients; Lemma 4 with no full Larmor circle | Section 1 ("Result and contribution"), Section 7 | `PRIOR_ART-2.md` verdict ("Our contribution is the remaining range of r ..., the lower regularity, and the step 'no full Larmor circle is needed'") |
| Bialy-Mironov-Shalom, Remark 2: "we conjecture that the complete circles in formulation of Theorem 2.4 can be replaced with arcs of radius r. If this conjecture holds, one can extend Theorem 2.4 to functions F ∈ C(Ωr), which means that the coefficients of the first integral Φ in Definition 2.2 can be assumed only continuous." Lemma 4 is related to it; it does not prove it | Abstract; Section 1, third item; Section 7 | arXiv:2001.02119v1, Section 2.3, Remark 2 (after Theorem 2.4) |
| Bialy-Mironov-Shalom, Theorems 2.3 and 2.4 (F smooth; F polynomial if polynomial on each circle C_s about a boundary point) | Section 7, second item | arXiv:2001.02119v1, Section 2.3 |
| Glutsyuk: "its version for magnetic billiards (an open conjecture, with a substantial progress made in [7, 10])"; [7] = Bialy-Mironov 2016, [10] = Bialy-Mironov, Russ. Math. Surveys | Section 1 | arXiv:2301.00464v3 (12 Aug 2023), Section 1.7 "Historical remarks" |
| Bialy-Mironov survey: "The only known example of an integrable magnetic billiard is a circular billiard in a constant magnetic field."; open questions 9.4 (1) total integrability in a strong field, (2) variable fields. It does not call the polynomial all-field problem open. | Section 1 | arXiv:2510.03790v2 (18 Oct 2025), Sections 7 and 9.4; arXiv comment "Submitted to the proceedings of ICM 2026" |
| Albach et al.: "The only known example of an integrable magnetic billiard is a circular billiard."; Question 1 (total integrability, strong field). It does not call the polynomial all-field problem open. | Section 1 | arXiv:2602.12896v1 (13 Feb 2026), contribution of M. Bialy, Question 1 |
| Bialy-Mironov, sphere and hyperbolic plane (other surfaces not covered) | Section 9, first item | Crossref record of doi:10.1070/RM9871 (vol. 74, no. 2, 187-209, 2019); `PRIOR_ART-2.md` credit list |
