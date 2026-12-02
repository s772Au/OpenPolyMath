<!--
template: 02-prove-sorry
title: [Prove-Sorry] reciprocal_sum_three (reciprocal-sum inequality, HM-AM bridge)
labels: task:prove-sorry
fixture: 004
demo_issue: 4
documentation_only: true
-->

### Lean file path

`theorems/seed_inequalities/reciprocal_sum.lean` (existing 23-line skeleton) and its paired markdown `theorems/seed_inequalities/reciprocal_sum.md`. The proof replaces the `sorry` at line 23 and flips the node from `status: open` to `status: closed`. This is the third of the three `[Prove-Sorry]` fixtures and the node named as the bridge anchor by issue #5.

### Target theorem name

`OpenPolymath.SeedInequalities.reciprocal_sum_three` — the only declaration in the module, with the positivity hypotheses `ha : 0 < a`, `hb : 0 < b` and `hc : 0 < c`.

### Goal state

```text
a b c : ℝ
ha : 0 < a
hb : 0 < b
hc : 0 < c
⊢ (a + b + c) * (1 / a + 1 / b + 1 / c) ≥ 9
```

### Context slice

The module imports `Mathlib` and opens the namespace `OpenPolymath.SeedInequalities`. Positivity hypotheses are in scope, so denominator clearing is legitimate. Relevant Mathlib facts and tactics: `field_simp`, `positivity`, `ring`, `ring_nf`, `linarith`, `nlinarith`, `sq_nonneg`, `mul_nonneg`, `one_div` and `div_pos`. The closed root module supplies the completing-the-square identity `sq_add_sq_sub_two_mul`. The intended polynomial identity is

$$(a+b+c)(ab+bc+ca) - 9abc = a(b-c)^{2} + b(c-a)^{2} + c(a-b)^{2},$$

which is the HM–AM comparison `H \le A` written without a harmonic-mean definition: `H = 3/(1/a+1/b+1/c)` and `A = (a+b+c)/3`, so `H \le A` is exactly `(a+b+c)(1/a+1/b+1/c) \ge 9`. Issue #5 records the bridge and compression evidence for this node.

### Human-anchor issue

#1 — `[Formalize]` Hardy–Littlewood–Pólya §2.1 two-variable AM–GM seed (closed, node `node:bb504201ea31`). The reciprocal node consumes the root's completing-the-square pattern. The human anchor for the statement is HLP, *Inequalities*, 2nd ed. (1952), Chapter II, §2.4 (harmonic, geometric and arithmetic means), <https://archive.org/details/inequalities0000hard_s5h4>. The companion `[Conjecture-RSI]` issue #5 is the proposal that records why the closure is a cross-branch bridge, not merely a fourth proof.

### Expected effort

Two to four focused hours plus about forty-five minutes of review. The proof path is: clear denominators with positivity; prove the cyclic-square identity by `ring`; discharge `0 ≤ a*(b-c)^2` and its two cyclic variants with `mul_nonneg` and `sq_nonneg`; close with `nlinarith`. Risks: denominator cleanup and sign side conditions can consume most of the time, so the fallback is to multiply the target by the positive product `a*b*c` explicitly rather than relying on automatic rewriting. The work may exceed a single two-hour claim window; if the claim expires, re-establish it before opening the pull request.

### Claim terms

- Claim by commenting `/claim`; mode `claim` atomically sets the `claimed` label, writes the hidden marker `<!-- rosettalean:claim {"issue":4,...} -->` and posts a confirmation comment. The CLI equivalent is `rosettalean-cli task claim --issue 4` (demo numbering).
- The claim is exclusive for `claim_ttl_hours = 2`; the 30-minute `claim-gc` sweep releases expired claims to the `claim-expired` label. At most `max_active_claims_per_user = 3` active claims.
- Read issue #5 before claiming: the closure must preserve the bridge narrative and the compression evidence recorded there.
- Open a proof pull request referencing this issue within `accepted_pr_grace_minutes = 120`. It must pass mode `verify` (offline, sandboxed, `network: none`) with `sorry-count = 0` and mode `pair-sync` with no unpaired files.
- On merge, `attribution-sync` recomputes the authors from the collective placeholder using the configured weights (`closed_sorry = 0.25` and `independent_review = 0.25`); if the #5 bridge proposal is accepted, the `cross_branch_bridge = 0.75` weight is also eligible. The collective signature remains last.
- Do not modify the theorem statement, name, namespace, argument order or hypothesis order; only the proof body and status frontmatter change.

### Contributor license acknowledgement

- [x] I license this contribution under the [Apache License 2.0](../../LICENSE-CODE) for Lean code and [CC BY 4.0](../../LICENSE-DOCS) for documentation, and I agree to the attribution ordering produced by `attribution-sync` with the collective signature last. I understand that the paper, SBOM and trajectory artifacts are generated and must not be hand-edited.
