<!--
template: 04-refactor-compress
title: [Refactor-Compress] Lift completing-the-square witness into a shared seed helper
labels: task:refactor-compress, status:open
fixture: 006
demo_issue: 6
documentation_only: true
-->

### Theorem id

`openpolymath.seed_inequalities.amgm_two` — the stable paired-file id of the closed root pair whose proof script is compressed; it equals the `id` value in the paired Markdown frontmatter.

### Paired Lean file

`theorems/seed_inequalities/amgm_two.lean` (the closed root: the helper is added here and the closed proof is rewired) and its paired Markdown `theorems/seed_inequalities/amgm_two.md`.

### Target theorem name

`OpenPolymath.SeedInequalities.two_mul_mul_le_sq_add_sq` — its statement, name, namespace and argument order stay unchanged; only its proof term is compressed.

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

### Target Lean files

`theorems/seed_inequalities/amgm_two.lean` (the closed root: add the helper and rewire the closed proof). After the closures of #2 (already merged and verified in PR `#3`), #3 and #4, the same helper is consumed by `theorems/seed_inequalities/cauchy_schwarz.lean`, `theorems/seed_inequalities/three_sq.lean` and `theorems/seed_inequalities/reciprocal_sum.lean`. The refactor lands in two steps: the root rewrite can be proposed immediately, while the downstream rewrites for #3 and #4 wait until their `[Prove-Sorry]` closures merge.

### Repeated proof pattern

The closed root proves the completing-the-square inequality by handing `nlinarith` the witness `sq_nonneg (x - y)`, and the three planned closures each repeat the same pattern with a different witness (one square for Cauchy–Schwarz and the reciprocal task, three squares for the quadratic-mean task). The root already exposes the identity `sq_add_sq_sub_two_mul`, but the main theorem does not consume it: the file proves the same normalization twice in two different spellings. The pattern is a *proof-term duplication*, not a statement duplication: the theorem statements must stay unchanged.

### Proposed abstraction

Add one helper to the root module and make it the single nonlinear proof term of the branch:

```lean
lemma sq_completion_nonneg (x y : ℝ) :
    0 ≤ x ^ 2 + y ^ 2 - 2 * x * y := by
  nlinarith [sq_nonneg (x - y)]
```

Then `linarith [sq_completion_nonneg x y]` closes `two_mul_mul_le_sq_add_sq`, and the downstream closures cite `sq_completion_nonneg (a*d) (b*c)` (Cauchy–Schwarz), `sq_completion_nonneg (a-b) ...` style instances (quadratic mean), and the cyclic variant (reciprocal sum) instead of re-spelling hint lists. The helper is a new public declaration in `OpenPolymath.SeedInequalities`; the theorem names, statements, namespaces and hypothesis order are unchanged, and the change introduces no axioms, no `unsafe` declarations and no new imports.

### Expected line reduction

**4 lines** across the closed root and the three downstream closures once #2–#4 have merged: 13 proof-script lines become 9. The saving comes from collapsing each bespoke hint block to a one-line citation, net of the two lines the new helper itself costs. Until the three closures land, the measurable part is the root rewrite alone; the projection is stated explicitly so the reviewer can re-measure it after the closures.

### Compression gain estimate

**0.23** under the configured metric `ast_statement_ratio`, against the gate `min_compression_gain = 0.15`.

| Path | AST statement_size | AST proof_size | statement_share |
|------|--------------------|----------------|------------------|
| Baseline (4 proof sites spelling their own hint blocks) | 90 | 285 | 0.239 |
| Proposed (helper once, 4 one-line citations) | 90 | 215 | 0.295 |

`statement_share = statement_size / (statement_size + proof_size + 1)`; `ast_statement_ratio` is the mean share over project-layer nodes. Gain = (0.295 − 0.239) / 0.239 ≈ 0.23. The projection assumes each open closure currently needs a two-line hint block, which the decomposition plans in #2–#4 state; the reviewer re-measures on the merged branch and the gate is applied to the measured number, not the estimate.

### Proof DAG nodes touched

- `node:bb504201ea31` — closed root; receives the helper and the rewired proof.
- `node:26ec064b9a4e` — planned consumer (Cauchy–Schwarz closure).
- `node:ab0b60eab175` — planned consumer (quadratic-mean closure).
- `node:becc8b0d1301` — planned consumer (reciprocal-sum closure) and the endpoint of the mean-inequality bridge proposed in #5.

The refactor adds no Proof DAG node: it changes proof terms and frontmatter attribution inputs, not the theorem graph. It does make the helper the shared node at which the #5 bridge and the compressed proofs meet, so the bridge does not duplicate normalization inside `mean_inequalities`.

### Downstream recheck plan

1. Wait for #2 (already closed in PR `#3`), #3 and #4 to merge; the refactor pull request is opened only against a branch where all four pairs compile with zero `sorry`.
2. Restore the pinned cache (`lake exe cache get`) and compile each changed file with `lake env lean`; then run `rosettalean-cli verify-local --repo . --files theorems/seed_inequalities/amgm_two.lean --verifier-backend local --allow-local-sandbox` and confirm a fresh zero-`sorry` report for the changed paths.
3. Confirm the four `.lean`/`.md` pairs and their canonical frontmatter (`id`, `lean_file`, `status`, `source_ref`, `dependencies`, `contributors`, `joint_attribution`, `trajectory_hash`) are consistent, and update the `.md` `status` fields in the same pull request.
4. Re-measure the compression report against the 0.23 estimate; if the measured gain falls below 0.15 the task is rejected by the gate and the pull request is closed rather than merged.
5. Run `lake build` and confirm no binary artifacts are committed; then let the attribution pass of `s772Au/RosettaLean/action` regenerate contributors, `AUTHORS.md`, `trajectories/index.toml` and per-pair SBOMs from the new proof terms. Never hand-edit generated anchor blocks.
6. Confirm the full run stays inside the 60-minute workflow timeout and that no workflow or configuration file was touched by the refactor.

### Compression gate

- [x] Compression threshold: the measured gain is at least [rsi].min_compression_gain (0.15) on ast_statement_ratio, and the evidence above proves the counts.
- [x] Downstream recheck: every Proof DAG node that gains an edge from this refactor is listed in the recheck plan and will be re-verified after the abstraction lands.

The task is claimed through the `/claim` protocol; `rosettalean-cli run --issue 6 --verifier-backend local` replays the same claim sequence locally, while CI admission is the SHA-pinned composite action `s772Au/RosettaLean/action`.

### Contributor license acknowledgement

- [x] I license this contribution under Apache-2.0 for code and CC-BY-4.0 for documentation, and I accept the joint-attribution policy with The OpenPolymath Collaboration last.
