import Mathlib

open Finset

namespace HalfIntegralCLP

/-- An instance of the restricted assignment problem with `n` jobs and `m` machines. Job `j`
has processing time `p j ∈ ℕ₊` on each machine in `M j` and `∞` on the other machines. -/
structure RAInstance (n m : ℕ) where
  p : Fin n → ℕ
  M : Fin n → Finset (Fin m)
  p_pos : ∀ j, 0 < p j

variable {n m : ℕ}

/-- The jobs with finite processing time on machine `i`. -/
def allowedJobs (P : RAInstance n m) (i : Fin m) : Finset (Fin n) :=
  univ.filter (fun j => i ∈ P.M j)

/-- The load `∑_{j ∈ C} p_j` of a set of jobs. -/
def load (P : RAInstance n m) (C : Finset (Fin n)) : ℕ :=
  ∑ j ∈ C, P.p j

/-- `𝒞_i(P,T)` (eq. 8 of the source): the sets `C ⊆ [n]` with `∑_{j∈C} p_{j,i} ≤ T`. A set with
a job that is not allowed on `i` has infinite load, so `C` is a subset of `allowedJobs P i`. -/
def configs (P : RAInstance n m) (i : Fin m) (T : ℤ) : Finset (Finset (Fin n)) :=
  (allowedJobs P i).powerset.filter (fun C => (load P C : ℤ) ≤ T)

/-- `x ∈ CLP(P,T)` (eqs. 9a-9c of the source). Only the entries `x i C` with `C ∈ 𝒞_i(P,T)`
are coordinates of the point; the other values of the function `x` are not used. -/
def InCLP (P : RAInstance n m) (T : ℤ) (x : Fin m → Finset (Fin n) → ℝ) : Prop :=
  (∀ i, ∑ C ∈ configs P i T, x i C = 1) ∧
  (∀ j, ∑ i, ∑ C ∈ (configs P i T).filter (fun C => j ∈ C), x i C = 1) ∧
  (∀ i, ∀ C ∈ configs P i T, 0 ≤ x i C)

/-- `CLP(P,T)` is feasible (nonempty). -/
def CLPFeasible (P : RAInstance n m) (T : ℤ) : Prop :=
  ∃ x, InCLP P T x

/-- Every entry `x_{i,C}` with `C ∈ 𝒞_i(P,T)` is `0`, `1/2` or `1`. -/
def IsHalfIntegral (P : RAInstance n m) (T : ℤ) (x : Fin m → Finset (Fin n) → ℝ) : Prop :=
  ∀ i, ∀ C ∈ configs P i T, x i C = 0 ∨ x i C = 1 / 2 ∨ x i C = 1

/-- Conjecture 10 of arXiv:2609.19967: for every instance `P`, if `T = LP(P)` is the smallest
integer with `CLP(P,T)` feasible, then `CLP(P,T)` has a half-integral point. -/
def Conjecture10 : Prop :=
  ∀ (n m : ℕ) (P : RAInstance n m) (T : ℤ), IsLeast {T : ℤ | CLPFeasible P T} T →
    ∃ x, InCLP P T x ∧ IsHalfIntegral P T x

/-- Every entry `x_{i,C}` with `C ∈ 𝒞_i(P,T)` is an integer multiple of `1/d`. -/
def IsFractionIntegral (P : RAInstance n m) (T : ℤ) (d : ℕ) (x : Fin m → Finset (Fin n) → ℝ) :
    Prop :=
  ∀ i, ∀ C ∈ configs P i T, ∃ z : ℤ, (d : ℝ) * x i C = z

/-- The machines that process a part of job `j` in the point `x`. -/
def machinesUsed (P : RAInstance n m) (T : ℤ) (x : Fin m → Finset (Fin n) → ℝ) (j : Fin n) :
    Set (Fin m) :=
  {i | ∃ C ∈ configs P i T, j ∈ C ∧ x i C ≠ 0}

