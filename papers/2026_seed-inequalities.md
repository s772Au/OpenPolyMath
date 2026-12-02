---
schema: openpolymath/v1
paper_id: 2026_seed-inequalities
title: "Day-1 Vertical Slice: Seed Inequalities"
branch: seed_inequalities
status: generated
license: CC-BY-4.0
generated_by: RosettaLean/rosettalean-action@v1
generated_at: "2026-12-02T06:30:00Z"
sbom: papers/sbom/mathlib-v4.36.0.toml
proof_dag_root: node:bb504201ea31
authors:
  - name: Day-1 Vertical Slice Contributors
    github: OpenPolymath
    weight: 0.6
  - name: RosettaLean Verification Maintainers
    github: RosettaLean
    weight: 0.4
  - name: The OpenPolymath Collaboration
    github: openpolymath
    role: collective
---

> **Generated document — do not edit.** This paper is rendered by `RosettaLean/rosettalean-action@v1` (mode `attribution-sync`) at 2026-12-02T06:30:00Z from the paired theorem files, the Proof DAG, the verification reports and the SBOM. It is overwritten wholesale on the next generation run; corrections belong in the upstream inputs listed in [papers/README.md](README.md). It reports verified state only and introduces no new mathematical claims.

# Day-1 Vertical Slice: Seed Inequalities

## Abstract

This report records the Day-1 vertical slice of OpenPolymath: one closed and verified seed theorem, the two-variable arithmetic mean–geometric mean inequality (Proof DAG node `node:bb504201ea31`, zero `sorry`, report `local-verify-seed-amgm-two`), together with three deliberately open child tasks that share the same completing-the-square reduction (Cauchy–Schwarz in two dimensions, the three-variable quadratic mean, and a reciprocal-sum inequality). The slice demonstrates the whole protocol path — paired Lean/Markdown artifacts, a Proof DAG, offline sandboxed verification, claim tracking, attribution weights, a pinned SBOM, a verified trajectory and this generated paper — on a minimal, human-anchored mathematical foundation. The report adds no new mathematics: every mathematical statement it contains is a verbatim restatement of a paired theorem file, and every status claim is drawn from a recorded verification result. The single verified result is `two_mul_mul_le_sq_add_sq`; the three remaining nodes are pending tasks with three tracked `sorry` clauses between them.

## 1 Introduction

OpenPolymath is a pure-text repository for machine-verified mathematics: every theorem is a paired `.lean`/`.md` artifact, every dependency is an edge in a Proof DAG, and every status change is mediated by a GitHub issue, a time-boxed claim and an offline verification action. The Day-1 vertical slice exists to prove that the entire loop works end to end before the repository scales to larger branches. Rather than starting with a spectacular theorem, the slice starts with the smallest human-anchored inequality that can carry the full machinery: the two-variable AM–GM seed, whose proof is one completing-the-square step.

The slice has three parts. First, a closed root node, verified with zero `sorry` and recorded in trajectory `traj-seed-0001`. Second, three open child tasks, each backed by a checked-in `[Prove-Sorry]` fixture and each compiling with exactly one tracked `sorry`. Third, the generated accounting artifacts that make the state auditable: the Proof DAG, the SBOM, the trajectory index, the attribution tables and this paper.

This paper is generated, not authored as a narrative. It makes no new mathematical claim, states no conjecture as a result, and its tables are rendered from source frontmatter. A reader who wants to check the report should reproduce the Lean verification (§5) and compare the recorded report ids; a reader who wants to change the report should change the upstream artifacts described in [papers/README.md](README.md).

## 2 Formalized Results

Exactly one node in this report is a formalized result. The other three rows are pending tasks, listed because the Proof DAG requires them for context, and are not results in any sense.

