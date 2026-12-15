import Mathlib

/-!
# The ratio of reflection complexity to factor complexity

* `every_limit`: every `L ∈ [1/2, 1]` is the limit of `r(n)/C(n)` for a recurrent binary sequence
  that is not eventually periodic.
* `tri_not_eventuallyPeriodic`, `complexity_tri`, `reflComplexity_tri`, `tri_ratio_tendsto`: the
  sequence of the triangular numbers, with `C(n) = ⌊(n+1)²/4⌋ + 2`, `r(n) = ⌊(n²+2n+15)/6⌋` for
  `n ≥ 2` and limit `2/3`.
* `not_conjecture35`: Conjecture 35 of arXiv:2610.14637 is false. (Z. He refuted it before, with
  other sequences: doi:10.5281/zenodo.25040258.)
-/

open Filter Topology Finset

namespace ReflectionComplexity

/-! ## Definitions (arXiv:2406.09302, Section 1; arXiv:2610.14637, Sections 1 and 2) -/

/-- The factor of length `n` of the sequence `x` at position `i`. -/
def factorAt {α : Type*} (x : ℕ → α) (n i : ℕ) : Fin n → α := fun j => x (i + j)

/-- The set of factors of length `n` of `x`. -/
def factors {α : Type*} (x : ℕ → α) (n : ℕ) : Set (Fin n → α) := Set.range (factorAt x n)

/-- The reversal of a word. -/
def reversal {α : Type*} {n : ℕ} (w : Fin n → α) : Fin n → α := fun j => w j.rev

/-- Two words are reflectively equivalent if they are equal or one is the reversal of the other. -/
def reflSetoid (α : Type*) (n : ℕ) : Setoid (Fin n → α) where
  r u v := v = u ∨ v = reversal u
  iseqv :=
    { refl := fun _ => Or.inl rfl
      symm := by
        rintro u v (rfl | rfl)
        · exact Or.inl rfl
        · exact Or.inr (by funext j; simp [reversal])
      trans := by
        rintro u v w (rfl | rfl) (rfl | rfl)
        · exact Or.inl rfl
        · exact Or.inr rfl
        · exact Or.inr rfl
        · exact Or.inl (by funext j; simp [reversal]) }

/-- Factor complexity `C(n)`: the number of distinct factors of length `n`. -/
noncomputable def complexity {α : Type*} (x : ℕ → α) (n : ℕ) : ℕ := (factors x n).ncard

/-- Reflection complexity `r(n)`: the number of factors of length `n` up to reflective
equivalence, that is, the number of equivalence classes that contain a factor. -/
noncomputable def reflComplexity {α : Type*} (x : ℕ → α) (n : ℕ) : ℕ :=
  (Quotient.mk (reflSetoid α n) '' factors x n).ncard

/-- `x` is eventually periodic: `x = u v v v ⋯` with `v` nonempty. -/
def EventuallyPeriodic {α : Type*} (x : ℕ → α) : Prop :=
  ∃ N p : ℕ, 0 < p ∧ ∀ i, N ≤ i → x (i + p) = x i

/-- `x` is recurrent: every factor of `x` occurs again after every position. -/
def Recurrent {α : Type*} (x : ℕ → α) : Prop :=
  ∀ n i N : ℕ, ∃ i', N ≤ i' ∧ factorAt x n i' = factorAt x n i

/-- Conjecture 35 of arXiv:2610.14637, for sequences over a finite alphabet `α`: if `x` is not
eventually periodic and `r(n)/C(n)` tends to `L`, then `L = 1/2` or `L = 1`. -/
def Conjecture35 : Prop :=
  ∀ (α : Type) [Finite α] (x : ℕ → α), ¬ EventuallyPeriodic x →
    ∀ L : ℝ, Tendsto (fun n => (reflComplexity x n : ℝ) / complexity x n) atTop (𝓝 L) →
      L = 1 / 2 ∨ L = 1

/-- The characteristic sequence of the triangular numbers (OEIS A010054). -/
noncomputable def tri (i : ℕ) : Bool :=
  open Classical in decide (∃ k : ℕ, i = k * (k + 1) / 2)

/-! ## Counting with an explicit list of factors -/

lemma mk_eq_iff {α : Type*} {n : ℕ} (u v : Fin n → α) :
    Quotient.mk (reflSetoid α n) u = Quotient.mk (reflSetoid α n) v ↔ u = v ∨ u = reversal v := by
  constructor
  · intro h
    exact (reflSetoid α n).symm (Quotient.exact h)
  · intro h
    exact Quotient.sound ((reflSetoid α n).symm h)

/-! ## Triangular numbers -/

/-- `T k = 0 + 1 + ⋯ + k`. -/
def T (k : ℕ) : ℕ := k * (k + 1) / 2

lemma T_zero : T 0 = 0 := rfl

lemma T_succ (k : ℕ) : T (k + 1) = T k + k + 1 := by
  unfold T
  have h : (k + 1) * (k + 1 + 1) = k * (k + 1) + (k + 1) * 2 := by ring
  rw [h, Nat.add_mul_div_right _ _ (by norm_num)]
  rfl

lemma T_mono : StrictMono T := strictMono_nat_of_lt_succ fun k => by rw [T_succ]; omega

lemma T_gap {k l : ℕ} (h : T k < T l) : T k + k + 1 ≤ T l := by
  have h1 : k + 1 ≤ l := T_mono.lt_iff_lt.1 h
  have := T_mono.monotone h1
  rwa [T_succ] at this

lemma T_gap' {k l : ℕ} (h : T l < T k) : T l + k ≤ T k := by
  obtain ⟨m, rfl⟩ : ∃ m, k = m + 1 :=
    ⟨k - 1, by have := T_mono.lt_iff_lt.1 h; omega⟩
  have h1 : l ≤ m := by have := T_mono.lt_iff_lt.1 h; omega
  have := T_mono.monotone h1
  rw [T_succ]; omega

lemma le_T (k : ℕ) : k ≤ T k := T_mono.le_apply

/-- The word that starts `a` places before the 1 at position `T k` has a 1 at offset `j`. -/
def One (k a j : ℕ) : Prop := ∃ l, T l + a = T k + j

/-- The 1 at position `T k` is the first 1 at or after position `T k - a`. -/
def Valid (k a : ℕ) : Prop := a < k ∨ (k = 0 ∧ a = 0)

lemma Valid.le {k a : ℕ} (h : Valid k a) : a ≤ T k := by
  have := le_T k
  rcases h with h | h <;> omega

lemma one_iff {k a j : ℕ} (hv : Valid k a) (hj : j ≤ a + k + 1) :
    One k a j ↔ j = a ∨ j = a + k + 1 := by
  constructor
  · rintro ⟨l, hl⟩
    rcases lt_trichotomy (T l) (T k) with h | h | h
    · have := T_gap' h
      rcases hv with h' | h'
      · omega
      · obtain ⟨rfl, rfl⟩ := h'; simp [T_zero] at h
    · omega
    · have := T_gap h; omega
  · rintro (rfl | rfl)
    · exact ⟨k, rfl⟩
    · exact ⟨k + 1, by rw [T_succ]; omega⟩

lemma one_third (k a : ℕ) : One k a (a + 2 * k + 3) :=
  ⟨k + 2, by rw [T_succ, T_succ]; omega⟩

lemma not_one_between {k a j : ℕ} (h1 : a + k + 1 < j) (h2 : j < a + 2 * k + 3) :
    ¬ One k a j := by
  rintro ⟨l, hl⟩
  have h3 : T (k + 1) < T l := by rw [T_succ]; omega
  have := T_gap h3
  rw [T_succ] at this; omega

/-- The distances between consecutive 1s increase from left to right. -/
lemma gaps_increase {k a j₁ j₂ j₃ : ℕ} (h₁ : One k a j₁) (h₂ : One k a j₂) (h₃ : One k a j₃)
    (h₁₂ : j₁ < j₂) (h₂₃ : j₂ < j₃) (hn : ∀ j, j₁ < j → j < j₂ → ¬ One k a j) :
    j₂ + j₂ < j₁ + j₃ := by
  obtain ⟨l₁, e₁⟩ := h₁
  obtain ⟨l₂, e₂⟩ := h₂
  obtain ⟨l₃, e₃⟩ := h₃
  have g₁ := T_gap (show T l₁ < T l₂ by omega)
  have g₂ := T_gap (show T l₂ < T l₃ by omega)
  have h := hn (j₁ + l₁ + 1) (by omega)
  have hlt : ¬ (j₁ + l₁ + 1 < j₂) := fun hh => h hh ⟨l₁ + 1, by rw [T_succ]; omega⟩
  have : l₁ < l₂ := T_mono.lt_iff_lt.1 (by omega)
  omega

/-! ## The factors of `tri` -/

/-- The factor of length `n` that starts `p.2` places before the 1 at position `T p.1`. -/
noncomputable def word (n : ℕ) (p : ℕ × ℕ) : Fin n → Bool := factorAt tri n (T p.1 - p.2)

lemma word_apply {n : ℕ} {p : ℕ × ℕ} (hp : p.2 ≤ T p.1) (j : Fin n) :
    word n p j = true ↔ One p.1 p.2 j := by
  simp only [word, factorAt, tri, decide_eq_true_eq, One]
  exact exists_congr fun l => by change _ = T l ↔ _; omega

lemma word_eq_iff {n : ℕ} {p q : ℕ × ℕ} (hp : Valid p.1 p.2) (hq : Valid q.1 q.2) :
    word n p = word n q ↔ ∀ j, j < n → (One p.1 p.2 j ↔ One q.1 q.2 j) := by
  constructor
  · intro h j hj
    rw [← word_apply hp.le ⟨j, hj⟩, ← word_apply hq.le ⟨j, hj⟩, h]
  · intro h
    funext j
    rw [Bool.eq_iff_iff, word_apply hp.le, word_apply hq.le]
    exact h j j.2

