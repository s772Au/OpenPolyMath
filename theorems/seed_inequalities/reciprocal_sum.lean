module

import Mathlib

/-!
# Open subgoal — reciprocal-sum inequality (conjecture seed)

Task: `[Conjecture-RSI]` proposal backed by a `[Prove-Sorry]` claim. The
statement is a concrete, human-anchored variant whose Proof DAG node bridges
the seed-inequalities slice to the order/algebra reasoning already used by the
closed `amgm_two` theorem.

The inequality `(a+b+c)(1/a+1/b+1/c) ≥ 9` is a Day-1 RSI demonstration; see
`docs/seed_issues/` for the machine-parseable proposal and the anti-mediocrity
evidence required by rosettalean.toml's `[rsi]` gates.
-/

namespace OpenPolymath.SeedInequalities

/-- Reciprocal-sum inequality for three positive reals. -/
theorem reciprocal_sum_three (a b c : ℝ) (ha : 0 < a) (hb : 0 < b) (hc : 0 < c) :
    (a + b + c) * (1 / a + 1 / b + 1 / c) ≥ 9 := by
  sorry

end OpenPolymath.SeedInequalities
