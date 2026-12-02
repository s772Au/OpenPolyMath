---
schema_version: 1
id: openpolymath.seed_inequalities.amgm_two
title: "Two-variable AM-GM inequality"
domain: seed_inequalities
lean_file: theorems/seed_inequalities/amgm_two.lean
status: verified
source_ref: "Hardy, G. H., Littlewood, J. E., & Pólya, G. — Inequalities, 2nd edition (Cambridge University Press, 1952), Chapter II, §2.1."
formal_statement: "∀ x y : ℝ, 2 * x * y ≤ x ^ 2 + y ^ 2"
dependencies:
  - name: Mathlib
    layer: infrastructure
    module: Mathlib
    kind: unknown
contributors:
  - name: "Day-1 Vertical Slice Contributors"
    handle: OpenPolymath
    score: 0.6
  - name: "RosettaLean Verification Maintainers"
    handle: RosettaLean
    score: 0.4
joint_attribution: "The OpenPolymath Collaboration"
trajectory_hash: "sha256:bca0991ced6c7fc8e2cc5121bc53c874f9844f9033c06147dc7e0bbb9f939f85"
---

# Two-variable AM-GM inequality

> **Status:** closed · **Branch:** `seed_inequalities` · **Proof DAG node:** `node:bb504201ea31` · **Verification report:** `local-verify-seed-amgm-two`
>
> This file is the human-readable pair of the Lean module `theorems/seed_inequalities/amgm_two.lean`. The module is verified with zero `sorry` clauses and is the root of the Day-1 Proof DAG; the generated slice report is [Day-1 Vertical Slice: Seed Inequalities](../../papers/2026_seed-inequalities.md).

## Statement

For all real numbers `x` and `y`,

$$2xy \le x^{2} + y^{2}.$$

Over the reals this is equivalent to the completing-the-square fact `(x-y)^2 \ge 0`, and for nonnegative `x` and `y` it is the polynomial form of the two-variable arithmetic mean–geometric mean inequality. Writing `u = x^2` and `v = y^2` for `x, y \ge 0` gives the familiar mean statement

$$\sqrt{uv} \le \frac{u+v}{2}.$$

The Lean module records the real-valued polynomial form and its symmetric presentation:

```lean
theorem two_mul_mul_le_sq_add_sq (x y : ℝ) :
    2 * x * y ≤ x ^ 2 + y ^ 2

theorem sq_add_sq_ge_two_mul_mul (x y : ℝ) :
    x ^ 2 + y ^ 2 ≥ 2 * x * y
```

Both declarations live in the namespace `OpenPolymath.SeedInequalities` and are imported by the library entry point `OpenPolymath.lean`, so `lake build` covers them.

## Proof idea

The proof is a single completing-the-square step. For arbitrary reals `x` and `y`:

$$(x-y)^2 \ge 0 \;\Longrightarrow\; x^2 - 2xy + y^2 \ge 0 \;\Longrightarrow\; 2xy \le x^2 + y^2.$$

Equality holds exactly when `x = y`. In Lean, `sq_nonneg (x - y)` supplies the nonnegative square and `nlinarith` normalizes the polynomial goal against that hypothesis. The module also exposes the underlying identity

$$x^{2} + y^{2} - 2xy = (x-y)^{2}$$

as the rewrite lemma `sq_add_sq_sub_two_mul`, proved by `ring`, so that downstream nodes can reuse the completing-the-square reduction instead of re-running a nonlinear arithmetic search.

## Formalization map

The module contains exactly three declarations. All three are in `OpenPolymath.SeedInequalities` and none of them carries a `sorry`.

| Declaration | Kind | Statement | Proof terminator | Role |
|-------------|------|-----------|------------------|------|
| `sq_add_sq_sub_two_mul` | lemma | `x ^ 2 + y ^ 2 - 2 * x * y = (x - y) ^ 2` | `ring` | Canonical completing-the-square identity; kept as the reusable rewrite for downstream reductions. It is not a proof dependency of the two corollaries below, which close directly from `sq_nonneg`. |
| `two_mul_mul_le_sq_add_sq` | theorem | `2 * x * y ≤ x ^ 2 + y ^ 2` | `nlinarith [sq_nonneg (x - y)]` | Primary statement and the payload consumed by the three child nodes of the Proof DAG. |
| `sq_add_sq_ge_two_mul_mul` | theorem | `x ^ 2 + y ^ 2 ≥ 2 * x * y` | `linarith [two_mul_mul_le_sq_add_sq x y]` | Symmetric orientation of the same inequality, for consumers that read the sum of squares on the left-hand side. |

