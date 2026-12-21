<!--
template: 02-prove-sorry
title: [Prove-Sorry] three_sq_inequality (three-variable quadratic mean)
labels: task:prove-sorry, status:open
fixture: 003
demo_issue: 3
documentation_only: true
-->

> **Fixture note:** this body is the original Day-1 task text for the issue form. The
> task closed in Issue `#4` / PR `#5` (`7ca55d5`) with zero `sorry`; it is retained as
> a documentation rendering, not an open claim.

### Theorem id

`openpolymath.seed_inequalities.three_sq` — the stable paired-file id, equal to the `id` value in the paired Markdown frontmatter.

### Paired Lean file

`theorems/seed_inequalities/three_sq.lean` (existing skeleton) and its paired Markdown `theorems/seed_inequalities/three_sq.md`. The proof replaces the tracked `sorry`; the pair leaves `status: open_sorry` for `status: verified`, and the paired Markdown plus its `trajectory_hash` are updated in the same pull request. The module docstring also asks the closure to expose a reusable `nlinarith` pattern; that follow-up is split out as the `[Refactor-Compress]` task in issue #6.

### Target theorem name

`OpenPolymath.SeedInequalities.three_sq_inequality` — the only declaration in the module.

### RosettaLean metadata block

<!-- rosettalean:meta
theorem_id: openpolymath.seed_inequalities.three_sq
lean_file: theorems/seed_inequalities/three_sq.lean
statement: "∀ a b c : ℝ, (a + b + c) ^ 2 ≤ 3 * (a ^ 2 + b ^ 2 + c ^ 2)"
lean_name: OpenPolymath.SeedInequalities.three_sq_inequality
title: "Three-variable quadratic-mean inequality"
domain: seed_inequalities
source_ref: "Mitrinović, D. S., Pečarić, J. E., & Volenec, V. — Recent Advances in Inequalities (1993), §1; related monographic record Recent Advances in Geometric Inequalities (Springer, 1989)."
dependencies:
  - name: Mathlib
    layer: infrastructure
  - name: OpenPolymath.SeedInequalities.two_mul_mul_le_sq_add_sq
    layer: project
    module: theorems.seed_inequalities.amgm_two
-->

### Goal state

```text
a b c : ℝ
⊢ (a + b + c) ^ 2 ≤ 3 * (a ^ 2 + b ^ 2 + c ^ 2)
```

### Context slice

The module imports `Mathlib` and opens the namespace `OpenPolymath.SeedInequalities`. The closed root pair `theorems/seed_inequalities/amgm_two.lean` supplies the pairwise inequality `two_mul_mul_le_sq_add_sq` and the identity `sq_add_sq_sub_two_mul`. Useful Mathlib facts and tactics: `sq_nonneg`, `mul_nonneg`, `pow_two_nonneg`, `ring`, `linarith` and `nlinarith`. The intended polynomial identity is

$$3(a^{2}+b^{2}+c^{2}) - (a+b+c)^{2} = (a-b)^{2} + (b-c)^{2} + (c-a)^{2},$$

so the proof is the sum of three nonnegative squares and needs no new imports.

### Human-anchor issue

#1 — `[Formalize]` Hardy–Littlewood–Pólya §2.1 two-variable AM–GM seed (closed, node `node:bb504201ea31`). The task consumes the root pairwise inequality. The human anchor for the three-variable statement is Mitrinović, Pečarić & Volenec, *Recent Advances in Inequalities* (1993), §1, with the related monographic record *Recent Advances in Geometric Inequalities* (Springer, 1989), <https://link.springer.com/book/10.1007/978-94-015-7842-4>.

### Expected effort

One to three focused hours plus about thirty minutes of review. The direct closure is `nlinarith [sq_nonneg (a - b), sq_nonneg (b - c), sq_nonneg (c - a)]`; the alternative is to sum three instances of the closed root `two_mul_mul_le_sq_add_sq` and finish with `linarith`. Risk: a three-hint `nlinarith` call spends more normalization steps than the two-variable seed, which is exactly the pattern issue #6 proposes to compress. The work fits in one `[claims].ttl_hours = 2` window; if it slips, the lease expires and must be re-established.

### Claim terms

- [x] I will comment `/claim <worker-id>` on this issue and wait for the `/claimed-by @<login> until <ISO-8601 UTC>` lease before starting work.
- [x] I will open a pull request that links this issue within `[claims].ttl_hours = 2` and posts `/done <PR-number> <worker-id>` when it is open.
- [x] I will not add binary artifacts, engine code or unrelated changes to this task.

The volunteer client path is `rosettalean-cli run --issue 3 --verifier-backend local`; it performs the same `/claim` sequence automatically. Local admission is `rosettalean-cli verify-local --repo . --files theorems/seed_inequalities/three_sq.lean --verifier-backend local --allow-local-sandbox`, and CI admission is the SHA-pinned composite action `s772Au/RosettaLean/action`. At most `[claims].max_active_claims_per_user = 3` claims may be active per contributor, and a released or expired claim is re-established with a fresh `/claim <worker-id>`. Coordinate with issue #6 before rewriting the proof script in a way that changes the hint pattern.

### Contributor license acknowledgement

- [x] I license this contribution under Apache-2.0 for code and CC-BY-4.0 for documentation, and I accept the joint-attribution policy with The OpenPolymath Collaboration last.
