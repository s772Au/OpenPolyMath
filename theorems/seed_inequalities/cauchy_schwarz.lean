module

import Mathlib

/-!
# Open subgoal — two-dimensional Cauchy–Schwarz

Task: `[Prove-Sorry] theorem `OpenPolymath.SeedInequalities.cauchy_schwarz_two``.
This file is a deliberate Day-1 vertical slice: it compiles with a tracked
`sorry` and is claimed through a structured GitHub Issue, not merged as a
closed theorem. RosettaLean (mode: verify) reports `sorry-count = 1`.

Candidate human anchor: Hardy, Littlewood & Pólya, *Inequalities*, Chapter II.
The proof is expected to collapse to the same completing-the-square identity as
the closed seed `amgm_two` after substituting
`u = a*c + b*d`, `v = a*d - b*c`.
-/

namespace OpenPolymath.SeedInequalities

/-- Two-dimensional Cauchy–Schwarz inequality. -/
theorem cauchy_schwarz_two (a b c d : ℝ) :
    (a * c + b * d) ^ 2 ≤ (a ^ 2 + b ^ 2) * (c ^ 2 + d ^ 2) := by
  sorry

end OpenPolymath.SeedInequalities
