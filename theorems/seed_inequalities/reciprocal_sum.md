---
schema_version: 1
id: openpolymath.seed_inequalities.reciprocal_sum
title: Reciprocal-sum inequality for three positive reals
domain: seed_inequalities
lean_file: theorems/seed_inequalities/reciprocal_sum.lean
status: verified
source_ref: Hardy, G. H., Littlewood, J. E., & Pólya, G. — Inequalities, 2nd edition (Cambridge University Press, 1952), Chapter II, §2.4 (harmonic-geometric-arithmetic mean chain).
formal_statement: "∀ a b c : ℝ, 0 < a → 0 < b → 0 < c → (a + b + c) * (1 / a + 1 / b + 1 / c) ≥ 9"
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
    score: 59.88
    contributions:
      - declaration: OpenPolymath.SeedInequalities.reciprocal_sum_three
        weight: 90.91
  - name: OpenPolymath Bootstrap
    handle: bot
    email: bot@openpolymath.local
    score: 40.12
    contributions:
      - declaration: OpenPolymath.SeedInequalities.two_mul_mul_le_sq_add_sq
        weight: 60.0
      - declaration: OpenPolymath.SeedInequalities.reciprocal_sum_three
        weight: 0.91
trajectory_hash: sha256:0a7ba3a70b325a96dd9fbdef0817d51e49e7a19d41979852061a7ddea41ccf77
joint_attribution: The OpenPolymath Collaboration
---

# Reciprocal-sum inequality for three positive reals

> **Status:** closed (verified, zero `sorry`) · **Branch:** `seed_inequalities` · **Proof DAG node:** `node:becc8b0d1301` · **Issue:** #6
>
> This file is the human-readable pair of the Lean module `theorems/seed_inequalities/reciprocal_sum.lean`. The module compiles with zero `sorry` clauses and reduces `reciprocal_sum_three` to `OpenPolymath.SeedInequalities.two_mul_mul_le_sq_add_sq` and `OpenPolymath.SeedInequalities.sq_add_sq_sub_two_mul` from `theorems.seed_inequalities.amgm_two`, passing the network-denied Docker kernel check and `#print axioms` audit. This node also serves as the cross-branch bridge anchor of the `[Conjecture-RSI]` fixture [005-conjecture-rsi-reciprocal-bridge.md](../../docs/seed_issues/005-conjecture-rsi-reciprocal-bridge.md).

## Statement

For positive real numbers `a`, `b` and `c`,

$$(a+b+c)\left(\frac{1}{a}+\frac{1}{b}+\frac{1}{c}\right) \ge 9.$$

The Lean declaration carries the positivity hypotheses explicitly, keeping the pinned statement unchanged while closing the tracked `sorry`:

```lean
theorem reciprocal_sum_three (a b c : ℝ) (ha : 0 < a) (hb : 0 < b) (hc : 0 < c) :
    (a + b + c) * (1 / a + 1 / b + 1 / c) ≥ 9
```

The declaration lives in the namespace `OpenPolymath.SeedInequalities` and is paired with this narrative under RosettaLean's paired-document check.

## Proof idea

The proof bridges the harmonic–arithmetic mean comparison (`H ≤ A`) to the closed two-variable AM–GM root `theorems.seed_inequalities.amgm_two`:

1. **Apply two-variable AM–GM cyclically.** From `two_mul_mul_le_sq_add_sq` on `(b, c)`, `(c, a)` and `(a, b)`, deduce `0 ≤ b^2 + c^2 - 2bc` and its two cyclic variants; multiplying by the positive scalars `a, b, c > 0` via `mul_nonneg` yields nonnegative residual terms `a(b^2 + c^2 - 2bc)`, `b(c^2 + a^2 - 2ca)` and `c(a^2 + b^2 - 2ab)`.

2. **Establish the cyclic-square identity.** Using `ring` together with `sq_add_sq_sub_two_mul` from `amgm_two`, expand and rewrite

$$(a+b+c)(ab+bc+ca) - 9abc = a(b-c)^{2} + b(c-a)^{2} + c(a-b)^{2},$$

   and combine with the three nonnegative terms via `linarith` to conclude `9abc ≤ (a+b+c)(ab+bc+ca)`.

3. **Clear denominators.** Because `0 < a * b * c` (`positivity`), `field_simp; ring` expresses `(a+b+c)(1/a+1/b+1/c)` as `((a+b+c)(ab+bc+ca))/(abc)`, and `le_div_iff₀` closes the goal cleanly.

## Formalization map

