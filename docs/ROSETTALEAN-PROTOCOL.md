# OpenPolyMath and RosettaLean

**Status:** compatibility note and repository-local policy (RosettaLean Contract v1.2 reviewed increment). This file is `informative`.
The **sole normative source of truth** for the protocol is the upstream
`RosettaLean/spec/` directory:

- `spec/schemas/rosettalean.schema.json` — `rosettalean.toml` manifest;
- `spec/schemas/frontmatter.schema.json` — paired Markdown frontmatter;
- `spec/schemas/issue-meta.schema.json` — the `<!-- rosettalean:meta ... -->` issue block;
- `spec/schemas/dag.schema.json` and `spec/schemas/trajectory.schema.json` — derived artifacts;
- `spec/paired-files.md`, `spec/claim-protocol.md`, `spec/security.md`;
- `spec/rosettalean.example.toml`.

If this note ever disagrees with `RosettaLean/spec/`, the upstream spec wins and
this note is a defect to be fixed. Action implementation and inputs are defined
by `RosettaLean/action/action.yml`; the CLI is `rosettalean-cli` as packaged by
RosettaLean (`init`, `run`, `verify-local`, `translate`, `status`).

## 1. Boundary

OpenPolyMath stores mathematics, generated reports/SBOM/trajectories, declarative
configuration and GitHub-native collaboration wiring. RosettaLean owns every
verification decision, Proof DAG extraction, attribution computation, sandbox
implementation and claim-referee implementation. This repository adds no
Python/JS/Shell engine, no verifier, no queue, no database and no server.

## 2. Manifest

`rosettalean.toml` is validated by `rosettalean-verify manifest --config rosettalean.toml`
against `spec/schemas/rosettalean.schema.json` (v1.2 increment). OpenPolyMath's
resolved values:

| Section | Values |
| --- | --- |
| `schema_version` | `"1.0"` |
| `[project]` | `name = "openpolymath"`; `joint_attribution = "The OpenPolymath Collaboration"`; Apache-2.0 project license |
| `[lean]` | `leanprover/lean4:v4.36.0`; Mathlib `fc4f59e577feb1a4956671bc04ac18aaaf8cd842`; `lakefile.toml` |
| `[paths]` | `theorems_root = "theorems"`; registration files `theorems.lean`, `OpenPolymath.lean`; `trajectory_root = "trajectories"`; `dag_root = "dag"` |
| `[collaboration]` | claim TTL 2 h; labels `claimed`, `status:open`, `status:verified`; protected-file policy on, including `.lake/**`, `**/*.olean` and `**/*.ilean` (precompiled-cache poisoning is a protected-file change) |
| `[claims]` | `ttl_hours = 2`; `max_active_claims_per_user = 3`; `trusted_claim_bots = ["github-actions[bot]"]` (forged `/claimed-by` leases from other accounts are ignored) |
| `[rsi]` | `applies_to_labels = ["task:conjecture-rsi", "task:refactor-compress"]` (gates bind only RSI/refactor tasks, not ordinary prove-sorry PRs); `compression_metric = "ast_statement_ratio"`; `min_compression_gain = 0.15`; `require_cross_branch_bridge = true`; `max_human_anchor_distance = 2`; `trivial_identity_policy = "reject"` |
| `[attribution.weights]` | `direct_reference = 0.25`, `compression = 0.30`, `depth = 0.20`, `reuse = 0.25` (sum 1.0) |

The protected-file policy is expressed under `[collaboration].protected_files`
in the v1.2 schema; there is no separate `[security]` table, and adding one
would fail manifest validation.

The lowercase project name is deliberate: the frontmatter `id` namespace is
required by the schema to be lowercase, and the pair checker requires
`id` to start with `project.name + "."`. The public brand remains **OpenPolymath**.

## 3. Paired knowledge

Every module under `paths.theorems_root` is a pair:

```text
theorems/<domain>/<name>.lean   Apache-2.0
theorems/<domain>/<name>.md     CC-BY-4.0, YAML frontmatter + prose
```

Frontmatter is validated by `spec/schemas/frontmatter.schema.json`. Required
fields: `id`, `lean_file`, `status`, `source_ref`, `dependencies`,
`contributors`, `joint_attribution`, `trajectory_hash`.

- `id`: `openpolymath.<domain>.<name>`, stable and lowercase.
- `lean_file`: repository-relative path of the sibling `.lean`.
- `status`: `verified` for a zero-`sorry` kernel-checked module; `open_sorry`
  while a placeholder remains.
- `source_ref`: the human literature anchor (book/section/arXiv id).
- `dependencies`: list of `{name, layer}` with `layer` in `infrastructure|project`;
  optional `module`, `kind`.
- `contributors`: score-descending individual list on RosettaLean's deterministic 0–100
  percentage scale (`SCORE_SCALE = 100.0`); `name` and `score` required. The
  Day-1 verified block sums to 100.0 (60.0 + 40.0).
- `joint_attribution`: exactly `project.joint_attribution` from the manifest;
  mounted after all individual contributors.
- `trajectory_hash`: `sha256:<64 hex>` over `trajectories/<domain>/<name>.jsonl`
  for `verified` modules, or `""` while `open_sorry`.

`schema_version: 1` is the canonical integer form. The story/narrative lives in
the body; the frontmatter is a generated/validated index, not free prose.
The four Day-1 seed pairs use the frozen slice ids
`openpolymath.seed_inequalities.{amgm_two,cauchy_schwarz,three_sq,reciprocal_sum}`.