/-- Weighted double counting: for a point `x` of CLP(P,T) and job weights `w`,
`∑_i ∑_C x_{i,C} · w(C) = ∑_j w_j`. -/
theorem weighted_count (P : RAInstance n m) (T : ℤ) (x : Fin m → Finset (Fin n) → ℝ)
    (hx : InCLP P T x) (w : Fin n → ℝ) :
    ∑ i, ∑ C ∈ configs P i T, x i C * ∑ j ∈ C, w j = ∑ j, w j := by
  have h1 : ∀ i, ∑ C ∈ configs P i T, x i C * ∑ j ∈ C, w j
      = ∑ j, w j * ∑ C ∈ (configs P i T).filter (fun C => j ∈ C), x i C := by
    intro i
    calc ∑ C ∈ configs P i T, x i C * ∑ j ∈ C, w j
        = ∑ C ∈ configs P i T, ∑ j, (if j ∈ C then w j * x i C else 0) := by
          refine Finset.sum_congr rfl (fun C _ => ?_)
          rw [Finset.mul_sum, ← Finset.sum_filter]
          refine Finset.sum_congr (by ext j; simp) (fun j _ => by ring)
      _ = ∑ j, ∑ C ∈ configs P i T, (if j ∈ C then w j * x i C else 0) := Finset.sum_comm
      _ = ∑ j, w j * ∑ C ∈ (configs P i T).filter (fun C => j ∈ C), x i C := by
          refine Finset.sum_congr rfl (fun j _ => ?_)
          rw [Finset.sum_filter, Finset.mul_sum]
          refine Finset.sum_congr rfl (fun C _ => ?_)
          split_ifs <;> simp
  rw [Finset.sum_congr rfl (fun i _ => h1 i), Finset.sum_comm]
  refine Finset.sum_congr rfl (fun j _ => ?_)
  rw [← Finset.mul_sum, hx.2.1 j, mul_one]

/-- Volume bound: `∑_i ∑_C x_{i,C} · p(C) ≤ m · T`. -/
theorem volume_le (P : RAInstance n m) (T : ℤ) (x : Fin m → Finset (Fin n) → ℝ)
    (hx : InCLP P T x) :
    ∑ i, ∑ C ∈ configs P i T, x i C * ((load P C : ℕ) : ℝ) ≤ m * (T : ℝ) := by
  have : ∀ i, ∑ C ∈ configs P i T, x i C * ((load P C : ℕ) : ℝ) ≤ (T : ℝ) := by
    intro i
    calc ∑ C ∈ configs P i T, x i C * ((load P C : ℕ) : ℝ)
        ≤ ∑ C ∈ configs P i T, x i C * (T : ℝ) := by
          refine Finset.sum_le_sum (fun C hC => ?_)
          refine mul_le_mul_of_nonneg_left ?_ (hx.2.2 i C hC)
          have h := (Finset.mem_filter.1 hC).2
          exact_mod_cast h
      _ = (T : ℝ) := by rw [← Finset.sum_mul, hx.1 i, one_mul]
  calc _ ≤ ∑ _i : Fin m, (T : ℝ) := Finset.sum_le_sum (fun i _ => this i)
    _ = m * (T : ℝ) := by simp

theorem volume_eq (P : RAInstance n m) (T : ℤ) (x : Fin m → Finset (Fin n) → ℝ)
    (hx : InCLP P T x) :
    ∑ i, ∑ C ∈ configs P i T, x i C * ((load P C : ℕ) : ℝ) = ∑ j, (P.p j : ℝ) := by
  rw [← weighted_count P T x hx (fun j => (P.p j : ℝ))]
  simp [load]

/-! ## The instances `P r`, `q = r + 1`

The machines are the pairs `(c,t)` of a copy `c < q` and `t ≤ q`. There are two kinds of jobs.
The point job `(c,k)`, `c < q`, `k ≤ q`, has size 1 and is allowed on the machines `(c,t)` with
`t ≠ k`. The filler `(t,f)`, `t ≤ q`, `f < q - 1`, has size `q` and is allowed on the machines
`(c,t)`, `c < q`. -/

