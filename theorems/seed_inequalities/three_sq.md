---
schema_version: 1
id: openpolymath.seed_inequalities.three_sq
title: "Three-variable quadratic-mean inequality"
domain: seed_inequalities
lean_file: theorems/seed_inequalities/three_sq.lean
status: open_sorry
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
  - name: "OpenPolymath Claim Pool"
    handle: openpolymath
    score: 100.0
joint_attribution: "The OpenPolymath Collaboration"
trajectory_hash: ""
---

# Three-variable quadratic-mean inequality

> **Status:** open (one tracked `sorry`) · **Branch:** `seed_inequalities` · **Proof DAG node:** `node:ab0b60eab175` · **Verification report:** `local-verify-seed-three-sq`
>
> This file is the human-readable pair of the Lean module `theorems/seed_inequalities/three_sq.lean`. The module compiles with an intentional `sorry` and is tracked as an open task; the open-state report `local-verify-seed-three-sq` records `sorry-count = 1`. The module docstring notes that closing this node should expose a reusable `nlinarith` pattern for the `[Refactor-Compress]` follow-up in issue #6.

## Statement

For all real numbers `a`, `b` and `c`,

$$(a+b+c)^{2} \le 3\,(a^{2}+b^{2}+c^{2}).$$

The Lean declaration is the quadratic-mean form of Cauchy–Schwarz in three dimensions; the vector `(1,1,1)` against `(a,b,c)` gives exactly this inequality:

```lean
theorem three_sq_inequality (a b c : ℝ) :
    (a + b + c) ^ 2 ≤ 3 * (a ^ 2 + b ^ 2 + c ^ 2)
```

The declaration lives at line 20 of the module, in the namespace `OpenPolymath.SeedInequalities`, and its proof body is the single `sorry` at line 22. The companion markdown is this file; RosettaLean's paired-document check (`rosettalean-verify pairs` / action `mode: "verify"`) requires both to exist with the same stem.

## Why this node is open

- **It is an unclaimed task, not an open mathematical question.** The inequality is an elementary quadratic-mean identity; the node is open because no contributor has claimed and closed it yet.
- **The `sorry` is intentional.** As with the other Day-1 seeds, the skeleton exists to exercise the full issue → claim → proof → verify → attribution loop; the protocol permits exactly one placeholder while the pair is `status: open_sorry`.
- **The node is also a compression seed.** Its module docstring explicitly marks the closure as the source of a reusable `nlinarith` pattern that issue #6 can lift into a lemma; closing this node without that follow-up would leave the pattern duplicated across the three open proofs.
- **The current state is recorded.** The open-state report is `local-verify-seed-three-sq` with `verified: false` and `sorry_count: 1`; individual authorship remains unallocated and the collective signature alone holds the document.

## Decomposition plan

The proof has two equivalent presentations, both of which reduce to the closed root `seed_inequalities.amgm_two`.

1. **Complete the square pairwise.** Expand the difference:

$$3(a^{2}+b^{2}+c^{2}) - (a+b+c)^{2} = (a-b)^{2} + (b-c)^{2} + (c-a)^{2} \ge 0.$$

2. **Sum three instances of the closed seed.** Apply `two_mul_mul_le_sq_add_sq` to the pairs `(a,b)`, `(b,c)` and `(c,a)`. Adding the three inequalities gives

$$2(ab+bc+ca) \le 2(a^{2}+b^{2}+c^{2}),$$

which rearranges to `(a+b+c)^2 \le 3(a^2+b^2+c^2)`.

3. **Close in Lean.** The direct terminator is `nlinarith [sq_nonneg (a - b), sq_nonneg (b - c), sq_nonneg (c - a)]`; after the issue #6 refactor the same proof cites the named `sq_completion_nonneg` helper three times instead of spelling the hints inline. The three-hint variant is expected to cost more normalization steps than the two-variable seed, which is why the refactor is tracked separately.

4. **Keep the interface stable.** Theorem name, namespace and statement stay fixed across closure; only the proof body and frontmatter status fields change. Equality holds exactly when `a = b = c`, which follows from the sum of three nonnegative squares.

## Claiming this task