## 4. Tasks and claims

Open tasks are Issues labelled `status:open`. The issue body contains exactly
one machine-readable block:

```html
<!-- rosettalean:meta
theorem_id: openpolymath.seed_inequalities.cauchy_schwarz
lean_file: theorems/seed_inequalities/cauchy_schwarz.lean
statement: "..."
source_ref: "..."
-->
```

The block validates against `spec/schemas/issue-meta.schema.json`. A worker
claims by commenting `/claim <worker-id>`; a referee (or the deterministic
first-come fallback in `spec/claim-protocol.md`) confirms with
`/claimed-by @<login> until <ISO-8601 UTC>`. Leases last `[claims].ttl_hours`
(2 hours), no contributor may hold more than `[claims].max_active_claims_per_user`
(3), and `/renew`, `/release`, and `/done <PR>` behave exactly as specified
upstream. The worker CLI implements this end to end.

## 5. Verification and CI

The composite action is referenced as
`rosettalean/rosettalean/action@v1` (implementation:
`RosettaLean/action/action.yml`). OpenPolyMath wiring:

| Workflow | Trigger | Job |
| --- | --- | --- |
| `verify.yml` | `pull_request` (opened, synchronize, reopened, ready_for_review) and `push` to `main` (cache warm for fork PRs) | checkout at PR head with `persist-credentials: false`; invoke the RosettaLean action with `mode: "verify"`, `config: rosettalean.toml`, PR base/head SHAs, `sandbox: "docker"`, `allow-local: "false"`; `attribution-comment: "true"` (real-time DAG/attribution preview) and `verify-attribution: "false"` (the post-merge `attribution-sync` is authoritative; PR authors are not forced to pre-fill contributors); contents read, minimal pull-request comment scope; fail closed. The action ref `rosettalean/rosettalean/action@v1` must be pinned to an immutable 40-character commit SHA before production release, and each workflow carries that security note next to the action step. |
| `claim-lock.yml` | `issue_comment` (`/claim`, `/renew`, `/release`) and `schedule` (`*/30 * * * *`) | repo-global serialization (`concurrency.group = "claim-lock-global"`, `cancel-in-progress: false`) so concurrent claims across different issues are validated against `max_active_claims_per_user = 3`; reconcile the claim label and lease comments through RosettaLean mode `claim` / `claim-gc`. |
| `attribution-sync.yml` | `push` to `main` | run the Proof DAG/attribution stage on the trusted branch, then guarded commit/push of generated frontmatter, anchor-scoped `AUTHORS.md`, `trajectories/index.toml` and `papers/sbom`; loop-suppressed. |

The action is a Contract v1.2 composite action with four fail-closed modes:
`verify` (default), `claim`, `claim-gc` and `attribution-sync`. It exposes the
standard outputs `verdict`, `checked`, `sorry-count`, `changed-paths` in addition
to `report`, `attribution` and `contributor-block`; evidence is written under
`.rosettalean/reports/` and uploaded by the action. No verifier, sandbox, claim
referee or DAG logic is reimplemented in this repository; each workflow invokes
the corresponding mode and lets the action fail closed.

## 6. CLI

```bash
rosettalean-cli init   --token "$GH_TOKEN" --login <login> \
                       --owner OpenPolymath --repo OpenPolyMath
rosettalean-cli status --limit 5
rosettalean-cli run    --issue 2 --verifier-backend local
rosettalean-cli verify-local --repo . --files theorems/seed_inequalities/cauchy_schwarz.lean
rosettalean-cli translate --lean-file theorems/<domain>/<name>.lean \
                       --lean-name <FQN> --theorem-id openpolymath.<domain>.<name> \
                       --statement "..." --context "..."
```

`rosettalean-cli` is the only volunteer client; the repo does not vendor it.
The worker config it writes contains the local secrets and is never committed.

## 7. Licenses and generated SBOM

- `LICENSE-CODE` — Apache-2.0: `.lean`, `.toml` project/config files,
  `.yml` workflows, `lakefile`, `lean-toolchain`.
- `LICENSE-DOCS` — CC-BY-4.0: `.md` (including theorem pairs, papers,
  governance), `trajectories/*.jsonl`/index metadata, and the generated
  `papers/sbom/*.toml` SBOMs.

The SBOM records the pinned Lean/Mathlib baseline, the 8 transitive packages
actually resolved by `lake-manifest.json` (`plausible`, `LeanSearchClient`,
`importGraph`, `proofwidgets`, `aesop`, `Qq`, `batteries`, `Cli`), and the
citation policy that Mathlib authors are cited, never listed as paper authors.

## 8. Drift control

Unknown top-level manifest keys are rejected by the schema. Changing a shared
field requires one pull request that updates the upstream spec first (or tracks
an upstream release), then this note and the consumer files together:
`rosettalean.toml`, the four seed pairs, issue templates/fixtures, workflows,
`AUTHORS.md`, `papers/sbom` and the generated paper. The validation gate is:

```bash
rosettalean-verify manifest --config rosettalean.toml
rosettalean-verify pairs --root . --config rosettalean.toml
```

`pairs` treats an `open_sorry` skeleton's placeholder as task state and validates
its frontmatter against the schema; a `verified` module with a `sorry` is a hard
failure. The repository currently reports `pairs_checked: 4, violations: []`.