The module imports `Mathlib` and `theorems.seed_inequalities.amgm_two` and exports a single zero-`sorry` theorem in `OpenPolymath.SeedInequalities`.

| Declaration | Kind | Statement | Proof strategy | Role |
|-------------|------|-----------|----------------|------|
| `reciprocal_sum_three` | theorem | `(a + b + c) * (1 / a + 1 / b + 1 / c) ≥ 9` | `two_mul_mul_le_sq_add_sq` + `sq_add_sq_sub_two_mul` + `ring` + `linarith` + `field_simp` | Primary three-variable reciprocal-sum inequality consuming `amgm_two` |

## Verification

| Check | Recorded result |
|-------|-----------------|
| Lean toolchain | `leanprover/lean4:v4.36.0` |
| Mathlib revision | `fc4f59e577feb1a4956671bc04ac18aaaf8cd842` (Mathlib v4.36.0 tag) |
| Compilation | exit status 0, no errors, no warnings |
| `sorry` count | 0 (closed gate satisfied) |
| `#print axioms` | `propext`, `Classical.choice`, `Quot.sound` (no unexpected axioms) |
| Sandbox | `DockerSandbox` (`rosettalean/verifier:0.1.0`, `network_enforced: true`) |
| Proof DAG extractor | `lean-meta-docker` (`validate_dag == []`, edge `reciprocal_sum_three -> two_mul_mul_le_sq_add_sq`) |
| Trajectory | [`trajectories/seed_inequalities/reciprocal_sum.jsonl`](../../trajectories/seed_inequalities/reciprocal_sum.jsonl) |

```bash
lake exe cache get
lake env lean theorems/seed_inequalities/reciprocal_sum.lean
```

## Human anchor and provenance

- **Human source.** Hardy, Littlewood & Pólya, *Inequalities*, 2nd edition (Cambridge University Press, 1952), Chapter II, §2.4, where the harmonic, geometric and arithmetic means are compared. Scan: <https://archive.org/details/inequalities0000hard_s5h4>.
- **Statement mapping.** HLP's mean comparison `H ≤ A` for three positive reals rearranges into `(a+b+c)(1/a+1/b+1/c) ≥ 9`, avoiding a separate harmonic-mean definition while preserving positivity hypotheses explicitly.
- **Proof mapping.** The cyclic-square reduction consumes `two_mul_mul_le_sq_add_sq` and `sq_add_sq_sub_two_mul` from `amgm_two`, realizing the cross-branch bridge proposal in [005-conjecture-rsi-reciprocal-bridge.md](../../docs/seed_issues/005-conjecture-rsi-reciprocal-bridge.md).
- **Provenance chain.** Human anchor → Lean module → offline Docker sandbox verification → trajectory [`reciprocal_sum.jsonl`](../../trajectories/seed_inequalities/reciprocal_sum.jsonl) → this paired Markdown frontmatter.

## Proof DAG context

`node:becc8b0d1301` is the first twelve hexadecimal digits of `SHA-256("seed_inequalities.reciprocal_sum")`.

| Field | Value |
|-------|-------|
| Node | `node:becc8b0d1301` |
| Parents | `node:bb504201ea31` (`OpenPolymath.SeedInequalities.two_mul_mul_le_sq_add_sq` in `theorems.seed_inequalities.amgm_two`) |
| Children | none |
| `sorry_subgoals` | empty |

The Proof DAG extracted by `rosettalean_meta` (`lean-meta-docker` backend) places `OpenPolymath.SeedInequalities.reciprocal_sum_three` at depth 0 with project dependency edge `OpenPolymath.SeedInequalities.reciprocal_sum_three -> OpenPolymath.SeedInequalities.two_mul_mul_le_sq_add_sq`.

## Attribution

<!-- rosettalean:attribution:begin -->
| Order | Contributor | Score |
|:-----:|-------------|------:|
| 1 | s772Au (@s772Au) | 59.88 |
| 2 | OpenPolymath Bootstrap (@bot) | 40.12 |
| — | **The OpenPolymath Collaboration** (joint attribution, always last) | — |

**Auto-generated block — do not edit.** Authoritative contributor attribution is computed post-merge by the repository `attribution-sync` workflow from the Proof DAG and git history, with `rosettalean.toml` `[project].joint_attribution` always mounted last.
<!-- rosettalean:attribution:end -->

## License

The narrative in this file is licensed under [CC BY 4.0](../../LICENSE-DOCS). The paired Lean source is licensed under the [Apache License 2.0](../../LICENSE-CODE). The document is part of [OpenPolymath](https://github.com/s772Au/OpenPolyMath) and is attributed to The OpenPolymath Collaboration.
