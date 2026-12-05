<!--
template: 03-conjecture-rsi
title: [Conjecture-RSI] HM-AM reciprocal bridge into seed_inequalities
labels: task:conjecture-rsi, status:open
fixture: 005
demo_issue: 5
documentation_only: true
-->

### Theorem id

`openpolymath.seed_inequalities.reciprocal_sum` — the stable paired-file id of the open node that this bridge proposal annotates; it equals the `id` value in the paired Markdown frontmatter.

### Paired Lean file

`theorems/seed_inequalities/reciprocal_sum.lean` and its paired Markdown `theorems/seed_inequalities/reciprocal_sum.md`. The companion `[Prove-Sorry]` issue #4 owns the closure of that pair; this proposal supplies the bridge and compression evidence that the gates require, and does not create a second claim on the same pair.

### Target theorem name

`OpenPolymath.SeedInequalities.reciprocal_sum_three` — the declaration whose closure creates the bridge endpoint.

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

### Proposed theorem statement

The statement is the classical HM–AM comparison in reciprocal form, already present as the open skeleton `OpenPolymath.SeedInequalities.reciprocal_sum_three`:

$$(a+b+c)\left(\frac{1}{a}+\frac{1}{b}+\frac{1}{c}\right) \ge 9 \qquad (a,b,c > 0).$$

The `[Conjecture-RSI]` proposal is not a new mathematical conjecture about the inequality: the inequality is classical. The proposal is the **bridge claim** that closing node `node:becc8b0d1301` with the cyclic-square proof creates the first Proof DAG edge from the mean-inequality side of the literature into the polynomial seed branch, and that the bridge proof compresses the naive closure by more than the configured gate. The supporting identity is

$$(a+b+c)(ab+bc+ca) - 9abc = a(b-c)^{2} + b(c-a)^{2} + c(a-b)^{2}.$$

The companion `[Prove-Sorry]` issue #4 owns the actual closure; this issue supplies the bridge and compression evidence that the gate requires.

### Compression gain estimate

**0.31** under the configured metric `ast_statement_ratio`, against the gate `min_compression_gain = 0.15`.

| Path | AST statement_size | AST proof_size | statement_share |
|------|--------------------|----------------|------------------|
| Naive closure (expand means, clear denominators, three independent nonlinear attempts, reorder) | 118 | 275 | 0.300 |
| Proposed closure (cyclic identity by `ring`, one denominator cleanup, one nonlinear step, reorder) | 118 | 182 | 0.393 |

`statement_share = statement_size / (statement_size + proof_size + 1)`; the metric `ast_statement_ratio` is the mean share over project-layer nodes. Gain = (0.393 − 0.300) / 0.300 ≈ 0.31. The estimate is measured on the prototype branch described under Compression evidence and is audited by the RosettaLean attribution pass before any compression weight is assigned; overstatements are rejected rather than rounded up.

### Compression evidence

- **Prototype baseline.** A scratch branch that closes the goal with the naive path (unfold means, `field_simp`, expand the product, three separate nonlinear attempts, then reassemble the reciprocal form) commits an AST statement_size of 118 and an AST proof_size of 275 on the prototype header.
- **Prototype compressed path.** The cyclic identity `(a+b+c)(ab+bc+ca) - 9abc = a(b-c)^2 + b(c-a)^2 + c(a-b)^2` is proved once by `ring`; the three nonnegativity facts are instances of `mul_nonneg` and `sq_nonneg`; a single `nlinarith` step closes the polynomial goal; the reciprocal form is recovered by one rewrite. The path keeps statement_size at 118 and reduces AST proof_size to 182.
- **Reuse evidence.** The closed root `sq_add_sq_sub_two_mul` already establishes the completing-the-square pattern in the same branch; the cyclic identity is its three-variable analogue, so the compressed path does not invent a new algebraic technique.
- **Auditability.** The unit counts come from the prototype branch and are re-measured on the closure pull request; the open-state verification report `local-verify-seed-reciprocal-sum` records the current state with one tracked `sorry` and is replaced by a zero-`sorry` report on closure.

### Bridge source branch

`mean_inequalities` — the harmonic/geometric/arithmetic mean chain. The branch currently contains **zero** Proof DAG nodes in this repository: before this proposal no node, edge or paired theorem referenced harmonic or arithmetic means, so the mean-inequality side is genuinely disconnected from the seed component.

### Bridge target branch

