---
schema_version: 1
id: openpolymath.seed_inequalities.three_sq
title: "Three-variable quadratic-mean inequality"
domain: seed_inequalities
lean_file: theorems/seed_inequalities/three_sq.lean
status: verified
source_ref: "Mitrinović, D. S., Pečarić, J. E., & Volenec, V. — Recent Advances in Inequalities (1993), §1; related monographic record Recent Advances in Geometric Inequalities (Springer, 1989)."
formal_statement: "∀ a b c : ℝ, (a + b + c) ^ 2 ≤ 3 * (a ^ 2 + b ^ 2 + c ^ 2)"
dependencies:
  - name: Mathlib
    layer: infrastructure
    module: Mathlib
    kind: unknown
  - name: OpenPolymath.SeedInequalities.two_mul_mul_le_sq_add_sq
    layer: project
    module: theorems.seed_inequalities.amgm_two
    kind: theorem
contributors:
  - name: s772Au
    handle: s772Au
    email: s772Au@users.noreply.github.com
    score: 55.56
    contributions:
      - declaration: OpenPolymath.SeedInequalities.three_sq_inequality
        weight: 77.78
  - name: OpenPolymath Bootstrap
    handle: bot
    email: bot@openpolymath.local
    score: 44.44
    contributions:
      - declaration: OpenPolymath.SeedInequalities.two_mul_mul_le_sq_add_sq
        weight: 60.0
      - declaration: OpenPolymath.SeedInequalities.three_sq_inequality
        weight: 2.22
trajectory_hash: sha256:1db9ffcca0d226e239ef5b40c2f2646f05562c58bc209407ddcb6a392b2fc4f8
joint_attribution: "The OpenPolymath Collaboration"
---

# Three-variable quadratic-mean inequality

> **Status:** closed (verified, zero `sorry`) · **Branch:** `seed_inequalities` · **Proof DAG node:** `node:ab0b60eab175` · **Issue:** #4
>
> This file is the human-readable pair of the Lean module `theorems/seed_inequalities/three_sq.lean`. The module compiles with zero `sorry` clauses and reduces `three_sq_inequality` directly to `OpenPolymath.SeedInequalities.two_mul_mul_le_sq_add_sq` from `theorems.seed_inequalities.amgm_two`, passing the network-denied Docker kernel check and `#print axioms` audit.

## Statement

For all real numbers `a`, `b` and `c`,

$$(a+b+c)^{2} \le 3\,(a^{2}+b^{2}+c^{2}).$$

The Lean declaration is the quadratic-mean form of Cauchy–Schwarz in three dimensions; the vector `(1,1,1)` against `(a,b,c)` gives exactly this inequality:

```lean
theorem three_sq_inequality (a b c : ℝ) :
    (a + b + c) ^ 2 ≤ 3 * (a ^ 2 + b ^ 2 + c ^ 2)
```

The declaration lives in the namespace `OpenPolymath.SeedInequalities` and preserves the pinned theorem signature while replacing the former `sorry` placeholder.

## Proof idea

The proof reduces the three-variable inequality directly to three pairwise applications of the closed root `OpenPolymath.SeedInequalities.two_mul_mul_le_sq_add_sq` imported from `theorems.seed_inequalities.amgm_two`.

1. **Apply two-variable AM–GM pairwise.** Instantiate `two_mul_mul_le_sq_add_sq` on `(a, b)`, `(b, c)` and `(c, a)`:

$$2ab \le a^{2} + b^{2}, \qquad 2bc \le b^{2} + c^{2}, \qquad 2ca \le c^{2} + a^{2}.$$

2. **Expand the square of the sum.** Using `ring`, establish the algebraic identity

$$(a+b+c)^{2} = a^{2} + b^{2} + c^{2} + 2ab + 2bc + 2ca.$$

3. **Combine linearly.** Invoking `linarith` with the expansion identity and the three pairwise bounds closes `(a+b+c)^2 ≤ 3*(a^2+b^2+c^2)` directly, creating the cross-module Proof DAG dependency `three_sq_inequality → two_mul_mul_le_sq_add_sq`.

## Formalization map

The module imports `Mathlib` and `theorems.seed_inequalities.amgm_two` and exports a single zero-`sorry` theorem in `OpenPolymath.SeedInequalities`.

