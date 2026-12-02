---
schema: openpolymath/v1
theorem_id: seed_inequalities.cauchy_schwarz
title: "Two-dimensional Cauchy-Schwarz inequality"
branch: seed_inequalities
lean_path: theorems/seed_inequalities/cauchy_schwarz.lean
status: open
license: CC-BY-4.0
human_anchors:
  - citation: "Hardy, G. H., Littlewood, J. E., & Pólya, G. — Inequalities, 2nd edition (Cambridge University Press, 1952)"
    locator: "Chapter II (Cauchy–Schwarz inequality; quadratic form in two real variables)"
    url: "https://archive.org/details/inequalities0000hard_s5h4"
proof_dag:
  node: "node:26ec064b9a4e"
  parents:
    - "node:bb504201ea31"
  children: []
  sorry_subgoals:
    - seed_inequalities.cauchy_schwarz.completing-square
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
  report_id: local-verify-seed-cauchy-schwarz
---

# Two-dimensional Cauchy-Schwarz inequality

> **Status:** open (one tracked `sorry`) · **Branch:** `seed_inequalities` · **Proof DAG node:** `node:26ec064b9a4e` · **Verification report:** `local-verify-seed-cauchy-schwarz`
>
> This file is the human-readable pair of the Lean module `theorems/seed_inequalities/cauchy_schwarz.lean`. The module compiles with an intentional `sorry` and is tracked as an open task; it is not a closed theorem and makes no claim of verified status. The open-state report `local-verify-seed-cauchy-schwarz` records `sorry-count = 1`.

## Statement

For all real numbers `a`, `b`, `c` and `d`,

$$(ac + bd)^{2} \le (a^{2} + b^{2})(c^{2} + d^{2}).$$

The Lean statement is the two-dimensional real instance of Cauchy–Schwarz, written in polynomial form so that no inner-product-space library is required:

```lean
theorem cauchy_schwarz_two (a b c d : ℝ) :
    (a * c + b * d) ^ 2 ≤ (a ^ 2 + b ^ 2) * (c ^ 2 + d ^ 2)
```

The declaration lives at line 22 of the module, in the namespace `OpenPolymath.SeedInequalities`, and its proof body is the single `sorry` at line 24. The companion markdown is this file; RosettaLean mode `pair-sync` requires both to exist with the same stem.

## Why this node is open

- **It is an unclaimed task, not an unsolved mathematical problem.** The inequality is elementary and true; the node is open because nobody has claimed and closed it, not because the mathematics is unknown.
- **The `sorry` is deliberate and tracked.** The skeleton is part of the Day-1 vertical slice: it exercises the full issue → claim → proof → verify → attribution loop on a small, human-anchored statement. The protocol allows `sorry` in open tasks (`allow_sorry_in_open_tasks = true`) and requires zero `sorry` only when a node becomes `status: closed`.
- **The claim window is short and renewable.** The task is published as issue #2 in the seed issue fixture numbering; a claim lives for `claim_ttl_hours = 2` and is swept every 30 minutes by `claim-gc`.
- **The current state is recorded, not hidden.** The open-state report id is `local-verify-seed-cauchy-schwarz` with `verified: false` and `sorry_count: 1`; no individual author credit has been allocated yet, and the collective signature alone holds the document.

## Decomposition plan

The intended proof is a two-step reduction to the closed root `seed_inequalities.amgm_two`.

1. **Isolate the residual square.** Expand the right-hand side and subtract the left-hand side:

$$(a^{2}+b^{2})(c^{2}+d^{2}) - (ac+bd)^{2} = (ad-bc)^{2}.$$

2. **Introduce the substitution named in the module docstring.** Put

$$u = ac + bd, \qquad v = ad - bc.$$

Then the parallelogram identity

$$u^{2} + v^{2} = (a^{2}+b^{2})(c^{2}+d^{2})$$

holds by `ring`, and the target inequality becomes `u^2 ≤ u^2 + v^2`, which is immediate because `v^2 ≥ 0`.

3. **Reduce to the closed seed.** Instantiate `sq_add_sq_sub_two_mul (a*d) (b*c)` from the root module to turn `(ad)^2 + (bc)^2 - 2*(ad)*(bc)` into `(ad-bc)^2`, then close with `sq_nonneg (a*d - b*c)`. The likely one-line terminator is `nlinarith [sq_nonneg (a*d - b*c)]`; the refactor task in issue #6 would instead let the proof cite a named `sq_completion_nonneg` helper.

4. **Keep the interface stable.** The theorem name, argument order, namespace and statement must not change when the proof lands; only the proof body and the `status`, `authors` and `rosettalean` frontmatter fields are updated by the closure pull request.

## Claiming this task

