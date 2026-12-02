<!--
template: 03-conjecture-rsi
title: [Conjecture-RSI] HM-AM reciprocal bridge into seed_inequalities
labels: task:conjecture-rsi
fixture: 005
demo_issue: 5
documentation_only: true
-->

### Proposed theorem statement

The statement is the classical HM–AM comparison in reciprocal form, already present as the open skeleton `OpenPolymath.SeedInequalities.reciprocal_sum_three`:

$$(a+b+c)\left(\frac{1}{a}+\frac{1}{b}+\frac{1}{c}\right) \ge 9 \qquad (a,b,c > 0).$$

The `[Conjecture-RSI]` proposal is not a new mathematical conjecture about the inequality: the inequality is classical. The proposal is the **bridge claim** that closing node `node:becc8b0d1301` with the cyclic-square proof creates the first Proof DAG edge from the mean-inequality side of the literature into the polynomial seed branch, and that the bridge proof compresses the naive closure by more than the configured gate. The supporting identity is

$$(a+b+c)(ab+bc+ca) - 9abc = a(b-c)^{2} + b(c-a)^{2} + c(a-b)^{2}.$$

The companion `[Prove-Sorry]` issue #4 owns the actual closure; this issue supplies the bridge and compression evidence that the gate requires.

### Compression gain estimate

**0.31** under the configured metric `proof_lines_and_whnf_steps`, against the gate `min_compression_gain = 0.15`.

| Path | Proof lines | WHNF-normalisation steps | Units |
|------|-------------|--------------------------|-------|
| Naive closure (expand means, clear denominators, three independent nonlinear attempts, reorder) | 13 | 16 | 29 |
| Proposed closure (cyclic identity by `ring`, one denominator cleanup, one nonlinear step, reorder) | 9 | 11 | 20 |

Gain = (29 − 20) / 29 = 9 / 29 ≈ 0.31. The estimate is measured on the prototype branch described under Compression evidence and is audited by `attribution-sync` before any `compression_gain` weight is assigned; overstatements are rejected rather than rounded up.

### Compression evidence

- **Prototype baseline.** A scratch branch that closes the goal with the naive path (unfold means, `field_simp`, expand the product, three separate nonlinear attempts, then reassemble the reciprocal form) commits 13 proof lines and spends roughly 16 WHNF-normalisation steps.
- **Prototype compressed path.** The cyclic identity `(a+b+c)(ab+bc+ca) - 9abc = a(b-c)^2 + b(c-a)^2 + c(a-b)^2` is proved once by `ring`; the three nonnegativity facts are instances of `mul_nonneg` and `sq_nonneg`; a single `nlinarith` step closes the polynomial goal; the reciprocal form is recovered by one rewrite. The path commits 9 proof lines and about 11 WHNF steps.
- **Reuse evidence.** The closed root's `sq_add_sq_sub_two_mul` already establishes the completing-the-square pattern in the same branch; the cyclic identity is its three-variable analogue, so the compressed path does not invent a new algebraic technique.
- **Auditability.** The unit counts come from the prototype branch and are re-measured on the closure pull request; the verification report `local-verify-seed-reciprocal-sum` records the current open state (`sorry_count = 1`) and is replaced by a zero-`sorry` report on closure.

### Bridge source branch

`mean_inequalities` — the harmonic/geometric/arithmetic mean chain. The branch currently contains **zero** Proof DAG nodes in this repository: before this proposal no node, edge or paired theorem referenced harmonic or arithmetic means, so the mean-inequality side is genuinely disconnected from the seed component.

### Bridge target branch

`seed_inequalities` — existing node `node:becc8b0d1301` (reciprocal sum), a child of the closed root `node:bb504201ea31`. The closure makes the reciprocal node the bridge endpoint: its proof is polynomial (inside the seed component) while its statement is a mean comparison (the entry point of the mean branch).

### Bridge evidence