abbrev Mach (r : ℕ) := Fin (r + 1) × Fin (r + 2)
abbrev Job (r : ℕ) := (Fin (r + 1) × Fin (r + 2)) ⊕ (Fin (r + 2) × Fin r)
abbrev numM (r : ℕ) := (r + 1) * (r + 2)
abbrev numJ (r : ℕ) := (r + 1) * (r + 2) + (r + 2) * r

def eM (r : ℕ) : Mach r ≃ Fin (numM r) := finProdFinEquiv
def eJ (r : ℕ) : Job r ≃ Fin (numJ r) :=
  (Equiv.sumCongr finProdFinEquiv finProdFinEquiv).trans finSumFinEquiv

def size (r : ℕ) : Job r → ℕ := Sum.elim (fun _ => 1) (fun _ => r + 1)

def allowed (r : ℕ) (a : Mach r) : Job r → Prop :=
  Sum.elim (fun b => a.1 = b.1 ∧ a.2 ≠ b.2) (fun b => a.2 = b.1)

instance (r : ℕ) (a : Mach r) (b : Job r) : Decidable (allowed r a b) := by
  rcases b with b | b <;> simp only [allowed, Sum.elim_inl, Sum.elim_inr] <;> infer_instance

/-- The instance with parameter `q = r + 1`. -/
def P (r : ℕ) : RAInstance (numJ r) (numM r) where
  p j := size r ((eJ r).symm j)
  M j := univ.filter (fun i => allowed r ((eM r).symm i) ((eJ r).symm j))
  p_pos j := by rcases (eJ r).symm j with b | b <;> simp [size]

/-- The full configurations of machine `a`: `none` is the set of its `q` point jobs and `some f`
is its filler `f`. -/
def opt (r : ℕ) (a : Mach r) : Option (Fin r) → Finset (Job r)
  | none => univ.filter (fun b => ∃ k, b = Sum.inl (a.1, k) ∧ a.2 ≠ k)
  | some f => {Sum.inr (a.2, f)}

def img (r : ℕ) (S : Finset (Job r)) : Finset (Fin (numJ r)) := S.map (eJ r).toEmbedding

theorem mem_img (r : ℕ) (S : Finset (Job r)) (b : Job r) : eJ r b ∈ img r S ↔ b ∈ S := by
  simp [img]

theorem load_img (r : ℕ) (S : Finset (Job r)) : load (P r) (img r S) = ∑ b ∈ S, size r b := by
  simp [load, img, P, Finset.sum_map]

theorem exists_img (r : ℕ) (C : Finset (Fin (numJ r))) : ∃ S, C = img r S :=
  ⟨C.map (eJ r).symm.toEmbedding, by ext j; simp [img]⟩

theorem img_inj (r : ℕ) {S S' : Finset (Job r)} (h : img r S = img r S') : S = S' :=
  Finset.map_injective _ h

theorem mem_configs (r : ℕ) (a : Mach r) (S : Finset (Job r)) (T : ℤ) :
    img r S ∈ configs (P r) (eM r a) T ↔
      (∀ b ∈ S, allowed r a b) ∧ ((∑ b ∈ S, size r b : ℕ) : ℤ) ≤ T := by
  rw [configs, Finset.mem_filter, Finset.mem_powerset, load_img]
  refine and_congr ?_ Iff.rfl
  constructor
  · intro h b hb
    have := h ((mem_img r S b).2 hb)
    simpa [allowedJobs, P] using this
  · intro h j hj
    obtain ⟨b, rfl⟩ := (eJ r).surjective j
    have := h b ((mem_img r S b).1 hj)
    simpa [allowedJobs, P] using this

theorem none_eq (r : ℕ) (a : Mach r) :
    opt r a none = ((univ : Finset (Fin (r + 2))).erase a.2).map
      ⟨fun k => (Sum.inl (a.1, k) : Job r), fun k k' h => by simpa using h⟩ := by
  ext b
  simp only [opt, mem_filter, mem_univ, true_and, mem_map, mem_erase, and_true]
  constructor
  · rintro ⟨k, rfl, h⟩; exact ⟨k, fun e => h e.symm, rfl⟩
  · rintro ⟨k, h, rfl⟩; exact ⟨k, rfl, fun e => h e.symm⟩