| Node | Theorem | Lean file | Markdown pair | Status | `sorry` | Verification report |
|------|---------|-----------|---------------|--------|-----------|---------------------|
| `node:bb504201ea31` | `two_mul_mul_le_sq_add_sq` (with `sq_add_sq_sub_two_mul`, `sq_add_sq_ge_two_mul_mul`) | [amgm_two.lean](../theorems/seed_inequalities/amgm_two.lean) | [amgm_two.md](../theorems/seed_inequalities/amgm_two.md) | **closed**, verified | 0 | `local-verify-seed-amgm-two` |
| `node:26ec064b9a4e` | `cauchy_schwarz_two` | [cauchy_schwarz.lean](../theorems/seed_inequalities/cauchy_schwarz.lean) | [cauchy_schwarz.md](../theorems/seed_inequalities/cauchy_schwarz.md) | open, pending | 1 | `local-verify-seed-cauchy-schwarz` |
| `node:ab0b60eab175` | `three_sq_inequality` | [three_sq.lean](../theorems/seed_inequalities/three_sq.lean) | [three_sq.md](../theorems/seed_inequalities/three_sq.md) | open, pending | 1 | `local-verify-seed-three-sq` |
| `node:becc8b0d1301` | `reciprocal_sum_three` | [reciprocal_sum.lean](../theorems/seed_inequalities/reciprocal_sum.lean) | [reciprocal_sum.md](../theorems/seed_inequalities/reciprocal_sum.md) | open, pending | 1 | `local-verify-seed-reciprocal-sum` |

The verified result states that for all reals `x` and `y`,

$$2xy \le x^{2} + y^{2},$$

with the completing-the-square identity `x^2 + y^2 - 2xy = (x-y)^2` exposed as a supporting lemma and the symmetric inequality `x^2 + y^2 \ge 2xy` exposed as a second theorem. The three pending rows are the Cauchy–Schwarz inequality `(ac+bd)^2 \le (a^2+b^2)(c^2+d^2)`, the quadratic-mean inequality `(a+b+c)^2 \le 3(a^2+b^2+c^2)`, and the reciprocal-sum inequality `(a+b+c)(1/a+1/b+1/c) \ge 9` for positive arguments. The branch carries three tracked `sorry` clauses, all confined to `status: open` nodes; the closed node carries none. No declaration in the slice introduces an axiom outside Lean's kernel and Mathlib, and no `unsafe` declaration exists in the paired sources.

## 3 Proof DAG

The branch is a single connected component with four nodes and three edges.

| Edge | Parent | Child | Consumption |
|------|--------|-------|-------------|
| 1 | `node:bb504201ea31` | `node:26ec064b9a4e` | The Cauchy–Schwarz task reduces to the root's completing-the-square identity after the substitution `u = ac+bd`, `v = ad-bc`. |
| 2 | `node:bb504201ea31` | `node:ab0b60eab175` | The quadratic-mean task sums three instances of the root's pairwise inequality. |
| 3 | `node:bb504201ea31` | `node:becc8b0d1301` | The reciprocal-sum task uses the cyclic completing-the-square identity in the same algebraic style as the root. |

```text
node:bb504201ea31  (amgm_two, closed, 0 sorry)
├── node:26ec064b9a4e  (cauchy_schwarz, open, 1 sorry)
├── node:ab0b60eab175  (three_sq, open, 1 sorry)
└── node:becc8b0d1301  (reciprocal_sum, open, 1 sorry)
```

Node identifiers are deterministic: `node:<12-hex>` is the first twelve hexadecimal digits of the SHA-256 digest of the corresponding theorem identifier. Node `node:bb504201ea31` is therefore the digest prefix of `seed_inequalities.amgm_two`, and the three children derive in the same way from their own theorem ids.

The root is `node:bb504201ea31` for three independent reasons. It has no parents, so no other node's proof is a prerequisite for it. It is the only node whose verification status is closed. And all three children name the root's completing-the-square identity as the reduction target of their decomposition plans, so the root is the shared frontier of the slice. Edge direction follows consumption: a parent edge points to work that a child would otherwise have to re-derive. The frontier consists of the three open children; closing any of them adds a verified node but does not yet create a new bridge, which is why the `[Conjecture-RSI]` proposal in §6 targets the reciprocal node rather than a generic sorry.