lemma word_eq_rev_iff {n : ℕ} {p q : ℕ × ℕ} (hp : Valid p.1 p.2) (hq : Valid q.1 q.2) :
    word n p = reversal (word n q) ↔
      ∀ j, j < n → (One p.1 p.2 j ↔ One q.1 q.2 (n - 1 - j)) := by
  have e : ∀ j : Fin n, ((j.rev : Fin n) : ℕ) = n - 1 - j := fun j => by
    rw [Fin.val_rev]; omega
  constructor
  · intro h j hj
    rw [← e ⟨j, hj⟩, ← word_apply hp.le ⟨j, hj⟩, ← word_apply hq.le, h]; rfl
  · intro h
    funext j
    rw [Bool.eq_iff_iff, word_apply hp.le, reversal, word_apply hq.le, e]
    exact h j j.2

lemma exists_valid (i : ℕ) : ∃ p : ℕ × ℕ, Valid p.1 p.2 ∧ i = T p.1 - p.2 := by
  classical
  have hex : ∃ k, i ≤ T k := ⟨i, le_T i⟩
  set k := Nat.find hex with hk
  have h1 : i ≤ T k := Nat.find_spec hex
  refine ⟨(k, T k - i), ?_, by simp only; omega⟩
  rcases Nat.eq_zero_or_pos k with h0 | h0
  · right; refine ⟨h0, ?_⟩; simp [h0, T_zero]
  · left
    have h2 : ¬ i ≤ T (k - 1) := Nat.find_min hex (by omega)
    have h3 : T k = T (k - 1) + k := by
      obtain ⟨m, hm⟩ : ∃ m, k = m + 1 := ⟨k - 1, by omega⟩
      rw [hm, T_succ]; simp; omega
    simp only; omega

/-- Pairs `(k, a)` with `a < k` and `c a + k + 2 ≤ n`. For `c = 1` they give the factors with two
or more 1s, except the prefix of `tri`; for `c = 2` they give one factor of each class. -/
def two (n c : ℕ) : Finset (ℕ × ℕ) :=
  (range n ×ˢ range n).filter fun p => p.2 < p.1 ∧ c * p.2 + p.1 + 2 ≤ n

/-- One entry `(k, a)` for each factor of length `n` (`c = 1`), or for each class (`c = 2`). -/
def index (n c : ℕ) : Finset (ℕ × ℕ) :=
  insert (n + 1, n) (insert (0, 0) (two n c ∪ ((range n).filter fun a => c * a + 1 ≤ n).image fun a => (n, a)))

lemma mem_index {n c : ℕ} (hc : 1 ≤ c) {p : ℕ × ℕ} : p ∈ index n c ↔
    (p.1 = n + 1 ∧ p.2 = n) ∨ (p.1 = 0 ∧ p.2 = 0) ∨
      (p.2 < p.1 ∧ c * p.2 + p.1 + 2 ≤ n) ∨ (p.1 = n ∧ p.2 < n ∧ c * p.2 + 1 ≤ n) := by
  obtain ⟨k, a⟩ := p
  have : c * a + k + 2 ≤ n → k < n := by omega
  have h2 : a ≤ c * a := Nat.le_mul_of_pos_left a hc
  simp only [index, two, mem_insert, Prod.mk.injEq, mem_union, mem_filter, mem_product, mem_range,
    mem_image]
  constructor
  · rintro (h | h | h | ⟨b, h, rfl, rfl⟩)
    · exact Or.inl h
    · exact Or.inr (Or.inl h)
    · exact Or.inr (Or.inr (Or.inl h.2))
    · exact Or.inr (Or.inr (Or.inr ⟨rfl, h⟩))
  · rintro (h | h | h | ⟨rfl, h⟩)
    · exact Or.inl h
    · exact Or.inr (Or.inl h)
    · exact Or.inr (Or.inr (Or.inl ⟨⟨by omega, by omega⟩, h⟩))
    · exact Or.inr (Or.inr (Or.inr ⟨a, h, rfl, rfl⟩))

lemma index_valid {n c : ℕ} (hc : 1 ≤ c) {p : ℕ × ℕ} (hp : p ∈ index n c) : Valid p.1 p.2 := by
  rw [mem_index hc] at hp
  unfold Valid
  omega

