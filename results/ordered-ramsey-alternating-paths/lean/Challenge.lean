import Mathlib

/-!
# Conjecture 4.13 of arXiv:2604.16188: the lower half, and the row b = 3

* `conj_4_13_lower`: for all a ≥ 3 and b ≥ 2, R_ord(C_a^mon, P_b^alt) ≥ ⌈(a - 1/2)(b - 1)⌉.
* `conj_4_13_row3`: for all a ≥ 3, R_ord(C_a^mon, P_3^alt) = 2a - 1.
-/

namespace OrdRamsey

/-! ## Definitions (arXiv:2604.16188, Section 1) -/

/-- The monotone cycle `C_a^mon` (a ≥ 3): edges `{i, i+1}` and `{0, a-1}`. -/
def monCycle (a : ℕ) : SimpleGraph (Fin a) :=
  SimpleGraph.fromRel (fun i j : Fin a => i.val + 1 = j.val ∨ (i.val = 0 ∧ j.val = a - 1))

/-- The vertex sequence `0, b-1, 1, b-2, 2, …` of the alternating path. -/
def altSeq (b k : ℕ) : ℕ := if k % 2 = 0 then k / 2 else b - 1 - k / 2

/-- The alternating path `P_b^alt`: the path `(0, b-1, 1, b-2, …, ⌊b/2⌋)`. -/
def altPath (b : ℕ) : SimpleGraph (Fin b) :=
  SimpleGraph.fromRel
    (fun i j : Fin b => ∃ k, k + 1 < b ∧ i.val = altSeq b k ∧ j.val = altSeq b (k + 1))

/-- `c` contains `H` in colour `col` with an increasing embedding. -/
def ContainsMono {k n : ℕ} (H : SimpleGraph (Fin k)) (c : Sym2 (Fin n) → Bool) (col : Bool) :
    Prop :=
  ∃ φ : Fin k ↪o Fin n, ∀ i j, H.Adj i j → c s(φ i, φ j) = col

/-- Every 2-edge-colouring of `K_n` contains `H₁` in colour 1 (`true`) or `H₂` in colour 2
(`false`), with increasing embeddings. `R_ord(H₁,H₂)` is the least `n` with this property. -/
def Arrows (n : ℕ) {k l : ℕ} (H₁ : SimpleGraph (Fin k)) (H₂ : SimpleGraph (Fin l)) : Prop :=
  ∀ c : Sym2 (Fin n) → Bool, ContainsMono H₁ c true ∨ ContainsMono H₂ c false

/-- `⌈(a - 1/2)(b - 1)⌉ = ⌈(2a - 1)(b - 1) / 2⌉`. -/
def f (a b : ℕ) : ℕ := ((2 * a - 1) * (b - 1) + 1) / 2

theorem conj_4_13_lower (a b : ℕ) (ha : 3 ≤ a) (hb : 2 ≤ b) (n : ℕ) (hn : n < f a b) :
    ¬ Arrows n (monCycle a) (altPath b) := by sorry

theorem conj_4_13_row3 (a : ℕ) (ha : 3 ≤ a) :
    Arrows (2 * a - 1) (monCycle a) (altPath 3) ∧
      ∀ n, n < 2 * a - 1 → ¬ Arrows n (monCycle a) (altPath 3) := by sorry

end OrdRamsey
