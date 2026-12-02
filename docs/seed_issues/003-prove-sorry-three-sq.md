<!--
template: 02-prove-sorry
title: [Prove-Sorry] three_sq_inequality (three-variable quadratic mean)
labels: task:prove-sorry
fixture: 003
demo_issue: 3
documentation_only: true
-->

### Lean file path

`theorems/seed_inequalities/three_sq.lean` (existing 22-line skeleton) and its paired markdown `theorems/seed_inequalities/three_sq.md`. The proof replaces the `sorry` at line 22. The module docstring also asks the closure to expose a reusable `nlinarith` pattern; that follow-up is deliberately split out as the `[Refactor-Compress]` task in issue #6.

### Target theorem name

`OpenPolymath.SeedInequalities.three_sq_inequality` — the only declaration in the module.

### Goal state

```text
a b c : ℝ
⊢ (a + b + c) ^ 2 ≤ 3 * (a ^ 2 + b ^ 2 + c ^ 2)
```

### Context slice

The module imports `Mathlib` and opens the namespace `OpenPolymath.SeedInequalities`. The closed root module `theorems/seed_inequalities/amgm_two.lean` supplies the pairwise inequality `two_mul_mul_le_sq_add_sq` and the identity `sq_add_sq_sub_two_mul`. Useful Mathlib facts and tactics: `sq_nonneg`, `mul_nonneg`, `pow_two_nonneg`, `ring`, `linarith` and `nlinarith`. The intended polynomial identity is

$$3(a^{2}+b^{2}+c^{2}) - (a+b+c)^{2} = (a-b)^{2} + (b-c)^{2} + (c-a)^{2},$$

so the proof is the sum of three nonnegative squares and needs no new imports.

### Human-anchor issue

#1 — `[Formalize]` Hardy–Littlewood–Pólya §2.1 two-variable AM–GM seed (closed, node `node:bb504201ea31`). The task consumes the root's pairwise inequality. The human anchor for the three-variable statement is Mitrinović, Pečarić & Volenec, *Recent Advances in Inequalities* (1993), §1, with the related monographic record *Recent Advances in Geometric Inequalities* (Springer, 1989), <https://link.springer.com/book/10.1007/978-94-015-7842-4>.

### Expected effort

One to three focused hours plus about thirty minutes of review. The direct closure is `nlinarith [sq_nonneg (a - b), sq_nonneg (b - c), sq_nonneg (c - a)]`; the alternative is to sum three instances of the closed root's `two_mul_mul_le_sq_add_sq` and finish with `linarith`. Risk: a three-hint `nlinarith` call spends more normalization steps than the two-variable seed, which is exactly the pattern issue #6 proposes to compress. The work fits in one two-hour claim window; if it slips, the claim expires and must be re-established.

### Claim terms

- Claim by commenting `/claim`; mode `claim` atomically sets the `claimed` label, writes the hidden marker comment `<!-- rosettalean:claim {"issue":3,...} -->` and posts a confirmation comment. The CLI equivalent is `rosettalean-cli task claim --issue 3` (demo numbering).
- The claim is exclusive for `claim_ttl_hours = 2`; the 30-minute `claim-gc` sweep releases expired claims to the `claim-expired` label. At most `max_active_claims_per_user = 3` active claims.
- Open a proof pull request referencing this issue within `accepted_pr_grace_minutes = 120`. It must pass mode `verify` (offline, sandboxed, `network: none`) with `sorry-count = 0` and mode `pair-sync` with no unpaired files.
- On merge, `attribution-sync` recomputes the authors from the collective placeholder to the verified weights (`closed_sorry = 0.25` plus `independent_review = 0.25`) and regenerates the paper, SBOM and trajectory index. The collective signature remains last.
- Do not modify the theorem statement, name, namespace or argument order; only the proof body and status frontmatter change. Coordinate with issue #6 before rewriting the proof script in a way that changes the hint pattern.

### Contributor license acknowledgement

- [x] I license this contribution under the [Apache License 2.0](../../LICENSE-CODE) for Lean code and [CC BY 4.0](../../LICENSE-DOCS) for documentation, and I agree to the attribution ordering produced by `attribution-sync` with the collective signature last. I understand that the paper, SBOM and trajectory artifacts are generated and must not be hand-edited.
