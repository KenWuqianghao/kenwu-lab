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

/-- Every `L ∈ [1/2, 1]` is the limit of `r(n)/C(n)` for a recurrent binary sequence that is not
eventually periodic. -/
theorem every_limit (L : ℝ) (h1 : 1 / 2 ≤ L) (h2 : L ≤ 1) : ∃ x : ℕ → Bool,
    Recurrent x ∧ ¬ EventuallyPeriodic x ∧
      Tendsto (fun n => (reflComplexity x n : ℝ) / complexity x n) atTop (𝓝 L) := by sorry

theorem tri_not_eventuallyPeriodic : ¬ EventuallyPeriodic tri := by sorry

/-- `C(n) = ⌊(n+1)²/4⌋ + 2` for `n ≥ 2`. -/
theorem complexity_tri {n : ℕ} (hn : 2 ≤ n) : complexity tri n = (n + 1) ^ 2 / 4 + 2 := by sorry

/-- `r(n) = ⌊(n² + 2n + 15)/6⌋` for `n ≥ 2`. -/
theorem reflComplexity_tri {n : ℕ} (hn : 2 ≤ n) :
    reflComplexity tri n = (n ^ 2 + 2 * n + 15) / 6 := by sorry

/-- For the characteristic sequence of the triangular numbers, `r(n)/C(n) → 2/3`. -/
theorem tri_ratio_tendsto :
    Tendsto (fun n => (reflComplexity tri n : ℝ) / complexity tri n) atTop (𝓝 (2 / 3)) := by sorry

/-- Conjecture 35 is false. The sequence `tri` is a counterexample. -/
theorem not_conjecture35 : ¬ Conjecture35 := by sorry

end ReflectionComplexity
