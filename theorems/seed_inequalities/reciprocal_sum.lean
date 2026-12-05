import Mathlib
import theorems.seed_inequalities.amgm_two

/-!
# Reciprocal-sum inequality for three positive reals

Human anchor: Hardy, Littlewood & Pólya, *Inequalities* (2nd ed., 1952),
Chapter II, §2.4 (harmonic–geometric–arithmetic mean chain); see the paired
markdown for provenance and `[Conjecture-RSI]` bridge context.

This file is **closed**: it contains no `sorry` and reduces
`OpenPolymath.SeedInequalities.reciprocal_sum_three` to
`OpenPolymath.SeedInequalities.two_mul_mul_le_sq_add_sq` and
`OpenPolymath.SeedInequalities.sq_add_sq_sub_two_mul` from
`theorems.seed_inequalities.amgm_two`.
-/

namespace OpenPolymath.SeedInequalities

/-- Reciprocal-sum inequality for three positive reals. -/
theorem reciprocal_sum_three (a b c : ℝ) (ha : 0 < a) (hb : 0 < b) (hc : 0 < c) :
    (a + b + c) * (1 / a + 1 / b + 1 / c) ≥ 9 := by
  have h1 : 0 ≤ a * (b ^ 2 + c ^ 2 - 2 * b * c) :=
    mul_nonneg ha.le (sub_nonneg.mpr (two_mul_mul_le_sq_add_sq b c))
  have h2 : 0 ≤ b * (c ^ 2 + a ^ 2 - 2 * c * a) :=
    mul_nonneg hb.le (sub_nonneg.mpr (two_mul_mul_le_sq_add_sq c a))
  have h3 : 0 ≤ c * (a ^ 2 + b ^ 2 - 2 * a * b) :=
    mul_nonneg hc.le (sub_nonneg.mpr (two_mul_mul_le_sq_add_sq a b))
  have hcyc : (a + b + c) * (a * b + b * c + c * a) - 9 * (a * b * c) =
      a * (b - c) ^ 2 + b * (c - a) ^ 2 + c * (a - b) ^ 2 := by
    ring
  rw [← sq_add_sq_sub_two_mul b c, ← sq_add_sq_sub_two_mul c a,
    ← sq_add_sq_sub_two_mul a b] at hcyc
  have hpoly : 9 * (a * b * c) ≤ (a + b + c) * (a * b + b * c + c * a) := by
    linarith [hcyc, h1, h2, h3]
  have habc : 0 < a * b * c := by positivity
  have hdiv : (a + b + c) * (1 / a + 1 / b + 1 / c) =
      ((a + b + c) * (a * b + b * c + c * a)) / (a * b * c) := by
    field_simp
    ring
  rw [ge_iff_le, hdiv, le_div_iff₀ habc]
  exact hpoly

end OpenPolymath.SeedInequalities
