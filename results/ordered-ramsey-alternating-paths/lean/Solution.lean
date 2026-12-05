import Mathlib

/-!
# Conjecture 4.13 of arXiv:2604.16188: the lower half, and the row b = 3

* `conj_4_13_lower`: for all a ≥ 3 and b ≥ 2, R_ord(C_a^mon, P_b^alt) ≥ ⌈(a - 1/2)(b - 1)⌉.
* `conj_4_13_row3`: for all a ≥ 3, R_ord(C_a^mon, P_3^alt) = 2a - 1.

Both statements were proved by hand in D. Gerloski's note of 2026-11-28 (GitHub,
DylanGerloski/ordered-ramsey-K3-P9alt, commit 3c4e9b4); the colouring below is a blow-up of
C_{2a-1} as in that note (equal to it for even b). J. Kim (Zenodo, doi:10.5281/zenodo.24626509, 2026-11-28) proved the lower half in Lean with a
different colouring. This file is an independent formal check.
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

example : (List.range 6).map (altSeq 6) = [0, 5, 1, 4, 2, 3] := by decide
example : (List.range 7).map (altSeq 7) = [0, 6, 1, 5, 2, 4, 3] := by decide
example : f 4 7 = 21 ∧ f 5 9 = 36 ∧ f 3 3 = 5 ∧ f 10 5 = 38 := by decide

/-! ## The construction

Parameters: `A = a - 3`, `o = ⌊(b-2)/2⌋`, `ev = (b - 1 even)`. Then `m = b - 1`,
`e = m - o`, the top level is `T = 2a - 2 = 2A + 4`. -/

section Construction

variable (A o : ℕ) (ev : Bool)

def mm : ℕ := if ev then 2 * o + 2 else 2 * o + 1
def ee : ℕ := if ev then o + 2 else o + 1
def E0 : ℕ := 2 * o + 1 + A * mm o ev + ee o ev
def len : ℕ := E0 A o ev + mm o ev - 1

/-- The level of position `p`. -/
def lev (p : ℕ) : ℕ :=
  if p < 2 * o + 1 then
    (if ev then (if p % 2 = 0 ∧ p ≠ 0 then 1 else 0) else (if p % 2 = 1 then 1 else 0))
  else if p < E0 A o ev then
    2 + 2 * ((p - (2 * o + 1)) / mm o ev) +
      (if (p - (2 * o + 1)) % mm o ev < ee o ev then 0 else 1)
  else
    (if ev then (if (p - E0 A o ev) % 2 = 0 then 2 * A + 4 else 2 * A + 3)
     else (if (p - E0 A o ev) % 2 = 1 then 2 * A + 4 else 2 * A + 3))

/-- Levels `x, y` are at cyclic distance at most 1 in `ℤ / (2A+5)`.
Both inputs must be in `0 .. 2 * A + 4`; the colouring gives only such levels. -/
def blueL (x y : ℕ) : Prop := (x ≤ y + 1 ∧ y ≤ x + 1) ∨ (x = 0 ∧ y = 2 * A + 4) ∨ (x = 2 * A + 4 ∧ y = 0)

instance (x y : ℕ) : Decidable (blueL A x y) := by unfold blueL; infer_instance

variable {A o ev}

lemma mm_pos : 0 < mm o ev := by cases ev <;> simp [mm]
lemma ee_le : ee o ev ≤ mm o ev := by cases ev <;> simp [mm, ee] <;> omega
lemma ee_pos : 0 < ee o ev := by cases ev <;> simp [ee]
lemma S_le_E0 : 2 * o + 1 + ee o ev ≤ E0 A o ev := by unfold E0; omega

lemma levS {p : ℕ} (hp : p < 2 * o + 1) : lev A o ev p =
    (if ev then (if p % 2 = 0 ∧ p ≠ 0 then 1 else 0) else (if p % 2 = 1 then 1 else 0)) := by
  simp [lev, hp]

lemma levS_le {p : ℕ} (hp : p < 2 * o + 1) : lev A o ev p ≤ 1 := by
  rw [levS hp]; split_ifs <;> omega

lemma levM {p : ℕ} (h1 : 2 * o + 1 ≤ p) (h2 : p < E0 A o ev) : lev A o ev p =
    2 + 2 * ((p - (2 * o + 1)) / mm o ev) +
      (if (p - (2 * o + 1)) % mm o ev < ee o ev then 0 else 1) := by
  simp [lev, h2, show ¬ p < 2 * o + 1 by omega]

lemma levE {p : ℕ} (h : E0 A o ev ≤ p) : lev A o ev p =
    (if ev then (if (p - E0 A o ev) % 2 = 0 then 2 * A + 4 else 2 * A + 3)
     else (if (p - E0 A o ev) % 2 = 1 then 2 * A + 4 else 2 * A + 3)) := by
  have := (S_le_E0 (A := A) (o := o) (ev := ev))
  simp [lev, show ¬ p < 2 * o + 1 by omega, show ¬ p < E0 A o ev by omega]

lemma levE_ge {p : ℕ} (h : E0 A o ev ≤ p) : 2 * A + 3 ≤ lev A o ev p := by
  rw [levE h]; split_ifs <;> omega

lemma levE_le {p : ℕ} (h : E0 A o ev ≤ p) : lev A o ev p ≤ 2 * A + 4 := by
  rw [levE h]; split_ifs <;> omega

/-- Facts about a middle position, in terms of the block index `k` and the remainder `r`. -/
lemma mid_facts {p : ℕ} (h1 : 2 * o + 1 ≤ p) (h2 : p < E0 A o ev) :
    ∃ k r, mm o ev * k + r = p - (2 * o + 1) ∧ r < mm o ev ∧ k ≤ A ∧ (k = A → r < ee o ev) ∧
      lev A o ev p = 2 + 2 * k + (if r < ee o ev then 0 else 1) := by
  refine ⟨(p - (2 * o + 1)) / mm o ev, (p - (2 * o + 1)) % mm o ev, Nat.div_add_mod _ _,
    Nat.mod_lt _ mm_pos, ?_, ?_, levM h1 h2⟩
  · by_contra hk
    push Not at hk
    have h3 : mm o ev * (A + 1) ≤ mm o ev * ((p - (2 * o + 1)) / mm o ev) :=
      Nat.mul_le_mul_left _ hk
    have h4 := Nat.div_add_mod (p - (2 * o + 1)) (mm o ev)
    have h5 : mm o ev * (A + 1) = A * mm o ev + mm o ev := by ring
    have := (ee_le (o := o) (ev := ev))
    unfold E0 at h2
    omega
  · intro hk
    have h4 := Nat.div_add_mod (p - (2 * o + 1)) (mm o ev)
    rw [hk] at h4
    have h5 : mm o ev * A = A * mm o ev := by ring
    unfold E0 at h2
    omega