1. Comment `/claim` on the live issue. `RosettaLean/rosettalean-action@v1` (mode `claim`) performs an atomic check-and-set of the `claimed` label, writes the hidden marker comment `<!-- rosettalean:claim {...} -->` and posts a confirmation comment.
2. The CLI path is `rosettalean-cli task claim --issue 2` (demo numbering; use the live issue number when the template is filed in a tracker). The claim is exclusive for `2` hours; `claim-gc` releases expired claims with the `claim-expired` label.
3. A contributor may hold at most `3` active claims. The `expires_at` field of the claim marker is authoritative; do not reopen a claim after expiry without a fresh `/claim`.
4. Open a proof pull request that references the issue within `accepted_pr_grace_minutes = 120` after the claim. The closure pull request must keep the pairing intact: same-stem `.lean` and `.md` files, valid `openpolymath/v1` frontmatter, and no new axioms or `unsafe` declarations.
5. Closing the node flips `status` to `closed`, sets `rosettalean.verified: true` and `sorry_count: 0` with a fresh report id, and lets `attribution-sync` recompute the author block from the collective-only placeholder to the verified weights.

## Verification expectations

| Phase | Expected `sorry` count | Gate |
|-------|-------------------------|------|
| Open (current) | 1 | Mode `verify` accepts the declared expected count for `status: open`; the report records a passing verdict with the tracked `sorry`. |
| Closure | 0 | Mode `verify` rejects any `status: closed` node with a nonzero `sorry` count; the closure pull request must attach a fresh report whose `sorry-count` is 0. |

```bash
lake exe cache get
lake env lean theorems/seed_inequalities/cauchy_schwarz.lean
lake build
```

Verification runs offline: `offline: true`, `sandbox: true`, `network: none`. The `static-precheck` mode never executes untrusted Lean; the `mathlib-cache` mode restores the pinned Mathlib cache before the sandboxed check. Note that plain `lake env lean` on a `sorry` file exits successfully with a warning; the zero-`sorry` requirement is enforced by the verification action, not by Lean's exit code.

## Human anchor and provenance

- **Human source.** Hardy, Littlewood & Pólya, *Inequalities*, 2nd edition (Cambridge University Press, 1952), Chapter II, where Cauchy's inequality and its two-variable quadratic form are developed. Scan: <https://archive.org/details/inequalities0000hard_s5h4>.
- **Statement mapping.** HLP present Cauchy–Schwarz in the general sum form; the Lean statement fixes the two-dimensional real case `(ac+bd)^2 \le (a^2+b^2)(c^2+d^2)`, i.e. the determinant form `(ad-bc)^2 \ge 0`. The restriction is deliberate: the Day-1 slice keeps the statement inside the polynomial fragment of Mathlib so that the proof reduces to the closed root without inner-product-space dependencies.
- **Proof mapping.** The residual-square decomposition above is the same completing-the-square argument recorded in the root node; the substitution `u`, `v` is exactly the one named in the module docstring.
- **Provenance state.** The human anchor is recorded in the module docstring and this frontmatter, but the authors block remains collective-only until verification: `verified: false`, `sorry_count: 1`, report `local-verify-seed-cauchy-schwarz`.

## Proof DAG context

`node:26ec064b9a4e` is the first twelve hexadecimal digits of `SHA-256("seed_inequalities.cauchy_schwarz")`.

| Field | Value |
|-------|-------|
| Node | `node:26ec064b9a4e` |
| Parents | `node:bb504201ea31` (closed two-variable AM-GM root) |
| Children | none |
| `sorry_subgoals` | `seed_inequalities.cauchy_schwarz.completing-square` |

The node is a child of the closed root and a frontier node of the Day-1 DAG: it consumes the root's completing-the-square reduction, and no other node consumes it yet. Its single `sorry` subgoal id names the missing reduction step rather than a theorem node; the id is stable so that issue trackers, the verification report and the decomposition plan above can refer to the same fragment of work.

## Attribution

<!-- rosettalean:attribution:begin -->
| Order | Author | GitHub | Weight |
|:-----:|--------|--------|:------:|
| 1 | The OpenPolymath Collaboration | [openpolymath](https://github.com/openpolymath) | 1.00 collective |

**Auto-generated block — do not edit.** This table is produced by `RosettaLean/rosettalean-action@v1` (mode `attribution-sync`). While the node is open and unverified, the collective signature holds a provisional weight of 1.00 and the author list contains no individual entries. On closure, attribution-sync replaces this row with the descending-weight block of the verified node and always keeps the collective signature last.
<!-- rosettalean:attribution:end -->

## License

The narrative in this file is licensed under [CC BY 4.0](../../LICENSE-DOCS). The paired Lean source is licensed under the [Apache License 2.0](../../LICENSE-CODE). The document is part of [OpenPolymath](https://github.com/OpenPolymath/OpenPolymath) and is attributed to The OpenPolymath Collaboration.
