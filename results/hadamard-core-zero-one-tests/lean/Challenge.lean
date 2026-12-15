import Mathlib

/-!
# The Hadamard core of the 4x4 totally nonnegative matrices

Source: A. S. Crans, S. M. Fallat, C. R. Johnson, *The Hadamard core of the totally nonnegative
matrices*, Linear Algebra Appl. 328 (2001) 203-222. `cfj_conjecture_6_1` is Conjecture 6.1 of that paper.

`Matrix.IsTotallyNonneg` is the definition of Mathlib: for every `n` and all strictly increasing
`rows cols : Fin n → ι`, `0 ≤ (M.submatrix rows cols).det`. `A ⊙ B` is `Matrix.hadamard A B`.
-/

open Matrix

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

/-- **Conjecture 6.1 of Crans, Fallat and Johnson (2001).** A totally nonnegative 4x4 matrix `A` is in
the Hadamard core if and only if `A ∘ Vᵢ` and `A ∘ Vᵢᵀ` are totally nonnegative for `i = 1, …, 6`. -/
theorem cfj_conjecture_6_1 (A : Matrix (Fin 4) (Fin 4) ℝ) (hA : A.IsTotallyNonneg) :
    InHadamardCore A ↔
      ∀ i : Fin 6, (A ⊙ V i).IsTotallyNonneg ∧ (A ⊙ (V i)ᵀ).IsTotallyNonneg := by sorry

/-- **Sharper form.** A totally nonnegative 4x4 matrix `A` is in the Hadamard core if and only if every
3x3 submatrix passes the tests `W` and `Wᵀ` and the four determinants with the hull matrices of
2341, 4123, 2413 and 3142 are nonnegative. -/
theorem hadamardCore_four_iff (A : Matrix (Fin 4) (Fin 4) ℝ) (hA : A.IsTotallyNonneg) :
    InHadamardCore A ↔
      (∀ r c : Fin 3 → Fin 4, StrictMono r → StrictMono c →
        (A.submatrix r c ⊙ W).IsTotallyNonneg ∧ (A.submatrix r c ⊙ Wᵀ).IsTotallyNonneg) ∧
      0 ≤ (A ⊙ S2341).det ∧ 0 ≤ (A ⊙ S4123).det ∧ 0 ≤ (A ⊙ S2413).det ∧ 0 ≤ (A ⊙ S3142).det := by sorry

/-- **Theorem 3.4 of Crans, Fallat and Johnson (2001).** A totally nonnegative 3x3 matrix `A` is in the
Hadamard core if and only if `A ∘ W` and `A ∘ Wᵀ` are totally nonnegative. -/
theorem cfj_theorem_3_4 (A : Matrix (Fin 3) (Fin 3) ℝ) (hA : A.IsTotallyNonneg) :
    InHadamardCore A ↔ (A ⊙ W).IsTotallyNonneg ∧ (A ⊙ Wᵀ).IsTotallyNonneg := by sorry