## 4 Human Anchors

Every node is anchored to published human mathematics, and the paired markdown files record both the citation and the statement-mapping details.

| Node | Citation | Locator | URL |
|------|----------|---------|-----|
| `node:bb504201ea31` | Hardy, Littlewood & Pólya, *Inequalities*, 2nd ed. (Cambridge University Press, 1952) | Chapter II, §2.1 (two-variable arithmetic and geometric means) | <https://archive.org/details/inequalities0000hard_s5h4> |
| `node:26ec064b9a4e` | Hardy, Littlewood & Pólya, *Inequalities*, 2nd ed. (1952) | Chapter II (Cauchy–Schwarz; two-variable quadratic form) | <https://archive.org/details/inequalities0000hard_s5h4> |
| `node:ab0b60eab175` | Mitrinović, Pečarić & Volenec, *Recent Advances in Inequalities* (1993); related monographic record *Recent Advances in Geometric Inequalities* (Springer, 1989) | §1 (quadratic-mean and sum-of-squares inequalities) | <https://link.springer.com/book/10.1007/978-94-015-7842-4> |
| `node:becc8b0d1301` | Hardy, Littlewood & Pólya, *Inequalities*, 2nd ed. (1952) | Chapter II, §2.4 (harmonic, geometric and arithmetic means) | <https://archive.org/details/inequalities0000hard_s5h4> |

The anchors are citations, not novelty claims. The root node maps the HLP two-variable AM–GM statement to its real-valued polynomial form; the Cauchy–Schwarz node maps HLP's quadratic form to the determinant identity `(ad-bc)^2 \ge 0`; the quadratic-mean node maps the Mitrinović–Pečarić–Volenec sum-of-squares discussion to the three-variable polynomial form; and the reciprocal node maps the mean chain `H \le A` to the product inequality. Each mapping is documented in the corresponding paired markdown file, so the provenance is auditable without leaving the repository.

## 5 Reproduction

The slice is pinned to Lean `leanprover/lean4:v4.36.0` and Mathlib revision `fc4f59e577feb1a4956671bc04ac18aaaf8cd842` (the Mathlib v4.36.0 tag). A clean checkout reproduces the artifact as follows:

```bash
lake exe cache get
lake env lean theorems/seed_inequalities/amgm_two.lean
lake env lean theorems/seed_inequalities/cauchy_schwarz.lean
lake env lean theorems/seed_inequalities/three_sq.lean
lake env lean theorems/seed_inequalities/reciprocal_sum.lean
lake build
```

| File | Expected local result | Expected verification result |
|------|----------------------|------------------------------|
| `amgm_two.lean` | exit 0, no `sorry` warning | `sorry-count = 0`; closed gate satisfied |
| `cauchy_schwarz.lean` | exit 0 with one `sorry` warning | `sorry-count = 1`; accepted for `status: open` |
| `three_sq.lean` | exit 0 with one `sorry` warning | `sorry-count = 1`; accepted for `status: open` |
| `reciprocal_sum.lean` | exit 0 with one `sorry` warning | `sorry-count = 1`; accepted for `status: open` |
| `lake build` | builds the library entry point `OpenPolymath.lean` | not used as a gate; the paired-file check is mode `verify` |

Two policies matter for reproducibility. First, local reproduction and verification are separated: `lake exe cache get` needs network access to restore the pinned Mathlib cache, while the verification action runs with `offline: true`, `sandbox: true` and `network: none` and consumes the restored cache. Second, the authoritative result is the action's report, not the compiler exit code: a `sorry` file compiles successfully, so the zero-`sorry` requirement for closed nodes is enforced by mode `verify` and recorded as `sorry-count` in the report. Mode `static-precheck` never executes untrusted Lean, and the repository forbids committing binary artifacts such as `.olean` files or build logs.

