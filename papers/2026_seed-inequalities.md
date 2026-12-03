---
schema_version: 1
id: openpolymath.papers.seed_inequalities_2026
title: "Day-1 Vertical Slice: Seed Inequalities"
status: draft
source_ref: "Four paired seed files under theorems/seed_inequalities/; each pair carries its own literature citation."
dependencies:
  - name: Mathlib
    layer: infrastructure
  - name: openpolymath.seed_inequalities.amgm_two
    layer: project
  - name: openpolymath.seed_inequalities.cauchy_schwarz
    layer: project
  - name: openpolymath.seed_inequalities.three_sq
    layer: project
  - name: openpolymath.seed_inequalities.reciprocal_sum
    layer: project
contributors:
  - name: Day-1 Vertical Slice Contributors
    handle: OpenPolymath
    score: 60.0
  - name: RosettaLean Verification Maintainers
    handle: RosettaLean
    score: 40.0
joint_attribution: The OpenPolymath Collaboration
trajectory_hash: "sha256:bca0991ced6c7fc8e2cc5121bc53c874f9844f9033c06147dc7e0bbb9f939f85"
---

> **Generated document — do not edit.** This paper is rendered by the repository attribution workflow, using the RosettaLean composite action `rosettalean/rosettalean/action@v1` for the Proof DAG and attribution stage, at 2026-12-02T06:30:00Z from the paired theorem files, the Proof DAG artifacts, the verification reports and the SBOM. It is overwritten wholesale on the next generation run; corrections belong in the upstream inputs listed in [papers/README.md](README.md). It reports the current draft state (1 verified / 3 open_sorry) and introduces no new mathematical claims.

# Day-1 Vertical Slice: Seed Inequalities

## Abstract

This draft report records the Day-1 vertical slice of OpenPolymath at **1 verified / 3 open_sorry**: one verified seed theorem, the two-variable arithmetic mean–geometric mean inequality (pair `openpolymath.seed_inequalities.amgm_two`, zero `sorry`), together with three deliberately open child tasks that share the same completing-the-square reduction (Cauchy–Schwarz in two dimensions, the three-variable quadratic mean, and a reciprocal-sum inequality). The slice demonstrates the whole protocol path — paired Lean/Markdown artifacts, a Proof DAG, offline sandboxed verification, claim tracking, attribution weights, a pinned SBOM, a verified trajectory and this generated paper — on a minimal, literature-anchored mathematical foundation. The report adds no new mathematics: every mathematical statement it contains is a verbatim restatement of a paired theorem file, and every status claim is drawn from a recorded verification result. The single verified result is `two_mul_mul_le_sq_add_sq`; the three remaining pairs are pending tasks with three tracked `sorry` clauses between them.

## 1 Introduction

OpenPolymath is a pure-text repository for machine-verified mathematics: every theorem is a paired `.lean`/`.md` artifact, every dependency is an edge in a Proof DAG, and every status change is mediated by a GitHub issue, a time-boxed claim lease and an offline verification action. The Day-1 vertical slice exists to prove that the entire loop works end to end before the repository scales to larger domains. Rather than starting with a spectacular theorem, the slice starts with the smallest literature-anchored inequality that can carry the full machinery: the two-variable AM–GM seed, whose proof is one completing-the-square step.

The slice has three parts. First, a verified root pair, checked with zero `sorry` and recorded in a verified trajectory. Second, three open child tasks, each backed by a checked-in `[Prove-Sorry]` fixture and each compiling with exactly one tracked `sorry`. Third, the generated accounting artifacts that make the state auditable: the Proof DAG artifacts, the SBOM, the trajectory index, the contributor ledger and this paper.

This paper is generated, not authored as a narrative. It makes no new mathematical claim, states no conjecture as a result, and its tables are rendered from source frontmatter. A reader who wants to check the report should reproduce the Lean verification (§5) and compare the recorded hashes; a reader who wants to change the report should change the upstream artifacts described in [papers/README.md](README.md).

