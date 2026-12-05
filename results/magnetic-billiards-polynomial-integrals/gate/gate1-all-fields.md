# VALUE: magnetic-billiard-all-fields (gate, 2026-12-01)

## Verdict: REJECTED (fails: chance)

- Value: PASS, narrow. Basis `history`: a survey by other authors names the statement as open, and two groups worked on it.
- Chance: FAIL. The full statement (every field strength) is below 1 in 10 after discount. The likely outcome is a partial result.

## Two-sentence description
A charged particle moves in a flat convex box in a uniform magnetic field and bounces off the wall; the round box has an exact
extra conserved quantity that is polynomial in the velocity. Is the round box the only one, at every field strength?

## Strongest argument against the target
1. The attack depends on one preprint that no referee and no second author checked. arXiv:2609.18937v2 (one author, 2 months old)
   has a "Generative AI disclosure": ChatGPT was used to "test candidate arguments". Semantic Scholar shows no citer (scout record,
   not rechecked). An error there makes all 10 hours void, and the session must first audit that proof.
2. The task says the reflection identities are local. The proof is only partly local. Step 1 is global: it uses "the turning-number
   identity for a positively oriented smooth Jordan curve" to get deg Q_m = m and Zeros(Q_m) inside the table. A corner or a
   non-embedded parallel curve breaks this step. The scout has a replacement for one sub-case and writes "I did no computation".
3. Intermediate field (r_0/2 <= r, beta >= min k): no theorem gives the polynomial F on the space of Larmor centres without the
   extra hypothesis of Bialy-Mironov Remark 1. Bialy-Mironov(-Shalom) wrote "out of reach" two times (2016, 2020). This part
   needs a new idea. It is not a transfer.
4. The scout wanted the target and still gives 0.15-0.2 for the literal statement. With P(Bhandari proof correct) < 1 and the usual
   optimism, the gate estimate is below 0.1.
5. The part that can succeed (weak field, smooth boundary) is a near-verbatim transfer of Bhandari Sections 4-8 with the 2016
   inputs. That is a routine corollary of his method, and he or Bialy-Mironov can write it in days. The "permanent record" would
   then be a partial result that stands on an unchecked proof.

## Pages opened by the gate (with quotes)
- arXiv:1804.03737 (cached text, lines 736-739; authors Bolsinov, Matveev, Miranda, Tabachnikov): "they proved that a non-circular
  magnetic Birkhoff billiard is not algebraically integrable for all but finitely many values of the magnitude of the (constant)
  magnetic field. It is plausible that the result holds for every value of the strength of the magnetic field, but this remains an
  open problem." It cites [17] = Bialy-Mironov 2016 only. It is prose, not a numbered problem. The statement that the survey names
  is thus the 2016 setting (weak field per the scout; setting not re-read by the gate: Not confirmed).
- arXiv:2609.18937v2 (downloaded, pdftotext): Theorem 1.1 needs a C-infinity simple closed boundary and 0 < r < r_0(gamma)/2. No
  convexity. Quote: "it does not address fields outside the strong-field regime (1.2)." Quote on step 1: "logarithmic differentiation
  of (1.4), together with the turning-number identity for a positively oriented smooth Jordan curve, yields deg Q_m = m,
  Zeros(Q_m) in Omega." Quote: "OpenAI's ChatGPT was used as an auxiliary research-assistance tool".
- arXiv:1605.03372 (downloaded): line 264 "not algebraically integrable for all but finitely many values"; line 276 "out of reach at
  present moment."
- arXiv:2001.02119 (downloaded): line 599 "does not admit a polynomial integral for all values of beta. This is out of reach".
- arXiv:1804.01686: NOT opened by the gate (scout quote only).

## Prior art
No new search by the gate (time limit 8 minutes). The scout found no settlement; OpenAlex and the arXiv API were NOT checked by the
scout. Not confirmed: that no 2026 paper settles the weak field.

## Value: PASS (narrow)
Reason: survey entry by third-party authors plus work by two independent groups (Bialy-Mironov-Shalom; Bhandari). A full answer
closes the polynomial Birkhoff conjecture for magnetic billiards. Against: removal of a finite exceptional set is near "minor
strengthening", and nothing downstream uses it.

## Chance: FAIL
Reason: the attack is a transfer of an unchecked proof; its global index step and the intermediate field have no worked-out
replacement; the likely outcome is "weak field, smooth only", a routine corollary.

## Option for the owner
A narrower target has a better chance: "weak field, smooth convex boundary, all beta < min k", with an audit of 2609.18937 as
step 1. The gate did not judge this target.

Outbox equivalent: {"next": "rejected", "fails": "chance"}