## 6 Recursive Self-Improvement

The slice is designed to feed the recursive-self-improvement flywheel: open nodes become claims, verified closures become attribution weight and regenerated papers, and improvement proposals must pass hard anti-mediocrity gates before they can claim work.

The gates are configured in `rosettalean.toml` and apply to `[Conjecture-RSI]` and `[Refactor-Compress]` proposals:

| Gate | Configuration | Effect |
|------|---------------|--------|
| Minimum compression gain | `min_compression_gain = 0.15` under metric `proof_lines_and_whnf_steps` | A proposal whose proof compression is below 0.15 is rejected. |
| Cross-branch bridge | `require_cross_branch_bridge = true` | A conjecture must connect branches that were previously disconnected in the Proof DAG. |
| Human-anchor distance | `max_human_anchor_distance = 2` | A conjecture must stay within two hops of a human-anchored sorry tree. |
| Triviality policy | `trivial_identity_policy = "reject"` | Renaming wrappers and trivial identities are rejected. |
| Claim hygiene | `claim_ttl_hours = 2`, `max_active_claims_per_user = 3`, sweep every 30 minutes | Claims are exclusive but temporary; expired claims are released. |
| Attribution weights | `proven_node = 1.0`, `closed_sorry = 0.25`, `compression_gain = 0.5`, `cross_branch_bridge = 0.75`, `independent_review = 0.25` | Verified work and reviewed compression/bridge contributions earn descending-weight credit. |

The next claims of the slice are listed below. They are proposals and pending tasks, not accomplishments; this report does not claim that any of them has happened.

| Issue | Template | Target | Expected effect |
|-------|----------|--------|-----------------|
| #2 | `[Prove-Sorry]` | `theorems/seed_inequalities/cauchy_schwarz.lean` | Removes one `sorry` from the frontier; adds the first verified child node. |
| #3 | `[Prove-Sorry]` | `theorems/seed_inequalities/three_sq.lean` | Removes one `sorry` and supplies the reusable pairwise-sum pattern. |
| #4 | `[Prove-Sorry]` | `theorems/seed_inequalities/reciprocal_sum.lean` | Removes one `sorry` and completes the three-child frontier. |
| #5 | `[Conjecture-RSI]` | Bridge proposal for `node:becc8b0d1301` | Claims a cross-branch bridge between the mean-inequality literature chain and the seed branch, with an estimated compression gain of 0.31 and human-anchor distance 0. |
| #6 | `[Refactor-Compress]` | `theorems/seed_inequalities/amgm_two.lean` and the three planned closures | Lifts the completing-the-square witness into a named helper and is projected to compress the four proof scripts by an estimated gain of 0.23 (above the 0.15 gate). |

Closing a node is not the end of the loop: the closure flips attributions from the collective placeholder to descending weights, `attribution-sync` regenerates this paper and the SBOM, and `trajectories/index.toml` gains a verified entry. The slice therefore exercises the full cycle — verify, attribute, publish, propose — on a branch small enough to audit in one sitting.

## 7 Attribution & Provenance

The paper mirrors the closed seed's author block, computed by attribution-sync from the Proof DAG weights and the independent review record.