## 2 Formalized Results

Exactly one pair in this report is a formalized, verified result. The other three rows are pending tasks, listed because the Proof DAG requires them for context, and are not results in any sense.

| Pair id | Theorem | Lean file | Markdown pair | Status | `sorry` |
|------|---------|-----------|---------------|--------|:---:|
| `openpolymath.seed_inequalities.amgm_two` | `two_mul_mul_le_sq_add_sq` (with `sq_add_sq_sub_two_mul`, `sq_add_sq_ge_two_mul_mul`) | [amgm_two.lean](../theorems/seed_inequalities/amgm_two.lean) | [amgm_two.md](../theorems/seed_inequalities/amgm_two.md) | **verified** | 0 |
| `openpolymath.seed_inequalities.cauchy_schwarz` | `cauchy_schwarz_two` | [cauchy_schwarz.lean](../theorems/seed_inequalities/cauchy_schwarz.lean) | [cauchy_schwarz.md](../theorems/seed_inequalities/cauchy_schwarz.md) | `open_sorry`, pending | 1 |
| `openpolymath.seed_inequalities.three_sq` | `three_sq_inequality` | [three_sq.lean](../theorems/seed_inequalities/three_sq.lean) | [three_sq.md](../theorems/seed_inequalities/three_sq.md) | `open_sorry`, pending | 1 |
| `openpolymath.seed_inequalities.reciprocal_sum` | `reciprocal_sum_three` | [reciprocal_sum.lean](../theorems/seed_inequalities/reciprocal_sum.lean) | [reciprocal_sum.md](../theorems/seed_inequalities/reciprocal_sum.md) | `open_sorry`, pending | 1 |

The verified result states that for all reals `x` and `y`,

$$2xy \le x^{2} + y^{2},$$

with the completing-the-square identity `x^2 + y^2 - 2xy = (x-y)^2` exposed as a supporting lemma and the symmetric inequality `x^2 + y^2 \ge 2xy` exposed as a second theorem. The three pending rows are the Cauchy–Schwarz inequality `(ac+bd)^2 \le (a^2+b^2)(c^2+d^2)`, the quadratic-mean inequality `(a+b+c)^2 \le 3(a^2+b^2+c^2)`, and the reciprocal-sum inequality `(a+b+c)(1/a+1/b+1/c) \ge 9` for positive arguments. The domain carries three tracked `sorry` clauses, all confined to `open_sorry` pairs; the verified pair carries none. No declaration in the slice introduces an axiom outside Lean's kernel and Mathlib, and no `unsafe` declaration exists in the paired sources.

## 3 Proof DAG

The seed domain is a single connected component with four pairs and three dependency edges.

| Edge | Parent pair | Child pair | Consumption |
|------|--------|-------|-------------|
| 1 | `openpolymath.seed_inequalities.amgm_two` | `openpolymath.seed_inequalities.cauchy_schwarz` | The Cauchy–Schwarz task reduces to the root's completing-the-square identity after the substitution `u = ac+bd`, `v = ad-bc`. |
| 2 | `openpolymath.seed_inequalities.amgm_two` | `openpolymath.seed_inequalities.three_sq` | The quadratic-mean task sums three instances of the root's pairwise inequality. |
| 3 | `openpolymath.seed_inequalities.amgm_two` | `openpolymath.seed_inequalities.reciprocal_sum` | The reciprocal-sum task uses the cyclic completing-the-square identity in the same algebraic style as the root. |

~~~text
openpolymath.seed_inequalities.amgm_two            verified, 0 sorry
├── openpolymath.seed_inequalities.cauchy_schwarz  open_sorry, 1 sorry
├── openpolymath.seed_inequalities.three_sq        open_sorry, 1 sorry
└── openpolymath.seed_inequalities.reciprocal_sum  open_sorry, 1 sorry
~~~

The edge set is exactly the project-layer `dependencies` recorded in each paired Markdown frontmatter; the generated Proof DAG artifact for each pair (`dag/<domain>/<name>.json`) is validated against `spec/schemas/dag.schema.json` and is what the attribution engine walks.

