# Numbers in the paper and their sources

| Number in the paper | Value | Source |
|---|---|---|
| c1, c2, W0, e, 9e | < 4.171, < 0.849, < 5.170, < 5.095, < 45.86 | `data/expected_all.txt` line 1 (4.17003, 0.84851, 5.16914, 5.09384, 45.84459) |
| gcd g of F and G divides 2¹⁰3²5² | | proof (Section 2.4 (a)); `all.py` also tests it on 360 points (`C0 sanity`), which the proof does not use |
| Candidates with H(X) ≤ 78 (the proof shows that none has ĥ < 0.19) | 14 X-coordinates and their (m, n) | `data/expected_all.txt` (`C1`); 181 exact square tests |
| ĥ(G1), ĥ(G2), ⟨G1, G2⟩ | [0.19708, 0.19711], [0.43562, 0.43565], [−0.07422, −0.07418] | `data/expected_all.txt` (`C2`) |
| Regulator bounds, index | R0 > 0.0803, R0 < 0.0859, index² < 4 | `data/expected_all.txt` (`C2`: 0.08035, 0.08587, 3.17) |
| Box | \|m\| ≤ 15, \|n\| ≤ 10 | `data/expected_all.txt` (`C2`) |
| C3 | 1550 points, 12 pass, X = ±6, ±10, ±30, roots {−7, −3, 1, 9} | `data/expected_all.txt` (`C3`) |
| #E(F7), #E(F11) | 13, 15 | proof; checked by hand |
| D(t) coefficients | 3125, −600194092, 3111696000000 | `data/expected_cert.txt` line 1; `data/expected_descent_check.txt` line 1 |
| a, b, b″ and their factors | −150048523; 2⁶3⁴5¹¹7⁴; 11²31²5569³ | `data/expected_descent_check.txt` line 2 |
| Places that exclude d | 2, 3, 7 (E′); 2, 11, 31 (E″) | `data/expected_cert.txt` |
| Surviving classes | {1, 5}, {1, 5569} | `data/expected_cert.txt`, `data/expected_descent_check.txt` |
| #E′(F13), #E′(F17) | 14, 22 | `data/expected_cert.txt` (last line) |
| Verifiers | two AI verifiers, both "HOLDS" for each theorem | the reports are not published with this result, so a reader cannot check them |
| PARI/GP ranks; points on y² = D(t) of height ≤ 10⁵ | 2; 0; only t = 0 | verifiers' reports; not used by the proofs |

The constants of Sections 2.3 and 2.4 (5.52, 34.24, 0.85, 12.75, 230400, 147200/27) are in the proof and are checked by hand.

Theorem 1 (Rubel(4)): both verifiers read the corrected text again. After that, "181" replaced "about 190", and an assertion for c1 and c2 was added to `all.py`. Theorem 2 (Rubel(5)): after the verifiers' reports, the wording of the descent step was changed; that text was not read again by a verifier. For this release, the output labels of `cert.py` were renamed (E to E′, E′ to E″), one wrong label in its printout was corrected, one unused function was removed, and assertions were added to `cert.py` and `descent_check.py`. The computed values did not change: the outputs are the same as before, except for the labels.