lemma factors_tri {n : ℕ} (hn : 2 ≤ n) : factors tri n = word n '' (index n 1) := by
  ext w
  constructor
  · rintro ⟨i, rfl⟩
    obtain ⟨⟨k, a⟩, hv, rfl⟩ := exists_valid i
    change word n (k, a) ∈ _
    simp only at hv
    by_cases h : a + k + 2 ≤ n
    · refine ⟨(k, a), ?_, rfl⟩
      rw [mem_coe, mem_index le_rfl]
      rcases hv with hv | hv
      · right; right; left; simp only; omega
      · right; left; exact hv
    · by_cases ha : a < n
      · refine ⟨(n, a), ?_, ?_⟩
        · rw [mem_coe, mem_index le_rfl]
          exact Or.inr (Or.inr (Or.inr ⟨rfl, ha, by simp only; omega⟩))
        · rw [word_eq_iff (Or.inl ha) hv]
          intro j hj
          rw [one_iff (Or.inl ha) (by omega), one_iff hv (by omega)]
          omega
      · refine ⟨(n + 1, n), ?_, ?_⟩
        · rw [mem_coe, mem_index le_rfl]; simp
        · have hv' : Valid (n + 1) n := Or.inl (by omega)
          rw [word_eq_iff hv' hv]
          intro j hj
          rw [one_iff hv' (by omega), one_iff hv (by omega)]
          omega
  · rintro ⟨p, -, rfl⟩
    exact ⟨_, rfl⟩

lemma word_injOn {n : ℕ} (hn : 2 ≤ n) : Set.InjOn (word n) (index n 1 : Set (ℕ × ℕ)) := by
  rintro ⟨k, a⟩ hp ⟨k', a'⟩ hq h
  have hv := index_valid le_rfl hp
  have hv' := index_valid le_rfl hq
  rw [word_eq_iff hv hv'] at h
  rw [mem_coe, mem_index le_rfl] at hp hq
  simp only at hp hq hv hv' h
  have key : ∀ j, j < n → j ≤ a + k + 1 → j ≤ a' + k' + 1 →
      ((j = a ∨ j = a + k + 1) ↔ (j = a' ∨ j = a' + k' + 1)) := fun j h1 h2 h3 => by
    rw [← one_iff hv h2, ← one_iff hv' h3]; exact h j h1
  have k1 := key a
  have k2 := key a'
  have k3 := key (a + k + 1)
  have k4 := key (a' + k' + 1)
  unfold Valid at hv hv'
  rw [Prod.mk.injEq]
  omega

lemma no_three {n : ℕ} {k a k' a' : ℕ} (hv' : Valid k' a')
    (h : ∀ j, j < n → (One k a j ↔ One k' a' (n - 1 - j))) : n ≤ a' + 2 * k' + 3 := by
  by_contra hlt
  push Not at hlt
  have o1 := (h (n - 1 - (a' + 2 * k' + 3)) (by omega)).2 (by
    rw [show n - 1 - (n - 1 - (a' + 2 * k' + 3)) = a' + 2 * k' + 3 by omega]; exact one_third _ _)
  have o2 := (h (n - 1 - (a' + k' + 1)) (by omega)).2 (by
    rw [show n - 1 - (n - 1 - (a' + k' + 1)) = a' + k' + 1 by omega]
    exact (one_iff hv' le_rfl).2 (Or.inr rfl))
  have o3 := (h (n - 1 - a') (by omega)).2 (by
    rw [show n - 1 - (n - 1 - a') = a' by omega]
    exact (one_iff hv' (by omega)).2 (Or.inl rfl))
  have := gaps_increase o1 o2 o3 (by omega) (by omega) (fun j h1 h2 hj => by
    have := (h j (by omega)).1 hj
    exact not_one_between (by omega) (by omega) this)
  omega

lemma image_mk_factors {n : ℕ} (hn : 2 ≤ n) :
    Quotient.mk (reflSetoid Bool n) '' factors tri n =
      (fun p => Quotient.mk (reflSetoid Bool n) (word n p)) '' (index n 2) := by
  rw [factors_tri hn, Set.image_image]
  apply Set.Subset.antisymm
  · rintro _ ⟨⟨k, a⟩, hp, rfl⟩
    have hv := index_valid le_rfl hp
    rw [mem_coe, mem_index le_rfl] at hp
    simp only at hp hv
    by_cases hR : (k, a) ∈ index n 2
    · exact ⟨_, hR, rfl⟩
    rw [mem_index (by norm_num)] at hR
    simp only at hR
    by_cases h2 : a < k ∧ a + k + 2 ≤ n
    · have hv' : Valid k (n - 2 - k - a) := Or.inl (by omega)
      refine ⟨(k, n - 2 - k - a), ?_, ?_⟩
      · rw [mem_coe, mem_index (by norm_num)]; simp only; omega
      · simp only
        rw [mk_eq_iff, word_eq_rev_iff hv' hv]
        right
        intro j hj
        simp only
        by_cases hj1 : j ≤ (n - 2 - k - a) + k + 1
        · by_cases hj2 : n - 1 - j ≤ a + k + 1
          · rw [one_iff hv' hj1, one_iff hv hj2]; omega
          · refine iff_of_false ?_ (not_one_between (by omega) (by omega))
            rw [one_iff hv' hj1]; omega
        · refine iff_of_false (not_one_between (by omega) (by omega)) ?_
          rw [one_iff hv (by omega)]; omega
    · have hk : k = n := by omega
      subst hk
      have hv' : Valid k (k - 1 - a) := Or.inl (by omega)
      refine ⟨(k, k - 1 - a), ?_, ?_⟩
      · rw [mem_coe, mem_index (by norm_num)]
        exact Or.inr (Or.inr (Or.inr ⟨rfl, by simp only; omega, by simp only; omega⟩))
      · simp only
        rw [mk_eq_iff, word_eq_rev_iff hv' hv]
        right
        intro j hj
        simp only
        rw [one_iff hv' (by omega), one_iff hv (by omega)]; omega
  · rintro _ ⟨⟨k, a⟩, hp, rfl⟩
    refine ⟨(k, a), ?_, rfl⟩
    rw [mem_coe, mem_index (by norm_num)] at hp ⊢
    simp only at hp ⊢
    omega

lemma mk_word_injOn {n : ℕ} (hn : 2 ≤ n) :
    Set.InjOn (fun p => Quotient.mk (reflSetoid Bool n) (word n p)) (index n 2 : Set (ℕ × ℕ)) := by
  rintro ⟨k, a⟩ hp ⟨k', a'⟩ hq h
  have hv := index_valid (by norm_num) hp
  have hv' := index_valid (by norm_num) hq
  simp only at h
  rw [mk_eq_iff] at h
  rcases h with h | h
  · refine word_injOn hn ?_ ?_ h
    · rw [mem_coe, mem_index (by norm_num)] at hp ⊢; simp only at hp ⊢; omega
    · rw [mem_coe, mem_index (by norm_num)] at hq ⊢; simp only at hq ⊢; omega
  · rw [word_eq_rev_iff hv hv'] at h
    rw [mem_coe, mem_index (by norm_num)] at hp hq
    simp only at hp hq hv hv' h
    have n3 := no_three hv' h
    have h' : ∀ j, j < n → (One k' a' j ↔ One k a (n - 1 - j)) := fun j hj => by
      have := h (n - 1 - j) (by omega)
      rw [show n - 1 - (n - 1 - j) = j by omega] at this
      exact this.symm
    have n3' := no_three hv h'
    have all : ∀ j, j < n → (One k a j ↔ j = a ∨ j = a + k + 1) := fun j hj => by
      by_cases hj1 : j ≤ a + k + 1
      · exact one_iff hv hj1
      · exact iff_of_false (not_one_between (by omega) (by omega)) (by omega)
    have all' : ∀ j, j < n → (One k' a' j ↔ j = a' ∨ j = a' + k' + 1) := fun j hj => by
      by_cases hj1 : j ≤ a' + k' + 1
      · exact one_iff hv' hj1
      · exact iff_of_false (not_one_between (by omega) (by omega)) (by omega)
    have key : ∀ j, j < n →
        ((j = a ∨ j = a + k + 1) ↔ (n - 1 - j = a' ∨ n - 1 - j = a' + k' + 1)) := fun j hj => by
      rw [← all j hj, ← all' _ (by omega)]; exact h j hj
    have k1 := key a
    have k2 := key (a + k + 1)
    have k3 := key (n - 1 - a')
    have k4 := key (n - 1 - (a' + k' + 1))
    unfold Valid at hv hv'
    rw [Prod.mk.injEq]
    omega

/-! ## The two counts -/

lemma card_two (n c : ℕ) : (two n c).card = ∑ a ∈ range n, (n - 2 - (c + 1) * a) := by
  unfold two
  rw [card_filter, sum_product_right]
  refine sum_congr rfl fun a _ => ?_
  rw [← card_filter]
  have : (range n).filter (fun k => a < k ∧ c * a + k + 2 ≤ n) = Finset.Ico (a + 1) (n - 1 - c * a) := by
    ext k; simp only [mem_filter, mem_range, mem_Ico]; omega
  simp only [this, Nat.card_Ico]
  rw [add_mul, one_mul]; omega

lemma card_index {n c : ℕ} (hn : 2 ≤ n) :
    (index n c).card = 2 + (∑ a ∈ range n, (n - 2 - (c + 1) * a)) +
      ((range n).filter fun a => c * a + 1 ≤ n).card := by
  unfold index
  rw [card_insert_of_notMem, card_insert_of_notMem, card_union_of_disjoint, card_two,
    card_image_of_injective]
  · omega
  · intro a b h; simpa using h
  · rw [disjoint_left]
    rintro ⟨k, a⟩ h1 h2
    simp only [two, mem_filter, mem_product, mem_range, mem_image, Prod.mk.injEq] at h1 h2
    omega
  · simp only [two, mem_union, mem_filter, mem_product, mem_range, mem_image, Prod.mk.injEq]
    omega
  · simp only [two, mem_insert, mem_union, mem_filter, mem_product, mem_range, mem_image, Prod.mk.injEq]
    omega

lemma sum_step (m n : ℕ) (hm : 1 ≤ m) :
    ∑ a ∈ range (n + m), (n + m - 2 - m * a) =
      (n + m - 2) + ∑ a ∈ range n, (n - 2 - m * a) := by
  obtain ⟨d, rfl⟩ : ∃ d, m = d + 1 := ⟨m - 1, by omega⟩
  rw [show n + (d + 1) = (n + d) + 1 by ring, sum_range_succ', add_comm]
  congr 1
  rw [← sum_subset (range_subset_range.2 (Nat.le_add_right n d))]
  · refine sum_congr rfl fun a _ => ?_
    rw [mul_add, mul_one]; omega
  · intro a _ ha
    rw [mem_range, not_lt] at ha
    have : a ≤ (d + 1) * a := Nat.le_mul_of_pos_left a (by omega)
    rw [mul_add]; omega

lemma sum_two : ∀ n : ℕ, 1 ≤ n → ∑ a ∈ range n, (n - 2 - 2 * a) = (n - 1) ^ 2 / 4
  | 0, h => by omega
  | 1, _ => by decide
  | 2, _ => by decide
  | n + 3, _ => by
    rw [show n + 3 = (n + 1) + 2 by ring, sum_step 2 (n + 1) (by norm_num), sum_two (n + 1) (by omega)]
    have : (n + 1 + 2 - 1) ^ 2 = (n + 1 - 1) ^ 2 + (n + 1) * 4 := by
      simp only [Nat.add_sub_cancel, show n + 1 + 2 - 1 = n + 2 by omega]; ring
    rw [this, Nat.add_mul_div_right _ _ (by norm_num)]; omega

lemma sum_three : ∀ n : ℕ, ∑ a ∈ range n, (n - 2 - 3 * a) = n * (n - 1) / 6
  | 0 => by decide
  | 1 => by decide
  | 2 => by decide
  | n + 3 => by
    rw [sum_step 3 n (by norm_num), sum_three n]
    have : (n + 3) * (n + 3 - 1) = n * (n - 1) + (n + 1) * 6 := by
      cases n with
      | zero => rfl
      | succ m => simp only [Nat.add_sub_cancel, show m + 1 + 3 - 1 = m + 3 by omega]; ring
    rw [this, Nat.add_mul_div_right _ _ (by norm_num)]; omega

/-- `C(n) = ⌊(n+1)²/4⌋ + 2` for `n ≥ 2`. -/
theorem complexity_tri {n : ℕ} (hn : 2 ≤ n) : complexity tri n = (n + 1) ^ 2 / 4 + 2 := by
  rw [complexity, factors_tri hn, (word_injOn hn).ncard_image, Set.ncard_coe_finset,
    card_index hn, filter_true_of_mem (fun a ha => by rw [mem_range] at ha; omega), card_range,
    sum_two n (by omega)]
  have : (n + 1) ^ 2 = (n - 1) ^ 2 + n * 4 := by
    obtain ⟨m, rfl⟩ : ∃ m, n = m + 1 := ⟨n - 1, by omega⟩
    simp only [Nat.add_sub_cancel]; ring
  rw [this, Nat.add_mul_div_right _ _ (by norm_num)]; omega

/-- `r(n) = ⌊(n² + 2n + 15)/6⌋` for `n ≥ 2`. -/
theorem reflComplexity_tri {n : ℕ} (hn : 2 ≤ n) :
    reflComplexity tri n = (n ^ 2 + 2 * n + 15) / 6 := by
  have hf : (range n).filter (fun a => 2 * a + 1 ≤ n) = range ((n + 1) / 2) := by
    ext a; simp only [mem_filter, mem_range]; omega
  rw [reflComplexity, image_mk_factors hn, (mk_word_injOn hn).ncard_image,
    Set.ncard_coe_finset, card_index hn, hf, card_range, sum_three]
  obtain ⟨m, rfl⟩ : ∃ m, n = m + 1 := ⟨n - 1, by omega⟩
  obtain ⟨q, s, hs, rfl⟩ : ∃ q s, s < 6 ∧ m = 6 * q + s := ⟨m / 6, m % 6, by omega, by omega⟩
  rw [Nat.add_sub_cancel]
  interval_cases s <;> ring_nf <;> omega

theorem tri_not_eventuallyPeriodic : ¬ EventuallyPeriodic tri := by
  rintro ⟨N, p, hp, h⟩
  have h1 : tri (T (N + p)) = true := by
    simp only [tri, decide_eq_true_eq]; exact ⟨_, rfl⟩
  have h2 : N ≤ T (N + p) := le_trans (by omega) (le_T (N + p))
  rw [← h _ h2] at h1
  simp only [tri, decide_eq_true_eq] at h1
  obtain ⟨l, hl⟩ := h1
  change _ = T l at hl
  have := T_gap (show T (N + p) < T l by omega)
  omega

namespace Family

/-! ## The sequence

`flag p` is a 0/1 sequence of density `p`. `U p j` holds the positions of the 1s of the word
`u_j`, which is `1 0^j 1` if `flag p j = 1` and `1 0^j 1 1` if `flag p j = 0`. -/

noncomputable def fl (p : ℝ) (j : ℕ) : ℕ := ⌊(j : ℝ) * p⌋₊

noncomputable def flag (p : ℝ) (j : ℕ) : ℕ := fl p (j + 1) - fl p j

def U (p : ℝ) (j : ℕ) : Set ℤ := {t | t = 0 ∨ t = j + 1 ∨ (t = j + 2 ∧ flag p j = 0)}

def q (m : ℕ) : ℕ := 5 ^ (m + 1)

/-- The positions of the 1s of `X_m`, a word of length `q m`:
`X_{m+1} = X_m 0^{q m} (u_{m+1} 0 ⋯ 0) 0 ⋯ 0 X_m`, five blocks of length `q m`. -/
def X (p : ℝ) : ℕ → Set ℤ
  | 0 => {0}
  | m + 1 => X p m ∪ ({t | t - 2 * q m ∈ U p (m + 1)} ∪ {t | t - 4 * q m ∈ X p m})

noncomputable def seq (p : ℝ) (i : ℕ) : Bool :=
  open Classical in decide (∃ m, (i : ℤ) ∈ X p m)

lemma q_succ (m : ℕ) : q (m + 1) = 5 * q m := by unfold q; ring

lemma lt_q (m : ℕ) : m + 4 < q m := by
  induction m with
  | zero => norm_num [q]
  | succ m ih => rw [q_succ]; omega

lemma U_range {p : ℝ} {j : ℕ} {t : ℤ} (h : t ∈ U p j) : 0 ≤ t ∧ t ≤ j + 2 := by
  rcases h with h | h | h <;> omega

lemma X_range {p : ℝ} : ∀ {m : ℕ} {t : ℤ}, t ∈ X p m → 0 ≤ t ∧ t < q m
  | 0, t, h => by
    have h : t = 0 := h
    norm_num [q]; omega
  | m + 1, t, h => by
    have := q_succ m
    have := lt_q m
    rcases h with h | h | h
    · have := X_range h; omega
    · have := U_range (show t - 2 * q m ∈ U p (m + 1) from h); push_cast at this; omega
    · have := X_range (show t - 4 * q m ∈ X p m from h); omega

lemma X_mono {p : ℝ} {m m' : ℕ} (h : m ≤ m') {t : ℤ} (ht : t ∈ X p m) : t ∈ X p m' := by
  induction m', h using Nat.le_induction with
  | base => exact ht
  | succ k _ ih => exact Or.inl ih

lemma X_stable {p : ℝ} {m m' : ℕ} {t : ℤ} (ht : t < q m) (h : t ∈ X p m') : t ∈ X p m := by
  induction m' with
  | zero => exact X_mono (Nat.zero_le _) h
  | succ k ih =>
    rcases le_total (k + 1) m with hk | hk
    · exact X_mono hk h
    rcases Nat.lt_or_ge k m with hk' | hk'
    · exact X_mono hk' h
    have hq : q m ≤ q k := Nat.pow_le_pow_right (by norm_num) (by omega)
    rcases h with h | h | h
    · exact ih h
    · have := U_range (show t - 2 * q k ∈ U p (k + 1) from h); omega
    · have := X_range (show t - 4 * q k ∈ X p k from h); omega

lemma seq_iff {p : ℝ} {m i : ℕ} (hi : i < q m) : seq p i = true ↔ (i : ℤ) ∈ X p m := by
  simp only [seq, decide_eq_true_eq]
  exact ⟨fun ⟨_, h⟩ => X_stable (by exact_mod_cast hi) h, fun h => ⟨m, h⟩⟩

/-! ## Windows of a set of positions -/

/-- The word of length `n` that shows the set `A` from position `c` on. -/
noncomputable def view (A : Set ℤ) (n : ℕ) (c : ℤ) : Fin n → Bool :=
  open Classical in fun j => decide (c + (j : ℕ) ∈ A)

lemma view_apply (A : Set ℤ) (n : ℕ) (c : ℤ) (j : Fin n) :
    view A n c j = true ↔ c + (j : ℕ) ∈ A := by
  simp [view]

lemma view_congr {A B : Set ℤ} {n : ℕ} {c d : ℤ}
    (h : ∀ j : ℕ, j < n → (c + j ∈ A ↔ d + j ∈ B)) : view A n c = view B n d := by
  funext j
  rw [Bool.eq_iff_iff, view_apply, view_apply]
  exact h j j.2

lemma factorAt_eq_view {p : ℝ} {n i m : ℕ} (h : i + n ≤ q m) :
    factorAt (seq p) n i = view (X p m) n i := by
  funext j
  have := j.2
  rw [Bool.eq_iff_iff, view_apply]
  change seq p (i + j) = true ↔ _
  rw [seq_iff (show i + (j : ℕ) < q m by omega)]; push_cast; rfl

/-- If every block has length at least `n`, a window meets at most one nonzero block. -/
lemma view_succ {p : ℝ} {n m : ℕ} (hn : n ≤ q m) (c : ℤ) :
    (∃ d, view (X p (m + 1)) n c = view (X p m) n d) ∨
      ∃ d, view (X p (m + 1)) n c = view (U p (m + 1)) n d := by
  have hq := lt_q m
  have hU : ∀ t : ℤ, t ∈ {t : ℤ | t - 2 * q m ∈ U p (m + 1)} → 2 * q m ≤ t ∧ t < 3 * q m := by
    intro t ht
    have := U_range (show t - 2 * q m ∈ U p (m + 1) from ht); push_cast at this; omega
  have hX : ∀ t : ℤ, t ∈ {t : ℤ | t - 4 * q m ∈ X p m} → 4 * q m ≤ t ∧ t < 5 * q m := by
    intro t ht
    have := X_range (show t - 4 * q m ∈ X p m from ht); omega
  by_cases h1 : c < q m
  · left
    refine ⟨c, view_congr fun j hj => ⟨?_, Or.inl⟩⟩
    rintro (h | h | h)
    · exact h
    · have := hU _ h; omega
    · have := hX _ h; omega
  · by_cases h2 : c < 3 * q m
    · right
      refine ⟨c - 2 * q m, view_congr fun j hj => ⟨?_, fun h => Or.inr (Or.inl ?_)⟩⟩
      · rintro (h | h | h)
        · have := X_range h; omega
        · change c + j - 2 * q m ∈ U p (m + 1) at h
          rwa [show c - 2 * q m + (j : ℤ) = c + j - 2 * q m by ring]
        · have := hX _ h; omega
      · change c + j - 2 * q m ∈ U p (m + 1)
        rwa [show c + (j : ℤ) - 2 * q m = c - 2 * q m + j by ring]
    · left
      refine ⟨c - 4 * q m, view_congr fun j hj => ⟨?_, fun h => Or.inr (Or.inr ?_)⟩⟩
      · rintro (h | h | h)
        · have := X_range h; omega
        · have := hU _ h; omega
        · change c + j - 4 * q m ∈ X p m at h
          rwa [show c - 4 * q m + (j : ℤ) = c + j - 4 * q m by ring]
      · change c + j - 4 * q m ∈ X p m
        rwa [show c + (j : ℤ) - 4 * q m = c - 4 * q m + j by ring]

lemma view_X {p : ℝ} {n K : ℕ} (hn : n ≤ q K) {m : ℕ} (hm : K ≤ m) (c : ℤ) :
    (∃ d, view (X p m) n c = view (X p K) n d) ∨
      ∃ j d, K < j ∧ view (X p m) n c = view (U p j) n d := by
  induction m, hm using Nat.le_induction generalizing c with
  | base => exact Or.inl ⟨c, rfl⟩
  | succ m hm ih =>
    have hq : q K ≤ q m := Nat.pow_le_pow_right (by norm_num) (by omega)
    rcases view_succ (p := p) (hn.trans hq) c with ⟨d, hd⟩ | ⟨d, hd⟩
    · rw [hd]; exact ih d
    · exact Or.inr ⟨m + 1, d, by omega, hd⟩

/-! ## Main words and exceptional words -/

/-- The main word `0^a u_j 0^b`. -/
noncomputable def mw (p : ℝ) (n : ℕ) (t : ℕ × ℕ) : Fin n → Bool := view (U p t.1) n (-t.2)

/-- Parameters `(j, a)` of the main words of length `n`. -/
def par (n K : ℕ) : Finset (ℕ × ℕ) :=
  (range n ×ˢ range n).filter fun t => K < t.1 ∧ t.2 + t.1 + 3 ≤ n

/-- All words that show a set `A ⊆ [0, N)`. -/
noncomputable def views (A : Set ℤ) (n N : ℕ) : Finset (Fin n → Bool) :=
  open Classical in (range (n + N + 1)).image fun c : ℕ => view A n ((c : ℤ) - n)

lemma mem_views {A : Set ℤ} {n N : ℕ} (hA : ∀ t ∈ A, 0 ≤ t ∧ t < N) (c : ℤ) :
    view A n c ∈ views A n N := by
  classical
  rw [views, mem_image]
  by_cases h : -(n : ℤ) ≤ c ∧ c ≤ N
  · refine ⟨(c + n).toNat, by rw [mem_range]; omega, ?_⟩
    congr 1; omega
  · refine ⟨0, by simp, view_congr fun j hj => iff_of_false ?_ ?_⟩
    · intro hh; have := hA _ hh; push_cast at this; omega
    · intro hh; have := hA _ hh; omega

lemma card_views (A : Set ℤ) (n N : ℕ) : (views A n N).card ≤ n + N + 1 := by
  classical
  exact card_image_le.trans (by rw [card_range])

/-- The exceptional words. -/
noncomputable def exc (p : ℝ) (n K : ℕ) : Finset (Fin n → Bool) :=
  open Classical in views (X p K) n (q K) ∪ (views {0} n 1 ∪ (views {0, 1} n 2 ∪
    (range n).image fun j : ℕ => view {(0 : ℤ), (j : ℤ) + 1} n (-((n : ℤ) - j - 2))))

lemma card_exc (p : ℝ) (n K : ℕ) : (exc p n K).card ≤ 4 * n + q K + 6 := by
  classical
  have h1 := card_views (X p K) n (q K)
  have h2 := card_views {0} n 1
  have h3 := card_views {0, 1} n 2
  have h4 : ((range n).image fun j : ℕ => view {(0 : ℤ), (j : ℤ) + 1} n (-((n : ℤ) - j - 2))).card ≤ n :=
    card_image_le.trans (by rw [card_range])
  unfold exc
  refine (card_union_le _ _).trans ?_
  refine (Nat.add_le_add_left (card_union_le _ _) _).trans ?_
  have := card_union_le (views {0, 1} n 2)
    ((range n).image fun j : ℕ => view {(0 : ℤ), (j : ℤ) + 1} n (-((n : ℤ) - j - 2)))
  omega

lemma view_U {p : ℝ} {n K j : ℕ} (hj : K < j) (d : ℤ) :
    view (U p j) n d ∈ exc p n K ∨ ∃ t ∈ par n K, view (U p j) n d = mw p n t := by
  classical
  have s1 : ∀ t ∈ ({0} : Set ℤ), 0 ≤ t ∧ t < ((1 : ℕ) : ℤ) := by rintro _ rfl; norm_num
  have s2 : ∀ t ∈ ({0, 1} : Set ℤ), 0 ≤ t ∧ t < ((2 : ℕ) : ℤ) := by rintro _ (rfl | rfl) <;> norm_num
  have m1 : ∀ c, view ({0} : Set ℤ) n c ∈ exc p n K := fun c => by
    unfold exc; exact mem_union_right _ (mem_union_left _ (mem_views s1 c))
  have m2 : ∀ c, view ({0, 1} : Set ℤ) n c ∈ exc p n K := fun c => by
    unfold exc; exact mem_union_right _ (mem_union_right _ (mem_union_left _ (mem_views s2 c)))
  by_cases h0 : 0 < d
  · -- the first 1 is not in the window
    left
    by_cases hf : flag p j = 0
    · rw [show view (U p j) n d = view {0, 1} n (d - (j + 1)) from view_congr fun i hi => by
        simp only [U, Set.mem_ofPred_eq, Set.mem_insert_iff, Set.mem_singleton_iff, hf, and_true]; omega]
      exact m2 _
    · rw [show view (U p j) n d = view {0} n (d - (j + 1)) from view_congr fun i hi => by
        simp only [U, Set.mem_ofPred_eq, Set.mem_singleton_iff, hf, and_false, or_false]; omega]
      exact m1 _
  by_cases h1 : d + n ≤ j + 1
  · -- only the first 1 can be in the window
    left
    rw [show view (U p j) n d = view {0} n d from view_congr fun i hi => by
      simp only [U, Set.mem_ofPred_eq, Set.mem_singleton_iff]; omega]
    exact m1 _
  by_cases h2 : d + n = j + 2
  · left
    rw [show view (U p j) n d = view {(0 : ℤ), (j : ℤ) + 1} n (-((n : ℤ) - j - 2)) from
      view_congr fun i hi => by
        simp only [U, Set.mem_ofPred_eq, Set.mem_insert_iff, Set.mem_singleton_iff]; omega]
    unfold exc
    refine mem_union_right _ (mem_union_right _ (mem_union_right _ (mem_image.2 ⟨j, ?_, rfl⟩)))
    rw [mem_range]; omega
  · right
    refine ⟨(j, (-d).toNat), ?_, ?_⟩
    · simp only [par, mem_filter, mem_product, mem_range]; omega
    · unfold mw; congr 1; simp only; omega

lemma factors_subset {p : ℝ} {n K : ℕ} (hn : n ≤ q K) {w : Fin n → Bool}
    (hw : w ∈ factors (seq p) n) : w ∈ exc p n K ∨ ∃ t ∈ par n K, w = mw p n t := by
  classical
  obtain ⟨i, rfl⟩ := hw
  have hq : i + n ≤ q (K + i + n) := by have := lt_q (K + i + n); omega
  rw [factorAt_eq_view hq]
  rcases view_X (p := p) hn (show K ≤ K + i + n by omega) i with ⟨d, hd⟩ | ⟨j, d, hj, hd⟩
  · left
    rw [hd]; unfold exc
    exact mem_union_left _ (mem_views (fun t ht => X_range ht) d)
  · rw [hd]; exact view_U hj d

lemma mw_mem {p : ℝ} {n K : ℕ} (hn : n ≤ q K) {t : ℕ × ℕ} (ht : t ∈ par n K) :
    mw p n t ∈ factors (seq p) n := by
  obtain ⟨j, a⟩ := t
  simp only [par, mem_filter, mem_product, mem_range] at ht
  obtain ⟨m, rfl⟩ : ∃ m, j = m + 1 := ⟨j - 1, by omega⟩
  have hq : q K ≤ q m := Nat.pow_le_pow_right (by norm_num) (by omega)
  have h5 := q_succ m
  have hl := lt_q m
  refine ⟨2 * q m - a, ?_⟩
  rw [factorAt_eq_view (m := m + 1) (by omega)]
  refine view_congr fun i hi => ⟨?_, fun h => Or.inr (Or.inl ?_)⟩
  · rintro (h | h | h)
    · have := X_range h; omega
    · change _ - 2 * (q m : ℤ) ∈ U p (m + 1) at h
      convert h using 1; simp only; omega
    · have := X_range (show _ - 4 * (q m : ℤ) ∈ X p m from h); omega
  · change _ - 2 * (q m : ℤ) ∈ U p (m + 1)
    convert h using 1; simp only; omega

/-- Position of the 1s of a main word. -/
lemma mw_apply {p : ℝ} {n j a i : ℕ} (hi : i < n) :
    mw p n (j, a) ⟨i, hi⟩ = true ↔ i = a ∨ i = a + j + 1 ∨ (i = a + j + 2 ∧ flag p j = 0) := by
  rw [mw, view_apply]; simp only [U, Set.mem_ofPred_eq]; omega

lemma mw_eq {p : ℝ} {n j a j' a' : ℕ} (h : mw p n (j, a) = mw p n (j', a')) (i : ℕ) (hi : i < n) :
    (i = a ∨ i = a + j + 1 ∨ (i = a + j + 2 ∧ flag p j = 0)) ↔
      (i = a' ∨ i = a' + j' + 1 ∨ (i = a' + j' + 2 ∧ flag p j' = 0)) := by
  rw [← mw_apply hi, ← mw_apply hi, h]

lemma mw_eq_rev_iff {p : ℝ} {n j a j' a' : ℕ} :
    mw p n (j, a) = reversal (mw p n (j', a')) ↔ ∀ i, i < n →
    ((i = a ∨ i = a + j + 1 ∨ (i = a + j + 2 ∧ flag p j = 0)) ↔
      (n - 1 - i = a' ∨ n - 1 - i = a' + j' + 1 ∨ (n - 1 - i = a' + j' + 2 ∧ flag p j' = 0))) := by
  have e : ∀ (i : ℕ) (hi : i < n), reversal (mw p n (j', a')) ⟨i, hi⟩ =
      mw p n (j', a') ⟨n - 1 - i, by omega⟩ := fun i hi => by
    unfold reversal; congr 1; ext; rw [Fin.val_rev]; simp only; omega
  constructor
  · intro h i hi
    rw [← mw_apply hi, ← mw_apply (show n - 1 - i < n by omega), h, e]
  · intro h
    funext ⟨i, hi⟩
    rw [Bool.eq_iff_iff, e, mw_apply, mw_apply]; exact h i hi

lemma mw_injOn (p : ℝ) (n K : ℕ) : Set.InjOn (mw p n) (par n K : Set (ℕ × ℕ)) := by
  rintro ⟨j, a⟩ h1 ⟨j', a'⟩ h2 h
  simp only [par, coe_filter, mem_product, mem_range, Set.mem_ofPred_eq] at h1 h2
  have k1 := mw_eq h a (by omega)
  have k2 := mw_eq h a' (by omega)
  have k3 := mw_eq h (a + j + 1) (by omega)
  have k4 := mw_eq h (a' + j' + 1) (by omega)
  rw [Prod.mk.injEq]
  omega

/-- One parameter for each class of main words. -/
noncomputable def rep (p : ℝ) (n K : ℕ) : Finset (ℕ × ℕ) :=
  (par n K).filter fun t => flag p t.1 = 0 ∨ 2 * t.2 + t.1 + 2 ≤ n

lemma mk_mw_injOn (p : ℝ) (n K : ℕ) :
    Set.InjOn (fun t => Quotient.mk (reflSetoid Bool n) (mw p n t)) (rep p n K : Set (ℕ × ℕ)) := by
  rintro ⟨j, a⟩ h1 ⟨j', a'⟩ h2 h
  simp only at h
  rw [mk_eq_iff] at h
  rcases h with h | h
  · exact mw_injOn p n K (mem_filter.1 h1).1 (mem_filter.1 h2).1 h
  · rw [mw_eq_rev_iff] at h
    simp only [rep, par, coe_filter, mem_filter, mem_product, mem_range, Set.mem_ofPred_eq] at h1 h2
    have k1 := h a (by omega)
    have k2 := h (a + j + 1) (by omega)
    have k3 := h (a + j + 2) (by omega)
    have k4 := h (n - 1 - a') (by omega)
    have k5 := h (n - 1 - (a' + j' + 1)) (by omega)
    have k6 := h (n - 1 - (a' + j' + 2)) (by omega)
    rw [Prod.mk.injEq]
    by_cases f1 : flag p j = 0 <;> by_cases f2 : flag p j' = 0 <;>
      simp only [f1, f2, and_true, and_false, or_false, true_or, false_or, or_true, true_iff] at h1 h2 k1 k2 k3 k4 k5 k6 <;>
      omega

lemma mk_mw_image (p : ℝ) (n K : ℕ) {t : ℕ × ℕ} (ht : t ∈ par n K) :
    ∃ s ∈ rep p n K, Quotient.mk (reflSetoid Bool n) (mw p n t) =
      Quotient.mk (reflSetoid Bool n) (mw p n s) := by
  by_cases h : t ∈ rep p n K
  · exact ⟨t, h, rfl⟩
  obtain ⟨j, a⟩ := t
  have hf : flag p j ≠ 0 ∧ n < 2 * a + j + 2 := by
    simp only [rep, mem_filter, ht, true_and, not_or, not_le] at h; exact h
  simp only [par, mem_filter, mem_product, mem_range] at ht
  refine ⟨(j, n - 2 - j - a), ?_, ?_⟩
  · simp only [rep, par, mem_filter, mem_product, mem_range]; omega
  · rw [mk_eq_iff, mw_eq_rev_iff]
    right
    intro i hi
    simp only [hf.1, and_false, or_false]; omega

/-! ## Bounds for the two complexities -/

lemma complexity_bounds {p : ℝ} {n K : ℕ} (hn : n ≤ q K) :
    (par n K).card ≤ complexity (seq p) n ∧
      complexity (seq p) n ≤ (par n K).card + (exc p n K).card := by
  classical
  have hfin : (factors (seq p) n).Finite := Set.toFinite _
  have hc : ((par n K).image (mw p n)).card = (par n K).card :=
    card_image_of_injOn (mw_injOn p n K)
  constructor
  · rw [← hc, complexity, ← Set.ncard_coe_finset]
    refine Set.ncard_le_ncard ?_ hfin
    intro w hw
    obtain ⟨t, ht, rfl⟩ := mem_image.1 (mem_coe.1 hw)
    exact mw_mem hn ht
  · have : factors (seq p) n ⊆ ((par n K).image (mw p n) ∪ exc p n K : Finset _) := by
      intro w hw
      rw [mem_coe, mem_union, mem_image]
      rcases factors_subset hn hw with h | ⟨t, ht, rfl⟩
      · exact Or.inr h
      · exact Or.inl ⟨t, ht, rfl⟩
    have h2 := Set.ncard_le_ncard this (Finset.finite_toSet _)
    rw [Set.ncard_coe_finset] at h2
    have h3 := card_union_le ((par n K).image (mw p n)) (exc p n K)
    rw [hc] at h3
    exact h2.trans h3

lemma reflComplexity_bounds {p : ℝ} {n K : ℕ} (hn : n ≤ q K) :
    (rep p n K).card ≤ reflComplexity (seq p) n ∧
      reflComplexity (seq p) n ≤ (rep p n K).card + (exc p n K).card := by
  classical
  have hc : ((rep p n K).image fun t => Quotient.mk (reflSetoid Bool n) (mw p n t)).card =
      (rep p n K).card := card_image_of_injOn (mk_mw_injOn p n K)
  constructor
  · rw [← hc, reflComplexity, ← Set.ncard_coe_finset]
    refine Set.ncard_le_ncard ?_ (Set.toFinite _)
    intro w hw
    obtain ⟨t, ht, rfl⟩ := mem_image.1 (mem_coe.1 hw)
    exact ⟨_, mw_mem hn (mem_filter.1 ht).1, rfl⟩
  · have : Quotient.mk (reflSetoid Bool n) '' factors (seq p) n ⊆
        (((rep p n K).image fun t => Quotient.mk (reflSetoid Bool n) (mw p n t)) ∪
          (exc p n K).image (Quotient.mk (reflSetoid Bool n)) : Finset _) := by
      rintro _ ⟨w, hw, rfl⟩
      rw [mem_coe, mem_union, mem_image, mem_image]
      rcases factors_subset hn hw with h | ⟨t, ht, rfl⟩
      · exact Or.inr ⟨w, h, rfl⟩
      · obtain ⟨s, hs, e⟩ := mk_mw_image p n K ht
        exact Or.inl ⟨s, hs, e.symm⟩
    have h2 := Set.ncard_le_ncard this (Finset.finite_toSet _)
    rw [Set.ncard_coe_finset] at h2
    have h3 := card_union_le ((rep p n K).image fun t => Quotient.mk (reflSetoid Bool n) (mw p n t))
      ((exc p n K).image (Quotient.mk (reflSetoid Bool n)))
    rw [hc] at h3
    have h4 : ((exc p n K).image (Quotient.mk (reflSetoid Bool n))).card ≤ _ := card_image_le
    exact h2.trans (h3.trans (Nat.add_le_add_left h4 _))

/-! ## Recurrence and aperiodicity -/

lemma seq_recurrent (p : ℝ) : Recurrent (seq p) := by
  intro n i N
  set m := i + n + N
  have hl := lt_q m
  have h5 := q_succ m
  refine ⟨4 * q m + i, by omega, ?_⟩
  rw [factorAt_eq_view (m := m + 1) (by omega), factorAt_eq_view (m := m) (by omega)]
  refine view_congr fun j hj => ⟨?_, fun h => Or.inr (Or.inr ?_)⟩
  · rintro (h | h | h)
    · have := X_range h; push_cast at this; omega
    · have := U_range (show _ - 2 * (q m : ℤ) ∈ U p (m + 1) from h); push_cast at this; omega
    · change _ - 4 * (q m : ℤ) ∈ X p m at h
      convert h using 1; push_cast; ring
  · change _ - 4 * (q m : ℤ) ∈ X p m
    convert h using 1; push_cast; ring

lemma seq_not_eventuallyPeriodic (p : ℝ) : ¬ EventuallyPeriodic (seq p) := by
  rintro ⟨N, d, hd, h⟩
  set m := N + d
  have hl := lt_q m
  have h5 := q_succ m
  have h1 := h (2 * q m - d) (by omega)
  rw [show 2 * q m - d + d = 2 * q m by omega] at h1
  have h2 : seq p (2 * q m) = true := by
    rw [seq_iff (m := m + 1) (by omega)]
    refine Or.inr (Or.inl ?_)
    change ((2 * q m : ℕ) : ℤ) - 2 * (q m : ℤ) ∈ U p (m + 1)
    left; push_cast; ring
  rw [h1, seq_iff (m := m + 1) (by omega)] at h2
  rcases h2 with h | h | h
  · have := X_range h; omega
  · have := U_range (show _ - 2 * (q m : ℤ) ∈ U p (m + 1) from h); omega
  · have := X_range (show _ - 4 * (q m : ℤ) ∈ X p m from h); omega

/-! ## Cardinalities -/

lemma card_par (n K : ℕ) : (par n K).card = ∑ j ∈ range n, if K < j then n - 2 - j else 0 := by
  unfold par
  rw [card_filter, sum_product]
  refine sum_congr rfl fun j _ => ?_
  rw [← card_filter]
  split_ifs with h
  · rw [show (range n).filter (fun a => K < j ∧ a + j + 3 ≤ n) = range (n - 2 - j) by
      ext a; simp only [mem_filter, mem_range]; omega, card_range]
  · rw [card_eq_zero, filter_eq_empty_iff]; intro a _; simp [h]

lemma card_rep (p : ℝ) (n K : ℕ) : (rep p n K).card = ∑ j ∈ range n, if K < j then
    (if flag p j = 0 then n - 2 - j else min (n - 2 - j) ((n - j) / 2)) else 0 := by
  unfold rep par
  rw [filter_filter, card_filter, sum_product]
  refine sum_congr rfl fun j _ => ?_
  rw [← card_filter]
  split_ifs with h hf
  · rw [show (range n).filter (fun a => (K < j ∧ a + j + 3 ≤ n) ∧ (flag p j = 0 ∨ 2 * a + j + 2 ≤ n)) =
      range (n - 2 - j) by ext a; simp only [mem_filter, mem_range]; omega, card_range]
  · rw [show (range n).filter (fun a => (K < j ∧ a + j + 3 ≤ n) ∧ (flag p j = 0 ∨ 2 * a + j + 2 ≤ n)) =
      range (min (n - 2 - j) ((n - j) / 2)) by ext a; simp only [mem_filter, mem_range]; omega, card_range]
  · rw [card_eq_zero, filter_eq_empty_iff]; intro a _; simp [h]

lemma sum_if_lt (n K : ℕ) : ∑ j ∈ range n, (if K < j then (0 : ℝ) else 1) ≤ K + 1 := by
  rw [← sum_filter_add_sum_filter_not (range n) (fun j => K < j)]
  rw [sum_congr rfl (g := fun _ => (0 : ℝ)) (fun j hj => by simp [(mem_filter.1 hj).2]),
    sum_congr rfl (s₁ := (range n).filter fun j => ¬ K < j) (g := fun _ => (1 : ℝ))
      (fun j hj => by simp [(mem_filter.1 hj).2])]
  simp only [sum_const_zero, zero_add, sum_const, nsmul_eq_mul, mul_one]
  have : ((range n).filter fun j => ¬ K < j) ⊆ range (K + 1) := by
    intro j hj; simp only [mem_filter, mem_range] at hj ⊢; omega
  have := card_le_card this
  rw [card_range] at this
  exact_mod_cast this

/-- If each term is `g j` up to 3, and the terms with `j ≤ K` are missing, then the sum
changes by at most `3 n + (K + 1) n`. -/
lemma sum_error {n K : ℕ} {f : ℕ → ℕ} {g : ℕ → ℝ}
    (hf : ∀ j < n, |(f j : ℝ) - g j| ≤ 3) (hg : ∀ j < n, 0 ≤ g j ∧ g j ≤ n) :
    |((∑ j ∈ range n, if K < j then f j else 0 : ℕ) : ℝ) - ∑ j ∈ range n, g j| ≤
      3 * n + (K + 1) * n := by
  rw [Nat.cast_sum, ← sum_sub_distrib]
  refine (abs_sum_le_sum_abs _ _).trans ?_
  have : ∀ j ∈ range n, |((if K < j then f j else 0 : ℕ) : ℝ) - g j| ≤
      3 + n * (if K < j then (0 : ℝ) else 1) := by
    intro j hj
    rw [mem_range] at hj
    split_ifs with h
    · simpa using hf j hj
    · have := hg j hj
      rw [Nat.cast_zero, zero_sub, abs_neg, abs_of_nonneg this.1]; linarith
  refine (sum_le_sum this).trans ?_
  rw [sum_add_distrib, ← mul_sum, sum_const, card_range, nsmul_eq_mul]
  have := mul_le_mul_of_nonneg_left (sum_if_lt n K) (Nat.cast_nonneg (α := ℝ) n)
  nlinarith

lemma fl_mono {p : ℝ} (hp : 0 ≤ p) (j : ℕ) : fl p j ≤ fl p (j + 1) := by
  refine Nat.floor_le_floor ?_
  push_cast; nlinarith

lemma flag_le {p : ℝ} (hp : 0 ≤ p) (hp1 : p ≤ 1) (j : ℕ) : flag p j ≤ 1 := by
  have : fl p (j + 1) ≤ fl p j + 1 := by
    unfold fl
    rw [← Nat.floor_add_one (by positivity)]
    refine Nat.floor_le_floor ?_
    push_cast; nlinarith
  unfold flag; omega

lemma sum_flag {p : ℝ} (hp : 0 ≤ p) (n : ℕ) : ∑ j ∈ range n, flag p j = fl p n := by
  induction n with
  | zero => simp [fl]
  | succ n ih => rw [sum_range_succ, ih, flag]; have := fl_mono hp n; omega

/-- The sum `∑_{j<n} c_j (n - j)` grows by the partial sum of `c`. -/
lemma weighted_succ (c : ℕ → ℝ) (n : ℕ) : ∑ j ∈ range (n + 1), c j * ((n + 1 : ℕ) - j : ℝ) =
    ∑ j ∈ range n, c j * ((n : ℝ) - j) + ∑ j ∈ range (n + 1), c j := by
  rw [sum_range_succ, sum_range_succ (fun j => c j), ← add_assoc, ← sum_add_distrib]
  congr 1
  · exact sum_congr rfl fun j _ => by push_cast; ring
  · push_cast; ring

lemma weighted_flag {p : ℝ} (hp : 0 ≤ p) (hp1 : p ≤ 1) (n : ℕ) :
    |∑ j ∈ range n, (flag p j : ℝ) * ((n : ℝ) - j) - p * (n : ℝ) ^ 2 / 2| ≤ (n : ℝ) := by
  induction n with
  | zero => simp
  | succ n ih =>
    rw [weighted_succ]
    have h1 : ∑ j ∈ range (n + 1), (flag p j : ℝ) = fl p (n + 1) := by
      rw [← sum_flag hp (n + 1)]; push_cast; rfl
    rw [h1]
    have h2 : (fl p (n + 1) : ℝ) ≤ ((n + 1 : ℕ) : ℝ) * p := Nat.floor_le (by positivity)
    have h3 : ((n + 1 : ℕ) : ℝ) * p < fl p (n + 1) + 1 := Nat.lt_floor_add_one _
    push_cast at h2 h3 ⊢
    rw [abs_le] at ih ⊢
    constructor <;> nlinarith

lemma weighted_one (n : ℕ) : ∑ j ∈ range n, ((n : ℝ) - j) = (n : ℝ) ^ 2 / 2 + n / 2 := by
  induction n with
  | zero => simp
  | succ n ih =>
    have := weighted_succ (fun _ => 1) n
    simp only [one_mul] at this
    rw [this, ih]; simp; ring

lemma card_par_bound (n K : ℕ) :
    |((par n K).card : ℝ) - (n : ℝ) ^ 2 / 2| ≤ ((K : ℝ) + 5) * (n : ℝ) := by
  have h := sum_error (n := n) (K := K) (f := fun j => n - 2 - j) (g := fun j => (n : ℝ) - j)
    (fun j hj => by
      rcases Nat.lt_or_ge (j + 1) n with h | h
      · rw [Nat.sub_sub, Nat.cast_sub (by omega)]; push_cast; rw [abs_le]; constructor <;> linarith
      · have : n = j + 1 := by omega
        subst this; rw [show j + 1 - 2 - j = 0 by omega]; push_cast; rw [abs_le]; constructor <;> linarith)
    (fun j hj => by
      have : (j : ℝ) < n := by exact_mod_cast hj
      have : (0 : ℝ) ≤ j := by positivity
      constructor <;> linarith)
  rw [← card_par, weighted_one] at h
  have hn : (0 : ℝ) ≤ n := by positivity
  rw [abs_le] at h ⊢
  constructor <;> nlinarith [h.1, h.2]

lemma card_rep_bound {p : ℝ} (hp : 0 ≤ p) (hp1 : p ≤ 1) (n K : ℕ) :
    |((rep p n K).card : ℝ) - (1 - p / 2) * (n : ℝ) ^ 2 / 2| ≤ ((K : ℝ) + 6) * (n : ℝ) := by
  have hfl : ∀ j, flag p j = 0 ∨ flag p j = 1 := fun j => by have := flag_le hp hp1 j; omega
  have h := sum_error (n := n) (K := K)
    (f := fun j => if flag p j = 0 then n - 2 - j else min (n - 2 - j) ((n - j) / 2))
    (g := fun j => ((n : ℝ) - j) - (flag p j : ℝ) * ((n : ℝ) - j) / 2)
    (fun j hj => by
      obtain ⟨d, rfl⟩ : ∃ d, n = j + d := ⟨n - j, by omega⟩
      rw [show ((j + d : ℕ) : ℝ) - j = d by push_cast; ring]
      rcases hfl j with h | h
      · have e1 : d ≤ (j + d - 2 - j) + 2 := by omega
        have e2 : (j + d - 2 - j) ≤ d := by omega
        have e1' : (d : ℝ) ≤ (j + d - 2 - j : ℕ) + 2 := by exact_mod_cast e1
        have e2' : ((j + d - 2 - j : ℕ) : ℝ) ≤ d := by exact_mod_cast e2
        simp only [h, ite_true, Nat.cast_zero, zero_mul, zero_div, sub_zero]
        rw [abs_le]; constructor <;> linarith
      · set f := min (j + d - 2 - j) ((j + d - j) / 2) with hf
        have e1 : d ≤ 2 * f + 4 := by omega
        have e2 : 2 * f ≤ d := by omega
        have e1' : (d : ℝ) ≤ 2 * f + 4 := by exact_mod_cast e1
        have e2' : (2 * f : ℝ) ≤ d := by exact_mod_cast e2
        simp only [h, one_ne_zero, ite_false, Nat.cast_one, one_mul]
        rw [abs_le]; constructor <;> linarith)
    (fun j hj => by
      have h1 : (j : ℝ) < n := by exact_mod_cast hj
      have h2 : (0 : ℝ) ≤ j := by positivity
      rcases hfl j with h | h <;> rw [h] <;> push_cast <;> constructor <;> linarith)
  rw [← card_rep, sum_sub_distrib, weighted_one, ← sum_div] at h
  have h2 := weighted_flag hp hp1 n
  have hn : (0 : ℝ) ≤ n := by positivity
  rw [abs_le] at h h2 ⊢
  constructor <;> nlinarith [h.1, h.2, h2.1, h2.2]

/-! ## The limit -/

/-- For each `n ≥ 6` there is a level `K` with `n ≤ q K ≤ 5 n` and `K² ≤ n`. -/
lemma exists_level {n : ℕ} (hn : 6 ≤ n) : ∃ K, n ≤ q K ∧ q K ≤ 5 * n ∧ K ^ 2 ≤ n := by
  classical
  have hex : ∃ K, n ≤ q K := ⟨n, by have := lt_q n; omega⟩
  set K := Nat.find hex with hK
  have h1 : n ≤ q K := Nat.find_spec hex
  have h0 : K ≠ 0 := by
    intro h; rw [h] at h1; norm_num [q] at h1; omega
  obtain ⟨m, hm⟩ : ∃ m, K = m + 1 := ⟨K - 1, by omega⟩
  have h2 : ¬ n ≤ q m := Nat.find_min hex (by omega)
  have h3 : ∀ m : ℕ, (m + 1) ^ 2 ≤ q m := by
    intro m
    induction m with
    | zero => norm_num [q]
    | succ m ih =>
      rw [q_succ]
      have : (m + 1 + 1) ^ 2 ≤ 5 * (m + 1) ^ 2 := by nlinarith [Nat.zero_le (m * m)]
      exact this.trans (Nat.mul_le_mul_left 5 ih)
  refine ⟨K, h1, ?_, ?_⟩
  · rw [hm, q_succ]; omega
  · rw [hm]; have := h3 m; omega

lemma tendsto_sq {f : ℕ → ℕ} {c : ℝ}
    (h : ∀ n : ℕ, 6 ≤ n → |(f n : ℝ) - c * n ^ 2| ≤ 30 * (√n * n)) :
    Tendsto (fun n => (f n : ℝ) / n ^ 2) atTop (𝓝 c) := by
  have h0 : Tendsto (fun n : ℕ => 30 * (√(n : ℝ))⁻¹) atTop (𝓝 0) := by
    have : Tendsto (fun n : ℕ => (√(n : ℝ))⁻¹) atTop (𝓝 0) :=
      tendsto_inv_atTop_zero.comp (Real.tendsto_sqrt_atTop.comp tendsto_natCast_atTop_atTop)
    simpa using this.const_mul 30
  rw [tendsto_iff_dist_tendsto_zero]
  refine squeeze_zero' (Eventually.of_forall fun n => dist_nonneg) ?_ h0
  filter_upwards [eventually_ge_atTop 6] with n hn
  have hn' : (0 : ℝ) < n := by exact_mod_cast (show 0 < n by omega)
  have hs : 0 < √(n : ℝ) := Real.sqrt_pos.2 hn'
  have hss : √(n : ℝ) * √n = n := Real.mul_self_sqrt hn'.le
  rw [Real.dist_eq, show (f n : ℝ) / n ^ 2 - c = (f n - c * n ^ 2) / n ^ 2 by field_simp, abs_div,
    abs_of_pos (show (0 : ℝ) < (n : ℝ) ^ 2 by positivity), div_le_iff₀ (by positivity)]
  refine (h n hn).trans (le_of_eq ?_)
  have : (n : ℝ) ^ 2 = √n * (√n * n) := by rw [← mul_assoc, hss]; ring
  rw [this]; field_simp

lemma bound_aux {n K e : ℕ} {a c : ℝ} {f : ℕ} (hn : 6 ≤ n) (hK : K ^ 2 ≤ n) (hq : q K ≤ 5 * n)
    (he : e ≤ 4 * n + q K + 6) {g : ℕ} (hg : |(g : ℝ) - a| ≤ ((K : ℝ) + 6) * (n : ℝ))
    (h1 : g ≤ f) (h2 : f ≤ g + e) (hc : c = a) : |(f : ℝ) - c| ≤ 30 * (√n * n) := by
  subst hc
  have hn' : (6 : ℝ) ≤ n := by exact_mod_cast hn
  have hk : (K : ℝ) ≤ √n := Real.le_sqrt_of_sq_le (by exact_mod_cast hK)
  have hs : (2 : ℝ) ≤ √n := Real.le_sqrt_of_sq_le (by linarith)
  have he' : (e : ℝ) ≤ 10 * n := by
    have : e ≤ 10 * n := by omega
    exact_mod_cast this
  have h1' : (g : ℝ) ≤ f := by exact_mod_cast h1
  have h2' : (f : ℝ) ≤ g + e := by exact_mod_cast h2
  have hkn : (K : ℝ) * n ≤ √n * n := by nlinarith
  have hsn : 2 * (n : ℝ) ≤ √n * n := by nlinarith
  rw [abs_le] at hg ⊢
  constructor <;> nlinarith [hg.1, hg.2]

lemma tendsto_ratio {p : ℝ} (hp : 0 ≤ p) (hp1 : p ≤ 1) :
    Tendsto (fun n => (reflComplexity (seq p) n : ℝ) / complexity (seq p) n) atTop
      (𝓝 (1 - p / 2)) := by
  have hC : Tendsto (fun n => (complexity (seq p) n : ℝ) / n ^ 2) atTop (𝓝 (1 / 2)) := by
    refine tendsto_sq fun n hn => ?_
    obtain ⟨K, h1, h2, h3⟩ := exists_level hn
    obtain ⟨b1, b2⟩ := complexity_bounds (p := p) h1
    have hb := card_par_bound n K
    refine bound_aux hn h3 h2 (card_exc p n K) (a := (n : ℝ) ^ 2 / 2)
      (c := 1 / 2 * (n : ℝ) ^ 2) (hb.trans ?_) b1 b2 (by ring)
    have : (0 : ℝ) ≤ n := by positivity
    nlinarith
  have hR : Tendsto (fun n => (reflComplexity (seq p) n : ℝ) / n ^ 2) atTop
      (𝓝 ((1 - p / 2) / 2)) := by
    refine tendsto_sq fun n hn => ?_
    obtain ⟨K, h1, h2, h3⟩ := exists_level hn
    obtain ⟨b1, b2⟩ := reflComplexity_bounds (p := p) h1
    exact bound_aux hn h3 h2 (card_exc p n K) (c := (1 - p / 2) / 2 * (n : ℝ) ^ 2)
      (card_rep_bound hp hp1 n K) b1 b2 (by ring)
  have := hR.div hC (by norm_num)
  rw [show (1 - p / 2) / 2 / (1 / 2) = 1 - p / 2 by ring] at this
  refine this.congr' ?_
  filter_upwards [eventually_ge_atTop 1] with n hn
  have : (n : ℝ) ≠ 0 := by positivity
  simp only [Pi.div_apply]
  rw [div_div_div_cancel_right₀ (by positivity)]

end Family

/-- Every `L ∈ [1/2, 1]` is the limit of `r(n)/C(n)` for a recurrent binary sequence that is not
eventually periodic. -/
theorem every_limit (L : ℝ) (h1 : 1 / 2 ≤ L) (h2 : L ≤ 1) : ∃ x : ℕ → Bool,
    Recurrent x ∧ ¬ EventuallyPeriodic x ∧
      Tendsto (fun n => (reflComplexity x n : ℝ) / complexity x n) atTop (𝓝 L) := by
  refine ⟨Family.seq (2 - 2 * L), Family.seq_recurrent _, Family.seq_not_eventuallyPeriodic _, ?_⟩
  have := Family.tendsto_ratio (p := 2 - 2 * L) (by linarith) (by linarith)
  rwa [show 1 - (2 - 2 * L) / 2 = L by ring] at this

lemma tendsto_quad {f : ℕ → ℕ} {c : ℝ}
    (h : ∀ n : ℕ, 2 ≤ n → |(f n : ℝ) - c * n ^ 2| ≤ 4 * n) :
    Tendsto (fun n => (f n : ℝ) / n ^ 2) atTop (𝓝 c) := by
  refine Family.tendsto_sq fun n hn => (h n (by omega)).trans ?_
  have hn' : (6 : ℝ) ≤ n := by exact_mod_cast hn
  have hs : (2 : ℝ) ≤ √n := Real.le_sqrt_of_sq_le (by linarith)
  nlinarith

/-- For the characteristic sequence of the triangular numbers, `r(n)/C(n) → 2/3`. -/
theorem tri_ratio_tendsto :
    Tendsto (fun n => (reflComplexity tri n : ℝ) / complexity tri n) atTop (𝓝 (2 / 3)) := by
  have hC : Tendsto (fun n => (complexity tri n : ℝ) / n ^ 2) atTop (𝓝 (1 / 4)) := by
    refine tendsto_quad fun n hn => ?_
    rw [complexity_tri hn]
    have h1 : ((n + 1) ^ 2 / 4) * 4 ≤ (n + 1) ^ 2 := Nat.div_mul_le_self _ _
    have h2 : (n + 1) ^ 2 < ((n + 1) ^ 2 / 4) * 4 + 4 := by omega
    set v := (n + 1) ^ 2 / 4
    have h1' : (v : ℝ) * 4 ≤ ((n : ℝ) + 1) ^ 2 := by exact_mod_cast h1
    have h2' : ((n : ℝ) + 1) ^ 2 < v * 4 + 4 := by exact_mod_cast h2
    have hn' : (2 : ℝ) ≤ n := by exact_mod_cast hn
    push_cast
    rw [abs_le]; constructor <;> nlinarith
  have hR : Tendsto (fun n => (reflComplexity tri n : ℝ) / n ^ 2) atTop (𝓝 (1 / 6)) := by
    refine tendsto_quad fun n hn => ?_
    rw [reflComplexity_tri hn]
    have h1 : ((n ^ 2 + 2 * n + 15) / 6) * 6 ≤ n ^ 2 + 2 * n + 15 := Nat.div_mul_le_self _ _
    have h2 : n ^ 2 + 2 * n + 15 < ((n ^ 2 + 2 * n + 15) / 6) * 6 + 6 := by omega
    set v := (n ^ 2 + 2 * n + 15) / 6
    have h1' : (v : ℝ) * 6 ≤ (n : ℝ) ^ 2 + 2 * n + 15 := by exact_mod_cast h1
    have h2' : (n : ℝ) ^ 2 + 2 * n + 15 < v * 6 + 6 := by exact_mod_cast h2
    have hn' : (2 : ℝ) ≤ n := by exact_mod_cast hn
    rw [abs_le]; constructor <;> nlinarith
  have := hR.div hC (by norm_num)
  rw [show (1 / 6 : ℝ) / (1 / 4) = 2 / 3 by norm_num] at this
  refine this.congr' ?_
  filter_upwards [eventually_ge_atTop 1] with n hn
  have : (n : ℝ) ≠ 0 := by positivity
  simp only [Pi.div_apply]
  rw [div_div_div_cancel_right₀ (by positivity)]

/-- Conjecture 35 is false. The sequence `tri` is a counterexample. -/
theorem not_conjecture35 : ¬ Conjecture35 := by
  intro h
  have := h Bool tri tri_not_eventuallyPeriodic (2 / 3) tri_ratio_tendsto
  norm_num at this

end ReflectionComplexity

#print axioms ReflectionComplexity.every_limit
#print axioms ReflectionComplexity.tri_not_eventuallyPeriodic
#print axioms ReflectionComplexity.complexity_tri
#print axioms ReflectionComplexity.reflComplexity_tri
#print axioms ReflectionComplexity.tri_ratio_tendsto
#print axioms ReflectionComplexity.not_conjecture35