The root is the root for three independent reasons. It has no project dependency, so no other pair's proof is a prerequisite for it. It is the only pair whose verification status is verified. And all three children name the root's theorem in their `dependencies` project layer, so the root is the shared frontier of the slice. Edge direction follows consumption: a parent edge points to work that a child would otherwise have to re-derive. The frontier consists of the three open children; closing any of them adds a verified node but does not yet create a new bridge, which is why the `[Conjecture-RSI]` proposal in §6 targets the reciprocal node rather than a generic sorry.

## 4 Literature references

Every pair is anchored to published human mathematics; each paired Markdown records the citation in its `source_ref` field.

| Pair id | Citation | Locator | URL |
|------|----------|---------|-----|
| `openpolymath.seed_inequalities.amgm_two` | Hardy, Littlewood & Pólya, *Inequalities*, 2nd ed. (Cambridge University Press, 1952) | Chapter II, §2.1 (two-variable arithmetic and geometric means) | <https://archive.org/details/inequalities0000hard_s5h4> |
| `openpolymath.seed_inequalities.cauchy_schwarz` | Hardy, Littlewood & Pólya, *Inequalities*, 2nd ed. (1952) | Chapter II (Cauchy–Schwarz; two-variable quadratic form) | <https://archive.org/details/inequalities0000hard_s5h4> |
| `openpolymath.seed_inequalities.three_sq` | Mitrinović, Pečarić & Volenec, *Recent Advances in Inequalities* (1993); related monographic record *Recent Advances in Geometric Inequalities* (Springer, 1989) | §1 (quadratic-mean and sum-of-squares inequalities) | <https://link.springer.com/book/10.1007/978-94-015-7842-4> |
| `openpolymath.seed_inequalities.reciprocal_sum` | Hardy, Littlewood & Pólya, *Inequalities*, 2nd ed. (1952) | Chapter II, §2.4 (harmonic, geometric and arithmetic means) | <https://archive.org/details/inequalities0000hard_s5h4> |

The references are citations, not novelty claims. The root pair maps the HLP two-variable AM–GM statement to its real-valued polynomial form; the Cauchy–Schwarz pair maps HLP's quadratic form to the determinant identity `(ad-bc)^2 \ge 0`; the quadratic-mean pair maps the Mitrinović–Pečarić–Volenec sum-of-squares discussion to the three-variable polynomial form; and the reciprocal pair maps the mean chain `H \le A` to the product inequality. Each mapping is documented in the corresponding paired Markdown file, so the provenance is auditable without leaving the repository.

## 5 Reproduction

The slice is pinned to Lean `leanprover/lean4:v4.36.0` and Mathlib revision `fc4f59e577feb1a4956671bc04ac18aaaf8cd842` (the Mathlib v4.36.0 tag). A clean checkout reproduces the artifact as follows:

~~~bash
lake exe cache get
lake env lean theorems/seed_inequalities/amgm_two.lean
lake env lean theorems/seed_inequalities/cauchy_schwarz.lean
lake env lean theorems/seed_inequalities/three_sq.lean
lake env lean theorems/seed_inequalities/reciprocal_sum.lean
lake build
~~~

| File | Expected local result | Expected verification result |
|------|----------------------|------------------------------|
| `amgm_two.lean` | exit 0, no `sorry` warning | zero `sorry`; `verified` gate satisfied |
| `cauchy_schwarz.lean` | exit 0 with one `sorry` warning | one `sorry`; accepted for `open_sorry` |
| `three_sq.lean` | exit 0 with one `sorry` warning | one `sorry`; accepted for `open_sorry` |
| `reciprocal_sum.lean` | exit 0 with one `sorry` warning | one `sorry`; accepted for `open_sorry` |
| `lake build` | builds the library entry point `OpenPolymath.lean` | not used as an admission gate; the paired-file check is the admission pipeline |

