import Mathlib

/-!
# The Hadamard core of the 4x4 totally nonnegative matrices

Source: A. S. Crans, S. M. Fallat, C. R. Johnson, *The Hadamard core of the totally nonnegative
matrices*, Linear Algebra Appl. 328 (2001) 203-222. `cfj_conjecture_6_1` is Conjecture 6.1 of that paper.

`Matrix.IsTotallyNonneg` is the definition of Mathlib: for every `n` and all strictly increasing
`rows cols : Fin n → ι`, `0 ≤ (M.submatrix rows cols).det`. `A ⊙ B` is `Matrix.hadamard A B`.

Proof: `det (A ∘ B) = ∑_w Imm_w(B) G_w(A)` over the 24 permutations `w`, where `Imm_w` is the
Kazhdan-Lusztig immanant and `G_w(A) = ∑_{v ≤ w} sgn(v) P_{v,w}(1) a_v` (`HC.kl_identity`).
* `Imm_w(B) ≥ 0`: for totally positive `B` a positive minor times `Imm_w(B)` is a sum of nonnegative
  products (`HC.I1234_tp`, ..., `HC.I4321_tp`). Totally positive matrices are dense in the totally
  nonnegative ones (`HC.nonneg_of_tp`).
* `G_w(A) ≥ 0`: a sum of products of test minors and minors of `A` (`HC.G1234_nonneg`, ...).
-/

open Matrix

/-! ### Definitions of the statements -/

/-- `A` is in the Hadamard core of the totally nonnegative matrices: `A` is totally nonnegative and
`A ∘ B` is totally nonnegative for every totally nonnegative `B` of the same size. -/
def InHadamardCore {n : ℕ} (A : Matrix (Fin n) (Fin n) ℝ) : Prop :=
  A.IsTotallyNonneg ∧
    ∀ B : Matrix (Fin n) (Fin n) ℝ, B.IsTotallyNonneg → (A ⊙ B).IsTotallyNonneg

/-- The 3x3 test matrix of Crans-Fallat-Johnson, Theorem 3.4. -/
def W : Matrix (Fin 3) (Fin 3) ℝ := !![1, 1, 0; 1, 1, 1; 1, 1, 1]

/-- The six 4x4 test matrices `V₁, …, V₆` of Crans-Fallat-Johnson, Conjecture 6.1. -/
def V : Fin 6 → Matrix (Fin 4) (Fin 4) ℝ :=
  ![!![1, 1, 0, 0; 1, 1, 1, 1; 1, 1, 1, 1; 1, 1, 1, 1],
    !![1, 1, 1, 0; 1, 1, 1, 1; 1, 1, 1, 1; 1, 1, 1, 1],
    !![1, 1, 1, 0; 1, 1, 1, 0; 1, 1, 1, 1; 1, 1, 1, 1],
    !![1, 1, 0, 0; 1, 1, 1, 0; 1, 1, 1, 1; 1, 1, 1, 1],
    !![1, 1, 0, 0; 1, 1, 1, 1; 1, 1, 1, 1; 0, 0, 1, 1],
    !![1, 1, 0, 0; 1, 1, 0, 0; 1, 1, 1, 1; 1, 1, 1, 1]]

/-- The hull matrices of the permutations 2341, 4123, 2413, 3142. -/
def S2341 : Matrix (Fin 4) (Fin 4) ℝ := !![1, 1, 0, 0; 1, 1, 1, 0; 1, 1, 1, 1; 1, 1, 1, 1]
def S4123 : Matrix (Fin 4) (Fin 4) ℝ := !![1, 1, 1, 1; 1, 1, 1, 1; 0, 1, 1, 1; 0, 0, 1, 1]
def S2413 : Matrix (Fin 4) (Fin 4) ℝ := !![1, 1, 0, 0; 1, 1, 1, 1; 1, 1, 1, 1; 0, 0, 1, 1]
def S3142 : Matrix (Fin 4) (Fin 4) ℝ := !![1, 1, 1, 0; 1, 1, 1, 0; 0, 1, 1, 1; 0, 1, 1, 1]

namespace HC

/-- 2x2 minor. -/
def m2 {n : ℕ} (B : Matrix (Fin n) (Fin n) ℝ) (i i' j j' : Fin n) : ℝ :=
  B i j * B i' j' - B i j' * B i' j

/-- 3x3 minor. -/
def m3 {n : ℕ} (B : Matrix (Fin n) (Fin n) ℝ) (i i' i'' j j' j'' : Fin n) : ℝ :=
  B i j * B i' j' * B i'' j'' - B i j * B i' j'' * B i'' j' - B i j' * B i' j * B i'' j''
    + B i j' * B i' j'' * B i'' j + B i j'' * B i' j * B i'' j' - B i j'' * B i' j' * B i'' j

/-- 4x4 determinant, expanded along the first row. -/
def d4 (B : Matrix (Fin 4) (Fin 4) ℝ) : ℝ :=
  B 0 0 * m3 B 1 2 3 1 2 3 - B 0 1 * m3 B 1 2 3 0 2 3 + B 0 2 * m3 B 1 2 3 0 1 3
    - B 0 3 * m3 B 1 2 3 0 1 2

/-- entries, 2x2 and 3x3 minors are nonnegative -/
structure TN3 {n : ℕ} (B : Matrix (Fin n) (Fin n) ℝ) : Prop where
  h1 : ∀ i j, 0 ≤ B i j
  h2 : ∀ i i' j j', i < i' → j < j' → 0 ≤ m2 B i i' j j'
  h3 : ∀ i i' i'' j j' j'', i < i' → i' < i'' → j < j' → j' < j'' → 0 ≤ m3 B i i' i'' j j' j''