`seed_inequalities` — existing node `node:becc8b0d1301` (reciprocal sum), a child of the closed root `node:bb504201ea31`. The closure makes the reciprocal node the bridge endpoint: its proof is polynomial (inside the seed component) while its statement is a mean comparison (the entry point of the mean branch).

### Bridge evidence

- **Mathematical evidence.** `H <= A` for three positive reals gives `(a+b+c)(1/a+1/b+1/c) >= 9` after clearing the positive factor; equality holds exactly when `a = b = c`.
- **Algebraic evidence.** The cyclic-square identity above is proved by `ring` over any commutative ring and each of its three terms is nonnegative because `a, b, c > 0` and squares are nonnegative. The proof consumes the same completing-the-square witness as the closed root, so the two endpoints share a proof technique rather than only a citation.
- **DAG evidence.** The frontmatter of all four seed pairs lists only `node:bb504201ea31` as a parent, and `grep -rn "mean_inequalities" theorems/` returns no node metadata. The closure of `node:becc8b0d1301` is therefore the first edge that a bridge-aware reader can follow from a mean statement into the seed component.
- **Anchor evidence.** The proposal sits at human-anchor distance 0: issue #1 is the direct formalization anchor, and HLP §2.4 is one citation hop from it.
- **Honesty constraint.** This is a proposal. Nothing here claims that the node is closed, that the bridge exists yet, or that any weight has been assigned; the evidence is auditable before merge.

### Anchor Issue

#1 — `[Formalize]` Hardy–Littlewood–Pólya §2.1 two-variable AM–GM seed (closed, node `node:bb504201ea31`). Distance 0 from the anchor issue; human anchors HLP *Inequalities*, 2nd ed. (1952), Chapter II, §2.4, <https://archive.org/details/inequalities0000hard_s5h4>, one hop away. The configured ceiling is `max_human_anchor_distance = 2`.

### Novelty argument

The proposal is not a trivial identity and not a renaming wrapper. The inequality is classical, but the repository-level contribution is relational: it supplies the first cross-branch edge between the mean-inequality chain and the polynomial seed DAG, and the compressed cyclic-square proof is reusable for any future mean comparison in the `mean_inequalities` branch. A proposal that merely restated `two_mul_mul_le_sq_add_sq` under a new name would fail the `trivial_identity_policy = "reject"` gate and would not be filed. The gate checks are met with explicit numbers: compression 0.31 >= 0.15, cross-branch bridge present, human-anchor distance 0 <= 2.

### Proof sketch

1. Clear denominators using the positivity hypotheses; the target becomes the polynomial comparison `(a+b+c)(ab+bc+ca) >= 9abc`.
2. Prove the cyclic-square identity by `ring`; it rewrites the difference of the two sides as a sum of three nonnegative terms.
3. Establish nonnegativity of each term; the positive coefficients and the square factors make `a*(b-c)^2 >= 0` and its cyclic variants immediate.
4. Close the polynomial goal with one nonlinear step, then recover the reciprocal form. The final closure is the job of issue #4; this issue records only the evidence and the sketch.

```lean
have hcyc : (a + b + c) * (a * b + b * c + c * a) - 9 * a * b * c
    = a * (b - c) ^ 2 + b * (c - a) ^ 2 + c * (a - b) ^ 2 := by
  ring

have h1 : 0 ≤ a * (b - c) ^ 2 := mul_nonneg ha.le (sq_nonneg (b - c))
-- cyclic analogues for h2 and h3 follow the same pattern
```

The issue is claimed through the `/claim` protocol, and `rosettalean-cli run --issue 5 --verifier-backend local` replays the same claim sequence locally; a local admission replay is `rosettalean-cli verify-local --repo . --files theorems/seed_inequalities/reciprocal_sum.lean --verifier-backend local --allow-local-sandbox`, while CI admission is the SHA-pinned composite action `s772Au/RosettaLean/action`.

### Anti-mediocrity gates

- [x] Compression gate: the measured compression gain is at least [rsi].min_compression_gain (0.15) on ast_statement_ratio, and the evidence above proves the counts.
- [x] Cross-branch bridge gate: this proposal connects previously disconnected Proof DAG branches and the bridge evidence names the node IDs and edges.
- [x] Human-anchor distance gate: this node is within [rsi].max_human_anchor_distance (2) Proof DAG edges of a human-anchored sorry tree named by the Anchor Issue.

### Contributor license acknowledgement

- [x] I license this contribution under Apache-2.0 for code and CC-BY-4.0 for documentation, and I accept the joint-attribution policy with The OpenPolymath Collaboration last.