| Order | Author | GitHub | Weight |
|:-----:|--------|--------|:------:|
| 1 | Day-1 Vertical Slice Contributors | [OpenPolymath](https://github.com/OpenPolymath) | 0.60 |
| 2 | RosettaLean Verification Maintainers | [RosettaLean](https://github.com/RosettaLean) | 0.40 |
| 3 | The OpenPolymath Collaboration | [openpolymath](https://github.com/openpolymath) | collective (always last, never numbered) |

Numeric weights are descending and sum to 1.00. Entries below `min_weight_to_sign = 0.05` do not sign generated artifacts; the collective signature is always last. The paper is managed by RosettaLean: it is generated by `RosettaLean/rosettalean-action@v1`, its author order and weights are recomputed by mode `attribution-sync`, and hand edits are rejected rather than merged. Authorship of the paper tracks authorship of the verified formalization and confers no independent claim.

Provenance runs from the human anchors through the paired theorem files to the recorded verification reports, then to the trajectory index and this paper. Mathlib appears in the provenance only as a pinned software dependency: its authors are cited in the SBOM and are not authors of this paper, of the theorem artifacts or of the repository's knowledge artifacts. The provenance chain for the slice is:

```text
human anchors (§4)
  → paired theorem files (theorems/seed_inequalities/*.lean + *.md)
  → offline verification reports (.rosettalean/reports)
  → verified trajectory traj-seed-0001
  → generated paper (this file) + generated SBOM (Appendix A)
```

## Appendix A. SBOM reference

The pinning data for this slice is the generated SBOM [papers/sbom/mathlib-v4.36.0.toml](sbom/mathlib-v4.36.0.toml), schema `openpolymath-sbom/v1`. It records:

- **Baseline:** Lean toolchain `leanprover/lean4:v4.36.0` (Lean `4.36.0`) and Mathlib `v4.36.0` at revision `fc4f59e577feb1a4956671bc04ac18aaaf8cd842`.
- **Direct dependencies:** `lean4 4.36.0` (Apache-2.0) and `mathlib4 v4.36.0` (Apache-2.0), each with its upstream source and role.
- **Transitive policy:** entries are enumerated from `lake-manifest.json` by attribution-sync and are never hand-edited; the Day-1 slice resolves no transitive Lake package beyond the two direct entries.
- **Citation:** Mathlib is cited as a dependency only (`sbom_citation_policy = "mathlib_in_sbom_only"`); Mathlib authors are not OpenPolymath authors.

The SBOM is generated by the same attribution run as this paper. Editing it by hand is prohibited and is detected as drift; the source of truth is `rosettalean.toml` `[lean]` plus the resolved Lake manifest. See [papers/sbom/README.md](sbom/README.md) for the field-by-field description.

## Appendix B. Trajectory reference

The closed root node is recorded as verified trajectory `traj-seed-0001` in [trajectories/index.toml](../trajectories/index.toml). Only verified closed proofs enter the trajectory index; the three open nodes are tracked as issues (#2, #3, #4) and are explicitly not trajectories.

| Field | Value |
|-------|-------|
| Trajectory id | `traj-seed-0001` |
| Theorem node | `node:bb504201ea31` (`seed_inequalities.amgm_two`) |
| Lean path | `theorems/seed_inequalities/amgm_two.lean` |
| Markdown pair | `theorems/seed_inequalities/amgm_two.md` |
| Status | verified |
| Verified at | 2026-12-02T06:30:00Z |
| Toolchain / Mathlib | `leanprover/lean4:v4.36.0` / `fc4f59e577feb1a4956671bc04ac18aaaf8cd842` |
| Proof steps | 3 |
| `sorry` count | 0 |
| Compression gain | 0.0 |
| Cross-branch bridge | false |
| Human-anchor distance | 0 |
| Authors | Day-1 Vertical Slice Contributors; RosettaLean Verification Maintainers |
| Report id | `local-verify-seed-amgm-two` |

The trajectory index is a lightweight metadata index: it stores identifiers, hashes-free path references, verification timestamps, step counts and attribution, never tactic traces, build logs, `olean` files or other large artifacts. The verifiable evidence for the trajectory is the Lean source plus the recorded report id.

---

**Generated by `RosettaLean/rosettalean-action@v1` (mode `attribution-sync`) at 2026-12-02T06:30:00Z. Do not edit this file by hand; regenerate it from the source artifacts described in [papers/README.md](README.md).**

Documentation license: [CC BY 4.0](../LICENSE-DOCS). Lean sources: [Apache License 2.0](../LICENSE-CODE). © The OpenPolymath Collaboration.
