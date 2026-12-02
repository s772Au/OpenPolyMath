---
schema: openpolymath/v1
theorem_id: seed_inequalities.reciprocal_sum
title: "Reciprocal-sum inequality for three positive reals"
branch: seed_inequalities
lean_path: theorems/seed_inequalities/reciprocal_sum.lean
status: open
license: CC-BY-4.0
human_anchors:
  - citation: "Hardy, G. H., Littlewood, J. E., & Pólya, G. — Inequalities, 2nd edition (Cambridge University Press, 1952)"
    locator: "Chapter II, §2.4 (harmonic, geometric and arithmetic means)"
    url: "https://archive.org/details/inequalities0000hard_s5h4"
proof_dag:
  node: "node:becc8b0d1301"
  parents:
    - "node:bb504201ea31"
  children: []
  sorry_subgoals:
    - seed_inequalities.reciprocal_sum.cyclic-square-identity
trajectories: []
authors:
  - name: The OpenPolymath Collaboration
    github: openpolymath
    weight: 1.0
    role: collective
rosettalean:
  verified: false
  verifier: RosettaLean/rosettalean-action@v1
  toolchain: leanprover/lean4:v4.36.0
  mathlib_rev: fc4f59e577feb1a4956671bc04ac18aaaf8cd842
  verified_at: "2026-12-02T06:30:00Z"
  sorry_count: 1
  report_id: local-verify-seed-reciprocal-sum
---

# Reciprocal-sum inequality for three positive reals

> **Status:** open (one tracked `sorry`) · **Branch:** `seed_inequalities` · **Proof DAG node:** `node:becc8b0d1301` · **Verification report:** `local-verify-seed-reciprocal-sum`
>
> This file is the human-readable pair of the Lean module `theorems/seed_inequalities/reciprocal_sum.lean`. The module compiles with an intentional `sorry` and is tracked as an open task; the open-state report `local-verify-seed-reciprocal-sum` records `sorry-count = 1`. This node is also the anchor of the `[Conjecture-RSI]` fixture [005-conjecture-rsi-reciprocal-bridge.md](../../docs/seed_issues/005-conjecture-rsi-reciprocal-bridge.md).

## Statement

For positive real numbers `a`, `b` and `c`,

$$(a+b+c)\left(\frac{1}{a}+\frac{1}{b}+\frac{1}{c}\right) \ge 9.$$

The Lean declaration carries the positivity hypotheses explicitly, so no division is performed outside the positive cone:

```lean
theorem reciprocal_sum_three (a b c : ℝ) (ha : 0 < a) (hb : 0 < b) (hc : 0 < c) :
    (a + b + c) * (1 / a + 1 / b + 1 / c) ≥ 9
```

The declaration lives at line 21 of the module, in the namespace `OpenPolymath.SeedInequalities`, and its proof body is the single `sorry` at line 23. The companion markdown is this file; RosettaLean mode `pair-sync` requires both to exist with the same stem.

## Why this node is open

- **It is an unclaimed task backed by a conjecture proposal.** The statement itself is a `[Prove-Sorry]` target; the `[Conjecture-RSI]` fixture in issue #5 argues that closing it is worth doing because the proof doubles as a cross-branch bridge between the mean-inequality reasoning and the closed seed DAG.
- **The `sorry` is deliberate and tracked.** The skeleton is part of the Day-1 vertical slice; the protocol allows `sorry` in open tasks (`allow_sorry_in_open_tasks = true`) and requires zero `sorry` only when a node becomes `status: closed`.
- **The claim window is short.** The task is published as issue #4 in the seed issue fixture numbering; claims live for `claim_ttl_hours = 2` and expired claims are swept every 30 minutes.
- **The current state is recorded.** The open-state report is `local-verify-seed-reciprocal-sum` with `verified: false` and `sorry_count: 1`; the authors block remains a collective-only placeholder.

## Connection to HM–AM

The statement is the three-variable reciprocal comparison between the arithmetic mean `A = (a+b+c)/3` and the harmonic mean `H = 3/(1/a + 1/b + 1/c)`. The classical mean chain `H \le G \le A` therefore gives

$$\frac{3}{\frac{1}{a}+\frac{1}{b}+\frac{1}{c}} \le \frac{a+b+c}{3},$$

and multiplying through by the positive factor `3(1/a + 1/b + 1/c)` yields exactly `(a+b+c)(1/a + 1/b + 1/c) \ge 9`. Equality holds when `a = b = c`. In the repository, this is the human-anchored point where the harmonic-mean side of the literature meets the polynomial seed branch: the module docstring calls the node a bridge between the seed slice and the order/algebra reasoning already used by the closed `amgm_two` root.

## Decomposition plan

1. **Clear denominators.** Since `a, b, c > 0`, the product `abc` is positive. Multiply the target by `abc`, or equivalently rewrite the reciprocals with `field_simp`, to obtain the polynomial goal

$$(a+b+c)(ab+bc+ca) \ge 9abc.$$

2. **Use the cyclic-square identity.** A direct expansion gives

$$(a+b+c)(ab+bc+ca) - 9abc = a(b-c)^{2} + b(c-a)^{2} + c(a-b)^{2}.$$