The identity lemma and the symmetric theorem are intentionally part of the public surface even though the Day-1 slice does not need them: they let later nodes state their reductions in the orientation that matches the human anchor, without re-deriving either direction.

## Verification

The closed-state gate requires a zero `sorry` count. The recorded verification was produced by the RosettaLean composite action (`rosettalean/rosettalean/action@v1`), which runs Lean inside a network-denied Docker sandbox (`sandbox: "docker"`, `allow-local-sandbox: "false"`).

```bash
lake exe cache get
lake env lean theorems/seed_inequalities/amgm_two.lean
lake build
```

| Check | Recorded result |
|-------|-----------------|
| Lean toolchain | `leanprover/lean4:v4.36.0` |
| Mathlib revision | `fc4f59e577feb1a4956671bc04ac18aaaf8cd842` (Mathlib v4.36.0 tag) |
| Compilation | exit status 0, no errors, no warnings attributed to unfinished proofs |
| `sorry` count | 0 (closed gate satisfied) |
| Verifier | `rosettalean/rosettalean/action@v1` |
| Report id | `local-verify-seed-amgm-two` (outputs: `verdict`, `checked`, `sorry-count`, `report`) |
| Verified at | 2026-12-02T06:30:00Z |
| Network during verification | none; the action restores the Lake/Mathlib cache before running the Docker-sandboxed kernel check |

Reports are written under `.rosettalean/reports` and are not committed to this repository.

## Human anchor and provenance

- **Human source.** Hardy, Littlewood & Pólya, *Inequalities*, 2nd edition (Cambridge University Press, 1952), Chapter II, §2.1: the arithmetic mean–geometric mean inequality for two nonnegative numbers. A scanned copy is available at <https://archive.org/details/inequalities0000hard_s5h4>.
- **Statement mapping.** The human source states the inequality for nonnegative reals with a square root; the Lean declaration records the equivalent polynomial form over all reals. On nonnegative pairs the two statements agree under the substitution `u = x^2`, `v = y^2`; over all reals the polynomial form is the stronger statement, because it drops the nonnegativity hypothesis rather than adding one.
- **Proof mapping.** HLP's completing-the-square argument is mirrored one-to-one: the square `(x-y)^2` is nonnegative, expansion and rearrangement give `2xy \le x^2 + y^2`, and the equality case is `x = y`.
- **Provenance chain.** Human anchor → Lean module → offline verification report `local-verify-seed-amgm-two` → this frontmatter → verified trajectory `traj-seed-0001` in [trajectories/index.toml](../../trajectories/index.toml) → the generated paper [Day-1 Vertical Slice: Seed Inequalities](../../papers/2026_seed-inequalities.md). The module docstring in the Lean file names the same anchor.

## Proof DAG context

`node:bb504201ea31` is derived deterministically from the theorem identifier: it is the first twelve hexadecimal digits of `SHA-256("seed_inequalities.amgm_two")`.

| Field | Value |
|-------|-------|
| Node | `node:bb504201ea31` |
| Parents | none |
| Children | `node:26ec064b9a4e` (Cauchy–Schwarz), `node:ab0b60eab175` (three-variable quadratic mean), `node:becc8b0d1301` (reciprocal sum) |
| `sorry_subgoals` | empty |

The node is the root of the Day-1 DAG because it is the only node without parents, the only node whose proof is closed, and the shared reduction target of all three children: each child reduces to the completing-the-square pattern proved here. Edge direction follows consumption: a child node depends on its parents, so `node:bb504201ea31` → `node:26ec064b9a4e` means that the Cauchy–Schwarz task is expected to consume this module. The current DAG frontier is the three open children, each with one tracked `sorry` and its own paired markdown file.

## Attribution

<!-- rosettalean:attribution:begin -->
| Order | Contributor | Score |
|:-----:|-------------|------:|
| 1 | Day-1 Vertical Slice Contributors (@OpenPolymath) | 0.60 |
| 2 | RosettaLean Verification Maintainers (@RosettaLean) | 0.40 |
| — | **The OpenPolymath Collaboration** (joint attribution, always last) | — |

**Auto-generated block — do not edit.** Individual contributors are emitted in descending score order by RosettaLean's Proof DAG attribution engine; the joint attribution is appended after them from `rosettalean.toml` `[project].joint_attribution`. Hand edits fail admission.
<!-- rosettalean:attribution:end -->

## License

The narrative in this file is licensed under [CC BY 4.0](../../LICENSE-DOCS). The paired Lean source is licensed under the [Apache License 2.0](../../LICENSE-CODE). The document is part of [OpenPolymath](https://github.com/OpenPolymath/OpenPolymath) and is attributed to The OpenPolymath Collaboration.
