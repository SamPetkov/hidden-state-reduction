import Mathlib.Algebra.Algebra.Basic
import Mathlib.Data.Real.Basic
import Mathlib.LinearAlgebra.Matrix.NonsingularInverse
import Mathlib.Tactic.Group

/-!
# The algebraic kernel-pencil identity

This file checks the finite matrix identity used in `paper/sections/core.tex`,
labels eq:H11 and eq:H12. It does not construct a Markov chain, prove transience,
identify a Laplace transform, or formalize an entropy bound.

In the abstract theorem invertible factors are represented by `Units`. The
matrix theorem below discharges factor invertibility from nonsingularity of R.
Invertibility of K + s I remains a precise hypothesis in general; the final
theorem discharges it for an explicit two-hidden-state rate slice.
-/

namespace HiddenState

/-- Construct the inverse-bearing pencil from the invertible factors, rather
than assuming invertibility of `R + s L`. The multiplication order is retained
throughout; no commutation of the matrix factors is used. -/
theorem kernel_rigidity_units
    {E : Type*} [Ring E] [Algebra ℝ E]
    (A K C T : Eˣ) (s : ℝ)
    (hT : (T : E) = (K : E) + s • (1 : E)) :
    let R : E := ((A * K⁻¹ * C : Eˣ) : E)
    let L : E := ((A * K⁻¹ * K⁻¹ * C : Eˣ) : E)
    ∃ S : Eˣ, (S : E) = R + s • L ∧
      R * ((S⁻¹ : Eˣ) : E) * R =
        (A : E) * ((T⁻¹ : Eˣ) : E) * (C : E) := by
  dsimp
  refine ⟨A * K⁻¹ * T * K⁻¹ * C, ?_, ?_⟩
  · simp only [Units.val_mul]
    rw [hT]
    simp [mul_add, add_mul, mul_assoc]
  · change (((A * K⁻¹ * C) * (A * K⁻¹ * T * K⁻¹ * C)⁻¹ *
      (A * K⁻¹ * C) : Eˣ) : E) = ((A * T⁻¹ * C : Eˣ) : E)
    congr 1
    group

section Matrices

variable {n : Type*} [Fintype n] [DecidableEq n]

/-- Nonsingular occurrence data force every square factor and the first-moment
matrix to be nonsingular. This is the matrix implication preceding the identity labelled eq:H12. -/
theorem matrix_factors_nonsingular
    (A K C : Matrix n n ℝ)
    (hR : (A * K⁻¹ * C).det ≠ 0) :
    A.det ≠ 0 ∧ K.det ≠ 0 ∧ C.det ≠ 0 ∧
      (A * K⁻¹ * K⁻¹ * C).det ≠ 0 := by
  simp only [Matrix.det_mul, mul_ne_zero_iff] at hR
  have hK : IsUnit K.det := Matrix.isUnit_nonsing_inv_det_iff.mp
    (isUnit_iff_ne_zero.mpr hR.1.2)
  refine ⟨hR.1.1, isUnit_iff_ne_zero.mp hK, hR.2, ?_⟩
  simp only [Matrix.det_mul, mul_ne_zero_iff]
  exact ⟨⟨⟨hR.1.1, hR.1.2⟩, hR.1.2⟩, hR.2⟩

/-- The concrete finite-matrix identity with factor invertibility derived from
the observed occurrence matrix. Nonsingularity of the shifted killed matrix
is explicit; its derivation from CTMC assumptions is outside this module. -/
theorem kernel_rigidity_matrix
    (A K C : Matrix n n ℝ) (s : ℝ)
    (hR : (A * K⁻¹ * C).det ≠ 0)
    (hT : (K + s • (1 : Matrix n n ℝ)).det ≠ 0) :
    let R := A * K⁻¹ * C
    let L := A * K⁻¹ * K⁻¹ * C
    IsUnit (R + s • L) ∧
      R * (R + s • L)⁻¹ * R = A * (K + s • 1)⁻¹ * C := by
  rcases matrix_factors_nonsingular A K C hR with ⟨hA, hK, hC, _⟩
  let Au := A.nonsingInvUnit (isUnit_iff_ne_zero.mpr hA)
  let Ku := K.nonsingInvUnit (isUnit_iff_ne_zero.mpr hK)
  let Cu := C.nonsingInvUnit (isUnit_iff_ne_zero.mpr hC)
  let Tu := (K + s • (1 : Matrix n n ℝ)).nonsingInvUnit
    (isUnit_iff_ne_zero.mpr hT)
  have hTu : (Tu : Matrix n n ℝ) = (Ku : Matrix n n ℝ) + s • 1 := rfl
  rcases kernel_rigidity_units Au Ku Cu Tu s hTu with ⟨S, hS, hId⟩
  have hAu : (Au : Matrix n n ℝ) = A := rfl
  have hKu : (Ku : Matrix n n ℝ) = K := rfl
  have hCu : (Cu : Matrix n n ℝ) = C := rfl
  have hTu' : (Tu : Matrix n n ℝ) = K + s • 1 := rfl
  simp only [Units.val_mul, Matrix.coe_units_inv, hAu, hKu, hCu] at hS hId
  dsimp only
  refine ⟨hS ▸ S.isUnit, ?_⟩
  simpa only [Matrix.coe_units_inv, hS, hAu, hCu, hTu'] using hId

end Matrices

/-- The negative hidden-generator block when both hidden states have strictly
positive total visible exit rates `a,b` and internal rates `u,v`. -/
def twoHiddenKilledBlock (a b u v : ℝ) : Matrix (Fin 2) (Fin 2) ℝ :=
  !![a + u, -u; -v, b + v]

/-- For this explicit killed-block form, every nonnegative shift has positive
determinant. This discharges the shifted determinant hypothesis of
`kernel_rigidity_matrix` for this rate slice; the CTMC and moment representation
bridges remain separate. -/
theorem twoHiddenKilledBlock_shifted_det_pos
    {a b u v s : ℝ} (ha : 0 < a) (hb : 0 < b)
    (hu : 0 ≤ u) (hv : 0 ≤ v) (hs : 0 ≤ s) :
    0 < (twoHiddenKilledBlock a b u v + s •
      (1 : Matrix (Fin 2) (Fin 2) ℝ)).det := by
  have hdet : (twoHiddenKilledBlock a b u v + s •
      (1 : Matrix (Fin 2) (Fin 2) ℝ)).det =
      (a + s) * (b + s) + (a + s) * v + (b + s) * u := by
    simp [twoHiddenKilledBlock, Matrix.det_fin_two]
    ring
  rw [hdet]
  have has : 0 < a + s := add_pos_of_pos_of_nonneg ha hs
  have hbs : 0 < b + s := add_pos_of_pos_of_nonneg hb hs
  exact add_pos_of_pos_of_nonneg
    (add_pos_of_pos_of_nonneg (mul_pos has hbs) (mul_nonneg has.le hv))
    (mul_nonneg hbs.le hu)

end HiddenState
