---
schema_version: 1
id: openpolymath.seed_inequalities.cauchy_schwarz
title: Two-dimensional Cauchy-Schwarz inequality
domain: seed_inequalities
lean_file: theorems/seed_inequalities/cauchy_schwarz.lean
status: verified
source_ref: Hardy, G. H., Littlewood, J. E., & Pólya, G. — Inequalities, 2nd edition (Cambridge University Press, 1952), Chapter II (Cauchy-Schwarz; two-variable quadratic form).
formal_statement: "∀ a b c d : ℝ, (a * c + b * d) ^ 2 ≤ (a ^ 2 + b ^ 2) * (c ^ 2 + d ^ 2)"
dependencies:
  - name: Mathlib
    layer: infrastructure
    module: Mathlib
    kind: unknown
contributors:
  - name: s772Au
    handle: s772Au
    email: s772Au@users.noreply.github.com
    score: 60.0
    contributions:
      - declaration: OpenPolymath.SeedInequalities.cauchy_schwarz_two
        weight: 60.0
  - name: OpenPolymath Bootstrap
    handle: bot
    email: bot@openpolymath.local
    score: 40.0
    contributions:
      - declaration: OpenPolymath.SeedInequalities.cauchy_schwarz_two
        weight: 40.0
trajectory_hash: sha256:b0be89911dbc31785b33a476b6aa69a02746b658fe53a69a4502f8d0cbe90109
joint_attribution: The OpenPolymath Collaboration
---

# Two-dimensional Cauchy-Schwarz inequality

> **Status:** closed (verified, zero `sorry`) · **Branch:** `seed_inequalities` · **Proof DAG node:** `node:26ec064b9a4e` · **Issue:** #2
>
> This file is the human-readable pair of the Lean module `theorems/seed_inequalities/cauchy_schwarz.lean`. The module compiles with zero `sorry` clauses and passes the network-denied Docker kernel check and `#print axioms` audit.

## Statement

For all real numbers `a`, `b`, `c` and `d`,

$$(ac + bd)^{2} \le (a^{2} + b^{2})(c^{2} + d^{2}).$$

The Lean statement is the two-dimensional real instance of Cauchy–Schwarz, written in polynomial form so that no inner-product-space library is required:

```lean
theorem cauchy_schwarz_two (a b c d : ℝ) :
    (a * c + b * d) ^ 2 ≤ (a ^ 2 + b ^ 2) * (c ^ 2 + d ^ 2)
```

The declaration lives at line 20 of the module in namespace `OpenPolymath.SeedInequalities` and keeps the pinned statement unchanged while closing the former `sorry` placeholder.

## Proof idea

The proof is a direct completing-the-square identity in real polynomial arithmetic, mirroring the reduction of the Day-1 root `seed_inequalities.amgm_two`.

1. **Expose the residual square.** Establish the polynomial identity

$$(a^{2}+b^{2})(c^{2}+d^{2}) - (ac+bd)^{2} = (ad-bc)^{2}$$

   using `ring`.

2. **Close by nonnegativity of squares.** Since `(a * d - b * c) ^ 2 ≥ 0` by `sq_nonneg (a * d - b * c)`, linear arithmetic (`linarith [sq_nonneg (a * d - b * c)]`) immediately yields `(a * c + b * d) ^ 2 ≤ (a ^ 2 + b ^ 2) * (c ^ 2 + d ^ 2)`.

This requires no extra project imports beyond `Mathlib` and keeps the proof term elementary and kernel-checked.

## Formalization map

The module contains a single theorem declaration in `OpenPolymath.SeedInequalities`, with zero `sorry` clauses.

| Declaration | Kind | Statement | Proof terminator | Role |
|-------------|------|-----------|------------------|------|
| `cauchy_schwarz_two` | theorem | `(a * c + b * d) ^ 2 ≤ (a ^ 2 + b ^ 2) * (c ^ 2 + d ^ 2)` | `ring` + `linarith [sq_nonneg (a * d - b * c)]` | Primary two-dimensional Cauchy–Schwarz inequality |

## Verification

| Check | Recorded result |
|-------|-----------------|
| Lean toolchain | `leanprover/lean4:v4.36.0` |
| Mathlib revision | `fc4f59e577feb1a4956671bc04ac18aaaf8cd842` (Mathlib v4.36.0 tag) |
| Compilation | exit status 0, no errors, no warnings |
| `sorry` count | 0 (closed gate satisfied) |
| `#print axioms` | `propext`, `Classical.choice`, `Quot.sound` (no unexpected axioms) |
| Sandbox | `DockerSandbox` (`rosettalean/verifier:0.1.0`, `network_enforced: true`) |
| Trajectory | [`trajectories/seed_inequalities/cauchy_schwarz.jsonl`](../../trajectories/seed_inequalities/cauchy_schwarz.jsonl) |

```bash
lake exe cache get
lake env lean theorems/seed_inequalities/cauchy_schwarz.lean
```

## Human anchor and provenance

- **Human source.** Hardy, Littlewood & Pólya, *Inequalities*, 2nd edition (Cambridge University Press, 1952), Chapter II, where Cauchy's inequality and its two-variable quadratic form are developed. Scan: <https://archive.org/details/inequalities0000hard_s5h4>.
- **Statement mapping.** HLP present Cauchy–Schwarz in the general sum form; the Lean statement fixes the two-dimensional real case `(ac+bd)^2 ≤ (a^2+b^2)(c^2+d^2)`, i.e. the determinant form `(ad-bc)^2 ≥ 0`.
- **Proof mapping.** The residual-square identity `(a^2+b^2)(c^2+d^2) - (ac+bd)^2 = (ad-bc)^2` mirrors HLP's quadratic-form proof and the completing-the-square strategy documented in the Day-1 slice.
- **Provenance chain.** Human anchor → Lean module → offline Docker sandbox verification → trajectory [`cauchy_schwarz.jsonl`](../../trajectories/seed_inequalities/cauchy_schwarz.jsonl) → this paired Markdown frontmatter.

## Proof DAG context

`node:26ec064b9a4e` is the first twelve hexadecimal digits of `SHA-256("seed_inequalities.cauchy_schwarz")`.

| Field | Value |
|-------|-------|
| Node | `node:26ec064b9a4e` |
| Related root | `node:bb504201ea31` (closed two-variable AM-GM root) |
| `sorry_subgoals` | empty |

The Proof DAG extracted by `rosettalean_meta` (`lean-meta-docker` backend) places `OpenPolymath.SeedInequalities.cauchy_schwarz_two` as the single project-layer root node over Mathlib infrastructure nodes.

## Attribution

<!-- rosettalean:attribution:begin -->
| Order | Contributor | Score |
|:-----:|-------------|------:|
| 1 | s772Au (@s772Au) | 60.0 |
| 2 | OpenPolymath Bootstrap (@bot) | 40.0 |
| — | **The OpenPolymath Collaboration** (joint attribution, always last) | — |

**Auto-generated block — do not edit.** Authoritative contributor attribution is computed post-merge by the repository `attribution-sync` workflow from the Proof DAG and git history, with `rosettalean.toml` `[project].joint_attribution` always mounted last.
<!-- rosettalean:attribution:end -->

## License

The narrative in this file is licensed under [CC BY 4.0](../../LICENSE-DOCS). The paired Lean source is licensed under the [Apache License 2.0](../../LICENSE-CODE). The document is part of [OpenPolymath](https://github.com/OpenPolymath/OpenPolyMath) and is attributed to The OpenPolymath Collaboration.