lemma levM_range {p : ℕ} (h1 : 2 * o + 1 ≤ p) (h2 : p < E0 A o ev) :
    2 ≤ lev A o ev p ∧ lev A o ev p ≤ 2 * A + 2 := by
  obtain ⟨k, r, -, -, hk, hkA, hl⟩ := mid_facts h1 h2
  rw [hl]
  split_ifs with h
  · omega
  · have : k ≠ A := fun h' => h (hkA h')
    omega

lemma levM_two {p : ℕ} (h1 : 2 * o + 1 ≤ p) (h2 : p < E0 A o ev) (h : lev A o ev p = 2) :
    p < 2 * o + 1 + ee o ev := by
  obtain ⟨k, r, hd, -, -, -, hl⟩ := mid_facts h1 h2
  rw [hl] at h
  split_ifs at h with hr
  · have : k = 0 := by omega
    subst this; simp at hd; omega
  · omega

lemma levM_top {p : ℕ} (h1 : 2 * o + 1 ≤ p) (h2 : p < E0 A o ev) (h : lev A o ev p = 2 * A + 2) :
    E0 A o ev ≤ p + ee o ev := by
  obtain ⟨k, r, hd, -, hk, -, hl⟩ := mid_facts h1 h2
  rw [hl] at h
  have hkA : k = A := by split_ifs at h <;> omega
  subst hkA
  have h5 : mm o ev * k = k * mm o ev := by ring
  unfold E0
  omega

