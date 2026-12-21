---
schema_version: 1
id: openpolymath.papers.seed_inequalities_2026
title: "Day-1 Vertical Slice: Seed Inequalities"
status: verified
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
  - name: OpenPolymath Bootstrap
    handle: bot
    score: 56.14
  - name: s772Au
    handle: s772Au
    score: 43.86
joint_attribution: The OpenPolymath Collaboration
trajectory_hash: "sha256:bca0991ced6c7fc8e2cc5121bc53c874f9844f9033c06147dc7e0bbb9f939f85"
---

> **Slice report (updated post-Issue #6).** This report summarizes the `seed_inequalities` vertical slice using the RosettaLean composite action `s772Au/RosettaLean/action` (SHA-pinned in `.github/workflows/`) from the paired theorem files, the verification reports, the trajectory index and the SBOM. Corrections belong in the upstream inputs listed in [papers/README.md](README.md). It reports the current state (**four verified / 0 `open_sorry`**) and introduces no new mathematical claims.

# Day-1 Vertical Slice: Seed Inequalities

## Abstract

This report records the `seed_inequalities` vertical slice of OpenPolymath at **four verified / 0 `open_sorry`**: the two-variable arithmetic mean–geometric mean inequality (`openpolymath.seed_inequalities.amgm_two`, zero `sorry`), the two-dimensional Cauchy–Schwarz inequality (`openpolymath.seed_inequalities.cauchy_schwarz`, closed with zero `sorry` in Issue `#2` / PR `#3`), the three-variable quadratic-mean inequality (`openpolymath.seed_inequalities.three_sq`, Issue `#4` / PR `#5`) and the reciprocal-sum inequality (`openpolymath.seed_inequalities.reciprocal_sum`, Issue `#6` / PR `#7`). The slice demonstrates the whole protocol path — paired Lean/Markdown artifacts, Proof DAG extraction, offline `DockerSandbox` verification, claim tracking, attribution weights, a pinned SBOM, verified trajectories and this slice report — on a minimal, literature-anchored mathematical foundation. The report adds no new mathematics: every mathematical statement it contains is a verbatim restatement of a paired theorem file, and every status claim is drawn from a recorded verification result. The verified results are `two_mul_mul_le_sq_add_sq`, `cauchy_schwarz_two`, `three_sq_inequality` and `reciprocal_sum_three`; no pair carries a tracked `sorry`.

## 1 Introduction

OpenPolymath is a pure-text repository for machine-verified mathematics: every theorem is a paired `.lean`/`.md` artifact, every dependency is an edge in a Proof DAG, and every status change is mediated by a GitHub issue, a time-boxed claim lease and an offline verification action. The Day-1 vertical slice exists to prove that the entire loop works end to end before the repository scales to larger domains. Rather than starting with a spectacular theorem, the slice starts with the smallest literature-anchored inequalities that can carry the full machinery: the two-variable AM–GM seed and its Cauchy–Schwarz sibling, proved via completing the square.

The slice has three parts. First, four verified pairs (`amgm_two`, `cauchy_schwarz`, `three_sq` and `reciprocal_sum`), checked with zero `sorry` and recorded in verified trajectories. Second, the three child `[Prove-Sorry]` fixtures (002, 003 and 004), all closed in Issues `#2`, `#4` and `#6` with paired Markdown frontier records retained as history. Third, the accounting artifacts that make the state auditable: the Proof DAG artifacts, the SBOMs, the trajectory index, the contributor ledger and this report.

This paper is rendered from repository inputs, not authored as an independent claim. It makes no new mathematical claim, states no conjecture as a result, and its tables reflect source frontmatter. A reader who wants to check the report should reproduce the Lean verification (§5) and compare the recorded hashes; a reader who wants to change the report should change the upstream artifacts described in [papers/README.md](README.md).

## 2 Formalized Results

All four pairs in this report are formalized, verified results.

| Pair id | Theorem | Lean file | Markdown pair | Status | `sorry` |
|------|---------|-----------|---------------|--------|:---:|
| `openpolymath.seed_inequalities.amgm_two` | `two_mul_mul_le_sq_add_sq` (with `sq_add_sq_sub_two_mul`, `sq_add_sq_ge_two_mul_mul`) | [amgm_two.lean](../theorems/seed_inequalities/amgm_two.lean) | [amgm_two.md](../theorems/seed_inequalities/amgm_two.md) | **verified** | 0 |
| `openpolymath.seed_inequalities.cauchy_schwarz` | `cauchy_schwarz_two` | [cauchy_schwarz.lean](../theorems/seed_inequalities/cauchy_schwarz.lean) | [cauchy_schwarz.md](../theorems/seed_inequalities/cauchy_schwarz.md) | **verified** (Issue `#2`) | 0 |
| `openpolymath.seed_inequalities.three_sq` | `three_sq_inequality` | [three_sq.lean](../theorems/seed_inequalities/three_sq.lean) | [three_sq.md](../theorems/seed_inequalities/three_sq.md) | **verified** (Issue `#4`) | 0 |
| `openpolymath.seed_inequalities.reciprocal_sum` | `reciprocal_sum_three` | [reciprocal_sum.lean](../theorems/seed_inequalities/reciprocal_sum.lean) | [reciprocal_sum.md](../theorems/seed_inequalities/reciprocal_sum.md) | **verified** (Issue `#6`) | 0 |

The four verified results state that for all reals `x, y, a, b, c, d`,

$$2xy \le x^{2} + y^{2}, \qquad (ac + bd)^{2} \le (a^{2} + b^{2})(c^{2} + d^{2}),$$
$$(a+b+c)^{2} \le 3(a^{2} + b^{2} + c^{2}), \qquad (a+b+c)\left(\tfrac{1}{a}+\tfrac{1}{b}+\tfrac{1}{c}\right) \ge 9,$$

with the completing-the-square identity `x^2 + y^2 - 2xy = (x-y)^2` (`sq_add_sq_sub_two_mul`), the symmetric inequality `x^2 + y^2 \ge 2xy`, and the Cauchy–Schwarz residual identity `(a^2+b^2)(c^2+d^2) - (ac+bd)^2 = (ad-bc)^2` closing `cauchy_schwarz_two` in Issue `#2`. The quadratic-mean inequality closed in Issue `#4` by summing three pairwise instances of the root inequality, and the reciprocal-sum inequality closed in Issue `#6` via the cyclic identity `(a+b+c)(ab+bc+ca) - 9abc = a(b-c)^2 + b(c-a)^2 + c(a-b)^2` for positive arguments. The domain carries zero tracked `sorry` clauses. No declaration in the slice introduces an axiom outside Lean's kernel (`propext`, `Classical.choice`, `Quot.sound`) and Mathlib, no `unsafe` declaration exists in the paired sources, and the `#print axioms` audit on all six public declarations (the helper lemma and the five theorems) returns exactly `[propext, Classical.choice, Quot.sound]`.

## 3 Proof DAG

Initially the seed domain formed a single root with three open children. All four nodes are now verified: `cauchy_schwarz` closed directly via `(ad-bc)^2` in Issue `#2` and is a standalone node over Mathlib infrastructure, while `three_sq` and `reciprocal_sum` closed as children of `amgm_two` in Issues `#4` and `#6`.

| Edge / Node | Parent pair | Child pair | Consumption |
|------|--------|-------|-------------|
| 1 (closed) | `Mathlib` (infrastructure) | `openpolymath.seed_inequalities.cauchy_schwarz` | Closed directly in PR `#3` via `(a^2+b^2)(c^2+d^2) - (ac+bd)^2 = (ad-bc)^2`, mirroring the completing-the-square family. |
| 2 (closed) | `openpolymath.seed_inequalities.amgm_two` | `openpolymath.seed_inequalities.three_sq` | Closed in PR `#5`; the quadratic-mean proof sums three instances of the root's pairwise inequality. |
| 3 (closed) | `openpolymath.seed_inequalities.amgm_two` | `openpolymath.seed_inequalities.reciprocal_sum` | Closed in PR `#7`; the reciprocal-sum proof uses the cyclic completing-the-square identity in the same algebraic style as the root. |

~~~text
openpolymath.seed_inequalities.amgm_two            verified, 0 sorry
├── openpolymath.seed_inequalities.three_sq        verified, 0 sorry (Issue #4 / PR #5)
└── openpolymath.seed_inequalities.reciprocal_sum  verified, 0 sorry (Issue #6 / PR #7)

openpolymath.seed_inequalities.cauchy_schwarz      verified, 0 sorry (Issue #2 / PR #3)
~~~

The edge set reflects the `dependencies` recorded in each paired Markdown frontmatter; locally `rosettalean-cli run` emits `dag/<domain>/<name>.json` (`spec/schemas/dag.schema.json`), while CI `verify` and `attribution-sync` extract the Proof DAG into `.rosettalean/reports/dag.json` using `Lean.Environment` inside `DockerSandbox`.

`amgm_two` is the root of the connected seed graph because it has no project dependency, is verified, and both former children name `two_mul_mul_le_sq_add_sq` in their `dependencies` project layer. All three closures add verified nodes but do not create a cross-region bridge, which is why the `[Conjecture-RSI]` proposal in §6 targets the reciprocal node rather than a generic sorry.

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
| `cauchy_schwarz.lean` | exit 0, no `sorry` warning | zero `sorry`; `verified` gate satisfied (Issue `#2`) |
| `three_sq.lean` | exit 0, no `sorry` warning | zero `sorry`; `verified` gate satisfied (Issue `#4`) |
| `reciprocal_sum.lean` | exit 0, no `sorry` warning | zero `sorry`; `verified` gate satisfied (Issue `#6`) |
| `lake build` | builds `OpenPolymath` and `theorems` | `rosettalean-verify pairs` + `DockerSandbox` enforce admission |

Two policies matter for reproducibility. First, local reproduction and verification are separated: `lake exe cache get` needs network access to restore the pinned Mathlib cache, while the verification action runs with a network-denied sandbox and consumes the restored cache. Second, the authoritative result is the admission report, not the compiler exit code: a `sorry` file compiles successfully, so the zero-`sorry` requirement for verified pairs is enforced by the static and kernel stages of the action and recorded in the report. The repository forbids committing binary artifacts such as `.olean` files or build logs. On the 2026-12-20 working tree at HEAD `badccaa`, an isolated local toolchain run compiled all four files with zero diagnostics and `lake build` completed all 18,263 jobs; the recorded outputs and the six-declaration `#print axioms` audit are in [VERIFICATION.md](../docs/VERIFICATION.md).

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

All four `[Prove-Sorry]` tasks are closed; the two RSI proposals are listed below. They are proposals, not accomplishments, and this report does not claim that either has happened.

| Fixture | Template | Target | Status / Expected effect |
|-------|----------|--------|-----------------|
| 002 | `[Prove-Sorry]` | `theorems/seed_inequalities/cauchy_schwarz.lean` | **Closed** in Issue `#2` / PR `#3` (`69202e8`); zero `sorry`, verified in `DockerSandbox`. |
| 003 | `[Prove-Sorry]` | `theorems/seed_inequalities/three_sq.lean` | **Closed** in Issue `#4` / PR `#5` (`7ca55d5`); zero `sorry`, three pairwise applications of the root inequality. |
| 004 | `[Prove-Sorry]` | `theorems/seed_inequalities/reciprocal_sum.lean` | **Closed** in Issue `#6` / PR `#7` (`b32b841`); zero `sorry`, cyclic completing-the-square identity. |
| 005 | `[Conjecture-RSI]` | Bridge proposal for `openpolymath.seed_inequalities.reciprocal_sum` | Targets a bridge between the mean-inequality literature chain and the seed domain, with recorded compression evidence and anchor distance. |
| 006 | `[Refactor-Compress]` | `theorems/seed_inequalities/amgm_two.lean` and the child closures | Lifts the completing-the-square witness into a named helper and is projected to compress the four proof scripts above the 0.15 gate. |

Closing a pair is not the end of the loop: the closure flips attribution from the placeholder to descending scores, `attribution-sync` regenerates pair frontmatter, `AUTHORS.md`, `trajectories/index.toml`, and per-pair SBOMs, and the slice report advances. The slice therefore exercises the full cycle — verify, attribute, publish, propose — on a domain small enough to audit in one sitting.

## 7 Attribution & Provenance

All four verified pairs carry per-pair contributor frontmatter computed from RosettaLean's Proof DAG weights and merged contribution history; the cumulative ledger is [AUTHORS.md](../AUTHORS.md). The table below mirrors this report's paper-level `contributors` frontmatter and is distinct from both the per-pair blocks and the cumulative ledger:

| Order | Contributor | GitHub | Normalized Score |
|:-----:|--------|--------|:------:|
| 1 | OpenPolymath Bootstrap | `bot` | 56.14 |
| 2 | s772Au | [`s772Au`](https://github.com/s772Au) | 43.86 |
| — | The OpenPolymath Collaboration | `openpolymath` | joint attribution (always last, never numbered) |

Each pair contributes 100 points. Dividing the ledger totals of 224.56 and 175.44 by four gives the percentages above. The joint attribution is always last. Contributorship of the paper tracks contributorship of the verified formalizations and confers no independent claim.

Provenance runs from the literature references through the paired theorem files to the recorded verification reports, then to the trajectory index and this report. Mathlib appears in the provenance only as a pinned software dependency: its authors are cited in the SBOM and are not contributors of this paper, of the theorem artifacts or of the repository's knowledge artifacts. The provenance chain for the slice is:

~~~text
literature references (§4)
  → paired theorem files (theorems/seed_inequalities/*.lean + *.md)
  → offline DockerSandbox verification reports
  → verified trajectories (trajectories/seed_inequalities/{amgm_two,cauchy_schwarz,three_sq,reciprocal_sum}.jsonl)
  → slice report (this file) + SBOMs (Appendix A)
~~~

## Appendix A. SBOM reference

The baseline pinning data for this slice is [`papers/sbom/mathlib-v4.36.0.toml`](sbom/mathlib-v4.36.0.toml) (schema `openpolymath-sbom/v1`), alongside per-pair infrastructure SBOMs generated by `attribution-sync` (such as [`papers/sbom/seed_inequalities__cauchy_schwarz.toml`](sbom/seed_inequalities__cauchy_schwarz.toml)). They record:

- **Baseline:** Lean toolchain `leanprover/lean4:v4.36.0` (Lean `4.36.0`) and Mathlib `v4.36.0` at revision `fc4f59e577feb1a4956671bc04ac18aaaf8cd842`.
- **Direct dependencies:** `lean4 4.36.0` (Apache-2.0) and `mathlib4 v4.36.0` (Apache-2.0), each with its upstream source and role.
- **Transitive packages (8, resolved by `lake-manifest.json`):** `plausible`, `LeanSearchClient`, `importGraph`, `proofwidgets`, `aesop`, `Qq`, `batteries` and `Cli`.
- **Citation:** Mathlib is cited as a dependency only; Mathlib authors are not OpenPolymath contributors.

Generated per-pair SBOMs are produced by `attribution-sync`; editing them by hand is prohibited. See [papers/sbom/README.md](sbom/README.md) for the field-by-field description. The SBOM TOMLs are documentation-adjacent output licensed CC-BY-4.0.

## Appendix B. Trajectory reference

All four verified pairs are recorded in [trajectories/index.toml](../trajectories/index.toml). Only verified, zero-`sorry` pairs enter the trajectory index, and at HEAD every seed pair qualifies:

| Field | `amgm_two` | `cauchy_schwarz` (Issue `#2`) | `three_sq` (Issue `#4`) | `reciprocal_sum` (Issue `#6`) |
|-------|-------|-------|-------|-------|
| Trajectory id (pair id) | `openpolymath.seed_inequalities.amgm_two` | `openpolymath.seed_inequalities.cauchy_schwarz` | `openpolymath.seed_inequalities.three_sq` | `openpolymath.seed_inequalities.reciprocal_sum` |
| Lean file | `theorems/seed_inequalities/amgm_two.lean` | `theorems/seed_inequalities/cauchy_schwarz.lean` | `theorems/seed_inequalities/three_sq.lean` | `theorems/seed_inequalities/reciprocal_sum.lean` |
| Trajectory file | `trajectories/seed_inequalities/amgm_two.jsonl` | `trajectories/seed_inequalities/cauchy_schwarz.jsonl` | `trajectories/seed_inequalities/three_sq.jsonl` | `trajectories/seed_inequalities/reciprocal_sum.jsonl` |
| Trajectory hash | `sha256:bca0991ced6c7fc8e2cc5121bc53c874f9844f9033c06147dc7e0bbb9f939f85` | `sha256:b0be89911dbc31785b33a476b6aa69a02746b658fe53a69a4502f8d0cbe90109` | `sha256:1db9ffcca0d226e239ef5b40c2f2646f05562c58bc209407ddcb6a392b2fc4f8` | `sha256:0a7ba3a70b325a96dd9fbdef0817d51e49e7a19d41979852061a7ddea41ccf77` |
| Status | `verified` | `verified` | `verified` | `verified` |
| Verified at | `2026-12-02T06:30:00Z` | `2026-12-04T03:51:11Z` | `2026-12-05T12:44:59Z` | `2026-12-05T13:28:37Z` |
| Toolchain / Mathlib | `leanprover/lean4:v4.36.0` / `fc4f59e577feb1a4956671bc04ac18aaaf8cd842` | `leanprover/lean4:v4.36.0` / `fc4f59e577feb1a4956671bc04ac18aaaf8cd842` | `leanprover/lean4:v4.36.0` / `fc4f59e577feb1a4956671bc04ac18aaaf8cd842` | `leanprover/lean4:v4.36.0` / `fc4f59e577feb1a4956671bc04ac18aaaf8cd842` |
| Contributors | OpenPolymath Bootstrap (100.0); joint attribution last | s772Au (60.0); OpenPolymath Bootstrap (40.0); joint attribution last | s772Au (55.56); OpenPolymath Bootstrap (44.44); joint attribution last | s772Au (59.88); OpenPolymath Bootstrap (40.12); joint attribution last |
| Summary | Two-variable AM-GM seed: completing the square closes the root with zero sorry. | Two-dimensional Cauchy–Schwarz: `(a^2+b^2)(c^2+d^2) - (ac+bd)^2 = (ad-bc)^2` closes with zero sorry. | Three-variable quadratic mean: three pairwise applications of the root inequality close with zero sorry. | Reciprocal sum: the cyclic identity `(a+b+c)(ab+bc+ca) - 9abc = a(b-c)^2 + b(c-a)^2 + c(a-b)^2` closes with zero sorry. |

The trajectory index is a lightweight metadata index: it stores identifiers, repository-relative paths, status and sha256 hashes, never tactic traces, build logs, `olean` files or other large artifacts. The verifiable evidence for each trajectory is the Lean source plus the recorded hash.

---

**Slice report maintained from verified repository state using `s772Au/RosettaLean/action` (SHA-pinned in `.github/workflows/`). See [papers/README.md](README.md) for upstream inputs.**

Documentation license: [CC BY 4.0](../LICENSE-DOCS). Lean sources: [Apache License 2.0](../LICENSE-CODE). © The OpenPolymath Collaboration.