lemma strictMono_vec2 {n : ℕ} {i i' : Fin n} (h : i < i') : StrictMono ![i, i'] := by
  intro a b hab
  fin_cases a <;> fin_cases b <;> simp_all

lemma strictMono_vec3 {n : ℕ} {i i' i'' : Fin n} (h : i < i') (h' : i' < i'') :
    StrictMono ![i, i', i''] := by
  have := h.trans h'
  intro a b hab
  fin_cases a <;> fin_cases b <;> simp_all

lemma tn3_of {n : ℕ} {B : Matrix (Fin n) (Fin n) ℝ} (hB : B.IsTotallyNonneg) : TN3 B where
  h1 := hB.nonneg
  h2 i i' j j' h h' := by
    have := hB (strictMono_vec2 h) (strictMono_vec2 h')
    rw [det_fin_two] at this
    simpa [m2] using this
  h3 i i' i'' j j' j'' a b c d := by
    have := hB (strictMono_vec3 a b) (strictMono_vec3 c d)
    rw [det_fin_three] at this
    simpa [m3] using this

lemma det4 (B : Matrix (Fin 4) (Fin 4) ℝ) : B.det = d4 B := by
  rw [det_succ_row_zero]
  simp [Fin.sum_univ_four, det_fin_three, d4, m3, Fin.succAbove]
  ring

lemma strictMono_eq_id {n : ℕ} {f : Fin n → Fin n} (hf : StrictMono f) : f = id := by
  funext x
  have h : Set.range f = Set.range (id : Fin n → Fin n) := by
    rw [(Finite.injective_iff_surjective.1 hf.injective).range_eq]; simp
  exact congrFun (hf.eq_of_range_eq strictMono_id h) x

lemma le_of_strictMono {n k : ℕ} {f : Fin k → Fin n} (hf : StrictMono f) : k ≤ n := by
  simpa using Fintype.card_le_of_injective f hf.injective

lemma small_minors {n k : ℕ} {B : Matrix (Fin n) (Fin n) ℝ} (h : TN3 B) (hk : k ≤ 3)
    {r c : Fin k → Fin n} (hr : StrictMono r) (hc : StrictMono c) :
    0 ≤ (B.submatrix r c).det := by
  interval_cases k
  · simp
  · simpa using h.h1 _ _
  · have := h.h2 _ _ _ _ (hr (show (0 : Fin 2) < 1 by decide)) (hc (show (0 : Fin 2) < 1 by decide))
    rw [det_fin_two]; simpa [m2] using this
  · have := h.h3 _ _ _ _ _ _ (hr (show (0 : Fin 3) < 1 by decide)) (hr (show (1 : Fin 3) < 2 by decide))
      (hc (show (0 : Fin 3) < 1 by decide)) (hc (show (1 : Fin 3) < 2 by decide))
    rw [det_fin_three]; simpa [m3] using this

lemma isTN3_iff (B : Matrix (Fin 3) (Fin 3) ℝ) : B.IsTotallyNonneg ↔ TN3 B :=
  ⟨tn3_of, fun h _ _ _ hr hc => small_minors h (le_of_strictMono hr) hr hc⟩

lemma isTN4_iff (B : Matrix (Fin 4) (Fin 4) ℝ) : B.IsTotallyNonneg ↔ TN3 B ∧ 0 ≤ d4 B := by
  constructor
  · intro h
    refine ⟨tn3_of h, ?_⟩
    have := h strictMono_id strictMono_id
    rwa [submatrix_id_id, det4] at this
  · rintro ⟨h, hd⟩ k r c hr hc
    rcases Nat.lt_or_ge k 4 with hk | hk
    · exact small_minors h (by omega) hr hc
    · obtain rfl : k = 4 := le_antisymm (le_of_strictMono hr) hk
      rw [strictMono_eq_id hr, strictMono_eq_id hc, submatrix_id_id, det4]
      exact hd

def Q (e : ℝ) : Matrix (Fin 4) (Fin 4) ℝ :=
  !![1, e, e^2, e^3;
     e, 1 + e^2, 2*e + e^3, 3*e^2 + e^4;
     e^2, 2*e + e^3, 1 + 4*e^2 + e^4, 3*e + 6*e^3 + e^5;
     e^3, 3*e^2 + e^4, 3*e + 6*e^3 + e^5, 1 + 9*e^2 + 9*e^4 + e^6]

structure TP4 (B : Matrix (Fin 4) (Fin 4) ℝ) : Prop where
  h1 : ∀ i j, 0 < B i j
  h2 : ∀ i i' j j', i < i' → j < j' → 0 < m2 B i i' j j'
  h3 : ∀ i i' i'' j j' j'', i < i' → i' < i'' → j < j' → j' < j'' → 0 < m3 B i i' i'' j j' j''
  h4 : 0 < d4 B

def P2 : Finset (Fin 4 × Fin 4) := {(0,1),(0,2),(0,3),(1,2),(1,3),(2,3)}
def P3 : Finset (Fin 4 × Fin 4 × Fin 4) := {(0,1,2),(0,1,3),(0,2,3),(1,2,3)}

lemma mem_P2 : ∀ a b : Fin 4, (a, b) ∈ P2 ↔ a < b := by decide
lemma mem_P3 : ∀ a b c : Fin 4, (a, b, c) ∈ P3 ↔ a < b ∧ b < c := by decide

lemma cb2 (X Y : Matrix (Fin 4) (Fin 4) ℝ) (i i' j j' : Fin 4) :
    m2 (X * Y) i i' j j' = ∑ p ∈ P2, m2 X i i' p.1 p.2 * m2 Y p.1 p.2 j j' := by
  simp [P2, m2, Matrix.mul_apply, Fin.sum_univ_four]
  ring

lemma cb3 (X Y : Matrix (Fin 4) (Fin 4) ℝ) (i i' i'' j j' j'' : Fin 4) :
    m3 (X * Y) i i' i'' j j' j'' =
      ∑ p ∈ P3, m3 X i i' i'' p.1 p.2.1 p.2.2 * m3 Y p.1 p.2.1 p.2.2 j j' j'' := by
  simp [P3, m3, Matrix.mul_apply, Fin.sum_univ_four]
  ring

lemma cb4 (X Y : Matrix (Fin 4) (Fin 4) ℝ) : d4 (X * Y) = d4 X * d4 Y := by
  simp only [← det4, det_mul]

lemma Q1 {e : ℝ} (he : 0 < e) (i j : Fin 4) : 0 < Q e i j := by
  fin_cases i <;> fin_cases j <;> simp [Q] <;> positivity

lemma Q2 {e : ℝ} (he : 0 < e) (p q : Fin 4 × Fin 4) (hp : p ∈ P2) (hq : q ∈ P2) :
    0 < m2 (Q e) p.1 p.2 q.1 q.2 := by
  fin_cases hp <;> fin_cases hq <;> simp [Q, m2, -sub_pos] <;> ring_nf <;> positivity

lemma Q3 {e : ℝ} (he : 0 < e) (p q : Fin 4 × Fin 4 × Fin 4) (hp : p ∈ P3) (hq : q ∈ P3) :
    0 < m3 (Q e) p.1 p.2.1 p.2.2 q.1 q.2.1 q.2.2 := by
  fin_cases hp <;> fin_cases hq <;> simp [Q, m3, -sub_pos] <;> ring_nf <;> positivity

lemma Q4 (e : ℝ) : d4 (Q e) = 1 := by
  simp [Q, d4, m3]; ring

lemma Q_tp {e : ℝ} (he : 0 < e) : TP4 (Q e) where
  h1 := Q1 he
  h2 i i' j j' h h' := Q2 he (i, i') (j, j') ((mem_P2 _ _).2 h) ((mem_P2 _ _).2 h')
  h3 i i' i'' j j' j'' a b c d :=
    Q3 he (i, i', i'') (j, j', j'') ((mem_P3 _ _ _).2 ⟨a, b⟩) ((mem_P3 _ _ _).2 ⟨c, d⟩)
  h4 := by rw [Q4]; exact one_pos

/-- `b_v = ∏ i, b_{i,v(i)}` -/
def p4 (B : Matrix (Fin 4) (Fin 4) ℝ) (i j k l : Fin 4) : ℝ := B 0 i * B 1 j * B 2 k * B 3 l

/-- 3x3 immanants of 132 and 213 (Kazhdan-Lusztig), on a submatrix. -/
def i132 {n : ℕ} (B : Matrix (Fin n) (Fin n) ℝ) (i i' i'' j j' j'' : Fin n) : ℝ :=
  B i j * B i' j'' * B i'' j' - B i j' * B i' j'' * B i'' j - B i j'' * B i' j * B i'' j'
    + B i j'' * B i' j' * B i'' j

def i213 {n : ℕ} (B : Matrix (Fin n) (Fin n) ℝ) (i i' i'' j j' j'' : Fin n) : ℝ :=
  B i j' * B i' j * B i'' j'' - B i j' * B i' j'' * B i'' j - B i j'' * B i' j * B i'' j'
    + B i j'' * B i' j' * B i'' j

lemma i132_nonneg {n : ℕ} {B : Matrix (Fin n) (Fin n) ℝ} (h : TN3 B) {i i' i'' j j' j'' : Fin n}
    (a : i < i') (a' : i' < i'') (b : j < j') (b' : j' < j'') : 0 ≤ i132 B i i' i'' j j' j'' := by
  have e := h.h1
  have m1 := h.h2 i i' j j' a b
  have m2' := h.h2 i i' j j'' a (b.trans b')
  have m3' := h.h2 i i'' j j' (a.trans a') b
  have m4 := h.h2 i i'' j j'' (a.trans a') (b.trans b')
  rcases (e i j).eq_or_lt with z | z
  · simp only [m2, ← z, zero_mul, zero_sub, Left.nonneg_neg_iff] at m1 m2' m3' m4
    have k1 := le_antisymm m1 (mul_nonneg (e _ _) (e _ _))
    have k2 := le_antisymm m2' (mul_nonneg (e _ _) (e _ _))
    have k3 := le_antisymm m3' (mul_nonneg (e _ _) (e _ _))
    have k4 := le_antisymm m4 (mul_nonneg (e _ _) (e _ _))
    have : i132 B i i' i'' j j' j'' = 0 := by
      unfold i132; rw [← z]
      linear_combination (-B i' j'') * k3 - B i'' j' * k2 + B i' j' * k4
    exact this.ge
  · refine (mul_nonneg_iff_of_pos_left z).1 ?_
    have : B i j * i132 B i i' i'' j j' j'' =
        B i j'' * B i'' j * m2 B i i' j j' + m2 B i i' j j'' * m2 B i i'' j j' := by
      unfold i132 m2; ring
    rw [this]
    exact add_nonneg (mul_nonneg (mul_nonneg (e _ _) (e _ _)) m1) (mul_nonneg m2' m3')

lemma i213_nonneg {n : ℕ} {B : Matrix (Fin n) (Fin n) ℝ} (h : TN3 B) {i i' i'' j j' j'' : Fin n}
    (a : i < i') (a' : i' < i'') (b : j < j') (b' : j' < j'') : 0 ≤ i213 B i i' i'' j j' j'' := by
  have e := h.h1
  have m1 := h.h2 i' i'' j' j'' a' b'
  have m2' := h.h2 i' i'' j j'' a' (b.trans b')
  have m3' := h.h2 i i'' j' j'' (a.trans a') b'
  have m4 := h.h2 i i'' j j'' (a.trans a') (b.trans b')
  rcases (e i'' j'').eq_or_lt with z | z
  · simp only [m2, ← z, mul_zero, zero_sub, Left.nonneg_neg_iff] at m1 m2' m3' m4
    have k1 := le_antisymm m1 (mul_nonneg (e _ _) (e _ _))
    have k2 := le_antisymm m2' (mul_nonneg (e _ _) (e _ _))
    have k3 := le_antisymm m3' (mul_nonneg (e _ _) (e _ _))
    have k4 := le_antisymm m4 (mul_nonneg (e _ _) (e _ _))
    have : i213 B i i' i'' j j' j'' = 0 := by
      unfold i213; rw [← z]
      linear_combination (-B i j') * k2 - B i' j * k3 + B i' j' * k4
    exact this.ge
  · refine (mul_nonneg_iff_of_pos_left z).1 ?_
    have : B i'' j'' * i213 B i i' i'' j j' j'' =
        B i j'' * B i'' j * m2 B i' i'' j' j'' + m2 B i i'' j' j'' * m2 B i' i'' j j'' := by
      unfold i213 m2; ring
    rw [this]
    exact add_nonneg (mul_nonneg (mul_nonneg (e _ _) (e _ _)) m1) (mul_nonneg m3' m2')

/-- Kazhdan-Lusztig immanant of 1234 -/
def I1234 (B : Matrix (Fin 4) (Fin 4) ℝ) : ℝ :=
  p4 B 0 1 2 3 - p4 B 0 1 3 2 - p4 B 0 2 1 3 - p4 B 1 0 2 3 + p4 B 0 2 3 1 + p4 B 0 3 1 2
    + p4 B 1 0 3 2 + p4 B 1 2 0 3 + p4 B 2 0 1 3 - p4 B 0 3 2 1 - p4 B 1 2 3 0 - p4 B 1 3 0 2
    - p4 B 2 0 3 1 - p4 B 2 1 0 3 - p4 B 3 0 1 2 + p4 B 1 3 2 0 + p4 B 2 1 3 0 + p4 B 2 3 0 1
    + p4 B 3 0 2 1 + p4 B 3 1 0 2 - p4 B 2 3 1 0 - p4 B 3 1 2 0 - p4 B 3 2 0 1 + p4 B 3 2 1 0

/-- Kazhdan-Lusztig immanant of 1243 -/
def I1243 (B : Matrix (Fin 4) (Fin 4) ℝ) : ℝ :=
  p4 B 0 1 3 2 - p4 B 0 2 3 1 - p4 B 0 3 1 2 - p4 B 1 0 3 2 + p4 B 0 3 2 1 + p4 B 1 2 3 0
    + p4 B 1 3 0 2 + p4 B 2 0 3 1 + p4 B 3 0 1 2 - p4 B 1 3 2 0 - p4 B 2 1 3 0 - p4 B 2 3 0 1
    - p4 B 3 0 2 1 - p4 B 3 1 0 2 + p4 B 2 3 1 0 + p4 B 3 1 2 0 + p4 B 3 2 0 1 - p4 B 3 2 1 0

/-- Kazhdan-Lusztig immanant of 1324 -/
def I1324 (B : Matrix (Fin 4) (Fin 4) ℝ) : ℝ :=
  p4 B 0 2 1 3 - p4 B 0 2 3 1 - p4 B 0 3 1 2 - p4 B 1 2 0 3 - p4 B 2 0 1 3 + p4 B 0 3 2 1
    + p4 B 1 2 3 0 + p4 B 1 3 0 2 + p4 B 2 0 3 1 + p4 B 2 1 0 3 + p4 B 3 0 1 2 - p4 B 1 3 2 0
    - p4 B 2 1 3 0 - 2 * p4 B 2 3 0 1 - p4 B 3 0 2 1 - p4 B 3 1 0 2 + 2 * p4 B 2 3 1 0
    + p4 B 3 1 2 0 + 2 * p4 B 3 2 0 1 - 2 * p4 B 3 2 1 0

/-- Kazhdan-Lusztig immanant of 2134 -/
def I2134 (B : Matrix (Fin 4) (Fin 4) ℝ) : ℝ :=
  p4 B 1 0 2 3 - p4 B 1 0 3 2 - p4 B 1 2 0 3 - p4 B 2 0 1 3 + p4 B 1 2 3 0 + p4 B 1 3 0 2
    + p4 B 2 0 3 1 + p4 B 2 1 0 3 + p4 B 3 0 1 2 - p4 B 1 3 2 0 - p4 B 2 1 3 0 - p4 B 2 3 0 1
    - p4 B 3 0 2 1 - p4 B 3 1 0 2 + p4 B 2 3 1 0 + p4 B 3 1 2 0 + p4 B 3 2 0 1 - p4 B 3 2 1 0

/-- Kazhdan-Lusztig immanant of 1342 -/
def I1342 (B : Matrix (Fin 4) (Fin 4) ℝ) : ℝ :=
  p4 B 0 2 3 1 - p4 B 0 3 2 1 - p4 B 1 2 3 0 - p4 B 2 0 3 1 + p4 B 1 3 2 0 + p4 B 2 1 3 0
    + p4 B 2 3 0 1 + p4 B 3 0 2 1 - p4 B 2 3 1 0 - p4 B 3 1 2 0 - p4 B 3 2 0 1 + p4 B 3 2 1 0

/-- Kazhdan-Lusztig immanant of 1423 -/
def I1423 (B : Matrix (Fin 4) (Fin 4) ℝ) : ℝ :=
  p4 B 0 3 1 2 - p4 B 0 3 2 1 - p4 B 1 3 0 2 - p4 B 3 0 1 2 + p4 B 1 3 2 0 + p4 B 2 3 0 1
    + p4 B 3 0 2 1 + p4 B 3 1 0 2 - p4 B 2 3 1 0 - p4 B 3 1 2 0 - p4 B 3 2 0 1 + p4 B 3 2 1 0

/-- Kazhdan-Lusztig immanant of 2143 -/
def I2143 (B : Matrix (Fin 4) (Fin 4) ℝ) : ℝ :=
  p4 B 1 0 3 2 - p4 B 1 2 3 0 - p4 B 1 3 0 2 - p4 B 2 0 3 1 - p4 B 3 0 1 2 + p4 B 1 3 2 0
    + p4 B 2 1 3 0 + p4 B 2 3 0 1 + p4 B 3 0 2 1 + p4 B 3 1 0 2 - p4 B 2 3 1 0
    - 2 * p4 B 3 1 2 0 - p4 B 3 2 0 1 + 2 * p4 B 3 2 1 0

/-- Kazhdan-Lusztig immanant of 2314 -/
def I2314 (B : Matrix (Fin 4) (Fin 4) ℝ) : ℝ :=
  p4 B 1 2 0 3 - p4 B 1 2 3 0 - p4 B 1 3 0 2 - p4 B 2 1 0 3 + p4 B 1 3 2 0 + p4 B 2 1 3 0
    + p4 B 2 3 0 1 + p4 B 3 1 0 2 - p4 B 2 3 1 0 - p4 B 3 1 2 0 - p4 B 3 2 0 1 + p4 B 3 2 1 0

/-- Kazhdan-Lusztig immanant of 3124 -/
def I3124 (B : Matrix (Fin 4) (Fin 4) ℝ) : ℝ :=
  p4 B 2 0 1 3 - p4 B 2 0 3 1 - p4 B 2 1 0 3 - p4 B 3 0 1 2 + p4 B 2 1 3 0 + p4 B 2 3 0 1
    + p4 B 3 0 2 1 + p4 B 3 1 0 2 - p4 B 2 3 1 0 - p4 B 3 1 2 0 - p4 B 3 2 0 1 + p4 B 3 2 1 0

/-- Kazhdan-Lusztig immanant of 1432 -/
def I1432 (B : Matrix (Fin 4) (Fin 4) ℝ) : ℝ :=
  p4 B 0 3 2 1 - p4 B 1 3 2 0 - p4 B 2 3 0 1 - p4 B 3 0 2 1 + p4 B 2 3 1 0 + p4 B 3 1 2 0
    + p4 B 3 2 0 1 - p4 B 3 2 1 0

/-- Kazhdan-Lusztig immanant of 2341 -/
def I2341 (B : Matrix (Fin 4) (Fin 4) ℝ) : ℝ :=
  p4 B 1 2 3 0 - p4 B 1 3 2 0 - p4 B 2 1 3 0 + p4 B 2 3 1 0 + p4 B 3 1 2 0 - p4 B 3 2 1 0

/-- Kazhdan-Lusztig immanant of 2413 -/
def I2413 (B : Matrix (Fin 4) (Fin 4) ℝ) : ℝ :=
  p4 B 1 3 0 2 - p4 B 1 3 2 0 - p4 B 2 3 0 1 - p4 B 3 1 0 2 + p4 B 2 3 1 0 + p4 B 3 1 2 0
    + p4 B 3 2 0 1 - p4 B 3 2 1 0

/-- Kazhdan-Lusztig immanant of 3142 -/
def I3142 (B : Matrix (Fin 4) (Fin 4) ℝ) : ℝ :=
  p4 B 2 0 3 1 - p4 B 2 1 3 0 - p4 B 2 3 0 1 - p4 B 3 0 2 1 + p4 B 2 3 1 0 + p4 B 3 1 2 0
    + p4 B 3 2 0 1 - p4 B 3 2 1 0

/-- Kazhdan-Lusztig immanant of 3214 -/
def I3214 (B : Matrix (Fin 4) (Fin 4) ℝ) : ℝ :=
  p4 B 2 1 0 3 - p4 B 2 1 3 0 - p4 B 2 3 0 1 - p4 B 3 1 0 2 + p4 B 2 3 1 0 + p4 B 3 1 2 0
    + p4 B 3 2 0 1 - p4 B 3 2 1 0

/-- Kazhdan-Lusztig immanant of 4123 -/
def I4123 (B : Matrix (Fin 4) (Fin 4) ℝ) : ℝ :=
  p4 B 3 0 1 2 - p4 B 3 0 2 1 - p4 B 3 1 0 2 + p4 B 3 1 2 0 + p4 B 3 2 0 1 - p4 B 3 2 1 0

/-- Kazhdan-Lusztig immanant of 2431 -/
def I2431 (B : Matrix (Fin 4) (Fin 4) ℝ) : ℝ :=
  p4 B 1 3 2 0 - p4 B 2 3 1 0 - p4 B 3 1 2 0 + p4 B 3 2 1 0

/-- Kazhdan-Lusztig immanant of 3241 -/
def I3241 (B : Matrix (Fin 4) (Fin 4) ℝ) : ℝ :=
  p4 B 2 1 3 0 - p4 B 2 3 1 0 - p4 B 3 1 2 0 + p4 B 3 2 1 0

/-- Kazhdan-Lusztig immanant of 3412 -/
def I3412 (B : Matrix (Fin 4) (Fin 4) ℝ) : ℝ :=
  p4 B 2 3 0 1 - p4 B 2 3 1 0 - p4 B 3 2 0 1 + p4 B 3 2 1 0

/-- Kazhdan-Lusztig immanant of 4132 -/
def I4132 (B : Matrix (Fin 4) (Fin 4) ℝ) : ℝ :=
  p4 B 3 0 2 1 - p4 B 3 1 2 0 - p4 B 3 2 0 1 + p4 B 3 2 1 0

/-- Kazhdan-Lusztig immanant of 4213 -/
def I4213 (B : Matrix (Fin 4) (Fin 4) ℝ) : ℝ :=
  p4 B 3 1 0 2 - p4 B 3 1 2 0 - p4 B 3 2 0 1 + p4 B 3 2 1 0

/-- Kazhdan-Lusztig immanant of 3421 -/
def I3421 (B : Matrix (Fin 4) (Fin 4) ℝ) : ℝ :=
  p4 B 2 3 1 0 - p4 B 3 2 1 0

/-- Kazhdan-Lusztig immanant of 4231 -/
def I4231 (B : Matrix (Fin 4) (Fin 4) ℝ) : ℝ :=
  p4 B 3 1 2 0 - p4 B 3 2 1 0

/-- Kazhdan-Lusztig immanant of 4312 -/
def I4312 (B : Matrix (Fin 4) (Fin 4) ℝ) : ℝ :=
  p4 B 3 2 0 1 - p4 B 3 2 1 0

/-- Kazhdan-Lusztig immanant of 4321 -/
def I4321 (B : Matrix (Fin 4) (Fin 4) ℝ) : ℝ :=
  p4 B 3 2 1 0

lemma TP4.tn {B : Matrix (Fin 4) (Fin 4) ℝ} (h : TP4 B) : TN3 B where
  h1 i j := (h.h1 i j).le
  h2 _ _ _ _ a b := (h.h2 _ _ _ _ a b).le
  h3 _ _ _ _ _ _ a b c d := (h.h3 _ _ _ _ _ _ a b c d).le

lemma tn_mul {X Y : Matrix (Fin 4) (Fin 4) ℝ} (hX : TN3 X) (hY : TN3 Y) : TN3 (X * Y) where
  h1 i j := by
    rw [Matrix.mul_apply]; exact Finset.sum_nonneg fun k _ => mul_nonneg (hX.h1 _ _) (hY.h1 _ _)
  h2 i i' j j' a b := by
    rw [cb2]
    refine Finset.sum_nonneg fun p hp => ?_
    have := (mem_P2 p.1 p.2).1 hp
    exact mul_nonneg (hX.h2 _ _ _ _ a this) (hY.h2 _ _ _ _ this b)
  h3 i i' i'' j j' j'' a b c d := by
    rw [cb3]
    refine Finset.sum_nonneg fun p hp => ?_
    have := (mem_P3 p.1 p.2.1 p.2.2).1 hp
    exact mul_nonneg (hX.h3 _ _ _ _ _ _ a b this.1 this.2) (hY.h3 _ _ _ _ _ _ this.1 this.2 c d)

/-- `X + e E₁₁` -/
def bump (e : ℝ) (X : Matrix (Fin 4) (Fin 4) ℝ) : Matrix (Fin 4) (Fin 4) ℝ :=
  X + !![e, 0, 0, 0; 0, 0, 0, 0; 0, 0, 0, 0; 0, 0, 0, 0]

lemma bump00 (e X) : bump e X 0 0 = X 0 0 + e := by simp [bump]
lemma bump_row (e X) (i j : Fin 4) (hi : i ≠ 0) : bump e X i j = X i j := by
  fin_cases i <;> fin_cases j <;> simp_all [bump]
lemma bump_col (e X) (i j : Fin 4) (hj : j ≠ 0) : bump e X i j = X i j := by
  fin_cases i <;> fin_cases j <;> simp_all [bump]

lemma bump_m2 (e X) (i i' j j' : Fin 4) (h : i < i') (h' : j < j') :
    m2 (bump e X) i i' j j' = m2 X i i' j j' + if i = 0 ∧ j = 0 then e * X i' j' else 0 := by
  have hi' : i' ≠ 0 := by rintro rfl; simp at h
  have hj' : j' ≠ 0 := by rintro rfl; simp at h'
  by_cases hi : i = 0
  · by_cases hj : j = 0
    · subst hi hj
      simp only [m2, bump00, bump_row e X i' _ hi', bump_col e X _ j' hj']; simp; ring
    · simp [m2, bump_col, hj, hj']
  · simp [m2, bump_row, hi, hi']

lemma bump_m3 (e X) (i i' i'' j j' j'' : Fin 4) (h : i < i') (k : i' < i'') (h' : j < j')
    (k' : j' < j'') : m3 (bump e X) i i' i'' j j' j'' =
      m3 X i i' i'' j j' j'' + if i = 0 ∧ j = 0 then e * m2 X i' i'' j' j'' else 0 := by
  have hi' : i' ≠ 0 := by rintro rfl; simp at h
  have hj' : j' ≠ 0 := by rintro rfl; simp at h'
  have hi'' : i'' ≠ 0 := by rintro rfl; simp at k
  have hj'' : j'' ≠ 0 := by rintro rfl; simp at k'
  by_cases hi : i = 0
  · by_cases hj : j = 0
    · subst hi hj
      simp only [m3, m2, bump00, bump_row e X i' _ hi', bump_row e X i'' _ hi'',
        bump_col e X _ j' hj', bump_col e X _ j'' hj'']; simp; ring
    · simp [m3, bump_col, hj, hj', hj'']
  · simp [m3, bump_row, hi, hi', hi'']

lemma bump_d4 (e X) : d4 (bump e X) = d4 X + e * m3 X 1 2 3 1 2 3 := by
  have h1 : (1 : Fin 4) ≠ 0 := by decide
  have h2 : (2 : Fin 4) ≠ 0 := by decide
  have h3 : (3 : Fin 4) ≠ 0 := by decide
  simp only [d4, m3, bump00, bump_row e X _ _ h1, bump_row e X _ _ h2, bump_row e X _ _ h3,
    bump_col e X _ _ h1, bump_col e X _ _ h2, bump_col e X _ _ h3]
  ring

lemma tn_bump {e : ℝ} (he : 0 < e) {X : Matrix (Fin 4) (Fin 4) ℝ} (h : TN3 X) : TN3 (bump e X) where
  h1 i j := by
    by_cases hi : i = 0
    · by_cases hj : j = 0
      · subst hi hj; rw [bump00]; exact add_nonneg (h.h1 _ _) he.le
      · rw [bump_col _ _ _ _ hj]; exact h.h1 _ _
    · rw [bump_row _ _ _ _ hi]; exact h.h1 _ _
  h2 i i' j j' a b := by
    rw [bump_m2 _ _ _ _ _ _ a b]
    have := h.h2 _ _ _ _ a b
    have := h.h1 i' j'
    split_ifs <;> positivity
  h3 i i' i'' j j' j'' a b c d := by
    rw [bump_m3 _ _ _ _ _ _ _ _ a b c d]
    have := h.h3 _ _ _ _ _ _ a b c d
    have := h.h2 _ _ _ _ b d
    split_ifs <;> positivity

/-- One step of the approximation. -/
def F (e : ℝ) (X : Matrix (Fin 4) (Fin 4) ℝ) : Matrix (Fin 4) (Fin 4) ℝ := Q e * bump e X * Q e

section
variable {e : ℝ} {X : Matrix (Fin 4) (Fin 4) ℝ}

lemma F_tn (he : 0 < e) (h : TN3 X) : TN3 (F e X) :=
  tn_mul (tn_mul (Q_tp he).tn (tn_bump he h)) (Q_tp he).tn

lemma F_1 (he : 0 < e) (h : TN3 X) (i j) : 0 < F e X i j := by
  have hb := tn_bump he h
  have q := Q_tp he
  have key : ∀ i, 0 < (Q e * bump e X) i 0 := fun i => by
    rw [Matrix.mul_apply]
    refine Finset.sum_pos' (fun k _ => mul_nonneg (q.h1 _ _).le (hb.h1 _ _)) ⟨0, Finset.mem_univ _, ?_⟩
    rw [bump00]; exact mul_pos (q.h1 _ _) (add_pos_of_nonneg_of_pos (h.h1 _ _) he)
  rw [F, Matrix.mul_apply]
  exact Finset.sum_pos' (fun k _ => mul_nonneg ((tn_mul q.tn hb).h1 _ _) (q.h1 _ _).le)
    ⟨0, Finset.mem_univ _, mul_pos (key i) (q.h1 _ _)⟩

lemma F_2 (he : 0 < e) (h : TN3 X) (h1 : ∀ i j, 0 < X i j) (i i' j j' : Fin 4) (a : i < i')
    (b : j < j') : 0 < m2 (F e X) i i' j j' := by
  have hb := tn_bump he h
  have q := Q_tp he
  have key : 0 < m2 (Q e * bump e X) i i' 0 1 := by
    rw [cb2]
    refine Finset.sum_pos' (fun p hp => mul_nonneg (q.tn.h2 _ _ _ _ a ((mem_P2 p.1 p.2).1 hp))
      (hb.h2 _ _ _ _ ((mem_P2 p.1 p.2).1 hp) (by decide))) ⟨(0, 1), by decide, ?_⟩
    refine mul_pos (q.h2 _ _ _ _ a (by decide)) ?_
    rw [bump_m2 _ _ _ _ _ _ (by decide) (by decide)]
    simpa using add_pos_of_nonneg_of_pos (h.h2 0 1 0 1 (by decide) (by decide)) (mul_pos he (h1 1 1))
  rw [F, cb2]
  exact Finset.sum_pos' (fun p hp => mul_nonneg ((tn_mul q.tn hb).h2 _ _ _ _ a ((mem_P2 p.1 p.2).1 hp))
    (q.tn.h2 _ _ _ _ ((mem_P2 p.1 p.2).1 hp) b))
    ⟨(0, 1), by decide, mul_pos key (q.h2 _ _ _ _ (by decide) b)⟩

lemma F_3 (he : 0 < e) (h : TN3 X)
    (h2 : ∀ i i' j j', i < i' → j < j' → 0 < m2 X i i' j j') (i i' i'' j j' j'' : Fin 4) (a : i < i')
    (a' : i' < i'') (b : j < j') (b' : j' < j'') : 0 < m3 (F e X) i i' i'' j j' j'' := by
  have hb := tn_bump he h
  have q := Q_tp he
  have key : 0 < m3 (Q e * bump e X) i i' i'' 0 1 2 := by
    rw [cb3]
    refine Finset.sum_pos' (fun p hp => ?_) ⟨(0, 1, 2), by decide, ?_⟩
    · have := (mem_P3 p.1 p.2.1 p.2.2).1 hp
      exact mul_nonneg (q.tn.h3 _ _ _ _ _ _ a a' this.1 this.2)
        (hb.h3 _ _ _ _ _ _ this.1 this.2 (by decide) (by decide))
    · refine mul_pos (q.h3 _ _ _ _ _ _ a a' (by decide) (by decide)) ?_
      rw [bump_m3 _ _ _ _ _ _ _ _ (by decide) (by decide) (by decide) (by decide)]
      simpa using add_pos_of_nonneg_of_pos
        (h.h3 0 1 2 0 1 2 (by decide) (by decide) (by decide) (by decide))
        (mul_pos he (h2 1 2 1 2 (by decide) (by decide)))
  rw [F, cb3]
  refine Finset.sum_pos' (fun p hp => ?_)
    ⟨(0, 1, 2), by decide, mul_pos key (q.h3 _ _ _ _ _ _ (by decide) (by decide) b b')⟩
  have := (mem_P3 p.1 p.2.1 p.2.2).1 hp
  exact mul_nonneg ((tn_mul q.tn hb).h3 _ _ _ _ _ _ a a' this.1 this.2)
    (q.tn.h3 _ _ _ _ _ _ this.1 this.2 b b')

lemma F_d (e X) : d4 (F e X) = d4 X + e * m3 X 1 2 3 1 2 3 := by
  rw [F, cb4, cb4, Q4, bump_d4]; ring
end

/-- If `X₁ = F X`, ..., `X₄ = F X₃`, then `X₄` is totally positive. -/
lemma tp_four {e : ℝ} (he : 0 < e) {X X1 X2 X3 X4 : Matrix (Fin 4) (Fin 4) ℝ} (h : TN3 X)
    (hd : 0 ≤ d4 X) (e1 : F e X = X1) (e2 : F e X1 = X2) (e3 : F e X2 = X3) (e4 : F e X3 = X4) :
    TP4 X4 := by
  have t1 := F_tn he h
  have u1 := F_1 he h
  have d1 := F_d e X
  rw [e1] at t1 u1 d1
  have t2 := F_tn he t1
  have v1 := F_1 he t1
  have v2 := F_2 he t1 u1
  have d2 := F_d e X1
  rw [e2] at t2 v1 v2 d2
  have t3 := F_tn he t2
  have w1 := F_1 he t2
  have w2 := F_2 he t2 v1
  have w3 := F_3 he t2 v2
  have d3 := F_d e X2
  rw [e3] at t3 w1 w2 w3 d3
  have z1 := F_1 he t3
  have z2 := F_2 he t3 w1
  have z3 := F_3 he t3 w2
  have z4 := F_d e X3
  rw [e4] at z1 z2 z3 z4
  have m0 := mul_nonneg he.le (h.h3 1 2 3 1 2 3 (by decide) (by decide) (by decide) (by decide))
  have m1 := mul_nonneg he.le (t1.h3 1 2 3 1 2 3 (by decide) (by decide) (by decide) (by decide))
  have m2 := mul_nonneg he.le (t2.h3 1 2 3 1 2 3 (by decide) (by decide) (by decide) (by decide))
  have m3 := mul_pos he (w3 1 2 3 1 2 3 (by decide) (by decide) (by decide) (by decide))
  exact ⟨z1, z2, z3, by linarith⟩

/-- Four steps make a TN matrix totally positive. -/
lemma tp_approx {e : ℝ} (he : 0 < e) {X : Matrix (Fin 4) (Fin 4) ℝ} (h : TN3 X) (hd : 0 ≤ d4 X) :
    TP4 (F e (F e (F e (F e X)))) :=
  tp_four he h hd rfl rfl rfl rfl

lemma F_zero (X) : F 0 X = X := by
  have : Q 0 = 1 := by ext i j; fin_cases i <;> fin_cases j <;> simp [Q]
  have h : bump 0 X = X := by ext i j; fin_cases i <;> fin_cases j <;> simp [bump]
  rw [F, this, h]; simp

lemma F_cont {G : ℝ → Matrix (Fin 4) (Fin 4) ℝ} (hG : Continuous G) :
    Continuous fun e => F e (G e) := by
  have hQ : Continuous Q := by
    refine continuous_matrix fun i j => ?_
    fin_cases i <;> fin_cases j <;> simp [Q] <;> fun_prop
  have hb : Continuous fun e : ℝ => (!![e, 0, 0, 0; 0, 0, 0, 0; 0, 0, 0, 0; 0, 0, 0, 0] :
      Matrix (Fin 4) (Fin 4) ℝ) := by
    refine continuous_matrix fun i j => ?_
    fin_cases i <;> fin_cases j <;> simp <;> fun_prop
  exact (hQ.matrix_mul (hG.add hb)).matrix_mul hQ

/-- A continuous function that is nonnegative on TP matrices is nonnegative on TN matrices. -/
theorem nonneg_of_tp {f : Matrix (Fin 4) (Fin 4) ℝ → ℝ} (hf : Continuous f)
    (h : ∀ B, TP4 B → 0 ≤ f B) {X : Matrix (Fin 4) (Fin 4) ℝ} (hX : TN3 X) (hd : 0 ≤ d4 X) :
    0 ≤ f X := by
  have c : Continuous fun e => f (F e (F e (F e (F e X)))) :=
    hf.comp (F_cont (F_cont (F_cont (F_cont continuous_const))))
  have t := (c.tendsto 0).mono_left (nhdsWithin_le_nhds (s := Set.Ioi 0))
  simp only [F_zero] at t
  exact ge_of_tendsto t (eventually_nhdsWithin_of_forall fun e he => h _ (tp_approx he hX hd))

set_option linter.unusedSimpArgs false

lemma I1234_tp {B : Matrix (Fin 4) (Fin 4) ℝ} (hp : TP4 B) : 0 ≤ I1234 B := by
  have h := hp.tn
  have key : I1234 B =
      d4 B := by
    unfold I1234; simp only [p4, d4, m3, m2, i132, i213]; ring
  rw [key]
  exact hp.h4.le

lemma I1243_tp {B : Matrix (Fin 4) (Fin 4) ℝ} (hp : TP4 B) : 0 ≤ I1243 B := by
  have h := hp.tn
  refine (mul_nonneg_iff_of_pos_left (hp.h2 0 1 0 1 (by decide) (by decide))).1 ?_
  have key : m2 B 0 1 0 1 * I1243 B =
      m3 B 0 1 2 0 1 2 * i132 B 0 1 3 0 1 3 + m3 B 0 1 2 0 1 3 * m3 B 0 1 3 0 1 2 := by
    unfold I1243; simp only [p4, d4, m3, m2, i132, i213]; ring
  rw [key]
  exact (add_nonneg (mul_nonneg (h.h3 0 1 2 0 1 2 (by decide) (by decide) (by decide) (by decide)) (i132_nonneg h (by decide) (by decide) (by decide) (by decide))) (mul_nonneg (h.h3 0 1 2 0 1 3 (by decide) (by decide) (by decide) (by decide)) (h.h3 0 1 3 0 1 2 (by decide) (by decide) (by decide) (by decide))))

lemma I2134_tp {B : Matrix (Fin 4) (Fin 4) ℝ} (hp : TP4 B) : 0 ≤ I2134 B := by
  have h := hp.tn
  refine (mul_nonneg_iff_of_pos_left (hp.h2 1 2 1 2 (by decide) (by decide))).1 ?_
  have key : m2 B 1 2 1 2 * I2134 B =
      m3 B 0 1 2 1 2 3 * m3 B 1 2 3 0 1 2 + m3 B 1 2 3 1 2 3 * i213 B 0 1 2 0 1 2 := by
    unfold I2134; simp only [p4, d4, m3, m2, i132, i213]; ring
  rw [key]
  exact (add_nonneg (mul_nonneg (h.h3 0 1 2 1 2 3 (by decide) (by decide) (by decide) (by decide)) (h.h3 1 2 3 0 1 2 (by decide) (by decide) (by decide) (by decide))) (mul_nonneg (h.h3 1 2 3 1 2 3 (by decide) (by decide) (by decide) (by decide)) (i213_nonneg h (by decide) (by decide) (by decide) (by decide))))

lemma I1342_tp {B : Matrix (Fin 4) (Fin 4) ℝ} (hp : TP4 B) : 0 ≤ I1342 B := by
  have h := hp.tn
  refine (mul_nonneg_iff_of_pos_left (hp.h2 0 2 0 2 (by decide) (by decide))).1 ?_
  have key : m2 B 0 2 0 2 * I1342 B =
      B 3 0 * m2 B 0 2 2 3 * m3 B 0 1 2 0 1 2 + m3 B 0 1 2 0 2 3 * i132 B 0 2 3 0 1 2 := by
    unfold I1342; simp only [p4, d4, m3, m2, i132, i213]; ring
  rw [key]
  exact (add_nonneg (mul_nonneg (mul_nonneg (h.h1 3 0) (h.h2 0 2 2 3 (by decide) (by decide))) (h.h3 0 1 2 0 1 2 (by decide) (by decide) (by decide) (by decide))) (mul_nonneg (h.h3 0 1 2 0 2 3 (by decide) (by decide) (by decide) (by decide)) (i132_nonneg h (by decide) (by decide) (by decide) (by decide))))

lemma I1423_tp {B : Matrix (Fin 4) (Fin 4) ℝ} (hp : TP4 B) : 0 ≤ I1423 B := by
  have h := hp.tn
  refine (mul_nonneg_iff_of_pos_left (hp.h2 0 2 0 2 (by decide) (by decide))).1 ?_
  have key : m2 B 0 2 0 2 * I1423 B =
      B 0 3 * m2 B 2 3 0 2 * m3 B 0 1 2 0 1 2 + m3 B 0 2 3 0 1 2 * i132 B 0 1 2 0 2 3 := by
    unfold I1423; simp only [p4, d4, m3, m2, i132, i213]; ring
  rw [key]
  exact (add_nonneg (mul_nonneg (mul_nonneg (h.h1 0 3) (h.h2 2 3 0 2 (by decide) (by decide))) (h.h3 0 1 2 0 1 2 (by decide) (by decide) (by decide) (by decide))) (mul_nonneg (h.h3 0 2 3 0 1 2 (by decide) (by decide) (by decide) (by decide)) (i132_nonneg h (by decide) (by decide) (by decide) (by decide))))

lemma I2143_tp {B : Matrix (Fin 4) (Fin 4) ℝ} (hp : TP4 B) : 0 ≤ I2143 B := by
  have h := hp.tn
  refine (mul_nonneg_iff_of_pos_left (hp.h1 1 1)).1 ?_
  have key : B 1 1 * I2143 B =
      B 0 3 * m2 B 1 2 1 2 * m2 B 1 3 0 1 + B 3 0 * m2 B 0 1 1 3 * m2 B 1 2 1 2 + m2 B 0 1 1 2 * i132 B 1 2 3 0 1 3 + m2 B 1 3 1 2 * i213 B 0 1 2 0 1 3 := by
    unfold I2143; simp only [p4, d4, m3, m2, i132, i213]; ring
  rw [key]
  exact (add_nonneg (add_nonneg (add_nonneg (mul_nonneg (mul_nonneg (h.h1 0 3) (h.h2 1 2 1 2 (by decide) (by decide))) (h.h2 1 3 0 1 (by decide) (by decide))) (mul_nonneg (mul_nonneg (h.h1 3 0) (h.h2 0 1 1 3 (by decide) (by decide))) (h.h2 1 2 1 2 (by decide) (by decide)))) (mul_nonneg (h.h2 0 1 1 2 (by decide) (by decide)) (i132_nonneg h (by decide) (by decide) (by decide) (by decide)))) (mul_nonneg (h.h2 1 3 1 2 (by decide) (by decide)) (i213_nonneg h (by decide) (by decide) (by decide) (by decide))))

lemma I2314_tp {B : Matrix (Fin 4) (Fin 4) ℝ} (hp : TP4 B) : 0 ≤ I2314 B := by
  have h := hp.tn
  refine (mul_nonneg_iff_of_pos_left (hp.h2 1 2 1 2 (by decide) (by decide))).1 ?_
  have key : m2 B 1 2 1 2 * I2314 B =
      B 2 0 * m2 B 0 1 1 2 * m3 B 1 2 3 1 2 3 + m3 B 0 1 2 1 2 3 * i213 B 1 2 3 0 1 2 := by
    unfold I2314; simp only [p4, d4, m3, m2, i132, i213]; ring
  rw [key]
  exact (add_nonneg (mul_nonneg (mul_nonneg (h.h1 2 0) (h.h2 0 1 1 2 (by decide) (by decide))) (h.h3 1 2 3 1 2 3 (by decide) (by decide) (by decide) (by decide))) (mul_nonneg (h.h3 0 1 2 1 2 3 (by decide) (by decide) (by decide) (by decide)) (i213_nonneg h (by decide) (by decide) (by decide) (by decide))))

lemma I3124_tp {B : Matrix (Fin 4) (Fin 4) ℝ} (hp : TP4 B) : 0 ≤ I3124 B := by
  have h := hp.tn
  refine (mul_nonneg_iff_of_pos_left (hp.h2 1 2 1 2 (by decide) (by decide))).1 ?_
  have key : m2 B 1 2 1 2 * I3124 B =
      B 0 2 * m2 B 1 2 0 1 * m3 B 1 2 3 1 2 3 + m3 B 1 2 3 0 1 2 * i213 B 0 1 2 1 2 3 := by
    unfold I3124; simp only [p4, d4, m3, m2, i132, i213]; ring
  rw [key]
  exact (add_nonneg (mul_nonneg (mul_nonneg (h.h1 0 2) (h.h2 1 2 0 1 (by decide) (by decide))) (h.h3 1 2 3 1 2 3 (by decide) (by decide) (by decide) (by decide))) (mul_nonneg (h.h3 1 2 3 0 1 2 (by decide) (by decide) (by decide) (by decide)) (i213_nonneg h (by decide) (by decide) (by decide) (by decide))))

lemma I1432_tp {B : Matrix (Fin 4) (Fin 4) ℝ} (hp : TP4 B) : 0 ≤ I1432 B := by
  have h := hp.tn
  refine (mul_nonneg_iff_of_pos_left (hp.h1 0 0)).1 ?_
  have key : B 0 0 * I1432 B =
      B 0 2 * B 3 0 * i132 B 0 1 2 0 1 3 + B 0 3 * m2 B 0 1 0 2 * m2 B 2 3 0 1 + m2 B 0 2 0 2 * i132 B 0 1 3 0 1 3 := by
    unfold I1432; simp only [p4, d4, m3, m2, i132, i213]; ring
  rw [key]
  exact (add_nonneg (add_nonneg (mul_nonneg (mul_nonneg (h.h1 0 2) (h.h1 3 0)) (i132_nonneg h (by decide) (by decide) (by decide) (by decide))) (mul_nonneg (mul_nonneg (h.h1 0 3) (h.h2 0 1 0 2 (by decide) (by decide))) (h.h2 2 3 0 1 (by decide) (by decide)))) (mul_nonneg (h.h2 0 2 0 2 (by decide) (by decide)) (i132_nonneg h (by decide) (by decide) (by decide) (by decide))))

lemma I2341_tp {B : Matrix (Fin 4) (Fin 4) ℝ} (hp : TP4 B) : 0 ≤ I2341 B := by
  have h := hp.tn
  have key : I2341 B =
      B 3 0 * m3 B 0 1 2 1 2 3 := by
    unfold I2341; simp only [p4, d4, m3, m2, i132, i213]; ring
  rw [key]
  exact (mul_nonneg (h.h1 3 0) (h.h3 0 1 2 1 2 3 (by decide) (by decide) (by decide) (by decide)))

lemma I2413_tp {B : Matrix (Fin 4) (Fin 4) ℝ} (hp : TP4 B) : 0 ≤ I2413 B := by
  have h := hp.tn
  refine (mul_nonneg_iff_of_pos_left (hp.h1 1 1)).1 ?_
  have key : B 1 1 * I2413 B =
      B 1 3 * m2 B 0 1 1 2 * m2 B 2 3 0 1 + m2 B 0 1 1 3 * i213 B 1 2 3 0 1 2 := by
    unfold I2413; simp only [p4, d4, m3, m2, i132, i213]; ring
  rw [key]
  exact (add_nonneg (mul_nonneg (mul_nonneg (h.h1 1 3) (h.h2 0 1 1 2 (by decide) (by decide))) (h.h2 2 3 0 1 (by decide) (by decide))) (mul_nonneg (h.h2 0 1 1 3 (by decide) (by decide)) (i213_nonneg h (by decide) (by decide) (by decide) (by decide))))

lemma I3142_tp {B : Matrix (Fin 4) (Fin 4) ℝ} (hp : TP4 B) : 0 ≤ I3142 B := by
  have h := hp.tn
  refine (mul_nonneg_iff_of_pos_left (hp.h1 1 1)).1 ?_
  have key : B 1 1 * I3142 B =
      B 3 1 * m2 B 0 1 2 3 * m2 B 1 2 0 1 + m2 B 1 3 0 1 * i213 B 0 1 2 1 2 3 := by
    unfold I3142; simp only [p4, d4, m3, m2, i132, i213]; ring
  rw [key]
  exact (add_nonneg (mul_nonneg (mul_nonneg (h.h1 3 1) (h.h2 0 1 2 3 (by decide) (by decide))) (h.h2 1 2 0 1 (by decide) (by decide))) (mul_nonneg (h.h2 1 3 0 1 (by decide) (by decide)) (i213_nonneg h (by decide) (by decide) (by decide) (by decide))))

lemma I3214_tp {B : Matrix (Fin 4) (Fin 4) ℝ} (hp : TP4 B) : 0 ≤ I3214 B := by
  have h := hp.tn
  refine (mul_nonneg_iff_of_pos_left (hp.h1 2 2)).1 ?_
  have key : B 2 2 * I3214 B =
      B 0 2 * B 1 1 * B 2 0 * m2 B 2 3 2 3 + B 0 2 * m2 B 1 2 2 3 * m2 B 2 3 0 1 + m2 B 0 2 2 3 * i213 B 1 2 3 0 1 2 := by
    unfold I3214; simp only [p4, d4, m3, m2, i132, i213]; ring
  rw [key]
  exact (add_nonneg (add_nonneg (mul_nonneg (mul_nonneg (mul_nonneg (h.h1 0 2) (h.h1 1 1)) (h.h1 2 0)) (h.h2 2 3 2 3 (by decide) (by decide))) (mul_nonneg (mul_nonneg (h.h1 0 2) (h.h2 1 2 2 3 (by decide) (by decide))) (h.h2 2 3 0 1 (by decide) (by decide)))) (mul_nonneg (h.h2 0 2 2 3 (by decide) (by decide)) (i213_nonneg h (by decide) (by decide) (by decide) (by decide))))

lemma I4123_tp {B : Matrix (Fin 4) (Fin 4) ℝ} (hp : TP4 B) : 0 ≤ I4123 B := by
  have h := hp.tn
  have key : I4123 B =
      B 0 3 * m3 B 1 2 3 0 1 2 := by
    unfold I4123; simp only [p4, d4, m3, m2, i132, i213]; ring
  rw [key]
  exact (mul_nonneg (h.h1 0 3) (h.h3 1 2 3 0 1 2 (by decide) (by decide) (by decide) (by decide)))

lemma I2431_tp {B : Matrix (Fin 4) (Fin 4) ℝ} (hp : TP4 B) : 0 ≤ I2431 B := by
  have h := hp.tn
  have key : I2431 B =
      B 3 0 * i132 B 0 1 2 1 2 3 := by
    unfold I2431; simp only [p4, d4, m3, m2, i132, i213]; ring
  rw [key]
  exact (mul_nonneg (h.h1 3 0) (i132_nonneg h (by decide) (by decide) (by decide) (by decide)))

lemma I3241_tp {B : Matrix (Fin 4) (Fin 4) ℝ} (hp : TP4 B) : 0 ≤ I3241 B := by
  have h := hp.tn
  have key : I3241 B =
      B 3 0 * i213 B 0 1 2 1 2 3 := by
    unfold I3241; simp only [p4, d4, m3, m2, i132, i213]; ring
  rw [key]
  exact (mul_nonneg (h.h1 3 0) (i213_nonneg h (by decide) (by decide) (by decide) (by decide)))

lemma I3412_tp {B : Matrix (Fin 4) (Fin 4) ℝ} (hp : TP4 B) : 0 ≤ I3412 B := by
  have h := hp.tn
  have key : I3412 B =
      m2 B 0 1 2 3 * m2 B 2 3 0 1 := by
    unfold I3412; simp only [p4, d4, m3, m2, i132, i213]; ring
  rw [key]
  exact (mul_nonneg (h.h2 0 1 2 3 (by decide) (by decide)) (h.h2 2 3 0 1 (by decide) (by decide)))

lemma I4132_tp {B : Matrix (Fin 4) (Fin 4) ℝ} (hp : TP4 B) : 0 ≤ I4132 B := by
  have h := hp.tn
  have key : I4132 B =
      B 0 3 * i132 B 1 2 3 0 1 2 := by
    unfold I4132; simp only [p4, d4, m3, m2, i132, i213]; ring
  rw [key]
  exact (mul_nonneg (h.h1 0 3) (i132_nonneg h (by decide) (by decide) (by decide) (by decide)))

lemma I4213_tp {B : Matrix (Fin 4) (Fin 4) ℝ} (hp : TP4 B) : 0 ≤ I4213 B := by
  have h := hp.tn
  have key : I4213 B =
      B 0 3 * i213 B 1 2 3 0 1 2 := by
    unfold I4213; simp only [p4, d4, m3, m2, i132, i213]; ring
  rw [key]
  exact (mul_nonneg (h.h1 0 3) (i213_nonneg h (by decide) (by decide) (by decide) (by decide)))

lemma I3421_tp {B : Matrix (Fin 4) (Fin 4) ℝ} (hp : TP4 B) : 0 ≤ I3421 B := by
  have h := hp.tn
  have key : I3421 B =
      B 2 1 * B 3 0 * m2 B 0 1 2 3 := by
    unfold I3421; simp only [p4, d4, m3, m2, i132, i213]; ring
  rw [key]
  exact (mul_nonneg (mul_nonneg (h.h1 2 1) (h.h1 3 0)) (h.h2 0 1 2 3 (by decide) (by decide)))

lemma I4231_tp {B : Matrix (Fin 4) (Fin 4) ℝ} (hp : TP4 B) : 0 ≤ I4231 B := by
  have h := hp.tn
  have key : I4231 B =
      B 0 3 * B 3 0 * m2 B 1 2 1 2 := by
    unfold I4231; simp only [p4, d4, m3, m2, i132, i213]; ring
  rw [key]
  exact (mul_nonneg (mul_nonneg (h.h1 0 3) (h.h1 3 0)) (h.h2 1 2 1 2 (by decide) (by decide)))

lemma I4312_tp {B : Matrix (Fin 4) (Fin 4) ℝ} (hp : TP4 B) : 0 ≤ I4312 B := by
  have h := hp.tn
  have key : I4312 B =
      B 0 3 * B 1 2 * m2 B 2 3 0 1 := by
    unfold I4312; simp only [p4, d4, m3, m2, i132, i213]; ring
  rw [key]
  exact (mul_nonneg (mul_nonneg (h.h1 0 3) (h.h1 1 2)) (h.h2 2 3 0 1 (by decide) (by decide)))

lemma I4321_tp {B : Matrix (Fin 4) (Fin 4) ℝ} (hp : TP4 B) : 0 ≤ I4321 B := by
  have h := hp.tn
  have key : I4321 B =
      B 0 3 * B 1 2 * B 2 1 * B 3 0 := by
    unfold I4321; simp only [p4, d4, m3, m2, i132, i213]
  rw [key]
  exact (mul_nonneg (mul_nonneg (mul_nonneg (h.h1 0 3) (h.h1 1 2)) (h.h1 2 1)) (h.h1 3 0))

/-- `[12|ab][34|ac] ≥ [12|ac][34|ab]` on a TP matrix. -/
lemma ratioA {B : Matrix (Fin 4) (Fin 4) ℝ} (hp : TP4 B) (a b c : Fin 4) (u : a < b) (v : b < c) :
    0 ≤ m2 B 0 1 a b * m2 B 2 3 a c - m2 B 0 1 a c * m2 B 2 3 a b := by
  have h := hp.tn
  refine (mul_nonneg_iff_of_pos_left (hp.h2 0 2 a b (by decide) u)).1 ?_
  have key : m2 B 0 2 a b * (m2 B 0 1 a b * m2 B 2 3 a c - m2 B 0 1 a c * m2 B 2 3 a b) =
      B 0 a * m2 B 2 3 a b * m3 B 0 1 2 a b c + B 2 a * m2 B 0 1 a b * m3 B 0 2 3 a b c := by
    simp only [m3, m2]; ring
  rw [key]
  exact add_nonneg
    (mul_nonneg (mul_nonneg (h.h1 _ _) (h.h2 _ _ _ _ (by decide) u)) (h.h3 _ _ _ _ _ _ (by decide) (by decide) u v))
    (mul_nonneg (mul_nonneg (h.h1 _ _) (h.h2 _ _ _ _ (by decide) u)) (h.h3 _ _ _ _ _ _ (by decide) (by decide) u v))

/-- `[12|ac][34|bc] ≥ [12|bc][34|ac]` on a TP matrix. -/
lemma ratioC {B : Matrix (Fin 4) (Fin 4) ℝ} (hp : TP4 B) (a b c : Fin 4) (u : a < b) (v : b < c) :
    0 ≤ m2 B 0 1 a c * m2 B 2 3 b c - m2 B 0 1 b c * m2 B 2 3 a c := by
  have h := hp.tn
  have w := u.trans v
  refine (mul_nonneg_iff_of_pos_left (hp.h2 0 2 a c (by decide) w)).1 ?_
  have key : m2 B 0 2 a c * (m2 B 0 1 a c * m2 B 2 3 b c - m2 B 0 1 b c * m2 B 2 3 a c) =
      B 0 c * m2 B 2 3 a c * m3 B 0 1 2 a b c + B 2 c * m2 B 0 1 a c * m3 B 0 2 3 a b c := by
    simp only [m3, m2]; ring
  rw [key]
  exact add_nonneg
    (mul_nonneg (mul_nonneg (h.h1 _ _) (h.h2 _ _ _ _ (by decide) w)) (h.h3 _ _ _ _ _ _ (by decide) (by decide) u v))
    (mul_nonneg (mul_nonneg (h.h1 _ _) (h.h2 _ _ _ _ (by decide) w)) (h.h3 _ _ _ _ _ _ (by decide) (by decide) u v))

/-- `[12|ab][34|bc] ≥ [12|bc][34|ab]` on a TP matrix. -/
lemma ratioB {B : Matrix (Fin 4) (Fin 4) ℝ} (hp : TP4 B) (a b c : Fin 4) (u : a < b) (v : b < c) :
    0 ≤ m2 B 0 1 a b * m2 B 2 3 b c - m2 B 0 1 b c * m2 B 2 3 a b := by
  have h := hp.tn
  refine (mul_nonneg_iff_of_pos_left (hp.h2 0 2 a b (by decide) u)).1 ?_
  have key : m2 B 0 2 a b * (m2 B 0 1 a b * m2 B 2 3 b c - m2 B 0 1 b c * m2 B 2 3 a b) =
      B 0 b * m2 B 2 3 a b * m3 B 0 1 2 a b c + B 2 b * m2 B 0 1 a b * m3 B 0 2 3 a b c := by
    simp only [m3, m2]; ring
  rw [key]
  exact add_nonneg
    (mul_nonneg (mul_nonneg (h.h1 _ _) (h.h2 _ _ _ _ (by decide) u)) (h.h3 _ _ _ _ _ _ (by decide) (by decide) u v))
    (mul_nonneg (mul_nonneg (h.h1 _ _) (h.h2 _ _ _ _ (by decide) u)) (h.h3 _ _ _ _ _ _ (by decide) (by decide) u v))

lemma I1324_eq (B : Matrix (Fin 4) (Fin 4) ℝ) : I1324 B =
    m2 B 0 1 0 2 * m2 B 2 3 1 3 - m2 B 0 1 0 3 * m2 B 2 3 1 2 - m2 B 0 1 1 2 * m2 B 2 3 0 3
      + m2 B 0 1 1 3 * m2 B 2 3 0 2 - 2 * (m2 B 0 1 2 3 * m2 B 2 3 0 1) := by
  unfold I1324; simp only [p4, m2]; ring

/-- Plücker relation for two rows. -/
lemma plucker (B : Matrix (Fin 4) (Fin 4) ℝ) (i i' : Fin 4) :
    m2 B i i' 0 2 * m2 B i i' 1 3 = m2 B i i' 0 1 * m2 B i i' 2 3 + m2 B i i' 0 3 * m2 B i i' 1 2 := by
  simp only [m2]; ring

lemma I1324_tp {B : Matrix (Fin 4) (Fin 4) ℝ} (hp : TP4 B) : 0 ≤ I1324 B := by
  have h := hp.tn
  have x13 := hp.h2 0 1 0 2 (by decide) (by decide)
  have y13 := hp.h2 2 3 0 2 (by decide) (by decide)
  have x34 := hp.h2 0 1 2 3 (by decide) (by decide)
  have y12 := hp.h2 2 3 0 1 (by decide) (by decide)
  have r1 := ratioA hp 0 2 3 (by decide) (by decide)
  have r2 := ratioC hp 0 1 2 (by decide) (by decide)
  have r3 := ratioA hp 0 1 2 (by decide) (by decide)
  have r4 := ratioB hp 0 2 3 (by decide) (by decide)
  have p1 := plucker B 0 1
  have p2 := plucker B 2 3
  rw [I1324_eq]
  refine (mul_nonneg_iff_of_pos_left (mul_pos x13 y13)).1 ?_
  generalize m2 B 0 1 0 1 = a12 at *
  generalize m2 B 0 1 0 2 = a13 at *
  generalize m2 B 0 1 0 3 = a14 at *
  generalize m2 B 0 1 1 2 = a23 at *
  generalize m2 B 0 1 1 3 = a24 at *
  generalize m2 B 0 1 2 3 = a34 at *
  generalize m2 B 2 3 0 1 = b12 at *
  generalize m2 B 2 3 0 2 = b13 at *
  generalize m2 B 2 3 0 3 = b14 at *
  generalize m2 B 2 3 1 2 = b23 at *
  generalize m2 B 2 3 1 3 = b24 at *
  generalize m2 B 2 3 2 3 = b34 at *
  have key : a13 * b13 * (a13 * b24 - a14 * b23 - a23 * b14 + a24 * b13 - 2 * (a34 * b12)) =
      (a13 * b14 - a14 * b13) * (a13 * b23 - a23 * b13)
        + a34 * b13 * (a12 * b13 - a13 * b12) + a13 * b12 * (a13 * b34 - a34 * b13) := by
    linear_combination a13 ^ 2 * p2 + b13 ^ 2 * p1
  rw [key]
  positivity

/-! ### The immanants on TN matrices -/

lemma cont_p4 (i j k l : Fin 4) : Continuous fun B : Matrix (Fin 4) (Fin 4) ℝ => p4 B i j k l := by
  have e : ∀ i j, Continuous fun B : Matrix (Fin 4) (Fin 4) ℝ => B i j :=
    fun i j => continuous_id.matrix_elem i j
  exact (((e 0 i).mul (e 1 j)).mul (e 2 k)).mul (e 3 l)

lemma I1234_nonneg {B : Matrix (Fin 4) (Fin 4) ℝ} (h : TN3 B) (hd : 0 ≤ d4 B) : 0 ≤ I1234 B := by
  refine nonneg_of_tp (f := I1234) ?_ (fun _ => I1234_tp) h hd
  have := cont_p4
  unfold I1234; fun_prop

lemma I1243_nonneg {B : Matrix (Fin 4) (Fin 4) ℝ} (h : TN3 B) (hd : 0 ≤ d4 B) : 0 ≤ I1243 B := by
  refine nonneg_of_tp (f := I1243) ?_ (fun _ => I1243_tp) h hd
  have := cont_p4
  unfold I1243; fun_prop

lemma I1324_nonneg {B : Matrix (Fin 4) (Fin 4) ℝ} (h : TN3 B) (hd : 0 ≤ d4 B) : 0 ≤ I1324 B := by
  refine nonneg_of_tp (f := I1324) ?_ (fun _ => I1324_tp) h hd
  have := cont_p4
  unfold I1324; fun_prop

lemma I2134_nonneg {B : Matrix (Fin 4) (Fin 4) ℝ} (h : TN3 B) (hd : 0 ≤ d4 B) : 0 ≤ I2134 B := by
  refine nonneg_of_tp (f := I2134) ?_ (fun _ => I2134_tp) h hd
  have := cont_p4
  unfold I2134; fun_prop

lemma I1342_nonneg {B : Matrix (Fin 4) (Fin 4) ℝ} (h : TN3 B) (hd : 0 ≤ d4 B) : 0 ≤ I1342 B := by
  refine nonneg_of_tp (f := I1342) ?_ (fun _ => I1342_tp) h hd
  have := cont_p4
  unfold I1342; fun_prop

lemma I1423_nonneg {B : Matrix (Fin 4) (Fin 4) ℝ} (h : TN3 B) (hd : 0 ≤ d4 B) : 0 ≤ I1423 B := by
  refine nonneg_of_tp (f := I1423) ?_ (fun _ => I1423_tp) h hd
  have := cont_p4
  unfold I1423; fun_prop

lemma I2143_nonneg {B : Matrix (Fin 4) (Fin 4) ℝ} (h : TN3 B) (hd : 0 ≤ d4 B) : 0 ≤ I2143 B := by
  refine nonneg_of_tp (f := I2143) ?_ (fun _ => I2143_tp) h hd
  have := cont_p4
  unfold I2143; fun_prop

lemma I2314_nonneg {B : Matrix (Fin 4) (Fin 4) ℝ} (h : TN3 B) (hd : 0 ≤ d4 B) : 0 ≤ I2314 B := by
  refine nonneg_of_tp (f := I2314) ?_ (fun _ => I2314_tp) h hd
  have := cont_p4
  unfold I2314; fun_prop

lemma I3124_nonneg {B : Matrix (Fin 4) (Fin 4) ℝ} (h : TN3 B) (hd : 0 ≤ d4 B) : 0 ≤ I3124 B := by
  refine nonneg_of_tp (f := I3124) ?_ (fun _ => I3124_tp) h hd
  have := cont_p4
  unfold I3124; fun_prop

lemma I1432_nonneg {B : Matrix (Fin 4) (Fin 4) ℝ} (h : TN3 B) (hd : 0 ≤ d4 B) : 0 ≤ I1432 B := by
  refine nonneg_of_tp (f := I1432) ?_ (fun _ => I1432_tp) h hd
  have := cont_p4
  unfold I1432; fun_prop

lemma I2341_nonneg {B : Matrix (Fin 4) (Fin 4) ℝ} (h : TN3 B) (hd : 0 ≤ d4 B) : 0 ≤ I2341 B := by
  refine nonneg_of_tp (f := I2341) ?_ (fun _ => I2341_tp) h hd
  have := cont_p4
  unfold I2341; fun_prop

lemma I2413_nonneg {B : Matrix (Fin 4) (Fin 4) ℝ} (h : TN3 B) (hd : 0 ≤ d4 B) : 0 ≤ I2413 B := by
  refine nonneg_of_tp (f := I2413) ?_ (fun _ => I2413_tp) h hd
  have := cont_p4
  unfold I2413; fun_prop

lemma I3142_nonneg {B : Matrix (Fin 4) (Fin 4) ℝ} (h : TN3 B) (hd : 0 ≤ d4 B) : 0 ≤ I3142 B := by
  refine nonneg_of_tp (f := I3142) ?_ (fun _ => I3142_tp) h hd
  have := cont_p4
  unfold I3142; fun_prop

lemma I3214_nonneg {B : Matrix (Fin 4) (Fin 4) ℝ} (h : TN3 B) (hd : 0 ≤ d4 B) : 0 ≤ I3214 B := by
  refine nonneg_of_tp (f := I3214) ?_ (fun _ => I3214_tp) h hd
  have := cont_p4
  unfold I3214; fun_prop

lemma I4123_nonneg {B : Matrix (Fin 4) (Fin 4) ℝ} (h : TN3 B) (hd : 0 ≤ d4 B) : 0 ≤ I4123 B := by
  refine nonneg_of_tp (f := I4123) ?_ (fun _ => I4123_tp) h hd
  have := cont_p4
  unfold I4123; fun_prop

lemma I2431_nonneg {B : Matrix (Fin 4) (Fin 4) ℝ} (h : TN3 B) (hd : 0 ≤ d4 B) : 0 ≤ I2431 B := by
  refine nonneg_of_tp (f := I2431) ?_ (fun _ => I2431_tp) h hd
  have := cont_p4
  unfold I2431; fun_prop

lemma I3241_nonneg {B : Matrix (Fin 4) (Fin 4) ℝ} (h : TN3 B) (hd : 0 ≤ d4 B) : 0 ≤ I3241 B := by
  refine nonneg_of_tp (f := I3241) ?_ (fun _ => I3241_tp) h hd
  have := cont_p4
  unfold I3241; fun_prop

lemma I3412_nonneg {B : Matrix (Fin 4) (Fin 4) ℝ} (h : TN3 B) (hd : 0 ≤ d4 B) : 0 ≤ I3412 B := by
  refine nonneg_of_tp (f := I3412) ?_ (fun _ => I3412_tp) h hd
  have := cont_p4
  unfold I3412; fun_prop

lemma I4132_nonneg {B : Matrix (Fin 4) (Fin 4) ℝ} (h : TN3 B) (hd : 0 ≤ d4 B) : 0 ≤ I4132 B := by
  refine nonneg_of_tp (f := I4132) ?_ (fun _ => I4132_tp) h hd
  have := cont_p4
  unfold I4132; fun_prop

lemma I4213_nonneg {B : Matrix (Fin 4) (Fin 4) ℝ} (h : TN3 B) (hd : 0 ≤ d4 B) : 0 ≤ I4213 B := by
  refine nonneg_of_tp (f := I4213) ?_ (fun _ => I4213_tp) h hd
  have := cont_p4
  unfold I4213; fun_prop

lemma I3421_nonneg {B : Matrix (Fin 4) (Fin 4) ℝ} (h : TN3 B) (hd : 0 ≤ d4 B) : 0 ≤ I3421 B := by
  refine nonneg_of_tp (f := I3421) ?_ (fun _ => I3421_tp) h hd
  have := cont_p4
  unfold I3421; fun_prop

lemma I4231_nonneg {B : Matrix (Fin 4) (Fin 4) ℝ} (h : TN3 B) (hd : 0 ≤ d4 B) : 0 ≤ I4231 B := by
  refine nonneg_of_tp (f := I4231) ?_ (fun _ => I4231_tp) h hd
  have := cont_p4
  unfold I4231; fun_prop

lemma I4312_nonneg {B : Matrix (Fin 4) (Fin 4) ℝ} (h : TN3 B) (hd : 0 ≤ d4 B) : 0 ≤ I4312 B := by
  refine nonneg_of_tp (f := I4312) ?_ (fun _ => I4312_tp) h hd
  have := cont_p4
  unfold I4312; fun_prop

lemma I4321_nonneg {B : Matrix (Fin 4) (Fin 4) ℝ} (h : TN3 B) (hd : 0 ≤ d4 B) : 0 ≤ I4321 B := by
  refine nonneg_of_tp (f := I4321) ?_ (fun _ => I4321_tp) h hd
  have := cont_p4
  unfold I4321; fun_prop

set_option linter.unusedSimpArgs false

/-! ### The dual functionals `G_w(A) = ∑_{v ≤ w} sgn(v) P_{v,w}(1) a_v` -/

/-- `det (A[i,i',i''|j,j',j''] ∘ W)` -/
def w3 {n : ℕ} (A : Matrix (Fin n) (Fin n) ℝ) (i i' i'' j j' j'' : Fin n) : ℝ :=
  A i j * A i' j' * A i'' j'' - A i j * A i' j'' * A i'' j' - A i j' * A i' j * A i'' j''
    + A i j' * A i' j'' * A i'' j

/-- `det (A[i,i',i''|j,j',j''] ∘ Wᵀ)` -/
def w3' {n : ℕ} (A : Matrix (Fin n) (Fin n) ℝ) (i i' i'' j j' j'' : Fin n) : ℝ :=
  A i j * A i' j' * A i'' j'' - A i j * A i' j'' * A i'' j' - A i j' * A i' j * A i'' j''
    + A i j'' * A i' j * A i'' j'

def G1234 (A : Matrix (Fin 4) (Fin 4) ℝ) : ℝ :=
  p4 A 0 1 2 3

def G1243 (A : Matrix (Fin 4) (Fin 4) ℝ) : ℝ :=
  p4 A 0 1 2 3 - p4 A 0 1 3 2

def G1324 (A : Matrix (Fin 4) (Fin 4) ℝ) : ℝ :=
  p4 A 0 1 2 3 - p4 A 0 2 1 3

def G2134 (A : Matrix (Fin 4) (Fin 4) ℝ) : ℝ :=
  p4 A 0 1 2 3 - p4 A 1 0 2 3

def G1342 (A : Matrix (Fin 4) (Fin 4) ℝ) : ℝ :=
  p4 A 0 1 2 3 - p4 A 0 1 3 2 - p4 A 0 2 1 3 + p4 A 0 2 3 1

def G1423 (A : Matrix (Fin 4) (Fin 4) ℝ) : ℝ :=
  p4 A 0 1 2 3 - p4 A 0 1 3 2 - p4 A 0 2 1 3 + p4 A 0 3 1 2

def G2143 (A : Matrix (Fin 4) (Fin 4) ℝ) : ℝ :=
  p4 A 0 1 2 3 - p4 A 0 1 3 2 - p4 A 1 0 2 3 + p4 A 1 0 3 2

def G2314 (A : Matrix (Fin 4) (Fin 4) ℝ) : ℝ :=
  p4 A 0 1 2 3 - p4 A 0 2 1 3 - p4 A 1 0 2 3 + p4 A 1 2 0 3

def G3124 (A : Matrix (Fin 4) (Fin 4) ℝ) : ℝ :=
  p4 A 0 1 2 3 - p4 A 0 2 1 3 - p4 A 1 0 2 3 + p4 A 2 0 1 3

def G1432 (A : Matrix (Fin 4) (Fin 4) ℝ) : ℝ :=
  p4 A 0 1 2 3 - p4 A 0 1 3 2 - p4 A 0 2 1 3 + p4 A 0 2 3 1 + p4 A 0 3 1 2 - p4 A 0 3 2 1

def G2341 (A : Matrix (Fin 4) (Fin 4) ℝ) : ℝ :=
  p4 A 0 1 2 3 - p4 A 0 1 3 2 - p4 A 0 2 1 3 - p4 A 1 0 2 3 + p4 A 0 2 3 1 + p4 A 1 0 3 2
    + p4 A 1 2 0 3 - p4 A 1 2 3 0

def G2413 (A : Matrix (Fin 4) (Fin 4) ℝ) : ℝ :=
  p4 A 0 1 2 3 - p4 A 0 1 3 2 - p4 A 0 2 1 3 - p4 A 1 0 2 3 + p4 A 0 3 1 2 + p4 A 1 0 3 2
    + p4 A 1 2 0 3 - p4 A 1 3 0 2

def G3142 (A : Matrix (Fin 4) (Fin 4) ℝ) : ℝ :=
  p4 A 0 1 2 3 - p4 A 0 1 3 2 - p4 A 0 2 1 3 - p4 A 1 0 2 3 + p4 A 0 2 3 1 + p4 A 1 0 3 2
    + p4 A 2 0 1 3 - p4 A 2 0 3 1

def G3214 (A : Matrix (Fin 4) (Fin 4) ℝ) : ℝ :=
  p4 A 0 1 2 3 - p4 A 0 2 1 3 - p4 A 1 0 2 3 + p4 A 1 2 0 3 + p4 A 2 0 1 3 - p4 A 2 1 0 3

def G4123 (A : Matrix (Fin 4) (Fin 4) ℝ) : ℝ :=
  p4 A 0 1 2 3 - p4 A 0 1 3 2 - p4 A 0 2 1 3 - p4 A 1 0 2 3 + p4 A 0 3 1 2 + p4 A 1 0 3 2
    + p4 A 2 0 1 3 - p4 A 3 0 1 2

def G2431 (A : Matrix (Fin 4) (Fin 4) ℝ) : ℝ :=
  p4 A 0 1 2 3 - p4 A 0 1 3 2 - p4 A 0 2 1 3 - p4 A 1 0 2 3 + p4 A 0 2 3 1 + p4 A 0 3 1 2
    + p4 A 1 0 3 2 + p4 A 1 2 0 3 - p4 A 0 3 2 1 - p4 A 1 2 3 0 - p4 A 1 3 0 2 + p4 A 1 3 2 0

def G3241 (A : Matrix (Fin 4) (Fin 4) ℝ) : ℝ :=
  p4 A 0 1 2 3 - p4 A 0 1 3 2 - p4 A 0 2 1 3 - p4 A 1 0 2 3 + p4 A 0 2 3 1 + p4 A 1 0 3 2
    + p4 A 1 2 0 3 + p4 A 2 0 1 3 - p4 A 1 2 3 0 - p4 A 2 0 3 1 - p4 A 2 1 0 3 + p4 A 2 1 3 0

def G3412 (A : Matrix (Fin 4) (Fin 4) ℝ) : ℝ :=
  2 * p4 A 0 1 2 3 - p4 A 0 1 3 2 - 2 * p4 A 0 2 1 3 - p4 A 1 0 2 3 + p4 A 0 2 3 1 + p4 A 0 3 1 2
    + p4 A 1 0 3 2 + p4 A 1 2 0 3 + p4 A 2 0 1 3 - p4 A 0 3 2 1 - p4 A 1 3 0 2 - p4 A 2 0 3 1
    - p4 A 2 1 0 3 + p4 A 2 3 0 1

def G4132 (A : Matrix (Fin 4) (Fin 4) ℝ) : ℝ :=
  p4 A 0 1 2 3 - p4 A 0 1 3 2 - p4 A 0 2 1 3 - p4 A 1 0 2 3 + p4 A 0 2 3 1 + p4 A 0 3 1 2
    + p4 A 1 0 3 2 + p4 A 2 0 1 3 - p4 A 0 3 2 1 - p4 A 2 0 3 1 - p4 A 3 0 1 2 + p4 A 3 0 2 1

def G4213 (A : Matrix (Fin 4) (Fin 4) ℝ) : ℝ :=
  p4 A 0 1 2 3 - p4 A 0 1 3 2 - p4 A 0 2 1 3 - p4 A 1 0 2 3 + p4 A 0 3 1 2 + p4 A 1 0 3 2
    + p4 A 1 2 0 3 + p4 A 2 0 1 3 - p4 A 1 3 0 2 - p4 A 2 1 0 3 - p4 A 3 0 1 2 + p4 A 3 1 0 2

def G3421 (A : Matrix (Fin 4) (Fin 4) ℝ) : ℝ :=
  p4 A 0 1 2 3 - p4 A 0 1 3 2 - p4 A 0 2 1 3 - p4 A 1 0 2 3 + p4 A 0 2 3 1 + p4 A 0 3 1 2
    + p4 A 1 0 3 2 + p4 A 1 2 0 3 + p4 A 2 0 1 3 - p4 A 0 3 2 1 - p4 A 1 2 3 0 - p4 A 1 3 0 2
    - p4 A 2 0 3 1 - p4 A 2 1 0 3 + p4 A 1 3 2 0 + p4 A 2 1 3 0 + p4 A 2 3 0 1 - p4 A 2 3 1 0

def G4231 (A : Matrix (Fin 4) (Fin 4) ℝ) : ℝ :=
  2 * p4 A 0 1 2 3 - 2 * p4 A 0 1 3 2 - p4 A 0 2 1 3 - 2 * p4 A 1 0 2 3 + p4 A 0 2 3 1
    + p4 A 0 3 1 2 + 2 * p4 A 1 0 3 2 + p4 A 1 2 0 3 + p4 A 2 0 1 3 - p4 A 0 3 2 1
    - p4 A 1 2 3 0 - p4 A 1 3 0 2 - p4 A 2 0 3 1 - p4 A 2 1 0 3 - p4 A 3 0 1 2 + p4 A 1 3 2 0
    + p4 A 2 1 3 0 + p4 A 3 0 2 1 + p4 A 3 1 0 2 - p4 A 3 1 2 0

def G4312 (A : Matrix (Fin 4) (Fin 4) ℝ) : ℝ :=
  p4 A 0 1 2 3 - p4 A 0 1 3 2 - p4 A 0 2 1 3 - p4 A 1 0 2 3 + p4 A 0 2 3 1 + p4 A 0 3 1 2
    + p4 A 1 0 3 2 + p4 A 1 2 0 3 + p4 A 2 0 1 3 - p4 A 0 3 2 1 - p4 A 1 3 0 2 - p4 A 2 0 3 1
    - p4 A 2 1 0 3 - p4 A 3 0 1 2 + p4 A 2 3 0 1 + p4 A 3 0 2 1 + p4 A 3 1 0 2 - p4 A 3 2 0 1

def G4321 (A : Matrix (Fin 4) (Fin 4) ℝ) : ℝ :=
  p4 A 0 1 2 3 - p4 A 0 1 3 2 - p4 A 0 2 1 3 - p4 A 1 0 2 3 + p4 A 0 2 3 1 + p4 A 0 3 1 2
    + p4 A 1 0 3 2 + p4 A 1 2 0 3 + p4 A 2 0 1 3 - p4 A 0 3 2 1 - p4 A 1 2 3 0 - p4 A 1 3 0 2
    - p4 A 2 0 3 1 - p4 A 2 1 0 3 - p4 A 3 0 1 2 + p4 A 1 3 2 0 + p4 A 2 1 3 0 + p4 A 2 3 0 1
    + p4 A 3 0 2 1 + p4 A 3 1 0 2 - p4 A 2 3 1 0 - p4 A 3 1 2 0 - p4 A 3 2 0 1 + p4 A 3 2 1 0

/-- What the tests say about `A`. -/
structure Good (A : Matrix (Fin 4) (Fin 4) ℝ) : Prop where
  tn : TN3 A
  hd : 0 ≤ d4 A
  w : ∀ i i' i'' j j' j'', i < i' → i' < i'' → j < j' → j' < j'' → 0 ≤ w3 A i i' i'' j j' j''
  w' : ∀ i i' i'' j j' j'', i < i' → i' < i'' → j < j' → j' < j'' → 0 ≤ w3' A i i' i'' j j' j''
  g2341 : 0 ≤ G2341 A
  g4123 : 0 ≤ G4123 A
  g2413 : 0 ≤ G2413 A
  g3142 : 0 ≤ G3142 A

lemma G1234_nonneg {A : Matrix (Fin 4) (Fin 4) ℝ} (h : Good A) : 0 ≤ G1234 A := by
  have key : G1234 A =
      A 0 0 * A 1 1 * A 2 2 * A 3 3 := by
    unfold G1234 ; simp only [p4, d4, m3, m2, w3, w3']
  rw [key]
  exact (mul_nonneg (mul_nonneg (mul_nonneg (h.tn.h1 0 0) (h.tn.h1 1 1)) (h.tn.h1 2 2)) (h.tn.h1 3 3))

lemma G1243_nonneg {A : Matrix (Fin 4) (Fin 4) ℝ} (h : Good A) : 0 ≤ G1243 A := by
  have key : G1243 A =
      A 0 0 * A 1 1 * m2 A 2 3 2 3 := by
    unfold G1243 ; simp only [p4, d4, m3, m2, w3, w3']; ring
  rw [key]
  exact (mul_nonneg (mul_nonneg (h.tn.h1 0 0) (h.tn.h1 1 1)) (h.tn.h2 2 3 2 3 (by decide) (by decide)))

lemma G1324_nonneg {A : Matrix (Fin 4) (Fin 4) ℝ} (h : Good A) : 0 ≤ G1324 A := by
  have key : G1324 A =
      A 0 0 * A 3 3 * m2 A 1 2 1 2 := by
    unfold G1324 ; simp only [p4, d4, m3, m2, w3, w3']; ring
  rw [key]
  exact (mul_nonneg (mul_nonneg (h.tn.h1 0 0) (h.tn.h1 3 3)) (h.tn.h2 1 2 1 2 (by decide) (by decide)))

lemma G2134_nonneg {A : Matrix (Fin 4) (Fin 4) ℝ} (h : Good A) : 0 ≤ G2134 A := by
  have key : G2134 A =
      A 2 2 * A 3 3 * m2 A 0 1 0 1 := by
    unfold G2134 ; simp only [p4, d4, m3, m2, w3, w3']; ring
  rw [key]
  exact (mul_nonneg (mul_nonneg (h.tn.h1 2 2) (h.tn.h1 3 3)) (h.tn.h2 0 1 0 1 (by decide) (by decide)))

lemma G1342_nonneg {A : Matrix (Fin 4) (Fin 4) ℝ} (h : Good A) : 0 ≤ G1342 A := by
  have key : G1342 A =
      A 0 0 * w3 A 1 2 3 1 2 3 := by
    unfold G1342 ; simp only [p4, d4, m3, m2, w3, w3']; ring
  rw [key]
  exact (mul_nonneg (h.tn.h1 0 0) (h.w 1 2 3 1 2 3 (by decide) (by decide) (by decide) (by decide)))

lemma G1423_nonneg {A : Matrix (Fin 4) (Fin 4) ℝ} (h : Good A) : 0 ≤ G1423 A := by
  have key : G1423 A =
      A 0 0 * w3' A 1 2 3 1 2 3 := by
    unfold G1423 ; simp only [p4, d4, m3, m2, w3, w3']; ring
  rw [key]
  exact (mul_nonneg (h.tn.h1 0 0) (h.w' 1 2 3 1 2 3 (by decide) (by decide) (by decide) (by decide)))

lemma G2143_nonneg {A : Matrix (Fin 4) (Fin 4) ℝ} (h : Good A) : 0 ≤ G2143 A := by
  have key : G2143 A =
      m2 A 0 1 0 1 * m2 A 2 3 2 3 := by
    unfold G2143 ; simp only [p4, d4, m3, m2, w3, w3']; ring
  rw [key]
  exact (mul_nonneg (h.tn.h2 0 1 0 1 (by decide) (by decide)) (h.tn.h2 2 3 2 3 (by decide) (by decide)))

lemma G2314_nonneg {A : Matrix (Fin 4) (Fin 4) ℝ} (h : Good A) : 0 ≤ G2314 A := by
  have key : G2314 A =
      A 3 3 * w3 A 0 1 2 0 1 2 := by
    unfold G2314 ; simp only [p4, d4, m3, m2, w3, w3']; ring
  rw [key]
  exact (mul_nonneg (h.tn.h1 3 3) (h.w 0 1 2 0 1 2 (by decide) (by decide) (by decide) (by decide)))

lemma G3124_nonneg {A : Matrix (Fin 4) (Fin 4) ℝ} (h : Good A) : 0 ≤ G3124 A := by
  have key : G3124 A =
      A 3 3 * w3' A 0 1 2 0 1 2 := by
    unfold G3124 ; simp only [p4, d4, m3, m2, w3, w3']; ring
  rw [key]
  exact (mul_nonneg (h.tn.h1 3 3) (h.w' 0 1 2 0 1 2 (by decide) (by decide) (by decide) (by decide)))

lemma G1432_nonneg {A : Matrix (Fin 4) (Fin 4) ℝ} (h : Good A) : 0 ≤ G1432 A := by
  have key : G1432 A =
      A 0 0 * m3 A 1 2 3 1 2 3 := by
    unfold G1432 ; simp only [p4, d4, m3, m2, w3, w3']; ring
  rw [key]
  exact (mul_nonneg (h.tn.h1 0 0) (h.tn.h3 1 2 3 1 2 3 (by decide) (by decide) (by decide) (by decide)))

lemma G2341_nonneg {A : Matrix (Fin 4) (Fin 4) ℝ} (h : Good A) : 0 ≤ G2341 A := h.g2341

lemma G2413_nonneg {A : Matrix (Fin 4) (Fin 4) ℝ} (h : Good A) : 0 ≤ G2413 A := h.g2413

lemma G3142_nonneg {A : Matrix (Fin 4) (Fin 4) ℝ} (h : Good A) : 0 ≤ G3142 A := h.g3142

lemma G3214_nonneg {A : Matrix (Fin 4) (Fin 4) ℝ} (h : Good A) : 0 ≤ G3214 A := by
  have key : G3214 A =
      A 3 3 * m3 A 0 1 2 0 1 2 := by
    unfold G3214 ; simp only [p4, d4, m3, m2, w3, w3']; ring
  rw [key]
  exact (mul_nonneg (h.tn.h1 3 3) (h.tn.h3 0 1 2 0 1 2 (by decide) (by decide) (by decide) (by decide)))

lemma G4123_nonneg {A : Matrix (Fin 4) (Fin 4) ℝ} (h : Good A) : 0 ≤ G4123 A := h.g4123

lemma G2431_nonneg {A : Matrix (Fin 4) (Fin 4) ℝ} (h : Good A) : 0 ≤ G2431 A := by
  have key : G2431 A =
      G2341 A + A 1 3 * w3 A 0 2 3 0 1 2 := by
    unfold G2431 G2341; simp only [p4, d4, m3, m2, w3, w3']; ring
  rw [key]
  exact (add_nonneg h.g2341 (mul_nonneg (h.tn.h1 1 3) (h.w 0 2 3 0 1 2 (by decide) (by decide) (by decide) (by decide))))

lemma G3241_nonneg {A : Matrix (Fin 4) (Fin 4) ℝ} (h : Good A) : 0 ≤ G3241 A := by
  have key : G3241 A =
      G3142 A + m2 A 0 1 1 2 * m2 A 2 3 0 3 := by
    unfold G3241 G3142; simp only [p4, d4, m3, m2, w3, w3']; ring
  rw [key]
  exact (add_nonneg h.g3142 (mul_nonneg (h.tn.h2 0 1 1 2 (by decide) (by decide)) (h.tn.h2 2 3 0 3 (by decide) (by decide))))

lemma G3412_nonneg {A : Matrix (Fin 4) (Fin 4) ℝ} (h : Good A) : 0 ≤ G3412 A := by
  have key : G3412 A =
      A 0 0 * m3 A 1 2 3 1 2 3 + A 3 3 * m3 A 0 1 2 0 1 2 + m2 A 0 3 1 2 * m2 A 1 2 0 3 := by
    unfold G3412 ; simp only [p4, d4, m3, m2, w3, w3']; ring
  rw [key]
  exact (add_nonneg (add_nonneg (mul_nonneg (h.tn.h1 0 0) (h.tn.h3 1 2 3 1 2 3 (by decide) (by decide) (by decide) (by decide))) (mul_nonneg (h.tn.h1 3 3) (h.tn.h3 0 1 2 0 1 2 (by decide) (by decide) (by decide) (by decide)))) (mul_nonneg (h.tn.h2 0 3 1 2 (by decide) (by decide)) (h.tn.h2 1 2 0 3 (by decide) (by decide))))

lemma G4132_nonneg {A : Matrix (Fin 4) (Fin 4) ℝ} (h : Good A) : 0 ≤ G4132 A := by
  have key : G4132 A =
      G3142 A + m2 A 0 1 0 3 * m2 A 2 3 1 2 := by
    unfold G4132 G3142; simp only [p4, d4, m3, m2, w3, w3']; ring
  rw [key]
  exact (add_nonneg h.g3142 (mul_nonneg (h.tn.h2 0 1 0 3 (by decide) (by decide)) (h.tn.h2 2 3 1 2 (by decide) (by decide))))

lemma G4213_nonneg {A : Matrix (Fin 4) (Fin 4) ℝ} (h : Good A) : 0 ≤ G4213 A := by
  have key : G4213 A =
      G2413 A + m2 A 0 3 2 3 * m2 A 1 2 0 1 := by
    unfold G4213 G2413; simp only [p4, d4, m3, m2, w3, w3']; ring
  rw [key]
  exact (add_nonneg h.g2413 (mul_nonneg (h.tn.h2 0 3 2 3 (by decide) (by decide)) (h.tn.h2 1 2 0 1 (by decide) (by decide))))

lemma G3421_nonneg {A : Matrix (Fin 4) (Fin 4) ℝ} (h : Good A) : 0 ≤ G3421 A := by
  have key : G3421 A =
      d4 A + A 0 3 * m3 A 1 2 3 0 1 2 := by
    unfold G3421 ; simp only [p4, d4, m3, m2, w3, w3']; ring
  rw [key]
  exact (add_nonneg h.hd (mul_nonneg (h.tn.h1 0 3) (h.tn.h3 1 2 3 0 1 2 (by decide) (by decide) (by decide) (by decide))))

lemma G4231_nonneg {A : Matrix (Fin 4) (Fin 4) ℝ} (h : Good A) : 0 ≤ G4231 A := by
  have key : G4231 A =
      d4 A + d4 A + I1324 A := by
    unfold G4231 I1324; simp only [p4, d4, m3, m2, w3, w3']; ring
  rw [key]
  exact (add_nonneg (add_nonneg h.hd h.hd) (I1324_nonneg h.tn h.hd))

lemma G4312_nonneg {A : Matrix (Fin 4) (Fin 4) ℝ} (h : Good A) : 0 ≤ G4312 A := by
  have key : G4312 A =
      d4 A + A 3 0 * m3 A 0 1 2 1 2 3 := by
    unfold G4312 ; simp only [p4, d4, m3, m2, w3, w3']; ring
  rw [key]
  exact (add_nonneg h.hd (mul_nonneg (h.tn.h1 3 0) (h.tn.h3 0 1 2 1 2 3 (by decide) (by decide) (by decide) (by decide))))

lemma G4321_nonneg {A : Matrix (Fin 4) (Fin 4) ℝ} (h : Good A) : 0 ≤ G4321 A := by
  have key : G4321 A =
      d4 A := by
    unfold G4321 ; simp only [p4, d4, m3, m2, w3, w3']; ring
  rw [key]
  exact h.hd

lemma hadamard_d4 (A B : Matrix (Fin 4) (Fin 4) ℝ) : d4 (A ⊙ B) =
    p4 A 0 1 2 3 * p4 B 0 1 2 3 - p4 A 0 1 3 2 * p4 B 0 1 3 2 - p4 A 0 2 1 3 * p4 B 0 2 1 3
    - p4 A 1 0 2 3 * p4 B 1 0 2 3 + p4 A 0 2 3 1 * p4 B 0 2 3 1 + p4 A 0 3 1 2 * p4 B 0 3 1 2
    + p4 A 1 0 3 2 * p4 B 1 0 3 2 + p4 A 1 2 0 3 * p4 B 1 2 0 3 + p4 A 2 0 1 3 * p4 B 2 0 1 3
    - p4 A 0 3 2 1 * p4 B 0 3 2 1 - p4 A 1 2 3 0 * p4 B 1 2 3 0 - p4 A 1 3 0 2 * p4 B 1 3 0 2
    - p4 A 2 0 3 1 * p4 B 2 0 3 1 - p4 A 2 1 0 3 * p4 B 2 1 0 3 - p4 A 3 0 1 2 * p4 B 3 0 1 2
    + p4 A 1 3 2 0 * p4 B 1 3 2 0 + p4 A 2 1 3 0 * p4 B 2 1 3 0 + p4 A 2 3 0 1 * p4 B 2 3 0 1
    + p4 A 3 0 2 1 * p4 B 3 0 2 1 + p4 A 3 1 0 2 * p4 B 3 1 0 2 - p4 A 2 3 1 0 * p4 B 2 3 1 0
    - p4 A 3 1 2 0 * p4 B 3 1 2 0 - p4 A 3 2 0 1 * p4 B 3 2 0 1 + p4 A 3 2 1 0 * p4 B 3 2 1 0 := by
  simp only [d4, m3, p4, hadamard_apply]; ring

/-- `det (A ∘ B) = ∑_w Imm_w(B) G_w(A)` -/
lemma kl_identity (A B : Matrix (Fin 4) (Fin 4) ℝ) : d4 (A ⊙ B) =
    I1234 B * G1234 A + I1243 B * G1243 A + I1324 B * G1324 A + I2134 B * G2134 A
    + I1342 B * G1342 A + I1423 B * G1423 A + I2143 B * G2143 A + I2314 B * G2314 A
    + I3124 B * G3124 A + I1432 B * G1432 A + I2341 B * G2341 A + I2413 B * G2413 A
    + I3142 B * G3142 A + I3214 B * G3214 A + I4123 B * G4123 A + I2431 B * G2431 A
    + I3241 B * G3241 A + I3412 B * G3412 A + I4132 B * G4132 A + I4213 B * G4213 A
    + I3421 B * G3421 A + I4231 B * G4231 A + I4312 B * G4312 A + I4321 B * G4321 A := by
  rw [hadamard_d4]
  unfold I1234 I1243 I1324 I2134 I1342 I1423 I2143 I2314 I3124 I1432 I2341 I2413 I3142 I3214 I4123 I2431 I3241 I3412 I4132 I4213 I3421 I4231 I4312 I4321
    G1234 G1243 G1324 G2134 G1342 G1423 G2143 G2314 G3124 G1432 G2341 G2413 G3142 G3214 G4123 G2431 G3241 G3412 G4132 G4213 G3421 G4231 G4312 G4321
  ring

lemma hadamard_d4_nonneg {A B : Matrix (Fin 4) (Fin 4) ℝ} (h : Good A) (hB : TN3 B) (hd : 0 ≤ d4 B) :
    0 ≤ d4 (A ⊙ B) := by
  rw [kl_identity]
  have x1234 := mul_nonneg (I1234_nonneg hB hd) (G1234_nonneg h)
  have x1243 := mul_nonneg (I1243_nonneg hB hd) (G1243_nonneg h)
  have x1324 := mul_nonneg (I1324_nonneg hB hd) (G1324_nonneg h)
  have x2134 := mul_nonneg (I2134_nonneg hB hd) (G2134_nonneg h)
  have x1342 := mul_nonneg (I1342_nonneg hB hd) (G1342_nonneg h)
  have x1423 := mul_nonneg (I1423_nonneg hB hd) (G1423_nonneg h)
  have x2143 := mul_nonneg (I2143_nonneg hB hd) (G2143_nonneg h)
  have x2314 := mul_nonneg (I2314_nonneg hB hd) (G2314_nonneg h)
  have x3124 := mul_nonneg (I3124_nonneg hB hd) (G3124_nonneg h)
  have x1432 := mul_nonneg (I1432_nonneg hB hd) (G1432_nonneg h)
  have x2341 := mul_nonneg (I2341_nonneg hB hd) (G2341_nonneg h)
  have x2413 := mul_nonneg (I2413_nonneg hB hd) (G2413_nonneg h)
  have x3142 := mul_nonneg (I3142_nonneg hB hd) (G3142_nonneg h)
  have x3214 := mul_nonneg (I3214_nonneg hB hd) (G3214_nonneg h)
  have x4123 := mul_nonneg (I4123_nonneg hB hd) (G4123_nonneg h)
  have x2431 := mul_nonneg (I2431_nonneg hB hd) (G2431_nonneg h)
  have x3241 := mul_nonneg (I3241_nonneg hB hd) (G3241_nonneg h)
  have x3412 := mul_nonneg (I3412_nonneg hB hd) (G3412_nonneg h)
  have x4132 := mul_nonneg (I4132_nonneg hB hd) (G4132_nonneg h)
  have x4213 := mul_nonneg (I4213_nonneg hB hd) (G4213_nonneg h)
  have x3421 := mul_nonneg (I3421_nonneg hB hd) (G3421_nonneg h)
  have x4231 := mul_nonneg (I4231_nonneg hB hd) (G4231_nonneg h)
  have x4312 := mul_nonneg (I4312_nonneg hB hd) (G4312_nonneg h)
  have x4321 := mul_nonneg (I4321_nonneg hB hd) (G4321_nonneg h)
  linarith [x1234, x1243, x1324, x2134, x1342, x1423, x2143, x2314, x3124, x1432, x2341, x2413, x3142, x3214, x4123, x2431, x3241, x3412, x4132, x4213, x3421, x4231, x4312, x4321]

/-! ### 3x3 minors of a Hadamard product -/

lemma hadamard_m2_nonneg {n : ℕ} {A B : Matrix (Fin n) (Fin n) ℝ} (hA : TN3 A) (hB : TN3 B)
    {i i' j j' : Fin n} (a : i < i') (b : j < j') : 0 ≤ m2 (A ⊙ B) i i' j j' := by
  have key : m2 (A ⊙ B) i i' j j' =
      m2 A i i' j j' * (B i j * B i' j') + A i j' * A i' j * m2 B i i' j j' := by
    simp only [m2, hadamard_apply]; ring
  rw [key]
  exact add_nonneg (mul_nonneg (hA.h2 _ _ _ _ a b) (mul_nonneg (hB.h1 _ _) (hB.h1 _ _)))
    (mul_nonneg (mul_nonneg (hA.h1 _ _) (hA.h1 _ _)) (hB.h2 _ _ _ _ a b))

lemma hadamard_m3_nonneg {n : ℕ} {A B : Matrix (Fin n) (Fin n) ℝ} (hA : TN3 A) (hB : TN3 B)
    {i i' i'' j j' j'' : Fin n} (a : i < i') (a' : i' < i'') (b : j < j') (b' : j' < j'')
    (w : 0 ≤ w3 A i i' i'' j j' j'') (w' : 0 ≤ w3' A i i' i'' j j' j'') :
    0 ≤ m3 (A ⊙ B) i i' i'' j j' j'' := by
  have key : m3 (A ⊙ B) i i' i'' j j' j'' =
      m3 B i i' i'' j j' j'' * (A i j * A i' j' * A i'' j'')
      + i132 B i i' i'' j j' j'' * (A i j * m2 A i' i'' j' j'')
      + i213 B i i' i'' j j' j'' * (A i'' j'' * m2 A i i' j j')
      + B i'' j * m2 B i i' j' j'' * w3 A i i' i'' j j' j''
      + B i j'' * m2 B i' i'' j j' * w3' A i i' i'' j j' j''
      + B i j'' * B i' j' * B i'' j * m3 A i i' i'' j j' j'' := by
    simp only [m2, m3, i132, i213, w3, w3', hadamard_apply]; ring
  rw [key]
  have A1 := hA.h1
  have B1 := hB.h1
  have t1 := mul_nonneg (hB.h3 _ _ _ _ _ _ a a' b b') (mul_nonneg (mul_nonneg (A1 i j) (A1 i' j')) (A1 i'' j''))
  have t2 := mul_nonneg (i132_nonneg hB a a' b b') (mul_nonneg (A1 i j) (hA.h2 _ _ _ _ a' b'))
  have t3 := mul_nonneg (i213_nonneg hB a a' b b') (mul_nonneg (A1 i'' j'') (hA.h2 _ _ _ _ a b))
  have t4 := mul_nonneg (mul_nonneg (B1 i'' j) (hB.h2 _ _ _ _ a b')) w
  have t5 := mul_nonneg (mul_nonneg (B1 i j'') (hB.h2 _ _ _ _ a' b)) w'
  have t6 := mul_nonneg (mul_nonneg (mul_nonneg (B1 i j'') (B1 i' j')) (B1 i'' j)) (hA.h3 _ _ _ _ _ _ a a' b b')
  linarith

lemma hadamard_tn3 {n : ℕ} {A B : Matrix (Fin n) (Fin n) ℝ} (hA : TN3 A) (hB : TN3 B)
    (w : ∀ i i' i'' j j' j'', i < i' → i' < i'' → j < j' → j' < j'' → 0 ≤ w3 A i i' i'' j j' j'')
    (w' : ∀ i i' i'' j j' j'', i < i' → i' < i'' → j < j' → j' < j'' → 0 ≤ w3' A i i' i'' j j' j'') :
    TN3 (A ⊙ B) where
  h1 _ _ := mul_nonneg (hA.h1 _ _) (hB.h1 _ _)
  h2 _ _ _ _ a b := hadamard_m2_nonneg hA hB a b
  h3 _ _ _ _ _ _ a a' b b' :=
    hadamard_m3_nonneg hA hB a a' b b' (w _ _ _ _ _ _ a a' b b') (w' _ _ _ _ _ _ a a' b b')

/-! ### The test matrices are totally nonnegative (integer check) -/

def WZ : Fin 3 → Fin 3 → ℤ := !![1, 1, 0; 1, 1, 1; 1, 1, 1]
def VZ : Fin 6 → Fin 4 → Fin 4 → ℤ :=
  ![(!![1, 1, 0, 0; 1, 1, 1, 1; 1, 1, 1, 1; 1, 1, 1, 1] : Matrix (Fin 4) (Fin 4) ℤ),
    (!![1, 1, 1, 0; 1, 1, 1, 1; 1, 1, 1, 1; 1, 1, 1, 1] : Matrix (Fin 4) (Fin 4) ℤ),
    (!![1, 1, 1, 0; 1, 1, 1, 0; 1, 1, 1, 1; 1, 1, 1, 1] : Matrix (Fin 4) (Fin 4) ℤ),
    (!![1, 1, 0, 0; 1, 1, 1, 0; 1, 1, 1, 1; 1, 1, 1, 1] : Matrix (Fin 4) (Fin 4) ℤ),
    (!![1, 1, 0, 0; 1, 1, 1, 1; 1, 1, 1, 1; 0, 0, 1, 1] : Matrix (Fin 4) (Fin 4) ℤ),
    (!![1, 1, 0, 0; 1, 1, 0, 0; 1, 1, 1, 1; 1, 1, 1, 1] : Matrix (Fin 4) (Fin 4) ℤ)]

lemma W_eq (i j) : W i j = (WZ i j : ℝ) := by
  fin_cases i <;> fin_cases j <;> simp [W, WZ]
lemma V_eq (k i j) : V k i j = (VZ k i j : ℝ) := by
  fin_cases k <;> fin_cases i <;> fin_cases j <;> simp [V, VZ]

/-- 2x2 and 3x3 minors over ℤ -/
def z2 {n : ℕ} (B : Fin n → Fin n → ℤ) (i i' j j' : Fin n) : ℤ :=
  B i j * B i' j' - B i j' * B i' j
def z3 {n : ℕ} (B : Fin n → Fin n → ℤ) (i i' i'' j j' j'' : Fin n) : ℤ :=
  B i j * z2 B i' i'' j' j'' - B i j' * z2 B i' i'' j j'' + B i j'' * z2 B i' i'' j j'

lemma tn3_of_int {n : ℕ} {B : Matrix (Fin n) (Fin n) ℝ} {C : Fin n → Fin n → ℤ}
    (h : ∀ i j, B i j = (C i j : ℝ)) (c1 : ∀ i j, 0 ≤ C i j)
    (c2 : ∀ i i' : Fin n, i < i' → ∀ j j' : Fin n, j < j' → 0 ≤ z2 C i i' j j')
    (c3 : ∀ i i' : Fin n, i < i' → ∀ i'', i' < i'' → ∀ j j' : Fin n, j < j' → ∀ j'', j' < j'' →
      0 ≤ z3 C i i' i'' j j' j'') : TN3 B where
  h1 i j := by rw [h]; exact_mod_cast c1 i j
  h2 i i' j j' a b := by
    have := c2 i i' a j j' b
    have e : m2 B i i' j j' = (z2 C i i' j j' : ℝ) := by simp only [m2, z2, h]; push_cast; ring
    rw [e]; exact_mod_cast this
  h3 i i' i'' j j' j'' a a' b b' := by
    have := c3 i i' a i'' a' j j' b j'' b'
    have e : m3 B i i' i'' j j' j'' = (z3 C i i' i'' j j' j'' : ℝ) := by
      simp only [m3, z3, z2, h]; push_cast; ring
    rw [e]; exact_mod_cast this

lemma W_tn : W.IsTotallyNonneg :=
  (isTN3_iff W).2 (tn3_of_int W_eq (by decide) (by decide) (by decide))

lemma V_tn (k : Fin 6) : (V k).IsTotallyNonneg := by
  refine (isTN4_iff _).2 ⟨tn3_of_int (V_eq k) ?_ ?_ ?_, ?_⟩
  · revert k; decide
  · revert k; decide
  · revert k; decide +kernel
  · fin_cases k <;> simp [d4, m3, V]

/-- All conditions of the sharper form. -/
def Cond (A : Matrix (Fin 4) (Fin 4) ℝ) : Prop :=
  (∀ r c : Fin 3 → Fin 4, StrictMono r → StrictMono c →
    (A.submatrix r c ⊙ W).IsTotallyNonneg ∧ (A.submatrix r c ⊙ Wᵀ).IsTotallyNonneg) ∧
  0 ≤ (A ⊙ S2341).det ∧ 0 ≤ (A ⊙ S4123).det ∧ 0 ≤ (A ⊙ S2413).det ∧ 0 ≤ (A ⊙ S3142).det

def Tests (A : Matrix (Fin 4) (Fin 4) ℝ) : Prop :=
  ∀ i : Fin 6, (A ⊙ V i).IsTotallyNonneg ∧ (A ⊙ (V i)ᵀ).IsTotallyNonneg

lemma w3_eq (M : Matrix (Fin 3) (Fin 3) ℝ) : m3 (M ⊙ W) 0 1 2 0 1 2 = w3 M 0 1 2 0 1 2 := by
  simp [m3, w3, W]

lemma w3'_eq (M : Matrix (Fin 3) (Fin 3) ℝ) : m3 (M ⊙ Wᵀ) 0 1 2 0 1 2 = w3' M 0 1 2 0 1 2 := by
  simp [m3, w3', W]

lemma good_of_cond {A : Matrix (Fin 4) (Fin 4) ℝ} (hA : A.IsTotallyNonneg) (h : Cond A) : Good A := by
  obtain ⟨h3, a, b, c, d⟩ := h
  have hA' := (isTN4_iff A).1 hA
  refine ⟨hA'.1, hA'.2, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · intro i i' i'' j j' j'' p p' q q'
    have := (tn3_of (h3 _ _ (strictMono_vec3 p p') (strictMono_vec3 q q')).1).h3 0 1 2 0 1 2
      (by decide) (by decide) (by decide) (by decide)
    rw [w3_eq] at this
    simpa [w3] using this
  · intro i i' i'' j j' j'' p p' q q'
    have := (tn3_of (h3 _ _ (strictMono_vec3 p p') (strictMono_vec3 q q')).2).h3 0 1 2 0 1 2
      (by decide) (by decide) (by decide) (by decide)
    rw [w3'_eq] at this
    simpa [w3'] using this
  · have e : (A ⊙ S2341).det = G2341 A := by
      rw [det4]; simp [d4, m3, S2341, G2341, p4]; ring
    rwa [e] at a
  · have e : (A ⊙ S4123).det = G4123 A := by
      rw [det4]; simp [d4, m3, S4123, G4123, p4]; ring
    rwa [e] at b
  · have e : (A ⊙ S2413).det = G2413 A := by
      rw [det4]; simp [d4, m3, S2413, G2413, p4]; ring
    rwa [e] at c
  · have e : (A ⊙ S3142).det = G3142 A := by
      rw [det4]; simp [d4, m3, S3142, G3142, p4]; ring
    rwa [e] at d

lemma core_of_good {A : Matrix (Fin 4) (Fin 4) ℝ} (hA : A.IsTotallyNonneg) (h : Good A) :
    InHadamardCore A := by
  refine ⟨hA, fun B hB => ?_⟩
  obtain ⟨b, hd⟩ := (isTN4_iff B).1 hB
  exact (isTN4_iff _).2 ⟨hadamard_tn3 h.tn b h.w h.w', hadamard_d4_nonneg h b hd⟩

lemma tests_of_core {A : Matrix (Fin 4) (Fin 4) ℝ} (h : InHadamardCore A) : Tests A :=
  fun i => ⟨h.2 _ (V_tn i), h.2 _ (V_tn i).transpose⟩

lemma exists_omit : ∀ x y z : Fin 4, x < y → y < z →
    ∃ a : Fin 4, x = a.succAbove 0 ∧ y = a.succAbove 1 ∧ z = a.succAbove 2 := by decide

lemma strictMono_omit {r : Fin 3 → Fin 4} (hr : StrictMono r) : ∃ a : Fin 4, r = a.succAbove := by
  obtain ⟨a, h0, h1, h2⟩ := exists_omit (r 0) (r 1) (r 2) (hr (by decide)) (hr (by decide))
  refine ⟨a, funext fun i => ?_⟩
  fin_cases i <;> assumption

/-- Each 3x3 submatrix position of some `Vᵢ` or `Vᵢᵀ` is `W`. -/
lemma exists_test_int : ∀ a b : Fin 4, ∃ k : Fin 6,
    (∀ i j : Fin 3, VZ k (a.succAbove i) (b.succAbove j) = WZ i j) ∨
    (∀ i j : Fin 3, VZ k (b.succAbove j) (a.succAbove i) = WZ i j) := by decide +kernel

lemma cond_of_tests {A : Matrix (Fin 4) (Fin 4) ℝ} (h : Tests A) : Cond A := by
  refine ⟨fun r c hr hc => ⟨?_, ?_⟩, ?_, ?_, ?_, ?_⟩
  · obtain ⟨a, rfl⟩ := strictMono_omit hr
    obtain ⟨b, rfl⟩ := strictMono_omit hc
    obtain ⟨k, hk | hk⟩ := exists_test_int a b
    · convert (h k).1.submatrix hr hc using 1
      ext i j; simp [V_eq, W_eq, hk]
    · convert (h k).2.submatrix hr hc using 1
      ext i j; simp [V_eq, W_eq, hk]
  · obtain ⟨a, rfl⟩ := strictMono_omit hr
    obtain ⟨b, rfl⟩ := strictMono_omit hc
    obtain ⟨k, hk | hk⟩ := exists_test_int b a
    · convert (h k).2.submatrix hr hc using 1
      ext i j; simp [V_eq, W_eq, hk]
    · convert (h k).1.submatrix hr hc using 1
      ext i j; simp [V_eq, W_eq, hk]
  · have e : S2341 = V 3 := rfl
    rw [e]; simpa using (h 3).1 strictMono_id strictMono_id
  · have e : S4123 = (V 3)ᵀ := by ext i j; fin_cases i <;> fin_cases j <;> simp [S4123, V]
    rw [e]; simpa using (h 3).2 strictMono_id strictMono_id
  · have e : S2413 = V 4 := rfl
    rw [e]; simpa using (h 4).1 strictMono_id strictMono_id
  · have e : S3142 = (V 4)ᵀ := by ext i j; fin_cases i <;> fin_cases j <;> simp [S3142, V]
    rw [e]; simpa using (h 4).2 strictMono_id strictMono_id

end HC

/-! ### Main theorems -/

/-- **Conjecture 6.1 of Crans, Fallat and Johnson (2001).** A totally nonnegative 4x4 matrix `A` is in
the Hadamard core if and only if `A ∘ Vᵢ` and `A ∘ Vᵢᵀ` are totally nonnegative for `i = 1, …, 6`. -/
theorem cfj_conjecture_6_1 (A : Matrix (Fin 4) (Fin 4) ℝ) (hA : A.IsTotallyNonneg) :
    InHadamardCore A ↔
      ∀ i : Fin 6, (A ⊙ V i).IsTotallyNonneg ∧ (A ⊙ (V i)ᵀ).IsTotallyNonneg :=
  ⟨HC.tests_of_core, fun h => HC.core_of_good hA (HC.good_of_cond hA (HC.cond_of_tests h))⟩

/-- **Sharper form.** A totally nonnegative 4x4 matrix `A` is in the Hadamard core if and only if every
3x3 submatrix passes the tests `W` and `Wᵀ` and the four determinants with the hull matrices of
2341, 4123, 2413 and 3142 are nonnegative. -/
theorem hadamardCore_four_iff (A : Matrix (Fin 4) (Fin 4) ℝ) (hA : A.IsTotallyNonneg) :
    InHadamardCore A ↔
      (∀ r c : Fin 3 → Fin 4, StrictMono r → StrictMono c →
        (A.submatrix r c ⊙ W).IsTotallyNonneg ∧ (A.submatrix r c ⊙ Wᵀ).IsTotallyNonneg) ∧
      0 ≤ (A ⊙ S2341).det ∧ 0 ≤ (A ⊙ S4123).det ∧ 0 ≤ (A ⊙ S2413).det ∧ 0 ≤ (A ⊙ S3142).det :=
  ⟨fun h => HC.cond_of_tests (HC.tests_of_core h), fun h => HC.core_of_good hA (HC.good_of_cond hA h)⟩

/-- **Theorem 3.4 of Crans, Fallat and Johnson (2001).** A totally nonnegative 3x3 matrix `A` is in the
Hadamard core if and only if `A ∘ W` and `A ∘ Wᵀ` are totally nonnegative. -/
theorem cfj_theorem_3_4 (A : Matrix (Fin 3) (Fin 3) ℝ) (hA : A.IsTotallyNonneg) :
    InHadamardCore A ↔ (A ⊙ W).IsTotallyNonneg ∧ (A ⊙ Wᵀ).IsTotallyNonneg := by
  refine ⟨fun h => ⟨h.2 _ HC.W_tn, h.2 _ HC.W_tn.transpose⟩, fun h => ⟨hA, fun B hB => ?_⟩⟩
  have w := (HC.tn3_of h.1).h3 0 1 2 0 1 2 (by decide) (by decide) (by decide) (by decide)
  have w' := (HC.tn3_of h.2).h3 0 1 2 0 1 2 (by decide) (by decide) (by decide) (by decide)
  rw [HC.w3_eq] at w
  rw [HC.w3'_eq] at w'
  have u : ∀ x y z : Fin 3, x < y → y < z → x = 0 ∧ y = 1 ∧ z = 2 := by decide
  refine (HC.isTN3_iff _).2 (HC.hadamard_tn3 (HC.tn3_of hA) (HC.tn3_of hB) ?_ ?_)
  · intro i i' i'' j j' j'' a a' b b'
    obtain ⟨rfl, rfl, rfl⟩ := u _ _ _ a a'
    obtain ⟨rfl, rfl, rfl⟩ := u _ _ _ b b'
    exact w
  · intro i i' i'' j j' j'' a a' b b'
    obtain ⟨rfl, rfl, rfl⟩ := u _ _ _ a a'
    obtain ⟨rfl, rfl, rfl⟩ := u _ _ _ b b'
    exact w'

#print axioms cfj_conjecture_6_1
#print axioms hadamardCore_four_iff
#print axioms cfj_theorem_3_4
