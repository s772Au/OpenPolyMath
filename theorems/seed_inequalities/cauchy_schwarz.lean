import Mathlib

/-!
# Two-dimensional Cauchy–Schwarz inequality

Human anchor: Hardy, Littlewood & Pólya, *Inequalities* (2nd ed., 1952),
Chapter II (Cauchy–Schwarz; two-variable quadratic form). The markdown pair
documents the proof idea and the attribution block.

This file is **closed**: it contains no `sorry` and is verified by
`lake env lean theorems/seed_inequalities/cauchy_schwarz.lean`.
-/

namespace OpenPolymath.SeedInequalities

/-- Two-dimensional Cauchy–Schwarz inequality. -/
theorem cauchy_schwarz_two (a b c d : ℝ) :
    (a * c + b * d) ^ 2 ≤ (a ^ 2 + b ^ 2) * (c ^ 2 + d ^ 2) := by
  have h : (a ^ 2 + b ^ 2) * (c ^ 2 + d ^ 2) - (a * c + b * d) ^ 2 = (a * d - b * c) ^ 2 := by
    ring
  linarith [sq_nonneg (a * d - b * c)]

end OpenPolymath.SeedInequalities
