module

import Mathlib

/-!
# Open subgoal — three-variable Cauchy–Schwarz (quadratic-mean form)

Task: `[Prove-Sorry] theorem `OpenPolymath.SeedInequalities.three_sq_inequality``.
This skeleton is intentionally open for the recursive-self-improvement flywheel:
closing it should expose a reusable `nlinarith` pattern that a
`[Refactor-Compress]` task can lift into a lemma.

Candidate human anchor: Mitrinović, Pečarić & Volenec, *Recent Advances in
Inequalities* (1993), §1; see the paired markdown for provenance.
-/

namespace OpenPolymath.SeedInequalities

/-- For reals `a b c`, `(a+b+c)^2 ≤ 3(a^2+b^2+c^2)`. -/
theorem three_sq_inequality (a b c : ℝ) :
    (a + b + c) ^ 2 ≤ 3 * (a ^ 2 + b ^ 2 + c ^ 2) := by
  sorry

end OpenPolymath.SeedInequalities
