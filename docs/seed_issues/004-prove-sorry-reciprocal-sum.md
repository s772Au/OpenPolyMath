<!--
template: 02-prove-sorry
title: [Prove-Sorry] reciprocal_sum_three (reciprocal-sum inequality, HM-AM bridge)
labels: task:prove-sorry, status:open
fixture: 004
demo_issue: 4
documentation_only: true
-->

> **Fixture note:** this body is the original Day-1 task text for the issue form. The
> task closed in Issue `#6` / PR `#7` (`b32b841`) with zero `sorry`; it is retained as
> a documentation rendering, not an open claim.

### Theorem id

`openpolymath.seed_inequalities.reciprocal_sum` — the stable paired-file id, equal to the `id` value in the paired Markdown frontmatter.

### Paired Lean file

`theorems/seed_inequalities/reciprocal_sum.lean` (existing skeleton) and its paired Markdown `theorems/seed_inequalities/reciprocal_sum.md`. The proof replaces the tracked `sorry`; the pair leaves `status: open_sorry` for `status: verified`, and the paired Markdown plus its `trajectory_hash` are updated in the same pull request. This is the third of the three `[Prove-Sorry]` fixtures and the node named as the bridge anchor by issue #5.

### Target theorem name

`OpenPolymath.SeedInequalities.reciprocal_sum_three` — the only declaration in the module, with the positivity hypotheses `ha : 0 < a`, `hb : 0 < b` and `hc : 0 < c`.

### RosettaLean metadata block

<!-- rosettalean:meta
theorem_id: openpolymath.seed_inequalities.reciprocal_sum
lean_file: theorems/seed_inequalities/reciprocal_sum.lean
statement: "∀ a b c : ℝ, 0 < a → 0 < b → 0 < c → (a + b + c) * (1 / a + 1 / b + 1 / c) ≥ 9"
lean_name: OpenPolymath.SeedInequalities.reciprocal_sum_three
title: "Reciprocal-sum inequality for three positive reals"
domain: seed_inequalities
source_ref: "Hardy, G. H., Littlewood, J. E., & Pólya, G. — Inequalities, 2nd edition (Cambridge University Press, 1952), Chapter II, §2.4 (harmonic-geometric-arithmetic mean chain)."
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
ha : 0 < a
hb : 0 < b
hc : 0 < c
⊢ (a + b + c) * (1 / a + 1 / b + 1 / c) ≥ 9
```

### Context slice

The module imports `Mathlib` and opens the namespace `OpenPolymath.SeedInequalities`. Positivity hypotheses are in scope, so denominator clearing is legitimate. Relevant Mathlib facts and tactics: `field_simp`, `positivity`, `ring`, `ring_nf`, `linarith`, `nlinarith`, `sq_nonneg`, `mul_nonneg`, `one_div` and `div_pos`. The closed root pair supplies the completing-the-square identity `sq_add_sq_sub_two_mul`. The intended polynomial identity is

$$(a+b+c)(ab+bc+ca) - 9abc = a(b-c)^{2} + b(c-a)^{2} + c(a-b)^{2},$$

which is the HM–AM comparison `H <= A` written without a harmonic-mean definition: `H = 3/(1/a+1/b+1/c)` and `A = (a+b+c)/3`, so `H <= A` is exactly `(a+b+c)(1/a+1/b+1/c) >= 9`. Issue #5 records the bridge and compression evidence for this node.

### Human-anchor issue

#1 — `[Formalize]` Hardy–Littlewood–Pólya §2.1 two-variable AM–GM seed (closed, node `node:bb504201ea31`). The reciprocal node consumes the root completing-the-square pattern. The human anchor for the statement is HLP, *Inequalities*, 2nd ed. (1952), Chapter II, §2.4 (harmonic, geometric and arithmetic means), <https://archive.org/details/inequalities0000hard_s5h4>. The companion `[Conjecture-RSI]` issue #5 is the proposal that records why the closure is a cross-branch bridge, not merely a fourth proof.

### Expected effort

Two to four focused hours plus about forty-five minutes of review. The proof path is: clear denominators with positivity; prove the cyclic-square identity by `ring`; discharge `0 <= a*(b-c)^2` and its two cyclic variants with `mul_nonneg` and `sq_nonneg`; close with `nlinarith`. Risks: denominator cleanup and sign side conditions can consume most of the time, so the fallback is to multiply the target by the positive product `a*b*c` explicitly rather than relying on automatic rewriting. The work may exceed a single `[claims].ttl_hours = 2` window; if the lease expires, re-establish it before opening the pull request.

### Claim terms

- [x] I will comment `/claim <worker-id>` on this issue and wait for the `/claimed-by @<login> until <ISO-8601 UTC>` lease before starting work.
- [x] I will open a pull request that links this issue within `[claims].ttl_hours = 2` and posts `/done <PR-number> <worker-id>` when it is open.
- [x] I will not add binary artifacts, engine code or unrelated changes to this task.

Read issue #5 before claiming: the closure must preserve the bridge narrative and the compression evidence recorded there. The volunteer client path is `rosettalean-cli run --issue 4 --verifier-backend local`; it performs the same `/claim` sequence automatically. Local admission is `rosettalean-cli verify-local --repo . --files theorems/seed_inequalities/reciprocal_sum.lean --verifier-backend local --allow-local-sandbox`, and CI admission is the SHA-pinned composite action `s772Au/RosettaLean/action`. At most `[claims].max_active_claims_per_user = 3` claims may be active per contributor. Do not modify the theorem statement, name, namespace, argument order or hypothesis order; only the proof body and the paired frontmatter fields change.

### Contributor license acknowledgement

- [x] I license this contribution under Apache-2.0 for code and CC-BY-4.0 for documentation, and I accept the joint-attribution policy with The OpenPolymath Collaboration last.
