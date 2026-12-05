<!--
template: 02-prove-sorry
title: [Prove-Sorry] cauchy_schwarz_two (two-dimensional Cauchy-Schwarz)
labels: task:prove-sorry, status:open
fixture: 002
demo_issue: 2
documentation_only: true
-->

> **Live tracker status (post-Issue #2):** This Day-1 fixture was filed as live Issue `#2`
> on `s772Au/OpenPolyMath` and **closed / verified** in PR `#3` (`69202e8`, attribution-synced
> in `703751a`). `theorems/seed_inequalities/cauchy_schwarz.lean` is now `status: verified`
> with zero `sorry`. The fixture text below is preserved as the Day-1 issue-form rendering.

### Theorem id

`openpolymath.seed_inequalities.cauchy_schwarz` — the stable paired-file id, equal to the `id` value in the paired Markdown frontmatter.

### Paired Lean file

`theorems/seed_inequalities/cauchy_schwarz.lean` (existing skeleton) and its paired Markdown `theorems/seed_inequalities/cauchy_schwarz.md`. The proof replaces the tracked `sorry`; the pair leaves `status: open_sorry` for `status: verified`, and the paired Markdown plus its `trajectory_hash` are updated in the same pull request.

### Target theorem name

`OpenPolymath.SeedInequalities.cauchy_schwarz_two` — the only declaration in the module.

### RosettaLean metadata block

<!-- rosettalean:meta
theorem_id: openpolymath.seed_inequalities.cauchy_schwarz
lean_file: theorems/seed_inequalities/cauchy_schwarz.lean
statement: "∀ a b c d : ℝ, (a * c + b * d) ^ 2 ≤ (a ^ 2 + b ^ 2) * (c ^ 2 + d ^ 2)"
lean_name: OpenPolymath.SeedInequalities.cauchy_schwarz_two
title: "Two-dimensional Cauchy-Schwarz inequality"
domain: seed_inequalities
source_ref: "Hardy, G. H., Littlewood, J. E., & Pólya, G. — Inequalities, 2nd edition (Cambridge University Press, 1952), Chapter II (Cauchy-Schwarz; two-variable quadratic form)."
dependencies:
  - name: Mathlib
    layer: infrastructure
  - name: OpenPolymath.SeedInequalities.two_mul_mul_le_sq_add_sq
    layer: project
    module: theorems.seed_inequalities.amgm_two
-->

### Goal state

```text
a b c d : ℝ
⊢ (a * c + b * d) ^ 2 ≤ (a ^ 2 + b ^ 2) * (c ^ 2 + d ^ 2)
```

### Context slice

The module imports `Mathlib` and opens the namespace `OpenPolymath.SeedInequalities`. The closed root pair `theorems/seed_inequalities/amgm_two.lean` is importable as `theorems.seed_inequalities.amgm_two` and provides `two_mul_mul_le_sq_add_sq`, `sq_add_sq_sub_two_mul` and `sq_add_sq_ge_two_mul_mul`. Relevant Mathlib facts and tactics: `sq_nonneg`, `pow_two_nonneg`, `mul_nonneg`, `ring`, `ring_nf`, `linarith` and `nlinarith`. The intended reduction is the equivalence

$$(a^{2}+b^{2})(c^{2}+d^{2}) - (ac+bd)^{2} = (ad-bc)^{2},$$

so the proof never leaves real polynomial arithmetic and never needs an inner-product-space API.

### Human-anchor issue

#1 — `[Formalize]` Hardy–Littlewood–Pólya §2.1 two-variable AM–GM seed (closed, node `node:bb504201ea31`). This task hangs off that anchored root: it consumes the root completing-the-square identity. The human anchor for the statement itself is HLP, *Inequalities*, 2nd ed. (1952), Chapter II (Cauchy–Schwarz; two-variable quadratic form), <https://archive.org/details/inequalities0000hard_s5h4>.

### Expected effort

One to two focused hours plus about thirty minutes of review. The likely one-line closure is `nlinarith [sq_nonneg (a*d - b*c)]`; the fallback is `have h : ... := by ring` for the identity followed by `linarith [sq_nonneg (a*d - b*c)]`. No new imports are needed, and the change touches one Lean file plus the paired Markdown frontmatter. Risk: `nlinarith` normalization cost grows with four free variables, so the fallback should be prepared. The work fits inside a single `[claims].ttl_hours = 2` window; if it slips, the lease expires and must be re-established.

### Claim terms

- [x] I will comment `/claim <worker-id>` on this issue and wait for the `/claimed-by @<login> until <ISO-8601 UTC>` lease before starting work.
- [x] I will open a pull request that links this issue within `[claims].ttl_hours = 2` and posts `/done <PR-number> <worker-id>` when it is open.
- [x] I will not add binary artifacts, engine code or unrelated changes to this task.

The volunteer client path is `rosettalean-cli run --issue 2 --verifier-backend local`; it performs the same `/claim` sequence automatically. Local admission is `rosettalean-cli verify-local --repo . --files theorems/seed_inequalities/cauchy_schwarz.lean --verifier-backend local --allow-local-sandbox`, and CI admission is the SHA-pinned composite action `s772Au/RosettaLean/action`. At most `[claims].max_active_claims_per_user = 3` claims may be active per contributor, and a released or expired claim is re-established with a fresh `/claim <worker-id>`.

### Contributor license acknowledgement

- [x] I license this contribution under Apache-2.0 for code and CC-BY-4.0 for documentation, and I accept the joint-attribution policy with The OpenPolymath Collaboration last.
