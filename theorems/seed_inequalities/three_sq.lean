import Mathlib
import theorems.seed_inequalities.amgm_two

/-!
# Three-variable Cauchy–Schwarz (quadratic-mean form)

Human anchor: Mitrinović, Pečarić & Volenec, *Recent Advances in
Inequalities* (1993), §1; see the paired markdown for provenance.

This file is **closed**: it contains no `sorry` and reduces
`OpenPolymath.SeedInequalities.three_sq_inequality` to
`OpenPolymath.SeedInequalities.two_mul_mul_le_sq_add_sq` from
`theorems.seed_inequalities.amgm_two`.
-/

namespace OpenPolymath.SeedInequalities

/-- For reals `a b c`, `(a+b+c)^2 ≤ 3(a^2+b^2+c^2)`. -/
theorem three_sq_inequality (a b c : ℝ) :
    (a + b + c) ^ 2 ≤ 3 * (a ^ 2 + b ^ 2 + c ^ 2) := by
  have hab : 2 * a * b ≤ a ^ 2 + b ^ 2 := two_mul_mul_le_sq_add_sq a b
  have hbc : 2 * b * c ≤ b ^ 2 + c ^ 2 := two_mul_mul_le_sq_add_sq b c
  have hca : 2 * c * a ≤ c ^ 2 + a ^ 2 := two_mul_mul_le_sq_add_sq c a
  have hexp : (a + b + c) ^ 2 =
      a ^ 2 + b ^ 2 + c ^ 2 + 2 * a * b + 2 * b * c + 2 * c * a := by
    ring
  linarith

end OpenPolymath.SeedInequalities
