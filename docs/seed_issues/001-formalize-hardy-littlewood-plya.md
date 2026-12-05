<!--
template: 01-formalize
title: [Formalize] Hardy-Littlewood-Polya 2.1 two-variable AM-GM seed
labels: task:formalize, status:open
fixture: 001
demo_issue: 1
documentation_only: true
-->

### Human source

Hardy, Littlewood & Pólya, *Inequalities*, 2nd edition (Cambridge University Press, 1952), Chapter II, §2.1, pp. 15–17. Archive copy: <https://archive.org/details/inequalities0000hard_s5h4>. The source states the two-variable arithmetic mean–geometric mean inequality for nonnegative reals; the formalization target is its real-valued polynomial form, so that the proof needs no square-root or nonnegativity side condition.

### Mathematical branch

`seed_inequalities` — paired path `theorems/seed_inequalities/amgm_two.md`. This issue opens the branch and produces its Proof DAG root; the `.lean` file and its `.md` pair land in the same pull request. The pair uses the canonical frontmatter (`id`, `lean_file`, `status`, `source_ref`, `dependencies`, `contributors`, `joint_attribution`, `trajectory_hash`) and closes at `status: verified` with zero `sorry`.

### Theorem id

`openpolymath.seed_inequalities.amgm_two` — the stable paired-file id, equal to the `id` value in the paired Markdown frontmatter and to the stem that names the Proof DAG node.

### Paired Lean file

`theorems/seed_inequalities/amgm_two.lean` (new file). The paired Markdown is created at `theorems/seed_inequalities/amgm_two.md` with the same stem. The pull-request admission check rejects the change if either half of the pair is missing or its frontmatter is invalid.

### Target theorem name

`OpenPolymath.SeedInequalities.two_mul_mul_le_sq_add_sq`, with the supporting declarations `sq_add_sq_sub_two_mul` and `sq_add_sq_ge_two_mul_mul` in the same namespace.

### RosettaLean metadata block

<!-- rosettalean:meta
theorem_id: openpolymath.seed_inequalities.amgm_two
lean_file: theorems/seed_inequalities/amgm_two.lean
statement: "∀ x y : ℝ, 2 * x * y ≤ x ^ 2 + y ^ 2"
lean_name: OpenPolymath.SeedInequalities.two_mul_mul_le_sq_add_sq
title: "Two-variable AM-GM inequality"
domain: seed_inequalities
source_ref: "Hardy, G. H., Littlewood, J. E., & Pólya, G. — Inequalities, 2nd edition (Cambridge University Press, 1952), Chapter II, §2.1."
dependencies:
  - name: Mathlib
    layer: infrastructure
-->

### Target theorem statement

For all real `x` and `y`,

$$2xy \le x^{2} + y^{2}.$$

```lean
import Mathlib

namespace OpenPolymath.SeedInequalities

lemma sq_add_sq_sub_two_mul (x y : ℝ) :
    x ^ 2 + y ^ 2 - 2 * x * y = (x - y) ^ 2 := by
  ring

theorem two_mul_mul_le_sq_add_sq (x y : ℝ) :
    2 * x * y ≤ x ^ 2 + y ^ 2 := by
  nlinarith [sq_nonneg (x - y)]

theorem sq_add_sq_ge_two_mul_mul (x y : ℝ) :
    x ^ 2 + y ^ 2 ≥ 2 * x * y := by
  linarith [two_mul_mul_le_sq_add_sq x y]

end OpenPolymath.SeedInequalities
```

### Mathlib dependencies

Root import `Mathlib` only. Proof surface: tactic `ring` for the completing-the-square identity, `nlinarith` with the hint `sq_nonneg (x - y)` for the main inequality, and `linarith` for the symmetric restatement. No new Mathlib API and no dependency outside Mathlib. Pins: Lean `leanprover/lean4:v4.36.0` and Mathlib `fc4f59e577feb1a4956671bc04ac18aaaf8cd842` (Mathlib v4.36.0 tag).

### Existing-Mathlib search evidence

Searched Mathlib v4.36.0 before proposing the declaration:

- `grep -rn "two_mul_mul_le_sq_add_sq" Mathlib/` — no matches; the packaged name does not exist.
- `grep -rn "le_sq_add_sq" Mathlib/` — hits appear only inside larger norm and inner-product developments, never as a standalone paired theorem.
- `grep -rn "geom_mean_le_arith_mean" Mathlib/` — `Real.geom_mean_le_arith_mean_weighted` proves the weighted AM–GM chain for nonnegative reals, but it is a measure/probability theorem, not the two-variable polynomial seed, and it is not suitable as a branch root with zero dependencies.
- `grep -rn "mul_self_add_mul_self" Mathlib/` — algebraic identity lemmas exist, but not this packaged inequality with the symmetric presentation.

Conclusion: the general AM–GM API exists in Mathlib, but the exact declaration is not a duplicate. The Day-1 target is the polynomial fragment that can serve as a dependency-free Proof DAG root.

### sorry decomposition plan

No `sorry` is planned for this issue; the closure must be zero-`sorry`. The proof is decomposed into three declarations.

1. `sq_add_sq_sub_two_mul`: the completing-the-square identity, closed by `ring`.
2. `two_mul_mul_le_sq_add_sq`: the main inequality, closed by `nlinarith [sq_nonneg (x - y)]`.
3. `sq_add_sq_ge_two_mul_mul`: the symmetric orientation, closed by `linarith` from the main theorem.

If the nonlinear step does not close on the pinned toolchain, the fallback is an explicit normalization (`ring_nf` followed by `linarith [sq_nonneg (x - y)]`). Any partial proof state that cannot be closed must be split into a child `[Prove-Sorry]` issue rather than merged with a tracked `sorry`, because the pair cannot reach `status: verified` with a nonzero sorry count.

### Novelty rationale

No mathematical novelty is claimed: HLP §2.1 is a classical inequality and the identity is elementary. The contribution proposed here is repository-level: the first human-anchored paired node, the first zero-`sorry` Proof DAG root, the first verified trajectory (`traj-seed-0001`), and the first paper and SBOM bundle. The `[Formalize]` form asks for novelty relative to existing Mathlib and existing OpenPolymath artifacts, not mathematical priority; the search evidence above is the duplicate check, and the paired Markdown records the anchor mapping.

### Contribution terms

- [x] I confirm this contribution is dual-licensed: source code under Apache-2.0 (LICENSE-CODE) and documentation under CC-BY-4.0 (LICENSE-DOCS).
- [x] I confirm this contribution is text only: no engine code, no binary artifacts and no vendored protocol tools.
- [x] I confirm the human source is public, accurately cited and not copied from non-public material.

Authorship scores are computed by RosettaLean from `[attribution.weights]` in `rosettalean.toml` (`direct_reference = 0.25`, `compression = 0.30`, `depth = 0.20`, `reuse = 0.25`), ordered descending, with the `joint_attribution` signature always last. Generated papers, SBOM entries and trajectories are derived artifacts that are never hand-edited.

### Automation consent

- [x] I consent to RosettaLean automated verification, paired-artifact checks and Proof DAG attribution for this task and its pull request.

The task is claimed through the `/claim` protocol, and `rosettalean-cli run --issue 1 --verifier-backend local` replays the same claim sequence locally; a local admission replay is `rosettalean-cli verify-local --repo . --files theorems/seed_inequalities/amgm_two.lean --verifier-backend local --allow-local-sandbox`, while CI admission is the SHA-pinned composite action `s772Au/RosettaLean/action`.
