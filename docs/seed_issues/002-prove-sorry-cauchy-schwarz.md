<!--
template: 02-prove-sorry
title: [Prove-Sorry] cauchy_schwarz_two (two-dimensional Cauchy-Schwarz)
labels: task:prove-sorry
fixture: 002
demo_issue: 2
documentation_only: true
-->

### Lean file path

`theorems/seed_inequalities/cauchy_schwarz.lean` (existing 24-line skeleton) and its paired markdown `theorems/seed_inequalities/cauchy_schwarz.md`. The proof replaces the `sorry` at line 24; the node flips from `status: open` to `status: closed`, and the paired markdown is updated in the same pull request.

### Target theorem name

`OpenPolymath.SeedInequalities.cauchy_schwarz_two` — the only declaration in the module.

### Goal state

```text
a b c d : ℝ
⊢ (a * c + b * d) ^ 2 ≤ (a ^ 2 + b ^ 2) * (c ^ 2 + d ^ 2)
```

### Context slice

The module imports `Mathlib` and opens the namespace `OpenPolymath.SeedInequalities`. The closed root module `theorems/seed_inequalities/amgm_two.lean` is importable as `theorems.seed_inequalities.amgm_two` and provides `two_mul_mul_le_sq_add_sq`, `sq_add_sq_sub_two_mul` and `sq_add_sq_ge_two_mul_mul`. Relevant Mathlib facts and tactics: `sq_nonneg`, `pow_two_nonneg`, `mul_nonneg`, `ring`, `ring_nf`, `linarith` and `nlinarith`. The intended reduction is the equivalence

$$(a^{2}+b^{2})(c^{2}+d^{2}) - (ac+bd)^{2} = (ad-bc)^{2},$$

so the proof never leaves real polynomial arithmetic and never needs an inner-product-space API.

### Human-anchor issue

#1 — `[Formalize]` Hardy–Littlewood–Pólya §2.1 two-variable AM–GM seed (closed, node `node:bb504201ea31`). This task hangs off that anchored root: it consumes the root's completing-the-square identity. The human anchor for the statement itself is HLP, *Inequalities*, 2nd ed. (1952), Chapter II (Cauchy–Schwarz; two-variable quadratic form), <https://archive.org/details/inequalities0000hard_s5h4>.

### Expected effort

One to two focused hours plus about thirty minutes of review. The likely one-line closure is `nlinarith [sq_nonneg (a*d - b*c)]`; the fallback is `have h : ... := by ring` for the identity followed by `linarith [sq_nonneg (a*d - b*c)]`. No new imports are needed, and the change touches one Lean file plus the markdown frontmatter. Risk: `nlinarith` normalization cost grows with four free variables, so the fallback should be prepared. The work fits inside a single two-hour claim window; if it slips, the claim expires and must be re-established.

### Claim terms

- Claim by commenting `/claim`; `RosettaLean/rosettalean-action@v1` mode `claim` atomically sets the `claimed` label, writes the hidden marker `<!-- rosettalean:claim {"issue":2,...} -->` and posts a confirmation comment. The CLI equivalent is `rosettalean-cli task claim --issue 2` (demo numbering).
- The claim is exclusive for `claim_ttl_hours = 2`; a sweep runs every 30 minutes and releases expired claims with the `claim-expired` label. At most `max_active_claims_per_user = 3` active claims.
- Open a proof pull request referencing this issue within `accepted_pr_grace_minutes = 120`. The pull request must pass mode `verify` (offline, sandboxed, `network: none`) with `sorry-count = 0` and mode `pair-sync` with no unpaired files.
- On merge, `attribution-sync` recomputes the authors from the collective placeholder to the verified weights (`closed_sorry = 0.25` plus `independent_review = 0.25`), regenerates the paper, SBOM and trajectory index, and the collective signature remains last.
- Do not modify the theorem statement, name, namespace or argument order; only the proof body and status frontmatter change.

### Contributor license acknowledgement

- [x] I license this contribution under the [Apache License 2.0](../../LICENSE-CODE) for Lean code and [CC BY 4.0](../../LICENSE-DOCS) for documentation, and I agree to the attribution ordering produced by `attribution-sync` with the collective signature last. I understand that the paper, SBOM and trajectory artifacts are generated and must not be hand-edited.