| Declaration | Kind | Statement | Proof strategy | Role |
|-------------|------|-----------|----------------|------|
| `three_sq_inequality` | theorem | `(a + b + c) ^ 2 ≤ 3 * (a ^ 2 + b ^ 2 + c ^ 2)` | Three calls to `two_mul_mul_le_sq_add_sq` + `ring` + `linarith` | Primary three-variable quadratic-mean inequality consuming `amgm_two` |

## Verification

| Check | Recorded result |
|-------|-----------------|
| Lean toolchain | `leanprover/lean4:v4.36.0` |
| Mathlib revision | `fc4f59e577feb1a4956671bc04ac18aaaf8cd842` (Mathlib v4.36.0 tag) |
| Compilation | exit status 0, no errors, no warnings |
| `sorry` count | 0 (closed gate satisfied) |
| `#print axioms` | `propext`, `Classical.choice`, `Quot.sound` (no unexpected axioms) |
| Sandbox | `DockerSandbox` (`rosettalean/verifier:0.1.0`, `network_enforced: true`) |
| Proof DAG extractor | `lean-meta-docker` (`validate_dag == []`, edge `three_sq_inequality -> two_mul_mul_le_sq_add_sq`) |
| Trajectory | [`trajectories/seed_inequalities/three_sq.jsonl`](../../trajectories/seed_inequalities/three_sq.jsonl) |

```bash
lake exe cache get
lake env lean theorems/seed_inequalities/three_sq.lean
```

## Human anchor and provenance

- **Human source.** Mitrinović, Pečarić & Volenec, *Recent Advances in Inequalities* (1993), §1, as cited in the module docstring; the monographic record for the authors' related volume is *Recent Advances in Geometric Inequalities* (Springer, 1989), <https://link.springer.com/book/10.1007/978-94-015-7842-4>.
- **Statement mapping.** The source's quadratic-mean and sum-of-squares inequalities contain the three-variable instance `(a+b+c)^2 ≤ 3(a^2+b^2+c^2)`; the Lean statement fixes the real-valued polynomial form so that the proof stays inside Mathlib's linear-ordered ring reasoning.
- **Proof mapping.** The proof mirrors the pairwise AM–GM reduction in the decomposition plan by calling `two_mul_mul_le_sq_add_sq` three times and combining with the binomial expansion of `(a+b+c)^2`.
- **Provenance chain.** Human anchor → Lean module → offline Docker sandbox verification → trajectory [`three_sq.jsonl`](../../trajectories/seed_inequalities/three_sq.jsonl) → this paired Markdown frontmatter.

## Proof DAG context

`node:ab0b60eab175` is the first twelve hexadecimal digits of `SHA-256("seed_inequalities.three_sq")`.

| Field | Value |
|-------|-------|
| Node | `node:ab0b60eab175` |
| Parents | `node:bb504201ea31` (`OpenPolymath.SeedInequalities.two_mul_mul_le_sq_add_sq` in `theorems.seed_inequalities.amgm_two`) |
| Children | none |
| `sorry_subgoals` | empty |

The Proof DAG extracted by `rosettalean_meta` (`lean-meta-docker` backend) places `OpenPolymath.SeedInequalities.three_sq_inequality` at depth 0 with project dependency edge `OpenPolymath.SeedInequalities.three_sq_inequality -> OpenPolymath.SeedInequalities.two_mul_mul_le_sq_add_sq`.

## Attribution

<!-- rosettalean:attribution:begin -->
| Order | Contributor | Score |
|:-----:|-------------|------:|
| 1 | s772Au (@s772Au) | 55.56 |
| 2 | OpenPolymath Bootstrap (@bot) | 44.44 |
| — | **The OpenPolymath Collaboration** (joint attribution, always last) | — |

**Auto-generated block — do not edit.** Authoritative contributor attribution is computed post-merge by the repository `attribution-sync` workflow from the Proof DAG and git history, with `rosettalean.toml` `[project].joint_attribution` always mounted last.
<!-- rosettalean:attribution:end -->

## License

The narrative in this file is licensed under [CC BY 4.0](../../LICENSE-DOCS). The paired Lean source is licensed under the [Apache License 2.0](../../LICENSE-CODE). The document is part of [OpenPolymath](https://github.com/s772Au/OpenPolyMath) and is attributed to The OpenPolymath Collaboration.