1. Comment `/claim <worker-id>` on the issue. The worker waits for the referee lease `/claimed-by @<login> until <ISO-8601 UTC>` before starting; the deterministic first-come fallback applies when no referee bot exists.
2. The supported CLI path is `rosettalean-cli run --issue 3 --verifier-backend local` (demo numbering; substitute the live issue number). A lease lasts `[claims].ttl_hours = 2` hours and is renewed with `/renew <worker-id> [until <ISO-8601 UTC>]`; `/release <worker-id>` returns it to the pool.
3. At most `[claims].max_active_claims_per_user = 3` active claims per contributor. The lease comment's `until` value is authoritative.
4. Open a proof pull request referencing the issue. The closure must keep the `.lean`/`.md` pairing, valid frontmatter per the upstream schema, and must not introduce `sorry`, `axiom`, `unsafe` or `native_decide`.
5. Closure changes `status` from `open_sorry` to `verified` and records the trajectory hash; `attribution-sync` then recomputes the contributor block and the paper/SBOM bundle.

## Verification expectations

| Phase | Expected `sorry` count | Gate |
|-------|-------------------------|------|
| Open (current) | 1 | The RosettaLean action accepts exactly one tracked `sorry` for `status: open_sorry` and records it in the kernel report. |
| Closure | 0 | A `verified` module with any `sorry` fails admission; a fresh zero-`sorry` report is required. |

```bash
lake exe cache get
lake env lean theorems/seed_inequalities/three_sq.lean
lake build
```

Verification runs in the action's Docker sandbox (`sandbox: "docker"`, `allow-local: "false"`, no network); the Lake/Mathlib cache is restored before the kernel check. A `sorry` file still exits 0 under plain `lake env lean` with a warning, so the closure gate is enforced by the action and its `sorry-count` output rather than by the compiler exit code.

## Human anchor and provenance

- **Human source.** Mitrinović, Pečarić & Volenec, *Recent Advances in Inequalities* (1993), §1, as cited in the module docstring; the monographic record for the authors' related volume is *Recent Advances in Geometric Inequalities* (Springer, 1989), <https://link.springer.com/book/10.1007/978-94-015-7842-4>.
- **Statement mapping.** The source's quadratic-mean and sum-of-squares inequalities contain the three-variable instance `(a+b+c)^2 \le 3(a^2+b^2+c^2)`; the Lean statement fixes the real-valued polynomial form so that the proof stays inside Mathlib's linear-ordered ring reasoning.
- **Proof mapping.** The source's argument is the sum of pairwise squares; here it is presented both as the three-instance sum of the closed AM-GM seed and as a direct `nlinarith` closure over three square witnesses.
- **Provenance state.** Anchor recorded in the module docstring and this frontmatter; authors remain collective-only until verification (`verified: false`, `sorry_count: 1`, report `local-verify-seed-three-sq`).

## Proof DAG context

`node:ab0b60eab175` is the first twelve hexadecimal digits of `SHA-256("seed_inequalities.three_sq")`.

| Field | Value |
|-------|-------|
| Node | `node:ab0b60eab175` |
| Parents | `node:bb504201ea31` (closed two-variable AM-GM root) |
| Children | none |
| `sorry_subgoals` | `seed_inequalities.three_sq.pairwise-amgm-sum` |

The node is a frontier child of the closed root. It is a sibling of `node:26ec064b9a4e` (Cauchy–Schwarz) and `node:becc8b0d1301` (reciprocal sum), and no node consumes it yet. The single `sorry` subgoal id names the missing pairwise-sum reduction, keeping the issue, the report and the decomposition plan aligned on one fragment of work.

## Attribution

<!-- rosettalean:attribution:begin -->
| Order | Contributor | Score |
|:-----:|-------------|------:|
| 1 | OpenPolymath Claim Pool (@openpolymath) | 100.00 (provisional) |
| — | **The OpenPolymath Collaboration** (joint attribution, always last) | — |

**Auto-generated block — do not edit.** An unverified `open_sorry` pair carries a provisional claim-pool contributor row; on closure the Proof DAG attribution engine replaces it with the descending-score contributor block. The joint attribution is always appended last from `rosettalean.toml` `[project].joint_attribution`.
<!-- rosettalean:attribution:end -->

## License

The narrative in this file is licensed under [CC BY 4.0](../../LICENSE-DOCS). The paired Lean source is licensed under the [Apache License 2.0](../../LICENSE-CODE). The document is part of [OpenPolymath](https://github.com/s772Au/OpenPolyMath) and is attributed to The OpenPolymath Collaboration.
