# Numbers in the paper and their sources

| Number in the paper | Value | Source |
|---|---|---|
| Samples in identity check A | 4161 | `data/expected_identity.txt` (`A ok`) |
| Models in identity check B | 40 | `data/expected_identity.txt` (`B ok`) |
| Cases and largest ratios in check C | 1659; 0.354; 0.119 | `data/expected_identity.txt` (`C ok`: 1659 inequalities, 0.3540, 0.1192) |
| Exact lower bounds | 0.2725 (k = 4000, n = 3997), 1.0347 (k = 12000, n = 11996) | `data/expected_exact_bound.txt` |
| Illustrative largest risks | 0.42, 1.16, 2.60, 4.31 | `data/expected_spikes.txt` (0.4194, 1.1550, 2.5970, 4.3121) |
| Crossing fraction range | 50–64 % | `data/expected_window.txt` (0.505, 0.560, 0.525, 0.640) |
| 32, 33, 34, 1/25, a²/1250 and the other constants | | paper, proofs; checked by hand |
| 9/32, 1/4 | | paper, Section 3 |
| Verifiers | two AI verifiers, both "HOLDS" | the two reports are not published with this result, so a reader cannot check them |

Places in the sources: Barron 1987 Problem 3.20 and Lemma 1; Barron 1998 pp. 46–49 (reply, and J. K. Ghosh's question); Grünwald and Kotłowski p. 813–816; Martin, Hong and Walker p. 4 (the sentence about the Cesàro average). Sentences in quotation marks in the paper are copied from the sources.

After the verifiers' reports, the wording repairs of their defect lists were made (wording in the proof text and the constants of Proposition 2). The final text, and this paper, were not read again by a verifier.
