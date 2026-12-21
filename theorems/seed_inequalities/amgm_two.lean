import Mathlib

/-!
# Two-variable AM–GM inequality

Human anchor: Hardy, Littlewood & Pólya, *Inequalities* (2nd ed., 1952),
Chapter II, §2.1 (the arithmetic mean–geometric mean inequality for two
nonnegative reals). The squared form below holds for all real inputs.
The three-square and reciprocal-sum proofs use the pairwise inequality.

This file is **closed**: it contains no `sorry` and is verified by
`lake env lean theorems/seed_inequalities/amgm_two.lean`.
-/

namespace OpenPolymath.SeedInequalities

/-- Auxiliary identity used by the seed proof: completing the square. -/
lemma sq_add_sq_sub_two_mul (x y : ℝ) :
    x ^ 2 + y ^ 2 - 2 * x * y = (x - y) ^ 2 := by
  ring

/-- Two-variable AM–GM: `2*a*b ≤ a^2 + b^2` for real `a, b`. -/
theorem two_mul_mul_le_sq_add_sq (x y : ℝ) :
    2 * x * y ≤ x ^ 2 + y ^ 2 := by
  nlinarith [sq_nonneg (x - y)]

/-- Symmetric presentation of the same seed inequality. -/
theorem sq_add_sq_ge_two_mul_mul (x y : ℝ) :
    x ^ 2 + y ^ 2 ≥ 2 * x * y := by
  linarith [two_mul_mul_le_sq_add_sq x y]

end OpenPolymath.SeedInequalities