Two policies matter for reproducibility. First, local reproduction and verification are separated: `lake exe cache get` needs network access to restore the pinned Mathlib cache, while the verification action runs with a network-denied sandbox and consumes the restored cache. Second, the authoritative result is the admission report, not the compiler exit code: a `sorry` file compiles successfully, so the zero-`sorry` requirement for verified pairs is enforced by the static and kernel stages of the action and recorded in the report. The repository forbids committing binary artifacts such as `.olean` files or build logs.

## 6 Recursive Self-Improvement

The slice is designed to feed the recursive-self-improvement flywheel: open pairs become claims, verified closures become attribution score and regenerated papers, and improvement proposals must pass hard anti-mediocrity gates before they can claim work.

The gates are configured in `rosettalean.toml` and apply to `[Conjecture-RSI]` and `[Refactor-Compress]` proposals:

| Gate | Configuration | Effect |
|------|---------------|--------|
| Minimum compression gain | `min_compression_gain = 0.15` under metric `ast_statement_ratio` | A proposal whose proof compression is below 0.15 is rejected. |
| Bridge requirement | `require_cross_branch_bridge = true` | A conjecture must connect Proof DAG regions that were previously disconnected. |
| Literature-anchor distance | `max_human_anchor_distance = 2` | A conjecture must stay within two hops of a node with a recorded `source_ref`. |
| Triviality policy | `trivial_identity_policy = "reject"` | Renaming wrappers and trivial identities are rejected. |
| Claim hygiene | `ttl_hours = 2`, `max_active_claims_per_user = 3` | Claims are exclusive but temporary; expired claims no longer block a new claim. |
| Attribution weights | `direct_reference = 0.25`, `compression = 0.30`, `depth = 0.20`, `reuse = 0.25` | Verified work and reviewed compression/bridge contributions earn descending-score credit. |

The next claims of the slice are listed below. They are proposals and pending tasks, not accomplishments; this report does not claim that any of them has happened.

| Fixture | Template | Target | Expected effect |
|-------|----------|--------|-----------------|
| 002 | `[Prove-Sorry]` | `theorems/seed_inequalities/cauchy_schwarz.lean` | Removes one `sorry` from the frontier; adds the first verified child node. |
| 003 | `[Prove-Sorry]` | `theorems/seed_inequalities/three_sq.lean` | Removes one `sorry` and supplies the reusable pairwise-sum pattern. |
| 004 | `[Prove-Sorry]` | `theorems/seed_inequalities/reciprocal_sum.lean` | Removes one `sorry` and completes the three-child frontier. |
| 005 | `[Conjecture-RSI]` | Bridge proposal for `openpolymath.seed_inequalities.reciprocal_sum` | Targets a bridge between the mean-inequality literature chain and the seed domain, with recorded compression evidence and anchor distance. |
| 006 | `[Refactor-Compress]` | `theorems/seed_inequalities/amgm_two.lean` and the three planned closures | Lifts the completing-the-square witness into a named helper and is projected to compress the four proof scripts above the 0.15 gate. |

Closing a pair is not the end of the loop: the closure flips attribution from the placeholder to descending scores, the attribution workflow regenerates this paper and the SBOM, and `trajectories/index.toml` gains a verified entry. The slice therefore exercises the full cycle — verify, attribute, publish, propose — on a domain small enough to audit in one sitting.

## 7 Attribution & Provenance

The paper mirrors the verified seed's contributor block, computed from the Proof DAG weights and the merged contribution history.