theorem card_none (r : ℕ) (a : Mach r) : (opt r a none).card = r + 1 := by
  rw [none_eq, card_map, card_erase_of_mem (mem_univ _)]; simp

theorem load_opt (r : ℕ) (a : Mach r) (o : Option (Fin r)) :
    ∑ b ∈ opt r a o, size r b = r + 1 := by
  cases o with
  | none =>
    have : ∀ b ∈ opt r a none, size r b = 1 := by
      intro b hb
      obtain ⟨k, rfl, -⟩ := (mem_filter.1 hb).2
      rfl
    rw [sum_congr rfl this, sum_const, card_none]; simp
  | some f => simp [opt, size]

theorem allowed_opt (r : ℕ) (a : Mach r) (o : Option (Fin r)) (b : Job r) (hb : b ∈ opt r a o) :
    allowed r a b := by
  cases o with
  | none =>
    obtain ⟨k, rfl, hk⟩ := (mem_filter.1 hb).2
    exact ⟨rfl, hk⟩
  | some f =>
    obtain rfl := mem_singleton.1 hb
    rfl

theorem opt_mem (r : ℕ) (a : Mach r) (o : Option (Fin r)) :
    img r (opt r a o) ∈ configs (P r) (eM r a) ((r + 1 : ℕ) : ℤ) := by
  rw [mem_configs, load_opt]
  exact ⟨allowed_opt r a o, le_refl _⟩

theorem inl_mem_opt (r : ℕ) (a : Mach r) (o : Option (Fin r)) (c : Fin (r + 1)) (k : Fin (r + 2)) :
    (Sum.inl (c, k) : Job r) ∈ opt r a o ↔ o = none ∧ a.1 = c ∧ a.2 ≠ k := by
  cases o with
  | none =>
    simp only [opt, mem_filter, mem_univ, true_and, Sum.inl.injEq, Prod.mk.injEq]
    constructor
    · rintro ⟨k', ⟨rfl, rfl⟩, h⟩; exact ⟨rfl, h⟩
    · rintro ⟨rfl, h⟩; exact ⟨k, ⟨rfl, rfl⟩, h⟩
  | some f => simp [opt]

theorem inr_mem_opt (r : ℕ) (a : Mach r) (o : Option (Fin r)) (t : Fin (r + 2)) (f : Fin r) :
    (Sum.inr (t, f) : Job r) ∈ opt r a o ↔ o = some f ∧ a.2 = t := by
  cases o with
  | none => simp [opt]
  | some g =>
    simp only [opt, mem_singleton, Sum.inr.injEq, Prod.mk.injEq, Option.some.injEq]
    constructor
    · rintro ⟨rfl, rfl⟩; exact ⟨rfl, rfl⟩
    · rintro ⟨rfl, rfl⟩; exact ⟨rfl, rfl⟩