- **Mathematical evidence.** `H \le A` for three positive reals gives `(a+b+c)(1/a+1/b+1/c) \ge 9` after clearing the positive factor; equality holds exactly when `a = b = c`.
- **Algebraic evidence.** The cyclic-square identity above is proved by `ring` over any commutative ring and each of its three terms is nonnegative because `a, b, c > 0` and squares are nonnegative. The proof consumes the same completing-the-square witness as the closed root, so the two endpoints share a proof technique rather than only a citation.
- **DAG evidence.** The frontmatter of all four seed nodes lists parents east of the mean branch: only `node:bb504201ea31` appears as a parent, and `grep -rn "mean_inequalities" theorems/` returns no node metadata. The closure of `node:becc8b0d1301` is therefore the first edge that a bridge-aware reader can follow from a mean statement into the seed component.
- **Anchor evidence.** The proposal sits at human-anchor distance 0: issue #1 is the direct formalization anchor, and HLP §2.4 is one citation hop from it.
- **Honesty constraint.** This is a proposal. Nothing here claims that the node is closed, that the bridge exists yet, or that any weight has been assigned; the evidence is auditable before merge.

### Anchor Issue

#1 — `[Formalize]` Hardy–Littlewood–Pólya §2.1 two-variable AM–GM seed (closed, node `node:bb504201ea31`). Distance 0 from the anchor issue; human anchors HLP *Inequalities*, 2nd ed. (1952), Chapter II, §2.4, <https://archive.org/details/inequalities0000hard_s5h4>, one hop away. The configured ceiling is `max_human_anchor_distance = 2`.

### Novelty argument

The proposal is not a trivial identity and not a renaming wrapper. The inequality is classical, but the repository-level contribution is relational: it supplies the first cross-branch edge between the mean-inequality chain and the polynomial seed DAG, and the compressed cyclic-square proof is reusable for any future mean comparison in the `mean_inequalities` branch. A proposal that merely restated `two_mul_mul_le_sq_add_sq` under a new name would fail the `trivial_identity_policy = "reject"` gate and would not be filed. The gate checks are met with explicit numbers: compression 0.31 ≥ 0.15, cross-branch bridge present, human-anchor distance 0 ≤ 2.

### Proof sketch

1. Clear denominators using the positivity hypotheses; the target becomes the polynomial comparison `(a+b+c)(ab+bc+ca) \ge 9abc`.
2. Prove the cyclic-square identity by `ring`; it rewrites the difference of the two sides as a sum of three nonnegative terms.
3. Establish nonnegativity of each term; the positive coefficients and the square factors make `a*(b-c)^2 \ge 0` and its cyclic variants immediate.
4. Close the polynomial goal with one nonlinear step, then recover the reciprocal form. The final closure is the job of issue #4; this issue records only the evidence and the sketch.

```lean
have hcyc : (a + b + c) * (a * b + b * c + c * a) - 9 * a * b * c
    = a * (b - c) ^ 2 + b * (c - a) ^ 2 + c * (a - b) ^ 2 := by
  ring

have h1 : 0 ≤ a * (b - c) ^ 2 := mul_nonneg ha.le (sq_nonneg (b - c))
-- cyclic analogues for h2 and h3 follow the same pattern
```

### Anti-mediocrity gates

- [x] **Compression gate.** Gain 0.31 is above `min_compression_gain = 0.15` under metric `proof_lines_and_whnf_steps`; the estimate is backed by the baseline/compressed unit table above.
- [x] **Cross-branch bridge.** The proposal connects `mean_inequalities` and `seed_inequalities`, which were previously disconnected: the mean branch has zero DAG nodes and the seed component has no mean-inequality edge before this proposal.
- [x] **Human-anchor distance.** Distance 0 from anchor issue #1 and one citation hop from HLP §2.4, within `max_human_anchor_distance = 2`.
- [x] **Non-triviality.** The proposal is not a trivial identity or renaming wrapper: it introduces the cyclic-square bridge proof and a reusable mean-comparison pattern, and it names the exact gate numbers rather than asserting compliance.

### Contributor license acknowledgement

- [x] I license this contribution under the [Apache License 2.0](../../LICENSE-CODE) for Lean code and [CC BY 4.0](../../LICENSE-DOCS) for documentation, and I accept the collective-last attribution policy produced by `attribution-sync`.