/-- Two middle positions whose levels differ by at most one are less than `m` apart. -/
lemma mid_window {p q : ℕ} (h1 : 2 * o + 1 ≤ p) (hpq : p < q) (h2 : q < E0 A o ev)
    (h : lev A o ev q ≤ lev A o ev p + 1) : q < p + mm o ev := by
  obtain ⟨k, r, hd, hr, -, -, hl⟩ := mid_facts h1 (by omega : p < E0 A o ev)
  obtain ⟨k', r', hd', hr', -, -, hl'⟩ := mid_facts (by omega : 2 * o + 1 ≤ q) h2
  rw [hl, hl'] at h
  have hkk : k ≤ k' := by
    by_contra hc
    push Not at hc
    have : mm o ev * (k' + 1) ≤ mm o ev * k := Nat.mul_le_mul_left _ hc
    have h5 : mm o ev * (k' + 1) = mm o ev * k' + mm o ev := by ring
    omega
  rcases (show k' = k ∨ k' = k + 1 ∨ k + 2 ≤ k' by omega) with h6 | h6 | h6
  · subst h6; omega
  · subst h6
    have h5 : mm o ev * (k + 1) = mm o ev * k + mm o ev := by ring
    split_ifs at h <;> omega
  · split_ifs at h <;> omega

lemma near_mono {p q : ℕ} (hpq : p < q) (_hq : q < len A o ev) :
    lev A o ev p ≤ lev A o ev q + 1 := by
  by_cases hp1 : p < 2 * o + 1
  · have := levS_le (A := A) (ev := ev) hp1; omega
  by_cases hq2 : E0 A o ev ≤ q
  · by_cases hp2 : E0 A o ev ≤ p
    · have := levE_ge (A := A) (o := o) (ev := ev) hq2
      have := levE_le (A := A) (o := o) (ev := ev) hp2
      omega
    · have := levM_range (A := A) (o := o) (ev := ev) (by omega) (by omega : p < E0 A o ev)
      have := levE_ge (A := A) (o := o) (ev := ev) hq2
      omega
  · obtain ⟨k, r, hd, hr, -, -, hl⟩ := mid_facts (by omega) (by omega : p < E0 A o ev)
    obtain ⟨k', r', hd', hr', -, -, hl'⟩ :=
      mid_facts (by omega : 2 * o + 1 ≤ q) (by omega : q < E0 A o ev)
    rw [hl, hl']
    have hkk : k ≤ k' := by
      by_contra hc
      push Not at hc
      have : mm o ev * (k' + 1) ≤ mm o ev * k := Nat.mul_le_mul_left _ hc
      have h5 : mm o ev * (k' + 1) = mm o ev * k' + mm o ev := by ring
      omega
    rcases (show k' = k ∨ k + 1 ≤ k' by omega) with h6 | h6
    · subst h6; split_ifs <;> omega
    · split_ifs <;> omega

lemma lev_le_top (p : ℕ) : lev A o ev p ≤ 2 * A + 4 := by
  by_cases hp1 : p < 2 * o + 1
  · have := levS_le (A := A) (ev := ev) hp1; omega
  by_cases hp2 : E0 A o ev ≤ p
  · exact levE_le hp2
  · have := levM_range (A := A) (o := o) (ev := ev) (p := p) (by omega) (by omega); omega

lemma levE_par {p q : ℕ} (hp : E0 A o ev ≤ p) (hq : E0 A o ev ≤ q)
    (h : lev A o ev p = lev A o ev q) : p % 2 = q % 2 := by
  rw [levE hp, levE hq] at h
  cases ev <;> simp at h <;> split_ifs at h <;> omega

lemma levE_sub_top {p : ℕ} (hp : E0 A o ev ≤ p) (hl : p < len A o ev)
    (h : lev A o ev p = 2 * A + 3) : p + 3 ≤ E0 A o ev + mm o ev := by
  rw [levE hp] at h
  unfold len at hl
  cases ev <;> simp [mm] at h hl ⊢ <;> omega

lemma levS_one {p : ℕ} (hp : p < 2 * o + 1) (h : lev A o ev p = 1) :
    (if ev then 2 else 1) ≤ p := by
  rw [levS hp] at h
  cases ev <;> simp at h ⊢ <;> omega

lemma levS_one_par {p q : ℕ} (hp : p < 2 * o + 1) (hq : q < 2 * o + 1)
    (h1 : lev A o ev p = 1) (h2 : lev A o ev q = 1) : p % 2 = q % 2 := by
  rw [levS hp] at h1; rw [levS hq] at h2
  cases ev <;> simp at h1 h2 <;> omega

lemma levS_zero_par {p q : ℕ} (hp : p < 2 * o + 1) (hq : q < 2 * o + 1) (hp0 : p ≠ 0) (hq0 : q ≠ 0)
    (h1 : lev A o ev p = 0) (h2 : lev A o ev q = 0) : p % 2 = q % 2 := by
  rw [levS hp] at h1; rw [levS hq] at h2
  cases ev <;> simp at h1 h2 <;> omega

lemma levS_zero_lb {p : ℕ} (hp : p < 2 * o + 1) (hp0 : p ≠ 0) (h1 : lev A o ev p = 0) :
    (if ev then 1 else 2) ≤ p := by
  rw [levS hp] at h1
  cases ev <;> simp at h1 ⊢ <;> omega

end Construction

/-! ## Increasing sequences -/

section Seq

variable (x : ℕ → ℕ) (m : ℕ) (hx : ∀ i j, i < j → j ≤ m → x i < x j)
include hx

lemma spread0 (i : ℕ) : ∀ d, i + d ≤ m → x i + d ≤ x (i + d) := by
  intro d
  induction d with
  | zero => intro _; simp
  | succ d ih =>
    intro h
    have h1 := ih (by omega)
    have h2 := hx (i + d) (i + d + 1) (by omega) (by omega)
    rw [show i + (d + 1) = i + d + 1 by omega]
    omega

lemma spread {i j : ℕ} (hij : i ≤ j) (hj : j ≤ m) : x i + (j - i) ≤ x j := by
  obtain ⟨d, rfl⟩ := Nat.exists_eq_add_of_le hij
  have := spread0 x m hx i d hj
  simpa [decide_eq_false_iff_not, decide_eq_true_eq] using this

lemma run (i₀ : ℕ) : ∀ k, i₀ + k ≤ m → (∀ i, i₀ ≤ i → i ≤ i₀ + k → x i % 2 = x i₀ % 2) →
    x i₀ + 2 * k ≤ x (i₀ + k) := by
  intro k
  induction k with
  | zero => intro _ _; simp
  | succ k ih =>
    intro h hp
    have h1 := ih (by omega) (fun i h1 h2 => hp i h1 (by omega))
    have h2 := hx (i₀ + k) (i₀ + k + 1) (by omega) (by omega)
    have h3 := hp (i₀ + k) (by omega) (by omega)
    have h4 := hp (i₀ + k + 1) (by omega) (by omega)
    rw [show i₀ + (k + 1) = i₀ + k + 1 by omega]
    omega

end Seq

/-! ## No red monotone cycle -/

section Core

variable {A o : ℕ} {ev : Bool}

lemma blueL_symm {x y : ℕ} : blueL A x y ↔ blueL A y x := by
  unfold blueL; omega

/-- A red edge `p < q` goes up by at least two levels. -/
lemma red_up {p q : ℕ} (hpq : p < q) (hq : q < len A o ev)
    (h : ¬ blueL A (lev A o ev p) (lev A o ev q)) : lev A o ev p + 2 ≤ lev A o ev q := by
  have := near_mono (A := A) (o := o) (ev := ev) hpq hq
  unfold blueL at h
  omega

theorem no_red (x : ℕ → ℕ) (hx : ∀ i j, i < j → j ≤ A + 2 → x i < x j)
    (hlen : x (A + 2) < len A o ev)
    (hred : ∀ i, i + 1 ≤ A + 2 → ¬ blueL A (lev A o ev (x i)) (lev A o ev (x (i + 1))))
    (hclose : ¬ blueL A (lev A o ev (x 0)) (lev A o ev (x (A + 2)))) : False := by
  have key : ∀ i, i ≤ A + 2 → lev A o ev (x 0) + 2 * i ≤ lev A o ev (x i) := by
    intro i
    induction i with
    | zero => intro _; simp
    | succ i ih =>
      intro hi
      have h1 := ih (by omega)
      have h2 : x (i + 1) < len A o ev := by
        rcases Nat.lt_or_ge (i + 1) (A + 2) with h | h
        · exact lt_trans (hx _ _ h le_rfl) hlen
        · rwa [show i + 1 = A + 2 by omega]
      have h3 := red_up (hx i (i + 1) (by omega) hi) h2 (hred i hi)
      omega
  have h1 := key (A + 2) le_rfl
  have h2 := lev_le_top (A := A) (o := o) (ev := ev) (x (A + 2))
  apply hclose
  unfold blueL
  omega

/-! ## No blue alternating path -/

theorem no_blue (x : ℕ → ℕ) (hx : ∀ i j, i < j → j ≤ mm o ev → x i < x j)
    (hlen : x (mm o ev) < len A o ev)
    (hblue : ∀ i j, i < j → j ≤ mm o ev → (i + j = mm o ev ∨ i + j = mm o ev + 1) →
      blueL A (lev A o ev (x i)) (lev A o ev (x j))) : False := by
  have hmo : (ev = true ∧ mm o ev = 2 * o + 2 ∧ ee o ev = o + 2) ∨
      (ev = false ∧ mm o ev = 2 * o + 1 ∧ ee o ev = o + 1) := by
    cases ev <;> simp [mm, ee]
  have hlenE : len A o ev = E0 A o ev + mm o ev - 1 := rfl
  have hE0 : 2 * o + 1 + ee o ev ≤ E0 A o ev := S_le_E0
  have hδ : (if ev then 1 else 0) + 2 * o + 1 = mm o ev := by cases ev <;> simp [mm]; omega
  have hδ' : (if ev then 1 else 0) + o + 1 = ee o ev := by cases ev <;> simp [ee]; omega
  have hδ1 : (if ev then 1 else 0) ≤ 1 := by split_ifs <;> omega
  have hδ2 : (if ev then 2 else 1) = (if ev then 1 else 0) + 1 := by split_ifs <;> omega
  have hδ3 : (if ev then 1 else 2) + (if ev then 1 else 0) = 2 := by split_ifs <;> omega
  generalize hdd : (if ev then 1 else 0) = δ at hδ hδ' hδ1 hδ2 hδ3
  set m := mm o ev with hm
  set E := E0 A o ev with hE
  set e := ee o ev with he
  have hmpos : 0 < m := by omega
  have sp : ∀ i j, i ≤ j → j ≤ m → x i + (j - i) ≤ x j := fun i j h1 h2 => spread x m hx h1 h2
  have mono : ∀ i j, i ≤ j → j ≤ m → x i ≤ x j := fun i j h1 h2 => by
    have := sp i j h1 h2; omega
  have hxlt : ∀ i, i ≤ m → x i < len A o ev := fun i hi => lt_of_le_of_lt (mono i m hi le_rfl) hlen
  have hb0 := hblue 0 m hmpos le_rfl (Or.inl (by omega))
  have hsp0 := sp 0 m (Nat.zero_le _) le_rfl
  unfold blueL at hb0
  by_cases hS0 : x 0 < 2 * o + 1
  · have hl0 := levS_le (A := A) (ev := ev) hS0
    by_cases hEm : E ≤ x m
    · -- first edge from the start block to the end block
      have hlm := levE_ge (A := A) (o := o) (ev := ev) hEm
      have hlm' := levE_le (A := A) (o := o) (ev := ev) hEm
      have hw0 : lev A o ev (x 0) = 0 := by omega
      have hwm : lev A o ev (x m) = 2 * A + 4 := by omega
      classical
      have hexS : ∃ i, 2 * o + 1 ≤ x i := ⟨m, by omega⟩
      have hexE : ∃ i, E ≤ x i := ⟨m, hEm⟩
      obtain ⟨s, hs, hsmin⟩ : ∃ s, 2 * o + 1 ≤ x s ∧ ∀ i < s, ¬ 2 * o + 1 ≤ x i :=
        ⟨Nat.find hexS, Nat.find_spec hexS, fun i hi => Nat.find_min hexS hi⟩
      obtain ⟨t, ht, htmin⟩ : ∃ t, E ≤ x t ∧ ∀ i < t, ¬ E ≤ x i :=
        ⟨Nat.find hexE, Nat.find_spec hexE, fun i hi => Nat.find_min hexE hi⟩
      have hs1 : 1 ≤ s := by
        by_contra h; have : s = 0 := by omega
        subst this; omega
      have hsm : s ≤ m := by
        by_contra h; exact hsmin m (by omega) (by omega)
      have htm : t ≤ m := by
        by_contra h; exact htmin m (by omega) hEm
      have hst : s ≤ t := by
        by_contra h; exact hsmin t (by omega) (by omega)
      -- vertices in the start block and the end block
      have inS : ∀ i, i < s → x i < 2 * o + 1 := fun i hi => by have := hsmin i hi; omega
      have inE : ∀ i, t ≤ i → i ≤ m → E ≤ x i := fun i h1 h2 => le_trans ht (mono t i h1 h2)
      -- wrap edges
      have wrap : ∀ i j, i < s → t ≤ j → j ≤ m → i < j → (i + j = m ∨ i + j = m + 1) →
          lev A o ev (x i) = 0 ∧ lev A o ev (x j) = 2 * A + 4 := by
        intro i j hi hj hjm hij hsum
        have h1 := hblue i j hij hjm hsum
        have h2 := levS_le (A := A) (ev := ev) (inS i hi)
        have h3 := levE_ge (A := A) (o := o) (ev := ev) (inE j hj hjm)
        have h4 := levE_le (A := A) (o := o) (ev := ev) (inE j hj hjm)
        unfold blueL at h1
        omega
      have hst' : s = t := by
        by_contra hne
        have hlt : s < t := by omega
        have midv : ∀ i, s ≤ i → i < t → 2 ≤ lev A o ev (x i) ∧ lev A o ev (x i) ≤ 2 * A + 2 :=
          fun i h1 h2 => levM_range (le_trans hs (mono s i h1 (by omega)))
            (by have := htmin i h2; omega)
        rcases Nat.lt_or_ge (m + 1) (s + t) with hc | hc
        · obtain ⟨h, hh⟩ : ∃ h, h = m + 1 - t := ⟨_, rfl⟩
          have w1 := wrap h t (by omega) le_rfl htm (by omega) (by omega)
          have h1 := hblue h (t - 1) (by omega) (by omega) (by omega)
          have h2 := midv (t - 1) (by omega) (by omega)
          unfold blueL at h1
          omega
        · obtain ⟨j, hj⟩ : ∃ j, j = m + 1 - s := ⟨_, rfl⟩
          have w1 := wrap (s - 1) j (by omega) (by omega) (by omega) (by omega) (by omega)
          have h1 := hblue s j (by omega) (by omega) (by omega)
          have h2 := midv s le_rfl hlt
          unfold blueL at h1
          omega
      subst hst'
      rcases Nat.lt_or_ge (m + 1) (2 * s) with hc | hc
      · -- many vertices in the start block: x 0, …, x k all have level 0
        obtain ⟨k, hk⟩ : ∃ k, k = m + 1 - s := ⟨_, rfl⟩
        have lz : ∀ i, i ≤ k → lev A o ev (x i) = 0 := by
          intro i hi
          rcases Nat.eq_zero_or_pos i with h0 | h0
          · subst h0; exact hw0
          · exact (wrap i (m + 1 - i) (by omega) (by omega) (by omega) (by omega) (by omega)).1
        have hk1 : 1 ≤ k := by omega
        have a2 : x 0 < x 1 := hx 0 1 (by omega) (by omega)
        have hx1 := levS_zero_lb (A := A) (inS 1 (by omega)) (by omega) (lz 1 (by omega))
        have hr := run x m hx 1 (k - 1) (by omega) (by
          intro i h1 h2
          have a1 : x 0 < x i := hx 0 i (by omega) (by omega)
          exact levS_zero_par (inS i (by omega)) (inS 1 (by omega)) (by omega) (by omega)
            (lz i (by omega)) (lz 1 (by omega)))
        rw [show 1 + (k - 1) = k by omega] at hr
        have h3 := sp k (s - 1) (by omega) (by omega)
        have h4 := inS (s - 1) (by omega)
        omega
      · -- many vertices in the end block: x j₀, …, x m all have level 2A+4
        obtain ⟨j₀, hj₀⟩ : ∃ j, j = m + 1 - s := ⟨_, rfl⟩
        have lt : ∀ j, j₀ ≤ j → j ≤ m → lev A o ev (x j) = 2 * A + 4 := fun j h1 h2 =>
          (wrap (m - j) j (by omega) (by omega) h2 (by omega) (by omega)).2
        have hr := run x m hx j₀ (m - j₀) (by omega) (by
          intro i h1 h2
          exact levE_par (inE i (by omega) (by omega)) (inE j₀ (by omega) (by omega))
            ((lt i h1 (by omega)).trans (lt j₀ le_rfl (by omega)).symm))
        rw [show j₀ + (m - j₀) = m by omega] at hr
        have h3 := sp s j₀ (by omega) (by omega)
        have h4 := inE s le_rfl hsm
        omega
    · by_cases hSm : x m < 2 * o + 1
      · omega
      · -- first edge from the start block to the middle
        have hlm := levM_range (A := A) (o := o) (ev := ev) (p := x m) (by omega) (by omega)
        have hw0 : lev A o ev (x 0) = 1 := by omega
        have hwm : lev A o ev (x m) = 2 := by omega
        have hm2 := levM_two (by omega) (by omega) hwm
        classical
        have hexS : ∃ i, 2 * o + 1 ≤ x i := ⟨m, by omega⟩
        obtain ⟨s, hs, hsmin⟩ : ∃ s, 2 * o + 1 ≤ x s ∧ ∀ i < s, ¬ 2 * o + 1 ≤ x i :=
          ⟨Nat.find hexS, Nat.find_spec hexS, fun i hi => Nat.find_min hexS hi⟩
        have hs1 : 1 ≤ s := by
          by_contra h; have : s = 0 := by omega
          subst this; omega
        have hsm : s ≤ m := by
          by_contra h; exact hsmin m (by omega) (by omega)
        have inS : ∀ i, i < s → x i < 2 * o + 1 := fun i hi => by have := hsmin i hi; omega
        have midv : ∀ i, s ≤ i → i ≤ m → 2 ≤ lev A o ev (x i) ∧ lev A o ev (x i) ≤ 2 * A + 2 :=
          fun i h1 h2 => levM_range (le_trans hs (mono s i h1 h2))
            (lt_of_le_of_lt (mono i m h2 le_rfl) (by omega))
        have hcount := sp s m hsm le_rfl
        have l1 : ∀ i, i < s → i ≤ m + 1 - s → lev A o ev (x i) = 1 := by
          intro i hi hi'
          rcases Nat.eq_zero_or_pos i with h0 | h0
          · subst h0; exact hw0
          · have h1 := hblue i (m + 1 - i) (by omega) (by omega) (by omega)
            have h2 := levS_le (A := A) (ev := ev) (inS i hi)
            have h3 := midv (m + 1 - i) (by omega) (by omega)
            unfold blueL at h1
            omega
        obtain ⟨k, hk⟩ : ∃ k, k = min (s - 1) (m + 1 - s) := ⟨_, rfl⟩
        have hr := run x m hx 0 k (by omega) (by
          intro i h1 h2
          exact levS_one_par (inS i (by omega)) (inS 0 (by omega))
            (l1 i (by omega) (by omega)) (l1 0 (by omega) (by omega)))
        have hx0 := levS_one (A := A) hS0 hw0
        rw [hδ2] at hx0
        simp only [Nat.zero_add] at hr
        have h3 := sp k (s - 1) (by omega) (by omega)
        have h4 := inS (s - 1) (by omega)
        omega
  · by_cases hE0' : E ≤ x 0
    · omega
    · have hl0 := levM_range (A := A) (o := o) (ev := ev) (p := x 0) (by omega) (by omega)
      by_cases hEm : E ≤ x m
      · -- first edge from the middle to the end block
        have hlm := levE_ge (A := A) (o := o) (ev := ev) hEm
        have hwm : lev A o ev (x m) = 2 * A + 3 := by omega
        have hw0 : lev A o ev (x 0) = 2 * A + 2 := by omega
        have htop := levM_top (by omega) (by omega) hw0
        classical
        have hexE : ∃ i, E ≤ x i := ⟨m, hEm⟩
        obtain ⟨t, ht, htmin⟩ : ∃ t, E ≤ x t ∧ ∀ i < t, ¬ E ≤ x i :=
          ⟨Nat.find hexE, Nat.find_spec hexE, fun i hi => Nat.find_min hexE hi⟩
        have ht1 : 1 ≤ t := by
          by_contra h; have : t = 0 := by omega
          subst this; omega
        have htm : t ≤ m := by
          by_contra h; exact htmin m (by omega) hEm
        have inE : ∀ i, t ≤ i → i ≤ m → E ≤ x i := fun i h1 h2 => le_trans ht (mono t i h1 h2)
        have hcount := sp 0 (t - 1) (by omega) (by omega)
        have hct := htmin (t - 1) (by omega)
        have rt : ∀ j, t ≤ j → m + 1 - t ≤ j → j ≤ m → lev A o ev (x j) = 2 * A + 3 := by
          intro j h1 h2 h3
          have b1 := hblue (m - j) j (by omega) h3 (by omega)
          have b2 := levM_range (A := A) (o := o) (ev := ev) (p := x (m - j))
            (le_trans (by omega) (mono 0 (m - j) (by omega) (by omega)))
            (by have := htmin (m - j) (by omega); omega)
          have b3 := levE_ge (A := A) (o := o) (ev := ev) (inE j h1 h3)
          unfold blueL at b1
          omega
        obtain ⟨j₀, hj₀⟩ : ∃ j, j = max t (m + 1 - t) := ⟨_, rfl⟩
        have hr := run x m hx j₀ (m - j₀) (by omega) (by
          intro i h1 h2
          exact levE_par (inE i (by omega) (by omega)) (inE j₀ (by omega) (by omega))
            ((rt i (by omega) (by omega) (by omega)).trans
              (rt j₀ (by omega) (by omega) (by omega)).symm))
        rw [show j₀ + (m - j₀) = m by omega] at hr
        have h3 := sp t j₀ (by omega) (by omega)
        have h5 := levE_sub_top hEm hlen hwm
        omega
      · -- both ends of the first edge in the middle
        have hlm := levM_range (A := A) (o := o) (ev := ev) (p := x m) (by omega) (by omega)
        have hw := mid_window (A := A) (o := o) (ev := ev) (p := x 0) (q := x m) (by omega)
          (hx 0 m hmpos le_rfl) (by omega) (by omega)
        omega

end Core

/-! ## The colouring and the main theorem -/

lemma alt_adj {b i j : ℕ} (hij : i < j) (hj : j < b) (hs : i + j = b - 1 ∨ i + j = b) :
    ∃ k, k + 1 < b ∧
      ((i = altSeq b k ∧ j = altSeq b (k + 1)) ∨ (j = altSeq b k ∧ i = altSeq b (k + 1))) := by
  rcases hs with hs | hs
  · refine ⟨2 * i, by omega, Or.inl ⟨?_, ?_⟩⟩ <;> simp only [altSeq] <;> split_ifs <;> omega
  · refine ⟨2 * i - 1, by omega, Or.inr ⟨?_, ?_⟩⟩ <;> simp only [altSeq] <;> split_ifs <;> omega

/-- The colouring of `K_n`: an edge is colour 1 (`true`) iff the levels of its ends are at
cyclic distance at least 2. -/
def col (A o : ℕ) (ev : Bool) (n : ℕ) : Sym2 (Fin n) → Bool :=
  Sym2.lift ⟨fun u v => !decide (blueL A (lev A o ev u.val) (lev A o ev v.val)), fun u v => by
    simp only [Bool.not_inj_iff]
    exact decide_eq_decide.mpr blueL_symm⟩

lemma col_mk {A o : ℕ} {ev : Bool} {n : ℕ} (u v : Fin n) :
    col A o ev n s(u, v) = !decide (blueL A (lev A o ev u.val) (lev A o ev v.val)) := by
  simp [col]

/-- **Lower half of Conjecture 4.13 of arXiv:2604.16188.** For all `a ≥ 3`, `b ≥ 2` and
`n < ⌈(a - 1/2)(b - 1)⌉`, some 2-edge-colouring of `K_n` has no increasing `C_a^mon` in colour 1
and no increasing `P_b^alt` in colour 2. So `R_ord(C_a^mon, P_b^alt) ≥ ⌈(a - 1/2)(b - 1)⌉`. -/
theorem conj_4_13_lower (a b : ℕ) (ha : 3 ≤ a) (hb : 2 ≤ b) (n : ℕ) (hn : n < f a b) :
    ¬ Arrows n (monCycle a) (altPath b) := by
  obtain ⟨A, rfl⟩ : ∃ A, a = A + 3 := ⟨a - 3, by omega⟩
  obtain ⟨o, ev, hm, he⟩ : ∃ o ev, mm o ev = b - 1 ∧ ee o ev = b - 1 - o := by
    rcases Nat.even_or_odd b with ⟨r, hr⟩ | ⟨r, hr⟩
    · exact ⟨r - 1, false, by simp [mm]; omega, by simp [ee]; omega⟩
    · exact ⟨r - 1, true, by simp [mm]; omega, by simp [ee]; omega⟩
  have hmul : (2 * (A + 3) - 1) * (b - 1) = 2 * (A * mm o ev) + 5 * mm o ev := by
    rw [show 2 * (A + 3) - 1 = 2 * A + 5 by omega, ← hm]; ring
  have hfl : f (A + 3) b ≤ len A o ev + 1 := by
    have h1 : (2 * o + 1 + ee o ev ≤ E0 A o ev) := S_le_E0
    have hmo : (mm o ev = 2 * o + 2 ∧ ee o ev = o + 2) ∨ (mm o ev = 2 * o + 1 ∧ ee o ev = o + 1) := by
      cases ev <;> simp [mm, ee]
    unfold f len E0
    rw [hmul]
    omega
  have hnl : n ≤ len A o ev := by omega
  intro h
  rcases h (col A o ev n) with ⟨φ, hφ⟩ | ⟨φ, hφ⟩
  · -- colour 1: a red increasing C_a^mon
    let x : ℕ → ℕ := fun i => if hi : i < A + 3 then (φ ⟨i, hi⟩).val else 0
    have hxv : ∀ i (hi : i < A + 3), x i = (φ ⟨i, hi⟩).val := fun i hi => by simp [x, hi]
    apply no_red (A := A) (o := o) (ev := ev) x
    · intro i j hij hj
      rw [hxv i (by omega), hxv j (by omega)]
      exact Fin.lt_def.mp (φ.lt_iff_lt.mpr (Fin.lt_def.mpr hij))
    · rw [hxv (A + 2) (by omega)]; have := (φ ⟨A + 2, by omega⟩).isLt; omega
    · intro i hi
      have hadj : (monCycle (A + 3)).Adj ⟨i, by omega⟩ ⟨i + 1, by omega⟩ := by
        rw [monCycle, SimpleGraph.fromRel_adj]
        exact ⟨by simp [Fin.ext_iff], Or.inl (Or.inl rfl)⟩
      have := hφ _ _ hadj
      rw [col_mk] at this
      rw [hxv i (by omega), hxv (i + 1) (by omega)]
      simpa [decide_eq_false_iff_not, decide_eq_true_eq] using this
    · have hadj : (monCycle (A + 3)).Adj ⟨0, by omega⟩ ⟨A + 2, by omega⟩ := by
        rw [monCycle, SimpleGraph.fromRel_adj]
        exact ⟨by simp [Fin.ext_iff], Or.inl (Or.inr ⟨rfl, by simp⟩)⟩
      have := hφ _ _ hadj
      rw [col_mk] at this
      rw [hxv 0 (by omega), hxv (A + 2) (by omega)]
      simp only [Bool.not_eq_eq_eq_not, Bool.not_true] at this
      exact of_decide_eq_false this
  · -- colour 2: a blue increasing P_b^alt
    let x : ℕ → ℕ := fun i => if hi : i < b then (φ ⟨i, hi⟩).val else 0
    have hxv : ∀ i (hi : i < b), x i = (φ ⟨i, hi⟩).val := fun i hi => by simp [x, hi]
    apply no_blue (A := A) (o := o) (ev := ev) x
    · intro i j hij hj
      rw [hxv i (by omega), hxv j (by omega)]
      exact Fin.lt_def.mp (φ.lt_iff_lt.mpr (Fin.lt_def.mpr hij))
    · rw [hxv (mm o ev) (by omega)]; have := (φ ⟨mm o ev, by omega⟩).isLt; omega
    · intro i j hij hj hs
      have hadj : (altPath b).Adj ⟨i, by omega⟩ ⟨j, by omega⟩ := by
        rw [altPath, SimpleGraph.fromRel_adj]
        refine ⟨by simp [Fin.ext_iff]; omega, ?_⟩
        obtain ⟨k, hk, h1 | h1⟩ := alt_adj (b := b) hij (by omega) (by omega)
        · exact Or.inl ⟨k, hk, h1⟩
        · exact Or.inr ⟨k, hk, h1⟩
      have := hφ _ _ hadj
      rw [col_mk] at this
      rw [hxv i (by omega), hxv j (by omega)]
      simpa [decide_eq_false_iff_not, decide_eq_true_eq] using this


/-! ## The row b = 3: R_ord(C_a^mon, P_3^alt) ≤ 2a - 1 -/

section Row3

variable {N : ℕ} (c : Sym2 (Fin N) → Bool)

/-- A colour-1 increasing path with `k` vertices inside `G` that ends at `v`. -/
def HasPath (G : Finset (Fin N)) : ℕ → Fin N → Prop
  | 0, _ => False
  | 1, v => v ∈ G
  | k + 2, v => v ∈ G ∧ ∃ u, u < v ∧ c s(u, v) = true ∧ HasPath G (k + 1) u

lemma HasPath.mem {G : Finset (Fin N)} : ∀ {k v}, HasPath c G k v → v ∈ G
  | 0, _, h => h.elim
  | 1, _, h => h
  | _ + 2, _, h => h.1

lemma HasPath.seq {G : Finset (Fin N)} : ∀ k v, HasPath c G (k + 1) v →
    ∃ x : ℕ → Fin N, x k = v ∧ (∀ i, i < k → x i < x (i + 1)) ∧ (∀ i, i ≤ k → x i ∈ G) ∧
      (∀ i, i < k → c s(x i, x (i + 1)) = true) := by
  intro k
  induction k with
  | zero => intro v h; exact ⟨fun _ => v, rfl, by simp, fun i _ => h, by simp⟩
  | succ k ih =>
    intro v h
    obtain ⟨hv, u, huv, hred, hu⟩ := h
    obtain ⟨x, hxk, hmono, hmem, hcol⟩ := ih u hu
    refine ⟨fun i => if i ≤ k then x i else v, by simp, ?_, ?_, ?_⟩
    · intro i hi
      by_cases h1 : i + 1 ≤ k
      · simp [show i ≤ k by omega, h1, hmono i (by omega)]
      · have : i = k := by omega
        subst this; simp [hxk, huv]
    · intro i hi
      by_cases h1 : i ≤ k
      · simp [h1, hmem i h1]
      · simp [h1, hv]
    · intro i hi
      by_cases h1 : i + 1 ≤ k
      · simp [show i ≤ k by omega, h1, hcol i (by omega)]
      · have : i = k := by omega
        subst this; simp [hxk, hred]

lemma seq_mono {x : ℕ → Fin N} {k : ℕ} (h : ∀ i, i < k → x i < x (i + 1)) :
    ∀ i j, i < j → j ≤ k → x i < x j := by
  intro i j hij hj
  induction j with
  | zero => omega
  | succ j ih =>
    rcases Nat.lt_or_ge i j with h1 | h1
    · exact lt_trans (ih h1 (by omega)) (h j (by omega))
    · have : i = j := by omega
      subst this; exact h i (by omega)

/-- Three vertices `x0 < x1 < x2` with `x0x2`, `x1x2` in colour 2 form a colour-2 `P_3^alt`. -/
lemma alt3_of {x0 x1 x2 : Fin N} (h01 : x0 < x1) (h12 : x1 < x2)
    (h02 : c s(x0, x2) = false) (h12' : c s(x1, x2) = false) : ContainsMono (altPath 3) c false := by
  let φf : Fin 3 → Fin N := ![x0, x1, x2]
  have hφ : StrictMono φf := by
    rw [Fin.strictMono_iff_lt_succ]
    intro i
    fin_cases i
    · exact h01
    · exact h12
  have hc : ∀ i j : Fin 3, (i.val = 0 ∧ j.val = 2) ∨ (i.val = 2 ∧ j.val = 1) →
      c s(φf i, φf j) = false := by
    intro i j h
    rcases h with ⟨h1, h2⟩ | ⟨h1, h2⟩
    · have e1 : i = 0 := Fin.ext h1
      have e2 : j = 2 := Fin.ext h2
      subst e1 e2; exact h02
    · have e1 : i = 2 := Fin.ext h1
      have e2 : j = 1 := Fin.ext h2
      subst e1 e2
      show c s(x2, x1) = false
      rw [Sym2.eq_swap]; exact h12'
  have e0 : altSeq 3 0 = 0 := rfl
  have e1 : altSeq 3 (0 + 1) = 2 := rfl
  have e1' : altSeq 3 1 = 2 := rfl
  have e2 : altSeq 3 (1 + 1) = 1 := rfl
  refine ⟨OrderEmbedding.ofStrictMono φf hφ, ?_⟩
  intro i j hadj
  rw [altPath, SimpleGraph.fromRel_adj] at hadj
  obtain ⟨-, hr⟩ := hadj
  simp only [OrderEmbedding.coe_ofStrictMono]
  rcases hr with ⟨k, hk, h1, h2⟩ | ⟨k, hk, h1, h2⟩
  · rcases (show k = 0 ∨ k = 1 by omega) with rfl | rfl
    · rw [e0] at h1; rw [e1] at h2; exact hc i j (Or.inl ⟨h1, h2⟩)
    · rw [e1'] at h1; rw [e2] at h2; exact hc i j (Or.inr ⟨h1, h2⟩)
  · rw [Sym2.eq_swap]
    rcases (show k = 0 ∨ k = 1 by omega) with rfl | rfl
    · rw [e0] at h1; rw [e1] at h2; exact hc j i (Or.inl ⟨h1, h2⟩)
    · rw [e1'] at h1; rw [e2] at h2; exact hc j i (Or.inr ⟨h1, h2⟩)

end Row3

theorem row3_upper (a : ℕ) (ha : 3 ≤ a) : Arrows (2 * a - 1) (monCycle a) (altPath 3) := by
  classical
  intro c
  by_cases hB : ContainsMono (altPath 3) c false
  · exact Or.inr hB
  left
  let z : Fin (2 * a - 1) := ⟨2 * a - 2, by omega⟩
  have zmax : ∀ v : Fin (2 * a - 1), v ≠ z → v < z := by
    intro v hv
    have := v.isLt
    have : v.val ≠ 2 * a - 2 := fun h => hv (Fin.ext h)
    rw [Fin.lt_def]; simp [z]; omega
  let Q : Finset (Fin (2 * a - 1)) := Finset.univ.filter (fun q => q < z ∧ c s(q, z) = false)
  have hQ : Q.card ≤ 1 := by
    rw [Finset.card_le_one]
    intro q1 h1 q2 h2
    simp only [Q, Finset.mem_filter, Finset.mem_univ, true_and] at h1 h2
    by_contra hne
    rcases lt_or_gt_of_ne hne with h | h
    · exact hB (alt3_of c h h2.1 h1.2 h2.2)
    · exact hB (alt3_of c h h1.1 h2.2 h1.2)
  let G : Finset (Fin (2 * a - 1)) := (Finset.univ.erase z) \ Q
  have hG : 2 * a - 3 ≤ G.card := by
    show 2 * a - 3 ≤ ((Finset.univ.erase z) \ Q).card
    have h1 := Finset.card_le_card_sdiff_add_card (s := Finset.univ.erase z) (t := Q)
    rw [Finset.card_erase_of_mem (Finset.mem_univ _), Finset.card_univ, Fintype.card_fin] at h1
    omega
  have hGz : ∀ v ∈ G, v < z ∧ c s(v, z) = true := by
    intro v hv
    simp only [G, Q, Finset.mem_sdiff, Finset.mem_erase, Finset.mem_univ, Finset.mem_filter,
      true_and, and_true] at hv
    have hvz := zmax v hv.1
    refine ⟨hvz, ?_⟩
    cases h : c s(v, z)
    · exact absurd ⟨hvz, h⟩ hv.2
    · rfl
  let lam : Fin (2 * a - 1) → ℕ := fun v => Nat.findGreatest (fun k => HasPath c G k v) (a - 1)
  have lam_spec : ∀ v ∈ G, 1 ≤ lam v ∧ HasPath c G (lam v) v := by
    intro v hv
    have h1 : HasPath c G 1 v := hv
    exact ⟨Nat.le_findGreatest (by omega) h1, Nat.findGreatest_spec (P := fun k => HasPath c G k v)
      (by omega : 1 ≤ a - 1) h1⟩
  have lam_le : ∀ v, lam v ≤ a - 1 := fun v => Nat.findGreatest_le _
  by_cases hfull : ∃ v ∈ G, lam v = a - 1
  · obtain ⟨v, hv, hlv⟩ := hfull
    have hp := (lam_spec v hv).2
    rw [hlv, show a - 1 = (a - 2) + 1 by omega] at hp
    obtain ⟨x, hxk, hmono, hmem, hcol⟩ := HasPath.seq c (a - 2) v hp
    let y : Fin a → Fin (2 * a - 1) := fun i => if i.val ≤ a - 2 then x i.val else z
    have hy : StrictMono y := by
      intro i j hij
      rw [Fin.lt_def] at hij
      have hj := j.isLt
      by_cases hj' : j.val ≤ a - 2
      · simp only [y, show i.val ≤ a - 2 by omega, hj', ite_true]
        exact seq_mono hmono _ _ hij hj'
      · simp only [y, show i.val ≤ a - 2 by omega, hj', ite_true, ite_false]
        exact (hGz _ (hmem _ (by omega))).1
    refine ⟨OrderEmbedding.ofStrictMono y hy, ?_⟩
    intro i j hadj
    rw [monCycle, SimpleGraph.fromRel_adj] at hadj
    obtain ⟨hne, hr⟩ := hadj
    have hi := i.isLt
    have hj := j.isLt
    simp only [OrderEmbedding.coe_ofStrictMono]
    -- reduce to the case i < j
    suffices key : ∀ p q : Fin a, (p.val + 1 = q.val ∨ (p.val = 0 ∧ q.val = a - 1)) →
        c s(y p, y q) = true by
      rcases hr with h | h
      · exact key i j h
      · rw [Sym2.eq_swap]; exact key j i h
    intro p q hpq
    have hq := q.isLt
    rcases hpq with h | ⟨h1, h2⟩
    · by_cases hq' : q.val ≤ a - 2
      · simp only [y, show p.val ≤ a - 2 by omega, hq', ite_true]
        rw [← h]; exact hcol _ (by omega)
      · simp only [y, show p.val ≤ a - 2 by omega, hq', ite_true, ite_false]
        exact (hGz _ (hmem _ (by omega))).2
    · simp only [y, show p.val ≤ a - 2 by omega, show ¬ q.val ≤ a - 2 by omega, ite_true, ite_false]
      exact (hGz _ (hmem _ (by omega))).2
  · exfalso
    push Not at hfull
    -- each label class in G has at most two vertices
    have up : ∀ u ∈ G, ∀ w ∈ G, u < w → lam u = lam w → c s(u, w) = false := by
      intro u hu w hw huw hl
      cases h : c s(u, w)
      · rfl
      · exfalso
        obtain ⟨h1, hpu⟩ := lam_spec u hu
        have hlt : lam w < a - 1 := lt_of_le_of_ne (lam_le w) (hfull w hw)
        obtain ⟨l, hl'⟩ : ∃ l, lam u = l + 1 := ⟨lam u - 1, by omega⟩
        have hpw : HasPath c G (l + 2) w := ⟨hw, u, huw, h, hl' ▸ hpu⟩
        have := Nat.le_findGreatest (P := fun k => HasPath c G k w) (by omega : l + 2 ≤ a - 1) hpw
        change l + 2 ≤ lam w at this
        omega
    have fib : ∀ L ∈ Finset.Icc 1 (a - 2), (G.filter (fun v => lam v = L)).card ≤ 2 := by
      intro L _
      by_contra hc
      push Not at hc
      obtain ⟨p, q, r, hp, hq, hr, hpq, hpr, hqr⟩ := Finset.two_lt_card_iff.mp hc
      simp only [Finset.mem_filter] at hp hq hr
      have key : ∀ u v w : Fin (2 * a - 1), u ∈ G → v ∈ G → w ∈ G → lam u = L → lam v = L → lam w = L →
          u < v → v < w → False := by
        intro u v w hu hv hw hlu hlv hlw huv hvw
        exact hB (alt3_of c huv hvw (up u hu w hw (lt_trans huv hvw) (by omega))
          (up v hv w hw hvw (by omega)))
      rcases lt_or_gt_of_ne hpq with h1 | h1 <;> rcases lt_or_gt_of_ne hpr with h2 | h2 <;>
        rcases lt_or_gt_of_ne hqr with h3 | h3
      · exact key p q r hp.1 hq.1 hr.1 hp.2 hq.2 hr.2 h1 h3
      · exact key p r q hp.1 hr.1 hq.1 hp.2 hr.2 hq.2 h2 h3
      · exact absurd (lt_trans h3 (lt_trans h2 h1)) (lt_irrefl _)
      · exact key r p q hr.1 hp.1 hq.1 hr.2 hp.2 hq.2 h2 h1
      · exact key q p r hq.1 hp.1 hr.1 hq.2 hp.2 hr.2 h1 h2
      · exact absurd (lt_trans h1 (lt_trans h2 h3)) (lt_irrefl _)
      · exact key q r p hq.1 hr.1 hp.1 hq.2 hr.2 hp.2 h3 h2
      · exact key r q p hr.1 hq.1 hp.1 hr.2 hq.2 hp.2 h3 h1
    have hmaps : ∀ v ∈ G, lam v ∈ Finset.Icc 1 (a - 2) := by
      intro v hv
      have h1 := (lam_spec v hv).1
      have h2 := lam_le v
      have h3 := hfull v hv
      simp only [Finset.mem_Icc]; omega
    have := Finset.card_le_mul_card_image_of_maps_to hmaps 2 fib
    rw [Nat.card_Icc] at this
    omega



/-- **The row b = 3 of Conjecture 4.13.** For all `a ≥ 3`, `R_ord(C_a^mon, P_3^alt) = 2a - 1`:
`K_{2a-1}` arrows the pair, and no smaller `K_n` does. -/
theorem conj_4_13_row3 (a : ℕ) (ha : 3 ≤ a) :
    Arrows (2 * a - 1) (monCycle a) (altPath 3) ∧
      ∀ n, n < 2 * a - 1 → ¬ Arrows n (monCycle a) (altPath 3) := by
  refine ⟨row3_upper a ha, fun n hn => conj_4_13_lower a 3 ha (by norm_num) n ?_⟩
  have : f a 3 = 2 * a - 1 := by unfold f; omega
  omega

end OrdRamsey

#print axioms OrdRamsey.conj_4_13_lower
#print axioms OrdRamsey.conj_4_13_row3