theorem opt_inj (r : ℕ) (a : Mach r) : Function.Injective (opt r a) := by
  intro o o' h
  cases o with
  | some f =>
    have := (inr_mem_opt r a o' a.2 f).1 (h ▸ (inr_mem_opt r a (some f) a.2 f).2 ⟨rfl, rfl⟩)
    exact this.1.symm
  | none =>
    cases o' with
    | none => rfl
    | some f =>
      have := (inr_mem_opt r a none a.2 f).1 (h.symm ▸ (inr_mem_opt r a (some f) a.2 f).2 ⟨rfl, rfl⟩)
      exact absurd this.1 (by simp)

/-- Every configuration of load `q` is one filler or all point jobs of the machine. -/
theorem full_is_opt (r : ℕ) (a : Mach r) (S : Finset (Job r)) (hS : ∀ b ∈ S, allowed r a b)
    (hl : ∑ b ∈ S, size r b = r + 1) : ∃ o, S = opt r a o := by
  by_cases h : ∃ b, Sum.inr b ∈ S
  · obtain ⟨⟨t, f⟩, hb⟩ := h
    have ht : a.2 = t := hS _ hb
    refine ⟨some f, ?_⟩
    subst ht
    refine (Finset.eq_singleton_iff_unique_mem.2 ⟨hb, fun b' hb' => ?_⟩)
    by_contra hne
    have h1 := Finset.add_sum_erase S (size r) hb
    have h2 : size r b' ≤ ∑ b ∈ S.erase (Sum.inr (a.2, f)), size r b :=
      Finset.single_le_sum (f := size r) (fun _ _ => Nat.zero_le _) (mem_erase.2 ⟨hne, hb'⟩)
    have h3 : 0 < size r b' := by rcases b' with b | b <;> simp [size]
    have h4 : size r (Sum.inr (a.2, f)) = r + 1 := rfl
    omega
  · refine ⟨none, Finset.eq_of_subset_of_card_le (fun b hb => ?_) ?_⟩
    · rcases b with ⟨c, k⟩ | b
      · have := hS _ hb
        exact (inl_mem_opt r a none c k).2 ⟨rfl, this.1, this.2⟩
      · exact absurd ⟨b, hb⟩ h
    · have : ∀ b ∈ S, size r b = 1 := by
        intro b hb
        rcases b with b | b
        · rfl
        · exact absurd ⟨b, hb⟩ h
      rw [sum_congr rfl this, sum_const, smul_eq_mul, mul_one] at hl
      rw [card_none, hl]

theorem sum_p (r : ℕ) : ∑ j, (P r).p j = numM r * (r + 1) := by
  rw [← (eJ r).sum_comp]
  simp [P, size, numM, Fintype.sum_sum_type]
  ring

theorem sum_p_real (r : ℕ) : ∑ j, ((P r).p j : ℝ) = (numM r : ℝ) * ((r : ℝ) + 1) := by
  exact_mod_cast sum_p r

/-- Every configuration in the support of a point of `CLP(P r, q)` has load exactly `q`. -/
theorem support_full (r : ℕ) (x : Fin (numM r) → Finset (Fin (numJ r)) → ℝ)
    (hx : InCLP (P r) ((r + 1 : ℕ) : ℤ) x) (i : Fin (numM r)) (C : Finset (Fin (numJ r)))
    (hC : C ∈ configs (P r) i ((r + 1 : ℕ) : ℤ)) (h0 : x i C ≠ 0) : load (P r) C = r + 1 := by
  set T : ℤ := ((r + 1 : ℕ) : ℤ) with hT
  have hle : ∀ i, ∀ C ∈ configs (P r) i T, ((load (P r) C : ℕ) : ℝ) ≤ (r : ℝ) + 1 := by
    intro i C hC
    have h := (Finset.mem_filter.1 hC).2
    rw [hT] at h
    exact_mod_cast h
  have hnn : ∀ i, ∀ C ∈ configs (P r) i T,
      0 ≤ x i C * ((r : ℝ) + 1 - ((load (P r) C : ℕ) : ℝ)) :=
    fun i C hC => mul_nonneg (hx.2.2 i C hC) (by linarith [hle i C hC])
  have hsum : ∑ i, ∑ C ∈ configs (P r) i T, x i C * ((r : ℝ) + 1 - ((load (P r) C : ℕ) : ℝ))
      = 0 := by
    have e : ∀ i, ∑ C ∈ configs (P r) i T, x i C * ((r : ℝ) + 1 - ((load (P r) C : ℕ) : ℝ))
        = (r : ℝ) + 1 - ∑ C ∈ configs (P r) i T, x i C * ((load (P r) C : ℕ) : ℝ) := by
      intro i
      simp_rw [mul_sub]
      rw [Finset.sum_sub_distrib, ← Finset.sum_mul, hx.1 i, one_mul]
    rw [Finset.sum_congr rfl (fun i _ => e i), Finset.sum_sub_distrib, volume_eq (P r) T x hx,
      sum_p_real]
    simp
    ring
  have hi := (Finset.sum_eq_zero_iff_of_nonneg
    (fun i _ => Finset.sum_nonneg (hnn i))).1 hsum i (Finset.mem_univ i)
  rcases mul_eq_zero.1 ((Finset.sum_eq_zero_iff_of_nonneg (hnn i)).1 hi C hC) with h | h
  · exact absurd h h0
  · have : ((load (P r) C : ℕ) : ℝ) = (r : ℝ) + 1 := by linarith
    exact_mod_cast this

/-- The weight of the set of all point jobs on machine `a`. -/
def ptsWeight (r : ℕ) (x : Fin (numM r) → Finset (Fin (numJ r)) → ℝ) (a : Mach r) : ℝ :=
  x (eM r a) (img r (opt r a none))

/-- The share of the point job `(c,k)` on a machine. -/
theorem share (r : ℕ) (x : Fin (numM r) → Finset (Fin (numJ r)) → ℝ)
    (hx : InCLP (P r) ((r + 1 : ℕ) : ℤ) x) (a : Mach r) (c : Fin (r + 1)) (k : Fin (r + 2)) :
    ∑ C ∈ (configs (P r) (eM r a) ((r + 1 : ℕ) : ℤ)).filter
        (fun C => eJ r (Sum.inl (c, k)) ∈ C), x (eM r a) C
      = if a.1 = c ∧ a.2 ≠ k then ptsWeight r x a else 0 := by
  have key : ∀ C ∈ configs (P r) (eM r a) ((r + 1 : ℕ) : ℤ), x (eM r a) C ≠ 0 →
      eJ r (Sum.inl (c, k)) ∈ C → C = img r (opt r a none) ∧ a.1 = c ∧ a.2 ≠ k := by
    intro C hC h0 hj
    have hl := support_full r x hx _ C hC h0
    obtain ⟨S, rfl⟩ := exists_img r C
    rw [load_img] at hl
    obtain ⟨o, rfl⟩ := full_is_opt r a S ((mem_configs r a S _).1 hC).1 hl
    obtain ⟨rfl, h⟩ := (inl_mem_opt r a o c k).1 ((mem_img r _ _).1 hj)
    exact ⟨rfl, h⟩
  split_ifs with h
  · refine Finset.sum_eq_single_of_mem _ (mem_filter.2 ⟨opt_mem r a none,
      (mem_img r _ _).2 ((inl_mem_opt r a none c k).2 ⟨rfl, h⟩)⟩) (fun C hC hne => ?_)
    by_contra h0
    exact hne (key C (mem_filter.1 hC).1 h0 (mem_filter.1 hC).2).1
  · refine Finset.sum_eq_zero (fun C hC => ?_)
    by_contra h0
    exact h (key C (mem_filter.1 hC).1 h0 (mem_filter.1 hC).2).2

/-- In every point of `CLP(P r, q)`, each set of all point jobs has weight `1/q`. -/
theorem ptsWeight_eq (r : ℕ) (x : Fin (numM r) → Finset (Fin (numJ r)) → ℝ)
    (hx : InCLP (P r) ((r + 1 : ℕ) : ℤ) x) (a : Mach r) :
    ((r : ℝ) + 1) * ptsWeight r x a = 1 := by
  obtain ⟨c, t0⟩ := a
  have hcov : ∀ k, (∑ t, ptsWeight r x (c, t)) - ptsWeight r x (c, k) = 1 := by
    intro k
    have h := hx.2.1 (eJ r (Sum.inl (c, k)))
    rw [← (eM r).sum_comp, Fintype.sum_prod_type] at h
    simp_rw [share r x hx _ c k] at h
    rw [Finset.sum_eq_single c (fun c' _ hc => by simp [hc]) (by simp)] at h
    rw [← h, ← Finset.add_sum_erase univ (fun t => ptsWeight r x (c, t)) (mem_univ k),
      ← Finset.add_sum_erase univ (fun t => if (c, t).1 = c ∧ (c, t).2 ≠ k then
        ptsWeight r x (c, t) else 0) (mem_univ k)]
    simp only [ne_eq, not_true_eq_false, and_false, ite_false, zero_add, true_and]
    rw [add_sub_cancel_left]
    refine Finset.sum_congr rfl (fun t ht => ?_)
    rw [ite_eq_left (ne_of_mem_erase ht)]
  have heq : ∀ t, ptsWeight r x (c, t) = ptsWeight r x (c, t0) := fun t => by
    linarith [hcov t, hcov t0]
  have h := hcov t0
  rw [Finset.sum_congr rfl (fun t _ => heq t)] at h
  simp at h
  linarith

/-- The point with value `1/q` on each full configuration. -/
noncomputable def x0 (r : ℕ) (i : Fin (numM r)) (C : Finset (Fin (numJ r))) : ℝ :=
  ∑ o, if img r (opt r ((eM r).symm i) o) = C then 1 / ((r : ℝ) + 1) else 0

theorem x0_mem (r : ℕ) : InCLP (P r) ((r + 1 : ℕ) : ℤ) (x0 r) := by
  have hr : (r : ℝ) + 1 ≠ 0 := by positivity
  refine ⟨fun i => ?_, fun j => ?_, fun i C _ => ?_⟩
  · obtain ⟨a, rfl⟩ := (eM r).surjective i
    simp only [x0, Equiv.symm_apply_apply]
    rw [Finset.sum_comm]
    simp_rw [Finset.sum_ite_eq, ite_eq_left (opt_mem r a _)]
    simp [Fintype.card_option]
    field_simp
  · obtain ⟨b, rfl⟩ := (eJ r).surjective j
    have h1 : ∀ a, ∑ C ∈ (configs (P r) (eM r a) ((r + 1 : ℕ) : ℤ)).filter
        (fun C => eJ r b ∈ C), x0 r (eM r a) C
        = ∑ o, if b ∈ opt r a o then 1 / ((r : ℝ) + 1) else 0 := by
      intro a
      simp only [x0, Equiv.symm_apply_apply]
      rw [Finset.sum_comm]
      refine Finset.sum_congr rfl (fun o _ => ?_)
      rw [Finset.sum_ite_eq]
      refine if_congr ?_ rfl rfl
      rw [mem_filter, mem_img]
      exact and_iff_right (opt_mem r a o)
    rw [← (eM r).sum_comp, Finset.sum_congr rfl (fun a _ => h1 a), Fintype.sum_prod_type]
    rcases b with ⟨c, k⟩ | ⟨t, f⟩
    · simp_rw [inl_mem_opt, Fintype.sum_option]
      simp only [true_and, reduceCtorEq, false_and, ite_false, Finset.sum_const_zero, add_zero]
      rw [Finset.sum_eq_single c (fun c' _ hc => by simp [hc]) (by simp)]
      simp only [true_and]
      rw [← Finset.sum_filter, Finset.sum_const, Finset.filter_ne', card_erase_of_mem (mem_univ _)]
      simp
      field_simp
    · simp_rw [inr_mem_opt, Fintype.sum_option]
      simp only [reduceCtorEq, false_and, ite_false, zero_add, Option.some.injEq]
      have : ∀ c : Fin (r + 1), ∑ t' : Fin (r + 2), ∑ f' : Fin r,
          (if f' = f ∧ t' = t then 1 / ((r : ℝ) + 1) else 0) = 1 / ((r : ℝ) + 1) := by
        intro c
        rw [Finset.sum_eq_single t (fun t' _ h => by simp [h]) (by simp),
          Finset.sum_eq_single f (fun f' _ h => by simp [h]) (by simp)]
        simp
      rw [Finset.sum_congr rfl (fun c _ => this c)]
      simp
      field_simp
  · refine Finset.sum_nonneg (fun o _ => ?_)
    split_ifs
    · positivity
    · exact le_refl _

/-- `LP(P r) = q`. -/
theorem isLeast_q (r : ℕ) : IsLeast {T : ℤ | CLPFeasible (P r) T} ((r + 1 : ℕ) : ℤ) := by
  refine ⟨⟨x0 r, x0_mem r⟩, fun T ⟨x, hx⟩ => ?_⟩
  have h1 := volume_le (P r) T x hx
  rw [volume_eq (P r) T x hx, sum_p_real] at h1
  have hpos : (0 : ℝ) < (numM r : ℕ) := by
    exact_mod_cast Nat.mul_pos (Nat.succ_pos _) (Nat.succ_pos _)
  have h2 := le_of_mul_le_mul_left h1 hpos
  exact_mod_cast h2

/-- For every `d`, there is an instance `P` such that no point of `CLP(P,LP(P))` has all its
entries in `(1/d)ℤ`. -/
theorem no_fixed_denominator (d : ℕ) (hd : 0 < d) :
    ∃ (n m : ℕ) (P : RAInstance n m) (T : ℤ), IsLeast {T : ℤ | CLPFeasible P T} T ∧
      ∀ x, InCLP P T x → ¬ IsFractionIntegral P T d x := by
  refine ⟨_, _, P d, _, isLeast_q d, fun x hx hd' => ?_⟩
  obtain ⟨z, hz⟩ := hd' (eM d (0, 0)) _ (opt_mem d (0, 0) none)
  have h := ptsWeight_eq d x hx (0, 0)
  unfold ptsWeight at h
  have h2 : ((d : ℝ) + 1) * z = d := by rw [← hz]; linear_combination (d : ℝ) * h
  have h3 : ((d : ℤ) + 1) * z = d := by exact_mod_cast h2
  have h4 : ((d : ℤ) + 1) ∣ d := ⟨z, h3.symm⟩
  have h5 := Int.le_of_dvd (by exact_mod_cast hd) h4
  omega

/-- For every `k`, there is an instance `P` such that every point of `CLP(P,LP(P))` processes
some job on more than `k` machines. -/
theorem no_bounded_support (k : ℕ) :
    ∃ (n m : ℕ) (P : RAInstance n m) (T : ℤ), IsLeast {T : ℤ | CLPFeasible P T} T ∧
      ∀ x, InCLP P T x → ∃ j, k < (machinesUsed P T x j).ncard := by
  refine ⟨_, _, P k, _, isLeast_q k, fun x hx => ⟨eJ k (Sum.inl (0, 0)), ?_⟩⟩
  have hsub : (((univ : Finset (Fin (k + 2))).erase 0).map
      ⟨fun t => eM k (0, t), fun t t' h => by simpa using h⟩ : Set (Fin (numM k)))
      ⊆ machinesUsed (P k) ((k + 1 : ℕ) : ℤ) x (eJ k (Sum.inl (0, 0))) := by
    intro i hi
    obtain ⟨t, ht, rfl⟩ := Finset.mem_map.1 (Finset.mem_coe.1 hi)
    refine ⟨_, opt_mem k (0, t) none, (mem_img k _ _).2
      ((inl_mem_opt k (0, t) none 0 0).2 ⟨rfl, rfl, ne_of_mem_erase ht⟩), fun h0 => ?_⟩
    have h := ptsWeight_eq k x hx (0, t)
    unfold ptsWeight at h
    change x (eM k (0, t)) _ = 0 at h0
    rw [h0, mul_zero] at h
    exact zero_ne_one h
  have hc := Set.ncard_le_ncard hsub (Set.toFinite _)
  rw [Set.ncard_coe_finset, card_map, card_erase_of_mem (mem_univ _), card_univ,
    Fintype.card_fin] at hc
  omega

/-- **Conjecture 10 of arXiv:2609.19967 is false.** -/
theorem not_conjecture10 : ¬ Conjecture10 := by
  intro h
  obtain ⟨n, m, P, T, hT, hP⟩ := no_fixed_denominator 2 (by norm_num)
  obtain ⟨x, hx, hh⟩ := h n m P T hT
  refine hP x hx (fun i C hC => ?_)
  rcases hh i C hC with h | h | h
  · exact ⟨0, by simp [h]⟩
  · exact ⟨1, by simp [h]⟩
  · exact ⟨2, by simp [h]⟩

end HalfIntegralCLP

#print axioms HalfIntegralCLP.not_conjecture10
#print axioms HalfIntegralCLP.no_fixed_denominator
#print axioms HalfIntegralCLP.no_bounded_support
