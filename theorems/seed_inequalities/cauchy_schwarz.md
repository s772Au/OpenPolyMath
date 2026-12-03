---
schema_version: 1
id: openpolymath.seed_inequalities.cauchy_schwarz
title: "Two-dimensional Cauchy-Schwarz inequality"
domain: seed_inequalities
lean_file: theorems/seed_inequalities/cauchy_schwarz.lean
status: open_sorry
source_ref: "Hardy, G. H., Littlewood, J. E., & Pólya, G. — Inequalities, 2nd edition (Cambridge University Press, 1952), Chapter II (Cauchy-Schwarz; two-variable quadratic form)."
formal_statement: "∀ a b c d : ℝ, (a * c + b * d) ^ 2 ≤ (a ^ 2 + b ^ 2) * (c ^ 2 + d ^ 2)"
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
- **The `sorry` is deliberate and tracked.** The skeleton is part of the Day-1 vertical slice: it exercises the full issue → claim → proof → verify → attribution loop on a small, human-anchored statement. The protocol permits exactly one placeholder in a `status: open_sorry` pair and requires zero `sorry` only when the pair becomes `status: verified`.
- **The claim window is short and renewable.** The task is published as issue #2 in the seed issue fixture numbering; a lease lasts `[claims].ttl_hours = 2` and expired leases are released by the claim sweep.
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

1. Comment `/claim <worker-id>` on the live issue. The worker waits for the referee lease `/claimed-by @<login> until <ISO-8601 UTC>` before starting; if no referee bot answers, the deterministic first-come fallback in `spec/claim-protocol.md` applies.
2. The supported CLI path is `rosettalean-cli run --issue 2 --verifier-backend local` (demo numbering; the worker claims, translates, verifies and opens the pull request). A lease lasts `[claims].ttl_hours = 2` and is renewed with `/renew` before half the lease elapses.
3. A contributor may hold at most `[claims].max_active_claims_per_user = 3` active claims. The lease comment's `until` timestamp is authoritative; use `/release` to return a claim to the pool.
4. Open a proof pull request that references the issue. The closure pull request must keep the pair intact: same-stem `.lean` and `.md` files, valid frontmatter per `spec/schemas/frontmatter.schema.json`, and no `sorry`, `axiom`, `unsafe`, `native_decide` or other admission escape hatches.
5. Closing the pair changes `status` from `open_sorry` to `verified` and records the `sha256:` hash of the accompanying trajectory JSONL; the attribution engine then regenerates the contributor block and the paper/SBOM bundle.

## Verification expectations

| Phase | Expected `sorry` count | Gate |
|-------|-------------------------|------|
| Open (current) | 1 | The RosettaLean action accepts exactly one tracked `sorry` for `status: open_sorry` and records it in the kernel report. |
| Closure | 0 | A `verified` module with any `sorry` fails admission; the closure pull request must attach a fresh RosettaLean report whose `sorry-count` is 0. |

```bash
lake exe cache get
lake env lean theorems/seed_inequalities/cauchy_schwarz.lean
lake build
```

Verification runs in the action's Docker sandbox with `sandbox: "docker"`, `allow-local: "false"` and no network. The action performs static admission, the kernel check and pair conformance in one fail-closed pipeline. Note that plain `lake env lean` on a `sorry` file exits successfully with a warning; the zero-`sorry` requirement is enforced by the action's `sorry-count` output, not by Lean's exit code.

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
| Order | Contributor | Score |
|:-----:|-------------|------:|
| 1 | OpenPolymath Claim Pool (@openpolymath) | 100.00 (provisional) |
| — | **The OpenPolymath Collaboration** (joint attribution, always last) | — |

**Auto-generated block — do not edit.** An unverified `open_sorry` pair carries a provisional claim-pool contributor row; on closure the Proof DAG attribution engine replaces it with the descending-score contributor block. The joint attribution is always appended last from `rosettalean.toml` `[project].joint_attribution`.
<!-- rosettalean:attribution:end -->

## License

The narrative in this file is licensed under [CC BY 4.0](../../LICENSE-DOCS). The paired Lean source is licensed under the [Apache License 2.0](../../LICENSE-CODE). The document is part of [OpenPolymath](https://github.com/OpenPolymath/OpenPolymath) and is attributed to The OpenPolymath Collaboration.