| Order | Contributor | GitHub | Score |
|:-----:|--------|--------|:------:|
| 1 | Day-1 Vertical Slice Contributors | [OpenPolymath](https://github.com/OpenPolymath) | 60.0 |
| 2 | RosettaLean Verification Maintainers | [RosettaLean](https://github.com/RosettaLean) | 40.0 |
| 3 | The OpenPolymath Collaboration | [openpolymath](https://github.com/openpolymath) | joint attribution (always last, never numbered) |

Individual scores are descending; the joint attribution is always last. The paper is managed by the repository attribution workflow: its contributor order and scores are recomputed from the Proof DAG, and hand edits are rejected rather than merged. Contributorship of the paper tracks contributorship of the verified formalization and confers no independent claim.

Provenance runs from the literature references through the paired theorem files to the recorded verification reports, then to the trajectory index and this paper. Mathlib appears in the provenance only as a pinned software dependency: its authors are cited in the SBOM and are not contributors of this paper, of the theorem artifacts or of the repository's knowledge artifacts. The provenance chain for the slice is:

~~~text
literature references (§4)
  → paired theorem files (theorems/seed_inequalities/*.lean + *.md)
  → offline verification reports
  → verified trajectory (trajectories/seed_inequalities/amgm_two.jsonl)
  → generated paper (this file) + generated SBOM (Appendix A)
~~~

## Appendix A. SBOM reference

The pinning data for this slice is the generated SBOM [papers/sbom/mathlib-v4.36.0.toml](sbom/mathlib-v4.36.0.toml), schema `openpolymath-sbom/v1`. It records:

- **Baseline:** Lean toolchain `leanprover/lean4:v4.36.0` (Lean `4.36.0`) and Mathlib `v4.36.0` at revision `fc4f59e577feb1a4956671bc04ac18aaaf8cd842`.
- **Direct dependencies:** `lean4 4.36.0` (Apache-2.0) and `mathlib4 v4.36.0` (Apache-2.0), each with its upstream source and role.
- **Transitive packages (8, resolved by `lake-manifest.json`):** `plausible`, `LeanSearchClient`, `importGraph`, `proofwidgets`, `aesop`, `Qq`, `batteries` and `Cli`.
- **Citation:** Mathlib is cited as a dependency only; Mathlib authors are not OpenPolymath contributors.

The SBOM is generated by the same attribution run as this paper. Editing it by hand is prohibited and is detected as drift; the source of truth is `rosettalean.toml` `[lean]` plus the resolved Lake manifest. See [papers/sbom/README.md](sbom/README.md) for the field-by-field description. The generated SBOM TOML is documentation-adjacent output licensed CC-BY-4.0.

## Appendix B. Trajectory reference

The verified root pair is recorded in [trajectories/index.toml](../trajectories/index.toml). Only verified, zero-`sorry` pairs enter the trajectory index; the three open pairs are tracked as issues and are explicitly not trajectories.

| Field | Value |
|-------|-------|
| Trajectory id (pair id) | `openpolymath.seed_inequalities.amgm_two` |
| Lean file | `theorems/seed_inequalities/amgm_two.lean` |
| Trajectory file | `trajectories/seed_inequalities/amgm_two.jsonl` |
| Trajectory hash | `sha256:bca0991ced6c7fc8e2cc5121bc53c874f9844f9033c06147dc7e0bbb9f939f85` |
| Status | verified |
| Verified at | 2026-12-02T06:30:00Z |
| Toolchain / Mathlib | `leanprover/lean4:v4.36.0` / `fc4f59e577feb1a4956671bc04ac18aaaf8cd842` |
| Contributors | Day-1 Vertical Slice Contributors (60.0); RosettaLean Verification Maintainers (40.0); joint attribution last |
| Summary | Two-variable AM-GM seed: completing the square closes the root with zero sorry. |

The trajectory index is a lightweight metadata index: it stores identifiers, repository-relative paths, verification timestamps, hashes and attribution, never tactic traces, build logs, `olean` files or other large artifacts. The verifiable evidence for the trajectory is the Lean source plus the recorded hash.

---

**Generated by `rosettalean/rosettalean/action@v1` (Proof DAG and attribution stage) at 2026-12-02T06:30:00Z. Do not edit this file by hand; regenerate it from the source artifacts described in [papers/README.md](README.md).**

Documentation license: [CC BY 4.0](../LICENSE-DOCS). Lean sources: [Apache License 2.0](../LICENSE-CODE). © The OpenPolymath Collaboration.