Each term is a positive coefficient times a square, hence nonnegative: `0 < a`, `0 < b`, `0 < c` and `(b-c)^2, (c-a)^2, (a-b)^2 \ge 0`. This is the same completing-the-square pattern as the root node, applied cyclically.

3. **Close in Lean.** Prove the identity with `have h : ... := by ring`, then discharge the nonnegativity with `nlinarith [mul_nonneg ha.le (sq_nonneg (b - c)), mul_nonneg hb.le (sq_nonneg (c - a)), mul_nonneg hc.le (sq_nonneg (a - b))]` after clearing the divisions. The expected tactic budget is one `ring` identity, one denominator cleanup and one nonlinear step; that is the basis of the compression estimate recorded in the conjecture fixture.

4. **Keep the interface stable.** Theorem name, argument order, hypothesis order `(ha, hb, hc)`, namespace and statement stay fixed across closure; only the proof body and frontmatter status fields change.

## Claiming this task

1. Comment `/claim`; mode `claim` atomically sets the `claimed` label, writes the hidden `<!-- rosettalean:claim {...} -->` marker and posts a confirmation comment.
2. The CLI path is `rosettalean-cli task claim --issue 4` (demo numbering; substitute the live issue number). The claim is exclusive for `2` hours; `claim-gc` releases expired claims with the `claim-expired` label.
3. At most `3` active claims per contributor; the `expires_at` value in the marker is authoritative.
4. Open a proof pull request referencing the issue within `accepted_pr_grace_minutes = 120`. The closure must keep `.lean`/`.md` pairing, valid `openpolymath/v1` frontmatter, and must not add axioms or `unsafe` declarations.
5. The conjecture fixture issue #5 is the companion proposal: read it before claiming so that the bridge and compression evidence are part of the closure narrative.

## Verification expectations

| Phase | Expected `sorry` count | Gate |
|-------|-------------------------|------|
| Open (current) | 1 | Mode `verify` accepts the declared expected count for `status: open` and records the tracked `sorry`. |
| Closure | 0 | Mode `verify` rejects a closed node with a nonzero `sorry` count; a fresh zero-`sorry` report is required. |

```bash
lake exe cache get
lake env lean theorems/seed_inequalities/reciprocal_sum.lean
lake build
```

Verification is offline (`offline: true`, `sandbox: true`, `network: none`); the pinned Mathlib cache is restored by the separate `mathlib-cache` mode. The compiler exits 0 on a `sorry` file with a warning, so the closure gate is the action's `sorry-count` output, not the Lean exit code.

## Human anchor and provenance

- **Human source.** Hardy, Littlewood & Pólya, *Inequalities*, 2nd edition (Cambridge University Press, 1952), Chapter II, §2.4, where the harmonic, geometric and arithmetic means are compared. Scan: <https://archive.org/details/inequalities0000hard_s5h4>.
- **Statement mapping.** HLP's mean comparison gives `H \le A` for three positive reals; the Lean statement records the equivalent product form `(a+b+c)(1/a+1/b+1/c) \ge 9`, which avoids introducing a separate harmonic-mean definition in Mathlib and keeps the proof inside the existing real-number API.
- **Proof mapping.** The cyclic-square decomposition is the arithmetic behind `A \ge H` written in polynomial form; it reuses the completing-the-square witness of the root node rather than importing a mean-inequality library.
- **Provenance state.** Anchor recorded in the module docstring and this frontmatter; authors remain collective-only until verification (`verified: false`, `sorry_count: 1`, report `local-verify-seed-reciprocal-sum`). This node is the designated anchor for the `[Conjecture-RSI]` fixture in issue #5, which records its compression and bridge evidence.

## Proof DAG context

`node:becc8b0d1301` is the first twelve hexadecimal digits of `SHA-256("seed_inequalities.reciprocal_sum")`.

| Field | Value |
|-------|-------|
| Node | `node:becc8b0d1301` |
| Parents | `node:bb504201ea31` (closed two-variable AM-GM root) |
| Children | none |
| `sorry_subgoals` | `seed_inequalities.reciprocal_sum.cyclic-square-identity` |

The node is the third frontier child of the closed root, a sibling of `node:26ec064b9a4e` and `node:ab0b60eab175`. It is the node the `[Conjecture-RSI]` proposal selects as the bridge: its proof consumes the root's completing-the-square reduction while its mean-inequality reading connects the seed branch to the harmonic-mean literature. No node consumes it yet, so it remains a frontier task with one `sorry` subgoal id naming the cyclic-square identity.

## Attribution

<!-- rosettalean:attribution:begin -->
| Order | Author | GitHub | Weight |
|:-----:|--------|--------|:------:|
| 1 | The OpenPolymath Collaboration | [openpolymath](https://github.com/openpolymath) | 1.00 collective |

**Auto-generated block — do not edit.** Produced by `RosettaLean/rosettalean-action@v1` (mode `attribution-sync`). An open, unverified node carries only the provisional collective row at weight 1.00; on closure the row is replaced by the descending-weight author block of the verified node, with the collective signature always last.
<!-- rosettalean:attribution:end -->

## License

The narrative in this file is licensed under [CC BY 4.0](../../LICENSE-DOCS). The paired Lean source is licensed under the [Apache License 2.0](../../LICENSE-CODE). The document is part of [OpenPolymath](https://github.com/OpenPolymath/OpenPolymath) and is attributed to The OpenPolymath Collaboration.
