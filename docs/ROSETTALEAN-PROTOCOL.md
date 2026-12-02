# RosettaLean Protocol for OpenPolymath

**Document status:** normative. The key words MUST, MUST NOT, REQUIRED, SHALL,
SHALL NOT, SHOULD, SHOULD NOT, MAY and OPTIONAL in this document are to be
interpreted as described in RFC 2119.

## Document control

| Field | Value |
| --- | --- |
| Document ID | OPM-PROTOCOL-v1 |
| Config schema version | 1.0 |
| Protocol version | v1 |
| Canonical configuration | `rosettalean.toml` at the repository root |
| Frontmatter schema | `openpolymath/v1` |
| Issue task schema | `openpolymath-task/v1` |
| Evidence report schema | `openpolymath-report/v1` |
| Upstream protocol repository | https://github.com/RosettaLean/RosettaLean |
| Composite action | `RosettaLean/rosettalean-action@v1` |
| Command line client | `rosettalean-cli` v1.x |
| Documentation license | CC-BY-4.0 (`LICENSE-DOCS`) |
| Code and example license | Apache-2.0 (`LICENSE-CODE`) |
| Collective signature | The OpenPolymath Collaboration |
| Last updated | 2026-12-02 |

**Delegation rule (normative).** Every verification, Lean compilation, sorry
counting, paired-artifact check, proof-DAG computation, attribution-weight
computation, SBOM regeneration, claim-lock decision and claim sweep in the
OpenPolymath repository is delegated to RosettaLean, consumed exclusively
through the single composite action `RosettaLean/rosettalean-action@v1` or the
`rosettalean-cli` v1.x client. **This repository contains no engine, no bot
server, no verifier, no scheduler, no cache service, no DAG implementation and
no claim database.** The repository stores the knowledge artifacts and the
declarative protocol wiring that tells RosettaLean what to check.

This document is the canonical, human-readable specification of that division.
`rosettalean.toml` is the canonical machine-readable configuration. The
portable format rules are enforced by RosettaLean in `mode: static-precheck`
on every pull request (see Section 2).

## Table of contents

1. [Hard boundary: knowledge repository, no engine code](#1-hard-boundary-knowledge-repository-no-engine-code)
2. [Composite action modes](#2-composite-action-modes)
3. [`rosettalean.toml` schema](#3-rosettaleantoml-schema)
4. [Paired theorem contract, frontmatter and sorry policy](#4-paired-theorem-contract-frontmatter-and-sorry-policy)
5. [Issue task envelope](#5-issue-task-envelope)
6. [Zero-server claim-lock protocol](#6-zero-server-claim-lock-protocol)
7. [Proof DAG and attribution weights](#7-proof-dag-and-attribution-weights)
8. [`rosettalean-cli` v1 commands](#8-rosettalean-cli-v1-commands)
9. [Verification evidence JSON report](#9-verification-evidence-json-report)
10. [Drift control and version-bump procedure](#10-drift-control-and-version-bump-procedure)

## 1. Hard boundary: knowledge repository, no engine code

### 1.1 What this repository stores

| Artifact class | Location and form | Produced by | Tracked |
| --- | --- | --- | --- |
| Lean 4 theorem modules | `theorems/BRANCH/TOPIC.lean`, UTF-8 text | human contributors; checked by RosettaLean | yes |
| Paired mathematical knowledge | `theorems/BRANCH/TOPIC.md`, UTF-8 text with `openpolymath/v1` YAML frontmatter | human contributors; metadata checked by RosettaLean | yes |
| Protocol configuration | `rosettalean.toml` (TOML) | Protocol Maintainers | yes |
| CI orchestration | `.github/workflows/verify.yml`, `.github/workflows/claim-lock.yml`, `.github/workflows/attribution-sync.yml` | Protocol Maintainers | yes |
| Issue task envelopes | `.github/ISSUE_TEMPLATE/01-formalize.yml`, `02-prove-sorry.yml`, `03-conjecture-rsi.yml`, `04-refactor-compress.yml`, `config.yml` | Protocol Maintainers | yes |
| Pull request checklist | `.github/PULL_REQUEST_TEMPLATE.md` | Protocol Maintainers | yes |
| Governance and protocol docs | `README.md`, `GOVERNANCE.md`, `CONTRIBUTING.md`, `SECURITY.md`, `AUTHORS.md`, `docs/*.md` | Governance Maintainers | yes |
| Generated research reports | `papers/PAPER_ID.md` | RosettaLean `mode: attribution-sync` output, reviewed by maintainers | yes |
| Generated software bill of materials | `papers/sbom/mathlib-v4.36.0.toml` | RosettaLean `mode: attribution-sync` output | yes, never hand-edited |
| Verified trajectory index | `trajectories/index.toml` and `trajectories/README.md` | RosettaLean output, generated from verified closed proofs only | yes |
| Seed issue fixtures | `docs/seed_issues/*.md` | documentation fixtures, not live issues | yes |
| Legal texts and seed Lean sources | `LICENSE-CODE`, `LICENSE-DOCS`, `lean-toolchain`, `lakefile.toml`, `OpenPolymath.lean` | maintainers | yes |
| Ephemeral verification evidence | `.rosettalean/reports/`, `.rosettalean-reports/`, `.rosettalecache/` | RosettaLean, runtime only | no; git-ignored |

### 1.2 Prohibited content

The following are hard boundary violations and MUST be rejected in review and by
`mode: static-precheck`:

1. **Engine code in any language.** No Python, Rust, JavaScript, TypeScript, Go,
   Java, C, C++, C#, Ruby, PHP, Perl, Haskell, OCaml, shell script libraries or
   any other executable implementation of verification, pairing, DAG, claim,
   cache or attribution logic. The only shell text permitted in the repository
   is the presentational and Git-plumbing shell embedded in workflow steps that
   is explicitly allowed by Section 1.5.
2. **Lean code beyond theorem statements and proofs.** A `.lean` file MUST
   contain only imports, namespaces, theorem or lemma statements and their
   proof terms. A `.lean` file MUST NOT contain a verifier, a parser, a build
   driver, `#eval` orchestration, or any other metaprogram used as engine code.
3. **Binaries and build products.** No `.olean`, `.ilean`, `.trace`,
   `.c`, `.o`, `.a`, `.so`, `.dll`, `.exe`, archives, datasets,
   notebooks or images. `.gitignore` and `[security].forbid_binary_artifacts`
   enforce this; the attribute policy in `.gitattributes` keeps every tracked
   text file at LF line endings.
4. **Vendored copies or forks of the protocol.** No copy of the RosettaLean
   action, CLI, schema files, or upstream runner code may be committed. No
   workflow may reference an action other than `RosettaLean/rosettalean-action@v1`.
5. **Secrets and personal data.** No tokens, private keys, credentials, private
   email addresses, personal data or non-public upstream material. Workflows
   never pass repository secrets to pull-request code.

### 1.3 Delegation map

| Operation | Delegate | Mode | Evidence consumed here |
| --- | --- | --- | --- |
| Static security scan, protocol/config/frontmatter drift check | RosettaLean | `static-precheck` | `verdict`, `report` |
| Restore the pinned Mathlib and Lake cache | RosettaLean | `mathlib-cache` | `cache-hit`, `cache-key` |
| Offline sandboxed Lean compilation, declaration lookup, sorry counting | RosettaLean | `verify` | `verdict`, `checked`, `sorry-count`, `report` |
| Lean and Markdown same-stem pairing and frontmatter validity | RosettaLean | `pair-sync` | `verdict`, `unpaired`, `report` |
| Atomic claim acquisition and marker/label writes | RosettaLean | `claim` | `claimed`, `expires-at`, `report` |
| Expired-claim sweep with linked-PR grace | RosettaLean | `claim-gc` | `released`, `retained`, `report` |
| Proof DAG weights, frontmatter authors, `AUTHORS.md` and SBOM | RosettaLean | `attribution-sync` | `changed-paths`, `author-order`, `sbom-updated`, `report` |

No GitHub workflow, maintainer script or contributing human recomputes any of
these outputs. A workflow only wires the action, renders evidence into the
workflow summary, and performs the one guarded Git push described in
Section 1.5.

### 1.4 Enforcement

* Branch protection on `main` (the `[security].trusted_branch` value) requires
  a passing `verify` job and review before merge. Untrusted branches cannot
  write generated artifacts.
* `mode: static-precheck` MUST run first on every pull request and MUST reject
  a pull request that adds an engine-code path, a binary artifact, an unpaired
  artifact, a schema-drift change, or a non-canonical action reference.
* `[security].verification_network` is `none` and `[security].sandbox_network`
  is `true`; verification cannot fetch the network and runs in the RosettaLean
  sandbox.
* The repository is text-only at the Git object level. Text is UTF-8, LF
  normalized, and free of executable payloads.

### 1.5 The only permitted automation surface in this repository

| Workflow | Step | Permitted shell work |
| --- | --- | --- |
| `verify.yml` | final summary step | Echo action outputs into `GITHUB_STEP_SUMMARY` through a step environment. It reads no pull-request text, performs no decision and no computation. |
| `attribution-sync.yml` | final commit step | Configure the bot identity, stage the generated attribution artifacts, test for a staged diff, commit with the loop-suppression marker and push to the trusted branch. It performs no computation. |

All other automation is declarative YAML that invokes the one composite action.
The claim workflow contains no label logic, no duration arithmetic and no
policy; it passes four identifiers to RosettaLean and lets the action decide.

### 1.6 Text-only invariants

* Every tracked file is UTF-8 text and, per `.gitattributes`, LF terminated.
* No compiled Lean artifact may be committed; build products are always
  regenerated by RosettaLean inside its sandbox.
* A pull request that introduces a binary artifact or an engine-code file
  fails `static-precheck`; it is not merged with a maintainer override.
* Verification reports live only in the git-ignored `.rosettalean/` directory
  and are never a source of record. The source of record is the annotated
  frontmatter plus the verification evidence fields defined in Section 9.
* The repository stays reproducible from text alone: `lean-toolchain` and
  `rosettalean.toml` pin every external dependency.

## 2. Composite action modes

### 2.1 Action identity and invocation rules

There is exactly one protocol action: `RosettaLean/rosettalean-action@v1`.
Every workflow step that participates in the protocol MUST use that exact
string. The following rules are mandatory:

1. `mode` is a required input and MUST be one of the seven modes in
   Section 2.2. There is no default mode.
2. `config` is always the root-level `rosettalean.toml`.
3. Action inputs are lowercase kebab-case strings. YAML booleans MUST be quoted
   strings: `offline: "true"`, `sandbox: "true"`.
4. `network` MUST be the literal string `none` whenever it is accepted.
5. `base-ref` and `head-ref` are full 40-character commit object names, or the
   empty string when the mode documents an initial state.
6. `paths` is an optional newline-delimited list of repository-relative paths;
   an omitted `paths` means "the whole configured path tree".
7. Outputs are consumed only through `${{ steps.ID.outputs.NAME }}`. A workflow
   MUST NOT parse a report file, re-count sorries, or reinterpret a verdict.
8. No step that invokes the action may set `continue-on-error`. The final
   summary step is the only step allowed to run after a failed action, and it
   uses `if: ${{ always() }}`.
9. No workflow may invoke the action from a pull request from a fork with
   write permissions. The read-only verification workflow is the only
   pull-request entry point.

### 2.2 Mode table

| Mode | Purpose | Owning workflow | Trigger | Required inputs | Optional inputs | Outputs |
| --- | --- | --- | --- | --- | --- | --- |
| `static-precheck` | Static security scan plus protocol, configuration and frontmatter drift check; never executes untrusted Lean and never uses the network | `verify.yml` | `pull_request` (opened, synchronize, reopened, ready_for_review) | `config`, `base-ref`, `head-ref`, `network: none` | none | `verdict`, `report` |
| `mathlib-cache` | Restore the Mathlib and Lake cache for the pinned toolchain, keyed by the toolchain and Lake files | `verify.yml` | `pull_request` (same run as precheck) | `config`, `cache-key` | none | `cache-hit`, `cache-key` |
| `verify` | Offline sandboxed Lean compilation, declaration lookup, sorry counting, closed/open policy enforcement and paired frontmatter validation | `verify.yml` | `pull_request` (same run) | `config`, `base-ref`, `head-ref`, `offline: "true"`, `sandbox: "true"`, `network: none` | `paths` | `verdict`, `checked`, `sorry-count`, `report` |
| `pair-sync` | Enforce that every `theorems/BRANCH/TOPIC.lean` has a same-stem `.md` with valid frontmatter, and the reverse | `verify.yml` | `pull_request` (same run) | `config` | `paths` | `verdict`, `unpaired`, `report` |
| `claim` | Atomic check-and-set claim: validate the `/claim` command, serialize with the issue label, write the hidden marker comment, write a confirmation comment and add the claim label | `claim-lock.yml` | `issue_comment` created | `config`, `issue-number`, `comment-id`, `claimant` | none | `claimed`, `expires-at`, `report` |
| `claim-gc` | Sweep expired claims using the configured TTL and accepted-PR grace, release or retain each claim | `claim-lock.yml` | `schedule` (30 minutes) and `workflow_dispatch` | `config` | none | `released`, `retained`, `report` |
| `attribution-sync` | Recompute Proof DAG weights and author order, update theorem `.md` author blocks, `AUTHORS.md` and `papers/sbom` | `attribution-sync.yml` | `push` to `main`, `workflow_dispatch` | `config`, `base-ref`, `head-ref` | none | `changed-paths`, `author-order`, `sbom-updated`, `report` |

### 2.3 Input dictionary

| Input | Type | Allowed values | Consumed by | Notes |
| --- | --- | --- | --- | --- |
| `config` | string | repository-relative TOML path | all seven modes | always `rosettalean.toml` |
| `base-ref` | string | 40-hex commit, or empty string for an initial state | `static-precheck`, `verify`, `attribution-sync` | pull request base SHA, push `before` SHA, or empty on first push |
| `head-ref` | string | 40-hex commit | `static-precheck`, `verify`, `attribution-sync` | pull request head SHA or pushed `github.sha` |
| `network` | string | `none` only | `static-precheck`, `verify` | no other value is accepted |
| `cache-key` | string | non-empty cache key | `mathlib-cache` | computed with `hashFiles('lean-toolchain', 'lakefile.toml', 'lake-manifest.json')` |
| `offline` | string | `true` only | `verify` | Lean compilation never resolves the network |
| `sandbox` | string | `true` only | `verify` | compilation runs inside the RosettaLean sandbox |
| `paths` | string | newline-delimited repository-relative paths | `verify`, `pair-sync` | omitted means the configured tree |
| `issue-number` | string | positive decimal | `claim` | the issue the comment belongs to |
| `comment-id` | string | positive decimal | `claim` | the triggering `/claim` comment |
| `claimant` | string | GitHub login | `claim` | the comment author login |

### 2.4 Output dictionary

| Output | Type | Modes | Meaning |
| --- | --- | --- | --- |
| `verdict` | string | `static-precheck`, `verify`, `pair-sync` | `pass` or `fail`; a fail is a non-zero action result |
| `report` | string | all seven modes | repository-relative path of the evidence JSON report described in Section 9 |
| `cache-hit` | string | `mathlib-cache` | `true` when the cache was restored, `false` on a miss filled by the action |
| `cache-key` | string | `mathlib-cache` | the resolved key actually used |
| `checked` | string | `verify` | decimal count of checked theorem files |
| `sorry-count` | string | `verify` | decimal count of remaining `sorry` occurrences across the head tree |
| `unpaired` | string | `pair-sync` | decimal count of unpaired or invalid artifacts |
| `claimed` | string | `claim` | `true` when the claim was granted or was already held by the same claimant; `false` otherwise |
| `expires-at` | string | `claim` | ISO-8601 UTC timestamp with `Z`, empty when `claimed` is `false` |
| `released` | string | `claim-gc` | decimal count of releases performed in this sweep |
| `retained` | string | `claim-gc` | decimal count of claims kept in this sweep |
| `changed-paths` | string | `attribution-sync` | newline-delimited repository-relative paths of rewritten artifacts |
| `author-order` | string | `attribution-sync` | newline-delimited GitHub logins in descending weight order, collective last |
| `sbom-updated` | string | `attribution-sync` | `true` when `papers/sbom` was regenerated |

### 2.5 Workflow wiring map

| Workflow file | Step identifier | Mode | Outputs used downstream |
| --- | --- | --- | --- |
| `.github/workflows/verify.yml` | `static_precheck` | `static-precheck` | `verdict`, `report` into the summary |
| `.github/workflows/verify.yml` | `mathlib_cache` | `mathlib-cache` | `cache-hit`, `cache-key` into the summary |
| `.github/workflows/verify.yml` | `verify` | `verify` | `verdict`, `checked`, `sorry-count`, `report` |
| `.github/workflows/verify.yml` | `pair_sync` | `pair-sync` | `verdict`, `unpaired`, `report` |
| `.github/workflows/claim-lock.yml` | `claim` | `claim` | `claimed`, `expires-at`, `report` |
| `.github/workflows/claim-lock.yml` | `claim_gc` | `claim-gc` | `released`, `retained`, `report` |
| `.github/workflows/attribution-sync.yml` | `attribution` | `attribution-sync` | `changed-paths`, `author-order`, `sbom-updated`, `report` |

Every workflow job in the table declares the exact values
`runs-on: ${{ vars.ROSETTALEAN_RUNNER || 'ubuntu-latest' }}` and
`timeout-minutes: 60`, matching `[ci].default_runner`,
`[ci].runner_variable` and `[ci].timeout_minutes`.

### 2.6 Failure semantics

* A non-passing `verdict` makes the action step fail and therefore fails the
  job. There is no soft-fail mode.
* `static-precheck` failing stops the verification run; later steps do not
  execute and no proof is trusted.
* The final summary step in `verify.yml` uses `if: ${{ always() }}` and reads
  each output from a step-scoped environment variable. Missing outputs render
  as `not-run`. The summary step never interpolates a pull request title,
  branch name or body into shell text.
* `claim` failing leaves the issue unclaimed: only a successful action adds the
  claim label and marker.
* `attribution-sync` failing leaves the tree unchanged. If it succeeds but
  produces no staged change, the commit step is a guarded no-op.
* Pull-request workflows are read-only (`contents: read`, `pull-requests:
  read`) and never receive repository secrets. The attribution workflow runs
  only on the trusted branch `main` and uses the job-scoped
  `secrets.GITHUB_TOKEN` for its one push.

## 3. `rosettalean.toml` schema

### 3.1 File rules

`rosettalean.toml` at the repository root is the canonical machine-readable
configuration and the single source of truth for numeric protocol parameters.
RosettaLean consumes it directly; this document is its normative explanation.
Rules:

1. The file MUST be UTF-8 TOML with LF line endings and MUST contain exactly the
   keys documented in Section 3.2. Unknown keys, missing keys, wrong TOML types
   or out-of-range values are configuration drift and fail `static-precheck`.
2. A key MAY change only together with an update to this document in the same
   pull request, under the procedure in Section 10.
3. Secrets are forbidden. The file contains no credentials; the attribution
   workflow obtains its push token from the job-scoped GitHub token, never from
   this file.
4. Values in the `Repo value` column below MUST equal the values in the current
   `rosettalean.toml`. The workflow files and issue templates inherit those
   values and MUST NOT hard-code competing copies: claim TTL, fleet runner,
   timeout, labels, schemas and RSI thresholds are read from this file.

### 3.2 Key-by-key schema

#### Top level

| Key | TOML type | Required | Repo value | Rule and consumer |
| --- | --- | --- | --- | --- |
| `schema_version` | string | yes | `"1.0"` | Configuration schema version; RosettaLean refuses unknown major versions. |
| `collaboration_name` | string | yes | `"The OpenPolymath Collaboration"` | Collective signature used in papers, `AUTHORS.md` and frontmatter; MUST match `[attribution].collective_name`. |

#### `[protocol]`

| Key | TOML type | Required | Repo value | Rule and consumer |
| --- | --- | --- | --- | --- |
| `rosettalean_repository` | string | yes | `"RosettaLean/RosettaLean"` | Upstream protocol repository, `owner/name`; MUST match the repository named in the action reference and the drift-control checklist. |
| `protocol_version` | string | yes | `"v1"` | Upstream protocol major version; governs the mode contract in Section 2. |
| `action` | string | yes | `"RosettaLean/rosettalean-action@v1"` | The only action reference any workflow may use. |
| `cli` | string | yes | `"rosettalean-cli"` | Local command line client name, Section 8. |
| `docs` | string | yes | `"docs/ROSETTALEAN-PROTOCOL.md"` | This document. |
| `frontmatter_schema` | string | yes | `"openpolymath/v1"` | Required `schema` value in every paired `.md`; Section 4. |
| `task_schema` | string | yes | `"openpolymath-task/v1"` | Issue task envelope schema; Section 5. |
| `report_dir` | string | yes | `".rosettalean/reports"` | Runtime evidence directory, git-ignored, Section 9. |

#### `[project]`

| Key | TOML type | Required | Repo value | Rule and consumer |
| --- | --- | --- | --- | --- |
| `name` | string | yes | `"OpenPolymath"` | Project name used in generated documents. |
| `repository` | string | yes | `"OpenPolymath/OpenPolymath"` | Canonical GitHub repository, `owner/name`. |
| `default_branch` | string | yes | `"main"` | Trusted branch; MUST match `[security].trusted_branch` and the attribution trigger. |
| `license_code` | string | yes | `"Apache-2.0"` | License identifier for Lean sources and code examples. |
| `license_docs` | string | yes | `"CC-BY-4.0"` | License identifier for Markdown knowledge; MUST match the required frontmatter `license`. |

#### `[paths]`

| Key | TOML type | Required | Repo value | Rule and consumer |
| --- | --- | --- | --- | --- |
| `theorems` | string | yes | `"theorems"` | Root of the paired artifact tree; Section 4. |
| `papers` | string | yes | `"papers"` | Generated research reports. |
| `trajectories` | string | yes | `"trajectories"` | Verified trajectory index. |
| `authors` | string | yes | `"AUTHORS.md"` | Generated contributor registry written by `attribution-sync`. |
| `sbom` | string | yes | `"papers/sbom"` | Generated software bill of materials directory; never hand-edited. |
| `seed_issues` | string | yes | `"docs/seed_issues"` | Machine-readable issue fixtures, documentation only. |
| `issue_templates` | string | yes | `.github/ISSUE_TEMPLATE` | Issue Forms directory checked against Section 5. |

#### `[claims]`

| Key | TOML type | Required | Repo value | Rule and consumer |
| --- | --- | --- | --- | --- |
| `claim_command` | string | yes | `"/claim"` | Exact command prefix a comment body MUST start with; Section 6. |
| `claim_label` | string | yes | `"claimed"` | Label added by `mode: claim`; no workflow edits it directly. |
| `release_label` | string | yes | `"claim-expired"` | Label added by `mode: claim-gc` when a claim is released. |
| `claim_ttl_hours` | integer | yes | `2` | Claim lifetime in hours; marker `ttl_hours` and `expires-at` derive from it. MUST be a positive integer. |
| `sweep_interval_minutes` | integer | yes | `30` | Sweep cadence; MUST equal the `claim-lock.yml` cron period. |
| `accepted_pr_grace_minutes` | integer | yes | `120` | Extra review grace after TTL for claims with a valid linked pull request. |
| `max_active_claims_per_user` | integer | yes | `3` | Per-claimant concurrency limit enforced by `mode: claim`. |
| `claim_marker_prefix` | string | yes | `"<!-- rosettalean:claim"` | Exact marker prefix; parser selects the hidden marker comment by this prefix. |

#### `[rsi]`

| Key | TOML type | Required | Repo value | Rule and consumer |
| --- | --- | --- | --- | --- |
| `min_compression_gain` | float | yes | `0.15` | Hard lower bound for any Conjecture-RSI or Refactor-Compress proposal; Section 5.5. |
| `require_cross_branch_bridge` | boolean | yes | `true` | Conjecture-RSI MUST connect previously disconnected Proof DAG branches. |
| `max_human_anchor_distance` | integer | yes | `2` | Maximum graph distance from a human-anchored sorry tree. |
| `compression_metric` | string | yes | `"proof_lines_and_whnf_steps"` | Measurement definition for compression proposals. |
| `trivial_identity_policy` | string | yes | `"reject"` | Trivial identities and renaming wrappers are rejected automatically. |
| `conjecture_task_labels` | array of string | yes | `["task:conjecture-rsi", "task:refactor-compress"]` | Labels that trigger the RSI gates. |

#### `[attribution]`

| Key | TOML type | Required | Repo value | Rule and consumer |
| --- | --- | --- | --- | --- |
| `collective_name` | string | yes | `"The OpenPolymath Collaboration"` | Exact `name` of the mandatory last author entry. |
| `collective_github` | string | yes | `"openpolymath"` | Exact `github` of the mandatory last author entry. |
| `collective_position` | string | yes | `"last"` | Collective position; only `last` is valid in v1. |
| `ordering` | string | yes | `"proof_dag_weight_desc"` | Author ordering algorithm; only this value is valid in v1. |
| `min_weight_to_sign` | float | yes | `0.05` | Authors below this normalized weight are dropped before writing. |
| `sbom_citation_policy` | string | yes | `"mathlib_in_sbom_only"` | Mathlib is cited only through the generated SBOM, not in theorem author blocks. |

#### `[attribution.weights]`

| Key | TOML type | Required | Repo value | Rule and consumer |
| --- | --- | --- | --- | --- |
| `proven_node` | float | yes | `1.0` | Weight for a proven Proof DAG node. |
| `closed_sorry` | float | yes | `0.25` | Weight for closing one sorry subgoal. |
| `compression_gain` | float | yes | `0.5` | Multiplier applied to the measured compression gain. |
| `cross_branch_bridge` | float | yes | `0.75` | Weight for a verified cross-branch bridge. |
| `independent_review` | float | yes | `0.25` | Weight for an independent review by a distinct contributor. |

#### `[frontmatter]`

| Key | TOML type | Required | Repo value | Rule and consumer |
| --- | --- | --- | --- | --- |
| `schema` | string | yes | `"openpolymath/v1"` | Expected frontmatter schema value. |
| `require_collective_author` | boolean | yes | `true` | Collective-last entry is mandatory in every author block. |
| `require_sorted_authors` | boolean | yes | `true` | Individual author weights MUST be non-increasing. |
| `required` | array of string | yes | `["schema", "theorem_id", "title", "branch", "lean_path", "status", "license", "human_anchors", "proof_dag", "authors", "rosettalean"]` | Exact set of top-level frontmatter keys; order recorded here is the canonical emission order. |

#### `[lean]`

| Key | TOML type | Required | Repo value | Rule and consumer |
| --- | --- | --- | --- | --- |
| `toolchain` | string | yes | `"leanprover/lean4:v4.36.0"` | Pinned Lean toolchain; MUST equal `lean-toolchain` and every frontmatter `rosettalean.toolchain`. |
| `mathlib_rev` | string | yes | `"fc4f59e577feb1a4956671bc04ac18aaaf8cd842"` | Pinned Mathlib commit; MUST equal every frontmatter `rosettalean.mathlib_rev`. |
| `require_zero_sorry_when_closed` | boolean | yes | `true` | Closed theorems MUST contain zero sorries. |
| `allow_sorry_in_open_tasks` | boolean | yes | `true` | Open tasks MAY carry the declared sorry count until closed. |

#### `[security]`

| Key | TOML type | Required | Repo value | Rule and consumer |
| --- | --- | --- | --- | --- |
| `verification_network` | string | yes | `"none"` | Verification MUST run with network disabled. |
| `sandbox_network` | boolean | yes | `true` | Verification runs in the RosettaLean sandbox. |
| `trusted_branch` | string | yes | `"main"` | The only branch allowed to receive generated artifacts and the attribution push. |
| `forbid_binary_artifacts` | boolean | yes | `true` | Committed binary artifacts are a hard protocol violation. |

#### `[ci]`

| Key | TOML type | Required | Repo value | Rule and consumer |
| --- | --- | --- | --- | --- |
| `default_runner` | string | yes | `"ubuntu-latest"` | Fallback runner label. |
| `runner_variable` | string | yes | `"ROSETTALEAN_RUNNER"` | Repository variable name read by the runner expression. |
| `timeout_minutes` | integer | yes | `60` | Job timeout; MUST equal `timeout-minutes` in every workflow. |

### 3.3 Consumer map

| Configuration group | Consumed by | Documented in |
| --- | --- | --- |
| `[protocol]`, `[project]` | `static-precheck` schema check; generated document headers | Sections 2, 4, 9 |
| `[paths]` | `pair-sync`, `attribution-sync`, generated report paths | Sections 4, 7, 9 |
| `[claims]` | `claim`, `claim-gc`, `claim-lock.yml` triggers | Section 6 |
| `[rsi]` | Conjecture-RSI and Refactor-Compress task validation | Section 5.5 |
| `[attribution]`, `[attribution.weights]` | `attribution-sync` and frontmatter author checks | Section 7 |
| `[frontmatter]` | `static-precheck`, `verify`, `pair-sync` | Section 4 |
| `[lean]` | `mathlib-cache`, `verify` | Sections 2, 4 |
| `[security]` | `static-precheck`, `verify` | Sections 1, 2 |
| `[ci]` | all three workflows | Section 2.5 |

## 4. Paired theorem contract, frontmatter and sorry policy

### 4.1 Pair layout

Every formalization is a text pair:

* Lean source: `theorems/BRANCH/TOPIC.lean`
* Paired knowledge: `theorems/BRANCH/TOPIC.md`

where:

* The branch directory name matches
  `[a-z][a-z0-9_]*`, at most 32 characters. The registered Day-1 branch is
  `seed_inequalities`; a new branch is registered by adding its first pair in a
  pull request reviewed by a Protocol Maintainer.
* The topic name matches `[a-z0-9_]+` and is the same stem in both files.
* `path` values in frontmatter are repository-relative, forward-slash paths.
* `mode: pair-sync` checks both directions: every tracked `.lean` below the
  configured theorem tree MUST have a same-stem `.md`, every `.md` MUST have
  a same-stem `.lean`, and every pair MUST carry valid frontmatter.
* A branch directory MUST NOT contain loose files outside pairs; no shared
  Markdown in the theorem tree; no nested subtrees. Pairing is flat inside one
  branch directory.
* The library entry point `OpenPolymath.lean` imports every closed theorem
  module so `lake build` covers the public surface.

### 4.2 Lean source contract

1. A `.lean` file MUST import the modules it uses (a broad `import Mathlib`
   is allowed and is the seed convention) and MUST compile under the toolchain
   pinned in `lean-toolchain` and `[lean].toolchain`.
2. `theorem_id` in the paired frontmatter is the stable branch-qualified pair
   identifier: the branch name, a period, then the file stem, for example
   `seed_inequalities.amgm_two`. It MUST match the `branch` field and file stem
   exactly (case-sensitive) and is the identity used for Proof DAG node minting
   (Section 7.2). It is not the Lean declaration name: issue envelopes record
   the fully qualified Lean declaration as `theorem_name`, and `mode: verify`
   records the declarations it finds in `lean_path` in the evidence report.
3. Helper lemmas are allowed and are part of the same pair; they are not
   separate nodes unless they receive their own pair.
4. A `closed` file MUST contain zero `sorry` (and zero `admit`), and MUST NOT
   introduce new `axiom` declarations.
5. An `open` file MUST contain exactly the sorry count declared in
   `rosettalean.sorry_count`, and every sorry MUST sit inside the target
   theorem or inside a named subgoal documented in the issue envelope.
6. Proof edits may change helper structure freely. Renaming `theorem_id` mints
   a new Proof DAG node and requires deprecating the old node in the same pull
   request (Section 7).

### 4.3 Markdown contract

The paired `.md` file MUST begin with a YAML frontmatter block delimited by
`---` on the first line and a lone `---` line, followed by an English prose
body with these required level-2 sections:

Required topic sections, in any order (the Day-1 seed bodies show one
conformant order):

1. `## Statement` - faithful informal restatement of the theorem. This
   heading is exact.
2. `## Human anchor and provenance` - the human mathematical source, with at
   least one citation and a working public URL matching `human_anchors`. This
   heading is exact.
3. For `closed` files, `## Proof idea` - the proof strategy. For `open` files,
   `## Decomposition plan` - the declared sorry subgoals and their closing plan.
4. For `closed` files, `## Verification`; for `open` files,
   `## Verification expectations` - toolchain, Mathlib revision, verifier,
   timestamp, sorry count, report ID and verdict, matching the `rosettalean`
   block.
5. `## Attribution` - the author block in the same order and weights as the
   frontmatter `authors` list, collective last. This heading is exact.
6. `## License` - the dual-license statement (Apache-2.0 code, CC-BY-4.0
   documentation). This heading is exact in the Day-1 seed bodies.

Ordering of those sections is not normative, and other sections (for example
`## Proof DAG context`, `## Formalization map` or a references list) are
allowed anywhere; their absence is not a violation. Every required topic
MUST be present under its exact heading.

The H1 title MUST equal the frontmatter `title`. The body carries no
unfilled template placeholders, no markup placeholder text and no unfilled fields.
Optional additional sections (for example `## Provenance` or a references list)
are allowed, but they do not replace the required sections.

### 4.4 `openpolymath/v1` frontmatter fields

Frontmatter is YAML 1.2 restricted to mappings, sequences and scalars. Anchors,
aliases, custom tags and duplicate keys are forbidden. Values that YAML would
coerce (timestamps, booleans, numeric strings) MUST be quoted.

| Field | Type | Required | Allowed values and rule |
| --- | --- | --- | --- |
| `schema` | string | yes | Exactly `openpolymath/v1`. |
| `theorem_id` | string | yes | Stable branch-qualified pair identifier: branch name, period, file stem (for example `seed_inequalities.amgm_two`). Unique across the repository, MUST match the `branch` value and the paired file stem, and is the source of the Proof DAG node ID (Section 7.2). The fully qualified Lean declaration name belongs to the issue envelope's `theorem_name` field, not to this frontmatter field. |
| `title` | string | yes | Human-readable English title; MUST equal the Markdown H1. |
| `branch` | string | yes | MUST equal the branch directory component and be a registered branch. |
| `lean_path` | string | yes | Repository-relative path of the paired `.lean`; MUST exist and be under `[paths].theorems`. |
| `status` | string | yes | One of `closed`, `open`, `draft`, `deprecated` (Section 4.7). |
| `license` | string | yes | Exactly `CC-BY-4.0` (from `[project].license_docs`). |
| `human_anchors` | sequence of mapping | yes | At least one entry; each entry has `citation` (string), `locator` (string) and `url` (HTTP or HTTPS string). Closed trees MUST have at least one anchor. |
| `proof_dag` | mapping | yes | Node record with `node`, `parents`, `children` and `sorry_subgoals` (Section 4.5). |
| `trajectories` | sequence of string | yes | Verified trajectory IDs; MAY be empty. Closed nodes with a recorded trajectory list exactly the IDs in `trajectories/index.toml`. |
| `authors` | sequence of mapping | yes | Non-empty author block (Section 4.6); each entry has `name`, `github`, `weight`, `role`. |
| `rosettalean` | mapping | yes | Verification evidence block (Section 4.8). |

No other top-level keys are permitted in v1. Unknown keys fail
`static-precheck`.

### 4.5 `proof_dag` block

| Key | Type | Required | Rule |
| --- | --- | --- | --- |
| `node` | string | yes | `node:` followed by 12 lowercase hexadecimal characters. New nodes are minted from `theorem_id` (Section 7.2); Day-1 bootstrap nodes are frozen registry constants (Section 7.3). |
| `parents` | sequence of string | yes | Node IDs this theorem depends on; empty for a branch root. |
| `children` | sequence of string | yes | Node IDs that depend on this theorem; empty until a dependent node is added. |
| `sorry_subgoals` | sequence of string | yes | Descriptive planning identifiers for declared sorry subgoals: the pair's `theorem_id`, a period, then a slug (for example `seed_inequalities.cauchy_schwarz.completing-square`). They are planning labels, not Proof DAG node IDs; they materialize into nodes only when a subgoal receives its own pair. Empty for a closed node or an open node with no declared subgoal. |

The graph invariants, seed edges and minting rules are specified in Section 7.

### 4.6 Author block and collective-last rule

1. `authors` is a non-empty sequence. Every entry MUST have `name`, `github`
   and a numeric `weight`. Individual entries MAY omit `role`; when present it
   is `author`, `reviewer` or `verifier`. The final collective entry MUST set
   `role: collective`.
2. Individual weights are decimal numbers with at most three decimal places,
   ordered non-increasing; ties broken by GitHub login ascending
   (case-insensitive). Trailing zeros are optional, so `0.6` and `0.600` are
   the same weight. `[frontmatter].require_sorted_authors` is `true`.
3. The collective entry is mandatory and MUST be the last entry:
   `name: The OpenPolymath Collaboration`, `github: openpolymath`,
   `role: collective`. `[frontmatter].require_collective_author` is `true`.
4. The collective entry carries a `weight` only when it is the sole author
   entry; in that case the weight is `1.0`. When individual authors are
   present, the collective entry carries no weight and does not participate in
   weight ordering.
5. Authors below `[attribution].min_weight_to_sign` (0.05) are omitted.
6. An `open` node whose proof is not yet closed carries only the collective
   entry with weight `1.0`; individual attribution is deferred until the node
   closes.
7. `attribution-sync` is the only writer of author blocks, `AUTHORS.md` and
   the SBOM. A pull request may propose an author block, but generated output
   replaces it on merge.

### 4.7 Status and sorry policy

| Status | `rosettalean.verified` | Sorry policy | Proof DAG and attribution | Paper and trajectory eligibility |
| --- | --- | --- | --- | --- |
| `closed` | `true` | Zero `sorry` and zero `admit`; `require_zero_sorry_when_closed`. `sorry_count` is `0`. | Fully attributed per Section 7. | Eligible; closed results appear in generated papers and trajectories. |
| `open` | `false` | Exactly the declared number of sorries, at least one; sorries only in the target proof or declared subgoals; `allow_sorry_in_open_tasks`. | Attribution pending: collective-only block, weight 1.0. | Ineligible; listed as pending, never as a formalized result. |
| `draft` | `false` | Sorries allowed; the pair is a work-in-progress proposal. | Collective-only block; not counted as a node result. | Ineligible. |
| `deprecated` | preserves the last recorded value | Sorry count is frozen for provenance; no new proof work. | Retained in the graph for provenance but excluded from active weights. | Ineligible; retained for history only. |

Status transitions:

* `draft` to `open`: allowed once the statement, human anchor and issue
  envelope exist; the same pull request sets `status: open`.
* `open` to `closed`: allowed only when the action reports `verdict: pass`,
  `sorry-count: 0` and the verified evidence fields are updated atomically in
  the same pull request.
* `closed` to `open` is a regression and is rejected unless it is a revert of
  a previously merged closure approved by a Protocol Maintainer.
* Any status to `deprecated`: allowed with a body note explaining the
  deprecation and the replacement node or theorem.
* `deprecated` to any working status requires a fresh pull request, a fresh
  verification report and maintainer approval.

Verification enforcement:

* A closed file containing a sorry fails `verify`; `verdict` is `fail`.
* An open file whose sorry count differs from the declared count fails
  `verify`.
* A missing, invalid or unknown frontmatter field fails `verify` and
  `pair-sync`.
* A frontmatter `verified` value that disagrees with the action result is a
  protocol violation; the action result wins and the pull request fails.
* The `verifier` string is always exactly `RosettaLean/rosettalean-action@v1`.

### 4.8 `rosettalean` evidence block

| Key | Type | Required | Rule |
| --- | --- | --- | --- |
| `verified` | boolean | yes | `true` only for `closed`; `false` for every other status. |
| `verifier` | string | yes | Exactly `RosettaLean/rosettalean-action@v1` (or the pinned CLI for a local report referenced by ID, recorded through the action). |
| `toolchain` | string | yes | Exactly `leanprover/lean4:v4.36.0` from `[lean].toolchain`. |
| `mathlib_rev` | string | yes | Exactly `fc4f59e577feb1a4956671bc04ac18aaaf8cd842` from `[lean].mathlib_rev`. |
| `verified_at` | string | yes | ISO-8601 UTC timestamp with trailing `Z`; for the Day-1 seeds exactly `2026-12-02T06:30:00Z`. |
| `sorry_count` | integer | yes | Non-negative integer matching the actual sorry count and the status policy. |
| `report_id` | string | yes | Unique evidence report ID (Section 9.5); for the Day-1 seeds one of the four IDs below. |

### 4.9 Day-1 seed values (normative fixtures)

| Pair | `theorem_id` | Lean declaration | Status | Sorry | `verified` | Report ID | Node | Authors |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `theorems/seed_inequalities/amgm_two` | `seed_inequalities.amgm_two` | `OpenPolymath.SeedInequalities.two_mul_mul_le_sq_add_sq` | `closed` | 0 | `true` | `local-verify-seed-amgm-two` | `node:bb504201ea31` | Day-1 Vertical Slice Contributors 0.6; RosettaLean Verification Maintainers 0.4; collective last |
| `theorems/seed_inequalities/cauchy_schwarz` | `seed_inequalities.cauchy_schwarz` | `OpenPolymath.SeedInequalities.cauchy_schwarz_two` | `open` | 1 | `false` | `local-verify-seed-cauchy-schwarz` | `node:26ec064b9a4e` | collective only, weight 1.0 |
| `theorems/seed_inequalities/three_sq` | `seed_inequalities.three_sq` | `OpenPolymath.SeedInequalities.three_sq_inequality` | `open` | 1 | `false` | `local-verify-seed-three-sq` | `node:ab0b60eab175` | collective only, weight 1.0 |
| `theorems/seed_inequalities/reciprocal_sum` | `seed_inequalities.reciprocal_sum` | `OpenPolymath.SeedInequalities.reciprocal_sum_three` | `open` | 1 | `false` | `local-verify-seed-reciprocal-sum` | `node:becc8b0d1301` | collective only, weight 1.0 |

All four seeds carry `verified_at: 2026-12-02T06:30:00Z`. The closed seed also
carries `trajectories: [traj-seed-0001]`; open seeds carry `trajectories: []`.
The closed seed's author block is the Day-1 bootstrap allocation explained in
Section 7.9.

### 4.10 Validation order

A pull request is trusted only after this sequence:

1. `static-precheck`: security, boundary, configuration and frontmatter schema.
2. `mathlib-cache`: restore the pinned cache for the exact toolchain.
3. `verify`: offline sandboxed compilation, declaration lookup, sorry counting
   and evidence validation.
4. `pair-sync`: same-stem pairing and ownership of both directions.

Review by a maintainer happens after all four pass. Merge to `main` then
triggers `attribution-sync`, which rewrites generated attribution artifacts.

## 5. Issue task envelope

### 5.1 Routing table

Every task is a GitHub issue created from a GitHub Issue Form. The title prefix
selects the template, the template applies its labels, and the form enforces the
field IDs listed below. The task envelope schema is `openpolymath-task/v1`.

| Title prefix | Template file | Labels applied by the template | Required field IDs | Task class |
| --- | --- | --- | --- | --- |
| `[Formalize] ` | `.github/ISSUE_TEMPLATE/01-formalize.yml` | `task:formalize`, `status:open` | `source_id`, `branch`, `lean_path`, `theorem_name`, `statement`, `mathlib_dependencies`, `search_evidence`, `sorry_decomposition`, `novelty_rationale`, `contribution_terms`, `automation_consent` | Add a new human-anchored theorem pair to the repository. |
| `[Prove-Sorry] ` | `.github/ISSUE_TEMPLATE/02-prove-sorry.yml` | `task:prove-sorry` | `lean_path`, `theorem_name`, `goal_state`, `context_slice`, `anchor_issue`, `expected_effort`, `claim_terms`, `contributor_license_ack` | Close a tracked sorry in an open theorem pair. |
| `[Conjecture-RSI] ` | `.github/ISSUE_TEMPLATE/03-conjecture-rsi.yml` | `task:conjecture-rsi` | `statement`, `compression_gain_estimate`, `compression_evidence`, `bridge_from`, `bridge_to`, `bridge_evidence`, `anchor_issue`, `novelty_argument`, `proof_sketch`, `anti_mediocrity_ack`, `contributor_license_ack` | Propose a recursive-self-improvement conjecture that passes the anti-mediocrity gates. |
| `[Refactor-Compress] ` | `.github/ISSUE_TEMPLATE/04-refactor-compress.yml` | `task:refactor-compress` | `target_paths`, `reused_pattern`, `proposed_abstraction`, `expected_line_reduction`, `compression_gain_estimate`, `proof_dag_nodes`, `recheck_plan`, `compression_ack`, `contributor_license_ack` | Compress duplicated proof structure and recheck the downstream DAG. |

The prefix comparison is case-sensitive and includes the single trailing space
after the closing bracket. An issue whose title does not start with one of these
four prefixes is not a task envelope.

### 5.2 Envelope parsing contract

1. The issue body is rendered from the matching Issue Form. Each field is
   emitted under a level-3 heading whose text is the exact
   `label` value documented in Section 5.3. Parsers MUST read the field by
   heading, not by positional order.
2. Scalar required controls use `validations: required: true`. Checkbox
   groups mark every option with `required: true`, which is the GitHub Issue
   Forms way to require an acknowledgement group; an issue cannot be created
   while a required control is empty or a required acknowledgement is
   unchecked.
3. The template applies the labels in Section 5.1 and the generated title
   carries the prefix. No workflow adds or removes task-routing labels; the
   routing decision is derived from the prefix and the applied labels.
4. `mode: claim` MUST reject a `/claim` on an issue whose title prefix is not a
   registered task prefix, whose template label is absent, whose required
   statement fields are empty, or whose acknowledgements are unchecked.
5. Envelope content is untrusted user text. No workflow may interpolate it into
   shell, environment variables used by shell command lines, or action inputs
   other than the four numeric and login identifiers listed in Section 2.3.
6. The issue fixtures in `docs/seed_issues/` are documentation renderings of
   the same headings and MUST stay consistent with Section 5.3.

### 5.3 Field dictionary

#### `[Formalize]` task fields

| ID | Heading label | Control | Required | Content rule |
| --- | --- | --- | --- | --- |
| `source_id` | Human source | input | yes | Citation of the human mathematical source with author, title, edition and locator. |
| `branch` | Mathematical branch | dropdown | yes | Target branch directory; one of the registered branch options, defaulting to `seed_inequalities`. |
| `lean_path` | Paired Lean path | input | yes | Repository-relative path of the new or existing `.lean` file. |
| `theorem_name` | Target theorem identifier | input | yes | Fully qualified Lean declaration name to be formalized. |
| `statement` | Target theorem statement | textarea | yes | Complete Lean proposition with binders and hypotheses. |
| `mathlib_dependencies` | Mathlib dependencies | textarea | yes | Imported modules and relevant Mathlib declarations already needed. |
| `search_evidence` | Existing-Mathlib search evidence | textarea | yes | Concrete `exact?` or search output showing the result is not already present in Mathlib. |
| `sorry_decomposition` | sorry decomposition plan | textarea | yes | Ordered subgoal plan with expected effort for each sorry. |
| `novelty_rationale` | Novelty rationale | textarea | yes | Why the result is worth adding beyond existing Mathlib content. |
| `contribution_terms` | Contribution terms | checkboxes | yes | All options required; includes the dual-license acknowledgement. |
| `automation_consent` | Automation consent | checkboxes | yes | The option is required; consent to RosettaLean verification and attribution automation. |

#### `[Prove-Sorry]` task fields

| ID | Heading label | Control | Required | Content rule |
| --- | --- | --- | --- | --- |
| `lean_path` | Lean file path | input | yes | Repository-relative path of the `.lean` file that owns the sorry. |
| `theorem_name` | Target theorem name | input | yes | Fully qualified declaration that contains the sorry. |
| `goal_state` | Goal state | textarea | yes | Exact Lean goal state at the sorry site, including context. |
| `context_slice` | Context slice | textarea | yes | Relevant local definitions, hypotheses and helper lemmas. |
| `anchor_issue` | Human-anchor issue | input | yes | Issue number that carries the human source and the sorry decomposition. |
| `expected_effort` | Expected effort | dropdown | yes | One of `small`, `medium`, `large`. |
| `claim_terms` | Claim terms | checkboxes | yes | All options required; `/claim` first, pull request within the 2-hour TTL, no binaries. |
| `contributor_license_ack` | Contributor license acknowledgement | checkboxes | yes | The option is required; dual-license and collective-attribution acceptance. |

#### `[Conjecture-RSI]` task fields

| ID | Heading label | Control | Required | Content rule |
| --- | --- | --- | --- | --- |
| `statement` | Proposed theorem statement | textarea | yes | Complete Lean proposition of the new node. |
| `compression_gain_estimate` | Compression gain estimate | input | yes | Decimal gain estimate measured with `proof_lines_and_whnf_steps`; MUST be at least 0.15. |
| `compression_evidence` | Compression evidence | textarea | yes | Before and after line and step counts supporting the estimate. |
| `bridge_from` | Bridge source branch | input | yes | Branch containing the node the bridge leaves. |
| `bridge_to` | Bridge target branch | input | yes | Previously disconnected branch the bridge reaches. |
| `bridge_evidence` | Bridge evidence | textarea | yes | Proof DAG node IDs and edge analysis proving the branches were disconnected before. |
| `anchor_issue` | Anchor Issue | input | yes | Issue number of the human-anchored sorry tree the proposal sits within 2 edges of. |
| `novelty_argument` | Novelty argument | textarea | yes | Why the result is not a trivial identity or a renaming wrapper. |
| `proof_sketch` | Proof sketch | textarea | yes | Ordered proof strategy for the proposed node. |
| `anti_mediocrity_ack` | Anti-mediocrity gates | checkboxes | yes | All three options required (Section 5.5). |
| `contributor_license_ack` | Contributor license acknowledgement | checkboxes | yes | The option is required; acceptance of the contribution licenses. |

#### `[Refactor-Compress]` task fields

| ID | Heading label | Control | Required | Content rule |
| --- | --- | --- | --- | --- |
| `target_paths` | Target Lean files | textarea | yes | Newline list of repository-relative `.lean` files to compress. |
| `reused_pattern` | Repeated proof pattern | textarea | yes | The shared proof fragment that appears in each target. |
| `proposed_abstraction` | Proposed abstraction | textarea | yes | New lemma or structure and where it lives. |
| `expected_line_reduction` | Expected line reduction | input | yes | Non-negative integer of lines removed after abstraction. |
| `compression_gain_estimate` | Compression gain estimate | input | yes | Decimal gain estimate; MUST be at least 0.15. |
| `proof_dag_nodes` | Proof DAG nodes touched | textarea | yes | Node IDs that gain a parent or child edge after the refactor. |
| `recheck_plan` | Downstream recheck plan | textarea | yes | Which nodes and branches are re-verified after the abstraction. |
| `compression_ack` | Compression gate | checkboxes | yes | Both options required: gain at or above 0.15, and downstream recheck planned. |
| `contributor_license_ack` | Contributor license acknowledgement | checkboxes | yes | The option is required; acceptance of the contribution licenses. |

### 5.4 Acknowledgement fields

All acknowledgement fields are checkbox groups whose individual options are
`required: true`. They are normative consent records, not decorative text.

| Field | Template | Required option content |
| --- | --- | --- |
| `contribution_terms` | `[Formalize]` | Dual-license acknowledgement (Apache-2.0 code, CC-BY-4.0 documentation), text-only contribution acceptance, and truthful human-source provenance. |
| `automation_consent` | `[Formalize]` | Consent to RosettaLean verification, pairing, DAG and attribution automation. |
| `claim_terms` | `[Prove-Sorry]` | Claim through `/claim` before work, pull request within the 2-hour claim TTL, and no binary artifacts. |
| `contributor_license_ack` | `[Prove-Sorry]`, `[Conjecture-RSI]`, `[Refactor-Compress]` | Acceptance of the dual license and the collective-last attribution policy. |
| `anti_mediocrity_ack` | `[Conjecture-RSI]` | The three gate statements in Section 5.5. |
| `compression_ack` | `[Refactor-Compress]` | Compression gain at or above 0.15 and a completed downstream recheck plan. |

### 5.5 Anti-mediocrity gates for `[Conjecture-RSI]` and `[Refactor-Compress]`

Both templates display a mandatory warning that all gates are required and that
trivial identities and renaming wrappers are rejected automatically. The gates
are read from `[rsi]` and MUST NOT be restated with different numbers in a
template, issue or proposal:

1. **Compression gate.** Measured compression gain, computed with
   `proof_lines_and_whnf_steps`, MUST be at least
   `[rsi].min_compression_gain`, currently `0.15`. The estimate and the
   evidence are separate required fields; an estimate without counts is
   rejected.
2. **Cross-branch bridge gate.** `[rsi].require_cross_branch_bridge` is
   `true`: the new node MUST connect branches that were previously
   disconnected in the Proof DAG, and the proposal MUST name the source and
   target branches plus the node IDs and edges proving the disconnect.
3. **Human-anchor distance gate.** The new node MUST lie within
   `[rsi].max_human_anchor_distance` (currently 2) graph edges of a
   human-anchored sorry tree, and the proposal MUST identify the anchor issue.
4. **Triviality rejection.** `[rsi].trivial_identity_policy` is `reject`. A
   proposal whose statement reduces to a definitional equality, a commutativity
   restatement, a `rfl`/renaming wrapper, or a theorem already present in
   Mathlib under an alias is rejected; the novelty argument must explain why
   the result is new.
5. **Refactor recheck.** A compression refactor MUST name the downstream nodes
   that gain edges, and the recheck plan MUST include a `mode: verify` run over
   the affected paths after the abstraction lands.

A proposal that fails one gate fails the whole task; there is no partial
credit and no maintainer override for the three numerical gates.

### 5.6 Canonical title examples

* `[Formalize] Hardy-Littlewood-Polya two-variable AM-GM`
* `[Prove-Sorry] Cauchy-Schwarz two-dimensional`
* `[Prove-Sorry] Three-square quadratic-mean inequality`
* `[Prove-Sorry] Reciprocal-sum three-variable inequality`
* `[Conjecture-RSI] Reciprocal-sum to order bridge`
* `[Refactor-Compress] AM-GM completing-the-square helper`

### 5.7 Label lifecycle

| Label | Applied by | Removed by | Meaning |
| --- | --- | --- | --- |
| `task:formalize` | `01-formalize.yml` | maintainer only, with a replacement task | Formalization task envelope. |
| `task:prove-sorry` | `02-prove-sorry.yml` | maintainer only | Sorry-closing task envelope. |
| `task:conjecture-rsi` | `03-conjecture-rsi.yml` | maintainer only | RSI conjecture task envelope. |
| `task:refactor-compress` | `04-refactor-compress.yml` | maintainer only | Compression refactor task envelope. |
| `status:open` | `01-formalize.yml` | maintainer only | The formalized pair is not yet merged. |
| `claimed` | RosettaLean `mode: claim` | RosettaLean `mode: claim-gc` on release | An active claim exists. |
| `claim-expired` | RosettaLean `mode: claim-gc` | RosettaLean `mode: claim` on a new successful claim | The previous claim lapsed or was released. |

The claim workflow YAML contains no `gh issue edit`, no label condition, no
duration arithmetic and no comment parsing. Those semantics live entirely in
RosettaLean, so a label policy change is a configuration change in
`rosettalean.toml`, not a workflow edit.

### 5.8 Template conformance

`mode: static-precheck` MUST verify that each template in
`.github/ISSUE_TEMPLATE` declares exactly the field IDs, heading labels,
required flags, title and labels in this section. Configuration, template and
documentation updates are atomic under Section 10.

## 6. Zero-server claim-lock protocol

### 6.1 Design principles

The repository runs no server, bot host, database or scheduler. The claim lock
is a **zero-server protocol**: GitHub issues, comments and labels are the only
durable state, and RosettaLean performs every read, validation, marker write and
label transition inside the `claim` and `claim-gc` modes. Workflow concurrency
serializes the two entry points, and RosettaLean makes each decision idempotent.

Consequences:

* No external lock service and no shared mutable state managed by this repo.
* No local clock is trusted: timestamps are read from GitHub comment metadata
  and the action computes expiry from the configured TTL.
* The workflow YAML is policy-free: it passes the issue number, the comment ID
  and the claimant login to the action and otherwise only checks out the
  default branch.

### 6.2 Claim state machine

| State | Evidence in the issue | Entered by | Left by |
| --- | --- | --- | --- |
| Unclaimed | No `claimed` label and no bot-authored marker comment | issue creation | `claim` success |
| Claimed | `claimed` label plus a bot-authored marker comment with an unexpired `expires_at` | `claim` | expiry, early release, or claim sweep |
| Grace | Claim expired but a valid linked pull request exists within `accepted_pr_grace_minutes` | `claim-gc` retenion decision | review completion, PR close, or grace exhaustion |
| Released | `claim-expired` label; no active marker validity | `claim-gc` or maintainer operation | a new successful `claim` |

Only RosettaLean writes the `claimed` and `claim-expired` labels. A maintainer
MAY remove `claimed` manually to abandon a claim; the next sweep reconciles
the marker and labels to the released state.

### 6.3 `/claim` sequence

1. A contributor comments a body that **starts with** the exact command
   `/claim` (from `[claims].claim_command`) on an open task issue. Additional
   prose after the command is ignored.
2. GitHub emits the `issue_comment` event. The workflow job condition accepts
   only `issue_comment` runs on issues that are not pull requests and only
   comment bodies starting with `/claim`. Any other comment ends the run
   without invoking the action.
3. The workflow checks out the default branch read-only and invokes
   `mode: claim` with `config`, `issue-number`, `comment-id` and `claimant`.
4. RosettaLean validates, in order: the issue is open and is not a pull
   request; the title prefix is a registered task prefix; the template label is
   present; required statement fields are present; no active marker exists for
   another claimant; the claimant's active claim count is below
   `max_active_claims_per_user`; the claimant is not the same as an existing
   holder of an expired-but-graced claim on the same issue.
5. On success RosettaLean writes one hidden marker comment, one human-readable
   confirmation comment and adds the `claimed` label. On rejection it writes a
   human-readable rejection comment explaining the rule that blocked the claim
   and adds no label.
6. Duplicate `/claim` comments from the same claimant during an active TTL are
   idempotent: the action returns `claimed: true`, the existing `expires-at` and
   writes no duplicate marker.
7. A different claimant during an active TTL gets `claimed: false` and a
   rejection comment. Claims are not transferred by comment; the old claim must
   expire or be released first.
8. The action's result is final. The workflow does not retry, does not edit the
   issue and does not synthesize a claim.

### 6.4 Hidden marker comment format

The marker is a single-line HTML comment. Rendering hides it; the parser reads
it as the authoritative machine record. The body MUST be exactly one line with
this shape, keys in this order and JSON object syntax:

```
<!-- rosettalean:claim {"issue":42,"claimant":"octocat","claimed_at":"2026-12-02T06:30:00Z","expires_at":"2026-12-02T08:30:00Z","ttl_hours":2} -->
```

| Marker field | Type | Meaning and validation |
| --- | --- | --- |
| `issue` | integer | Issue number the comment belongs to; MUST equal the issue being claimed. |
| `claimant` | string | GitHub login of the claimant, exactly as reported by GitHub. |
| `claimed_at` | string | ISO-8601 UTC timestamp with `Z`, from the triggering comment metadata. |
| `expires_at` | string | ISO-8601 UTC timestamp with `Z`, exactly `claimed_at` plus `claim_ttl_hours` hours. |
| `ttl_hours` | integer | Claims TTL in hours, exactly `[claims].claim_ttl_hours` (2 at bootstrap). |

Parsing rules:

1. Only comments authored by the RosettaLean bot identity are candidates.
2. A candidate marker comment MUST begin with `[claims].claim_marker_prefix`
   as its first bytes and MUST contain exactly one marker object.
3. Markers quoted inside human comments, markers not at byte zero, markers from
   human authors and malformed JSON are ignored and never grant a claim.
4. If several valid bot markers exist, the one from the most recent comment
   wins; older markers are historical audit records only.
5. The marker is the lock record; the `claimed` label is the fast human-visible
   projection. If they disagree, the action reconciles to the marker and reports
   the drift in its evidence report.

### 6.5 TTL and sweep timing

| Parameter | Value | Source | Behavior |
| --- | --- | --- | --- |
| Claim TTL | 2 hours | `[claims].claim_ttl_hours` | `expires_at` is exactly two hours after `claimed_at` for every claim. |
| Sweep schedule | every 30 minutes | `*/30 * * * *` cron in `claim-lock.yml`, matching `[claims].sweep_interval_minutes` | Each scheduled run invokes `mode: claim-gc` exactly once. |
| Release deadline | TTL plus at most 30 minutes | TTL and sweep cadence | A claim with no valid linked pull request is released by the first sweep after `expires_at`; worst-case delay is 30 minutes. |
| Accepted-PR grace | 120 minutes | `[claims].accepted_pr_grace_minutes` | A claim retained because a valid linked pull request exists MAY stay active up to 120 minutes past `expires_at` while review completes. |
| Per-user claim limit | 3 active claims | `[claims].max_active_claims_per_user` | A claimant with three active claims cannot acquire a fourth. |

Sweep algorithm, all inside `claim-gc`:

1. List open issues currently carrying the `claimed` label.
2. For each, resolve the authoritative bot marker and compare `expires_at`
   with the GitHub server time reported through the API.
3. If the marker is unexpired, report the claim in `retained` and change
   nothing.
4. If expired, look for a valid linked pull request. A linked pull request is
   valid when it is open, its body or timeline links the issue with
   `Closes #N`, `Fixes #N` or `Part of #N`, and it was created before the
   claim's `expires_at`. If exactly such a pull request exists, retain the claim
   in the grace state and never extend the grace beyond
   `accepted_pr_grace_minutes`.
5. Otherwise add `claim-expired`, remove `claimed`, and report the release in
   `released`. The action posts one release comment naming the expired claim
   and the reason category.
6. Broken markers, orphan labels and duplicate claims are repaired to the state
   implied by the most recent valid marker; a malformed or absent marker with a
   `claimed` label is released.

### 6.6 Limits, fairness and idempotency

* One active claim per issue at any time.
* Claims are per GitHub login, not per team; a team coordinates through its
  members' claim counts.
* A claimant MUST NOT hold more than three active claims across the repository.
* The sweep and a new claim may run concurrently; RosettaLean performs the
  label transition as a check-and-set, so a claim that arrives during a sweep
  either preserves the claim or wins the issue consistently. No workflow retry
  or conflict logic exists in this repository.
* Repeated sweeps are idempotent and produce `released: 0` and
  `retained` equal to the existing claim count when no state changes.
* A pull request that closes without merging releases the claim at the next
  sweep; a merged pull request that links the issue is treated as complete and
  the issue is closed by its author or a maintainer.

### 6.7 Security properties

* The marker is not self-asserted: only the bot identity can create a valid
  marker, so a contributor cannot grant themselves a claim by typing a marker
  in a comment.
* Claiming grants no repository write permission. Work still happens through
  normal pull requests and the normal protected-branch review.
* The claim workflow runs with `issues: write` only because the action must
  write the marker and comments; it has `contents: read` and `pull-requests:
  read` only. It never checks out or executes untrusted code.
* The claimant input is a GitHub login and the numeric IDs are GitHub-issued
  identifiers; they are passed to the action, never to a shell command line.
* No secret is exposed to a comment event. The default job token is scoped by
  the workflow permissions declared at the top of `claim-lock.yml`.
* Long-lived claims cannot block an issue forever: the 2-hour TTL plus the
  30-minute sweep is the maximum quiet period without a linked pull request,
  and the grace path requires a real pull request, not a comment.

### 6.8 Failure and recovery

| Failure | Effect | Recovery |
| --- | --- | --- |
| Action crash before marker write | No label, no marker; comment stays without a claim | Re-comment `/claim`; sweep sees no claim to reconcile |
| Action crash after marker, before label | Marker grants the claim on the next sweep; label is repaired | Next sweep or next `/claim` reconciles |
| Label applied, marker missing | Sweep releases the issue and removes the label | Contributor waits for the sweep, then re-claims |
| Two claimants race | At most one marker/label set survives; the loser receives a rejection | Loser claims after expiry or after release |
| Malformed marker JSON | Marker ignored; stale label released by sweep | Contributor re-claims |

### 6.9 Maintainer operations

Maintainers MAY remove `claimed` to abandon a claim and MAY add `claim-expired`
to force-release an issue for abuse. These manual label operations are
projections only: the next `claim-gc` run reconciles labels and markers and
reports the outcome in its evidence report. Maintainers MUST NOT hand-write
claim markers and MUST NOT add workflow label logic to replace a RosettaLean
decision.

## 7. Proof DAG and attribution weights

### 7.1 Node record schema

Each paired theorem is one Proof DAG node. Helper lemmas are part of the pair
and are not separate nodes. The graph record lives in the paired `.md`
frontmatter `proof_dag` block (Section 4.5) and is validated by the action:

| Key | Type | Required | Graph rule |
| --- | --- | --- | --- |
| `node` | string | yes | `node:` plus 12 lowercase hexadecimal characters; unique across the repository. |
| `parents` | sequence of string | yes | Node IDs this theorem builds on; empty only for a branch root. |
| `children` | sequence of string | yes | Node IDs that build on this theorem; empty when nothing depends on it yet. |
| `sorry_subgoals` | sequence of string | yes | Descriptive subgoal identifiers (Section 4.5): the pair's `theorem_id`, a period, then a slug. They are planning labels, not Proof DAG node IDs, and are empty for closed nodes. |

### 7.2 Node ID minting

A node ID is `node:` followed by the first 12 lowercase hexadecimal characters
of the SHA-256 digest of the UTF-8 encoding of the canonical `theorem_id`
string exactly as it appears in frontmatter: the branch name, a period, then
the file stem, for example `seed_inequalities.amgm_two`. No whitespace, no
trailing newline, no case normalization and no path segments are added to the
hashed bytes. The four Day-1 seed node IDs in Section 7.3 are the exact output
of this rule and are frozen registry constants; they MUST be used verbatim and
MUST NOT be renamed or re-minted. Every node added after bootstrap MUST be
minted the same way, and the minting is performed by RosettaLean; no
contributor computes a hash by hand.

### 7.3 Frozen Day-1 registry

| Node ID | Lean declaration | Lean path | Status | Parents | Children | sorry_subgoals | verified | Report ID |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `node:bb504201ea31` | `OpenPolymath.SeedInequalities.two_mul_mul_le_sq_add_sq` | `theorems/seed_inequalities/amgm_two.lean` | `closed` | none | `node:26ec064b9a4e`, `node:ab0b60eab175`, `node:becc8b0d1301` | none | `true` | `local-verify-seed-amgm-two` |
| `node:26ec064b9a4e` | `OpenPolymath.SeedInequalities.cauchy_schwarz_two` | `theorems/seed_inequalities/cauchy_schwarz.lean` | `open` | `node:bb504201ea31` | none | `seed_inequalities.cauchy_schwarz.completing-square` | `false` | `local-verify-seed-cauchy-schwarz` |
| `node:ab0b60eab175` | `OpenPolymath.SeedInequalities.three_sq_inequality` | `theorems/seed_inequalities/three_sq.lean` | `open` | `node:bb504201ea31` | none | `seed_inequalities.three_sq.pairwise-amgm-sum` | `false` | `local-verify-seed-three-sq` |
| `node:becc8b0d1301` | `OpenPolymath.SeedInequalities.reciprocal_sum_three` | `theorems/seed_inequalities/reciprocal_sum.lean` | `open` | `node:bb504201ea31` | none | `seed_inequalities.reciprocal_sum.cyclic-square-identity` | `false` | `local-verify-seed-reciprocal-sum` |

The Day-1 graph is a single-root tree: `node:bb504201ea31` is the branch root
with no parents and three children; the three open nodes have exactly that root
as parent and no children. `traj-seed-0001` is the only verified trajectory in
the Day-1 index and belongs to the closed root.

### 7.4 Graph invariants

1. A node ID appears exactly once in the repository, and `theorem_id` values are
   unique.
2. Parent and child lists are symmetric: if X lists Y as a parent, Y MUST list X
   as a child, and the reverse.
3. The graph is acyclic. A cycle is a protocol violation and fails
   `static-precheck` and `verify`.
4. Every branch has exactly one root node with empty `parents`; every non-root
   node is reachable from its branch root through parent edges.
5. Every node stays in exactly one branch, matching the frontmatter `branch`
   and the directory component.
6. `sorry_subgoals` holds descriptive planning identifiers, not graph nodes.
   Each identifier MUST be unique within the pair, MUST begin with the pair's
   `theorem_id` followed by a period, and its slug MUST match
   `[a-z0-9_-]+`. When a subgoal later receives its own paired theorem, that
   pair's node materializes and the descriptive identifier is retained as
   provenance.
7. A `closed` node has empty `sorry_subgoals` and `verified` evidence of
   zero sorries. An `open` or `draft` node MAY list descriptive subgoal
   identifiers; the verification report's sorry count remains authoritative.
8. Deprecated nodes stay in the graph for provenance and may keep children, but
   they receive no new weights.
9. `attribution-sync` is the writer of computed weights and of generated
   artifacts; it may regenerate a node's author block but never invents a node.
   A new node enters the graph only through a merged pull request pair.

The seed graph has no cross-branch edge yet. A first cross-branch edge can only
be introduced by a `[Conjecture-RSI]` proposal that passes Section 5.5.

### 7.5 Bridge edges

A cross-branch bridge is a node whose parent set spans two previously
disconnected components of the Proof DAG. The bridge is valid only when:

* the source and target branches were disconnected before the bridge (no path
  between any node of the two branches);
* the proposal names `bridge_from`, `bridge_to` and the node evidence
  (`bridge_evidence`);
* the bridge node's own pair passes `verify` and `pair-sync`;
* before merging, only one branch edge is added per proposal.

`attribution-sync` credits exactly one `[attribution.weights].cross_branch_bridge`
event to the bridge node's authors per valid bridge and records the new
connectivity in the evidence report. It does not award the credit twice for a
re-application of the same edge.

### 7.6 Attribution events and weights

| Event | Config key | Weight | Applied when |
| --- | --- | --- | --- |
| Proven node | `[attribution.weights].proven_node` | 1.0 | A `closed` node's proof merges and its report passes. |
| Closed sorry subgoal | `[attribution.weights].closed_sorry` | 0.25 | Each declared sorry subgoal that reaches `closed`. |
| Compression gain | `[attribution.weights].compression_gain` | 0.5 | Multiplier applied to the measured gain of an accepted compression or RSI node, with the gain capped at 1.0. |
| Cross-branch bridge | `[attribution.weights].cross_branch_bridge` | 0.75 | A valid bridge from Section 7.5 is merged. |
| Independent review | `[attribution.weights].independent_review` | 0.25 | A distinct contributor performs a review recorded on the merged pull request. |

### 7.7 Weight computation

For each individual author, RosettaLean computes:

`raw(author) = 1.0 * proven_nodes + 0.25 * closed_sorry_subgoals +
0.5 * min(1.0, compression_gain) + 0.75 * cross_branch_bridges +
0.25 * independent_reviews`

using the values in the current `[attribution.weights]` table, then:

1. Sums the raw scores of all individual authors.
2. Normalizes each score to `weight = raw / total`, rounded half-up to at
   most three decimal places with trailing zeros optional.
3. Repairs rounding drift deterministically by adjusting the largest weight so
   the individual weights sum to exactly 1.0.
4. Drops entries whose normalized weight is below
   `[attribution].min_weight_to_sign` (0.05).
5. Sorts by weight descending, then GitHub login ascending for ties.
6. Appends the collective entry last per Section 7.8.

`[attribution].ordering` is `proof_dag_weight_desc`; no other ordering is
valid in v1. `[attribution].sbom_citation_policy` is
`mathlib_in_sbom_only`, so Mathlib is cited through the SBOM, not as an
individual theorem author.

### 7.8 Collective-last rule

The collective entry is mandatory, is always last, and never participates in
individual weight ordering:

| Situation | Author block shape | Collective weight |
| --- | --- | --- |
| No individual authors | One entry: `name: The OpenPolymath Collaboration`, `github: openpolymath`, `weight: 1.0`, `role: collective` | `1.0` |
| One or more individual authors | Individual entries in descending weight order, then collective as the final entry | omitted |

`[frontmatter].require_collective_author` and
`[frontmatter].require_sorted_authors` are both `true`; a missing collective
entry, a non-last collective entry or ascending individual weights fail
`static-precheck` and `pair-sync`. `AUTHORS.md`, generated papers and every
theorem `.md` use the same author order.

### 7.9 Day-1 bootstrap allocation

The closed seed `node:bb504201ea31` records the bootstrap allocation:

1. Day-1 Vertical Slice Contributors, GitHub `OpenPolymath`, weight `0.6`.
2. RosettaLean Verification Maintainers, GitHub `RosettaLean`, weight
   `0.4`.
3. The OpenPolymath Collaboration, GitHub `openpolymath`, role
   `collective`.

This allocation was fixed by the maintainers when the Day-1 vertical slice was
created so that the repository ships with a complete attribution example. It is
preserved verbatim by `attribution-sync` and is not recomputed. The open seeds
carry the collective-only block with weight `1.0` because their attribution
is pending until they close. Once a post-bootstrap node is added, the weights
in Section 7.7 apply from that change onward and the bootstrap block remains
unchanged as historical output.

### 7.10 Generated artifacts and idempotency

`mode: attribution-sync` is the only writer of:

* theorem `.md` `authors` blocks, `trajectories` pointers and
  `rosettalean` evidence refreshes where permissible;
* `AUTHORS.md` (see Section 3.2 `[paths].authors`);
* `papers/sbom` (see `[paths].sbom`);
* generated paper author blocks and `papers/PAPER_ID.md` attribution sections.

Outputs:

| Output | Format | Rule |
| --- | --- | --- |
| `changed-paths` | newline-delimited repository-relative paths | Exactly the paths the run rewrote; empty when nothing changed. |
| `author-order` | newline-delimited GitHub logins | Descending weight, collective last. |
| `sbom-updated` | `true` or `false` | Whether the SBOM file changed. |
| `report` | path | Evidence report per Section 9. |

Idempotency rule: a second run over an unchanged tree MUST return
`changed-paths` empty and rewrite no file. The workflow's commit step then
performs a guarded no-op. Generated artifacts are never hand-edited, and
`static-precheck` rejects a pull request that edits them without the action.

## 8. `rosettalean-cli` v1 commands

### 8.1 Availability and pinning

The `rosettalean-cli` v1.x client is distributed by the upstream
RosettaLean/RosettaLean project; this repository never vendors or forks it.
`[protocol].cli` names the client and `[protocol].protocol_version` pins the
contract major version. A local `rosettalean-cli --version` MUST report a v1
release before a maintainer uses it. If the installed client's major version
differs from `protocol_version`, local commands MUST NOT be used as evidence.

### 8.2 Command table

Two command families exist. The volunteer-facing commands are the supported
contributor entry points used by `README.md`, `docs/ONBOARDING.md`,
`CONTRIBUTING.md` and the seed issue fixtures; the mode-mirroring commands are
the maintainer-facing equivalents of the composite action modes in Section 2,
used by the reproduction recipes in Section 8.4 and by protocol maintenance.

#### 8.2.1 Volunteer-facing entry points

| Command | Purpose | Key flags and outputs |
| --- | --- | --- |
| `rosettalean-cli auth login --github` | Authenticate the local client against GitHub so task and submission commands can act on the volunteer's behalf | `--github` selects GitHub authentication; stores a local credential, never a repository file |
| `rosettalean-cli task list --label LABEL --status open` | List open task envelopes filtered by template label | `--label` takes a task label such as `task:prove-sorry`; `--status open` restricts to claimable tasks |
| `rosettalean-cli task claim --issue N` | Claim a task issue through the zero-server claim protocol (equivalent to commenting `/claim`) | `--issue N`; prints the claim decision and expiry |
| `rosettalean-cli context --issue N` | Fetch the task envelope, goal state, context slice and local protocol context for an issue | `--issue N`; prints the resolved task context |
| `rosettalean-cli verify --issue N` | Run the local verification pipeline for the artifact paths and sorry policy declared by the issue envelope | `--issue N`; prints the local verdict and report path |
| `rosettalean-cli submit --issue N` | Validate the current commit range and print the pull request submission checklist and evidence | `--issue N`; prints the submission summary and exit status |

The six commands above are the only volunteer-facing entry points. Public
documentation MUST use exactly these spellings, and the seed issue fixtures use
`rosettalean-cli task claim --issue N` as the CLI equivalent of `/claim`.
Volunteer-facing commands never replace CI: only the composite action in CI
produces the evidence admitted by branch protection.

`context --issue N` accepts `--out DIR` to write the resolved context bundle, and
`submit --issue N` accepts `--pr` to open a ready-for-review pull request.
The `/claim` comment and `task claim --issue N` are equivalent and both are
idempotent while a lease is live. The mode-mirroring commands in Section 8.2.2
remain the reproducible evidence front end for maintainers; `verify --issue N`
and `verify --config rosettalean.toml ...` must produce the same verdict for
the same tree.

#### 8.2.2 Mode-mirroring commands

| Command | Mirrors mode | Required flags | Optional flags | Primary output |
| --- | --- | --- | --- | --- |
| `rosettalean-cli --version` | none | none | none | Version banner on standard output; exit 0. |
| `rosettalean-cli static-precheck` | `static-precheck` | `--config rosettalean.toml --base-ref BASE --head-ref HEAD --network none` | none | `verdict`, report path; exit 0 on pass. |
| `rosettalean-cli mathlib-cache` | `mathlib-cache` | `--config rosettalean.toml --cache-key KEY` | none | `cache-hit`, `cache-key`. |
| `rosettalean-cli verify` | `verify` | `--config rosettalean.toml --base-ref BASE --head-ref HEAD --offline --sandbox --network none` | `--paths FILE` | `verdict`, `checked`, `sorry-count`, report path. |
| `rosettalean-cli pair-sync` | `pair-sync` | `--config rosettalean.toml` | `--paths FILE` | `verdict`, `unpaired`, report path. |
| `rosettalean-cli claim` | `claim` | `--config rosettalean.toml --issue-number N --comment-id N --claimant LOGIN` | none | `claimed`, `expires-at`, report path. Requires a GitHub token with issue write access. |
| `rosettalean-cli claim-gc` | `claim-gc` | `--config rosettalean.toml` | none | `released`, `retained`, report path. Requires a GitHub token with issue write access. |
| `rosettalean-cli attribution-sync` | `attribution-sync` | `--config rosettalean.toml --base-ref BASE --head-ref HEAD` | none | `changed-paths`, `author-order`, `sbom-updated`, report path. |
| `rosettalean-cli report show` | none | `--config rosettalean.toml --report-id ID` | none | Read-only evidence view for maintainers; never used by a workflow. |

`BASE` and `HEAD` are full commit object names, or the empty string for an
initial state where the command allows it.

### 8.3 Exit codes

| Exit code | Meaning | Workflow equivalent |
| --- | --- | --- |
| `0` | Success; `verdict: pass` where a verdict exists. | Action step succeeds. |
| `1` | Protocol or verification failure; `verdict: fail`. | Action step fails; job fails. |
| `2` | Usage or configuration error (bad flag, unknown mode, unreadable config). | Action step fails. |
| `3` | Environmental failure (toolchain or cache unavailable, sandbox start error). | Action step fails. |

A non-zero exit is always a failure for merge purposes. There is no local
override flag that turns failure into success.

### 8.4 Local reproduction recipes

The canonical local verification commands, run from the repository root, are:

```
rosettalean-cli --version
rosettalean-cli static-precheck --config rosettalean.toml --base-ref origin/main --head-ref HEAD --network none
rosettalean-cli pair-sync --config rosettalean.toml
rosettalean-cli verify --config rosettalean.toml --base-ref origin/main --head-ref HEAD --offline --sandbox --network none
```

A claim check, when a maintainer has a token and issue access, is:

```
rosettalean-cli claim-gc --config rosettalean.toml
```

The pull request template repeats the four verification commands. Local
observation never replaces CI: the action in CI is the only evidence admitted
by branch protection.

### 8.5 CI parity

The composite action and the CLI are two front ends of the same RosettaLean
implementation. This repository adds no wrapper script, no Makefile target and
no engine code around either front end; a workflow step invokes the action, and
a contributor invokes the CLI. That is the complete automation surface.

## 9. Verification evidence JSON report

### 9.1 Lifecycle

Each mode writes one JSON report into `[protocol].report_dir`
(`.rosettalean/reports`) named with the report ID followed by `.json`, for
example `verify-4f2c1a9b7d0e.json`. The directory is git-ignored
and ephemeral in CI. The report is the machine record the action uses to derive
its outputs; workflows and contributors consume only the documented outputs and
never parse the JSON. The report is not a source of record after the run; the
durable record is the annotated frontmatter plus the evidence fields in
Section 4.8.

### 9.2 Common envelope fields

| Field | Type | Required | Rule |
| --- | --- | --- | --- |
| `schema` | string | yes | Exactly `openpolymath-report/v1`. |
| `report_id` | string | yes | Unique ID per Section 9.5. |
| `mode` | string | yes | One of the seven modes in Section 2.2. |
| `verdict` | string | yes | `pass` or `fail`. |
| `action_ref` | string | yes | `RosettaLean/rosettalean-action@v1`, or the CLI version plus `local` for CLI reports. |
| `cli_version` | string | yes | v1.x version string of the implementation that wrote the report. |
| `config_digest` | string | yes | Lowercase SHA-256 of `rosettalean.toml` bytes. |
| `base_ref` | string | yes | Full base object name, or the empty string for an initial state. |
| `head_ref` | string | yes | Full head object name. |
| `generated_at` | string | yes | ISO-8601 UTC timestamp with `Z`. |
| `toolchain` | string | yes | `leanprover/lean4:v4.36.0` from `[lean].toolchain`. |
| `mathlib_rev` | string | yes | The pinned Mathlib commit from `[lean].mathlib_rev`. |
| `checked` | integer | yes | Number of checked artifacts; `0` when the mode checks none. |
| `sorry_count` | integer | yes | Repository sorry count for `verify`; `-1` for modes that do not count. |
| `errors` | sequence of object | yes | Each object has `code` (string), `message` (string), `path` (string or empty) and `line` (integer, `0` when not line-specific). |
| `summary` | string | yes | One-line human-readable result. |

### 9.3 Per-mode payloads

| Mode | Payload field | Type | Meaning |
| --- | --- | --- | --- |
| `static-precheck` | `findings` | sequence of object with `severity`, `code`, `path`, `message` | Static security findings; any `error` severity fails. |
| `static-precheck` | `protocol_drift` | sequence of string | Drifted action references, modes, inputs or config keys. |
| `static-precheck` | `binary_artifacts` | sequence of string | Paths of forbidden binary artifacts. |
| `static-precheck` | `engine_code_paths` | sequence of string | Paths containing prohibited engine code. |
| `static-precheck` | `templates` | sequence of string | Issue templates validated against Section 5. |
| `mathlib-cache` | `cache_key` | string | Resolved cache key. |
| `mathlib-cache` | `cache_hit` | boolean | Whether the cache was restored. |
| `mathlib-cache` | `restored_bytes` | integer | Restored cache size for diagnostics. |
| `verify` | `files` | sequence of object | Per-file record: `lean_path`, `theorem_id`, `status`, `declarations`, `sorry_count`, `expected_sorry_count`, `sorry_policy_ok`, `frontmatter_ok`, `build_ok`, `duration_ms`. |
| `verify` | `pair_ok` | boolean | Whether each file had a same-stem partner at check time. |
| `pair-sync` | `pairs` | sequence of object | `lean_path`, `md_path`, `paired`. |
| `pair-sync` | `unpaired` | sequence of string | Artifacts missing a partner. |
| `pair-sync` | `orphans` | sequence of string | Partnered files that violate the layout rules. |
| `pair-sync` | `frontmatter_errors` | sequence of string | Schema and field violations. |
| `claim` | `issue`, `comment_id`, `claimant` | integer, integer, string | Inputs echoed from GitHub, not from free text. |
| `claim` | `claimed`, `claimed_at`, `expires_at`, `ttl_hours` | boolean, string, string, integer | Claim decision and marker values. |
| `claim` | `marker_comment_id` | integer | ID of the hidden marker comment, or `0` when rejected. |
| `claim` | `active_claims_for_user` | integer | Claim count for the claimant after this decision. |
| `claim` | `rejection_reason` | string | Empty on success; rule code on rejection. |
| `claim-gc` | `released`, `retained`, `grace` | sequence of object | Issue number plus reason code for each decision. |
| `claim-gc` | `repairs` | sequence of object | Reconciliations of label/marker drift. |
| `attribution-sync` | `changed_paths` | sequence of string | Rewritten paths. |
| `attribution-sync` | `nodes` | sequence of object | Node ID, theorem ID, status and resulting raw score. |
| `attribution-sync` | `author_order` | sequence of object | `name`, `github`, `weight`. |
| `attribution-sync` | `sbom_updated`, `sbom_path` | boolean, string | SBOM regeneration result. |
| `attribution-sync` | `papers` | sequence of string | Generated paper paths touched. |

### 9.4 Field rules

* JSON is UTF-8, deterministic, pretty-printed with two-space indentation and a
  trailing newline.
* Enumerations are lowercase; counts are JSON integers, never strings; booleans
  are JSON booleans.
* Paths are repository-relative with forward slashes.
* Timestamps are ISO-8601 UTC with a `Z` suffix.
* Digests are lowercase hexadecimal.
* Reports contain no secrets, tokens, personal data or copied issue bodies. A
  report may quote a short rule code, never the raw untrusted comment text.
* A report is written only by RosettaLean. A human-written or edited report is
  not admissible evidence.

### 9.5 Report IDs

* CI reports use the mode name, a hyphen, then the first 12 characters of
  `head_ref`, for example `verify-4f2c1a9b7d0e`.
* CLI local reports use `local-`, the mode name, a hyphen, then the first
  12 characters of `HEAD`.
* The four Day-1 bootstrap reports use the fixed IDs
  `local-verify-seed-amgm-two`, `local-verify-seed-cauchy-schwarz`,
  `local-verify-seed-three-sq` and `local-verify-seed-reciprocal-sum`.
* Frontmatter `rosettalean.report_id` MUST name the report that established the
  current proof evidence. Because CI reports are ephemeral, the ID is a
  provenance token and need not resolve to a retained file outside the run that
  produced it.

## 10. Drift control and version-bump procedure

### 10.1 Drift classes

| Drift class | Example | Detected by | Blocks merge |
| --- | --- | --- | --- |
| Configuration drift | A key added to `rosettalean.toml` without this document | `static-precheck` | yes |
| Schema drift | A new required frontmatter field not in Section 4.4 | `static-precheck`, `pair-sync` | yes |
| Template drift | A required issue-form field ID changed without Section 5 | `static-precheck` | yes |
| Workflow drift | A mode, input, output or action ref that differs from Section 2 | `static-precheck` | yes |
| Action-ref drift | `@main`, a SHA pin, a fork or a renamed action | `static-precheck` | yes |
| Documentation drift | This document contradicts `rosettalean.toml` | maintainer review plus `static-precheck` for machine-checkable tables | yes |
| Frontmatter drift | A theorem pair hand-edited away from the emitted schema | `verify`, `pair-sync`, `attribution-sync` | yes |
| Generated-artifact drift | A hand edit to `AUTHORS.md`, `papers/sbom` or generated authors | `attribution-sync` overwrite plus review | yes |

### 10.2 Atomic co-edit matrix

| Change | Files that MUST change in the same pull request |
| --- | --- |
| Mode, input or output renamed, added or removed | this document Section 2, `rosettalean.toml` `[protocol]`, every affected workflow step, PR template verification command |
| Claim parameter changed | this document Section 6, `rosettalean.toml` `[claims]`, `claim-lock.yml` trigger or input names |
| RSI gate changed | this document Sections 5.4 and 5.5, `rosettalean.toml` `[rsi]`, the two RSI templates |
| Runner or timeout convention changed | `rosettalean.toml` `[ci]`, all three workflow `runs-on` and `timeout-minutes` lines, this document Section 2.5 |
| Toolchain or Mathlib revision changed | `lean-toolchain`, `rosettalean.toml` `[lean]`, `lakefile.toml`, this document Sections 3.2 and 4.8, generated SBOM revision |
| New default branch or trusted branch | `rosettalean.toml` `[project]` and `[security]`, `attribution-sync.yml` branch filter, branch protection |
| New task template or field ID | `.github/ISSUE_TEMPLATE` file, `.github/ISSUE_TEMPLATE/config.yml` if contact links change, this document Section 5, PR template |

A pull request that changes one column without its partners fails
`static-precheck` and is not merged.

### 10.3 Version ladder

| Version field | Initial value | Increment rule |
| --- | --- | --- |
| `schema_version` | `1.0` | Minor `1.y` for backward-compatible additions of optional keys or optional inputs; major `2.0` for removals, renames or new required keys/fields. |
| `protocol_version` | `v1` | Follows the upstream RosettaLean protocol major; a breaking upstream change moves it to `v2` only when the action and CLI major move too. |
| Action ref | `RosettaLean/rosettalean-action@v1` | Moves only together with an upstream major release; never pinned to another mutable ref. |
| CLI major | `v1.x` | Moves only together with `protocol_version`. |

Patch-level fixes (typos, clarification, security hardening that changes no
machine-checkable contract) require a documentation correction and no version
change.

### 10.4 Bump procedure

1. Open a protocol-change pull request whose title starts with the prefix
   `protocol(v1): ` followed by a short change description, and apply the
   label `protocol:change`. Task envelopes are not used for protocol changes.
2. Inventory the diff against the matrix in Section 10.2 and list every coupled
   file in the pull request description.
3. Update this document first: Section 2, 3, 4, 5, 6, 7, 8, 9 or 10 as coupled.
4. Update `rosettalean.toml` with the matching key and version-field changes.
5. Update all three workflows so mode names, inputs, action ref, runner
   expression and timeout still match Section 2 exactly.
6. Update the four issue templates, `config.yml` and
   `.github/PULL_REQUEST_TEMPLATE.md` so field IDs, labels, contact links and
   verification commands match Sections 5 and 8.
7. Run local checks from Section 8.4: `rosettalean-cli static-precheck`,
   `rosettalean-cli pair-sync` and `rosettalean-cli verify`.
8. Validate every YAML file with PyYAML from WSL:
   ```
   wsl.exe -d Ubuntu-24.04 -- bash -lc "cd /mnt/c/Users/13656/Desktop/OpenPolyMath && /opt/ctf-venv/bin/python3 -c 'import yaml,sys; [yaml.safe_load(open(p, encoding="utf-8")) for p in sys.argv[1:]]; print("yaml-ok")' .github/workflows/verify.yml .github/workflows/claim-lock.yml .github/workflows/attribution-sync.yml .github/ISSUE_TEMPLATE/01-formalize.yml .github/ISSUE_TEMPLATE/02-prove-sorry.yml .github/ISSUE_TEMPLATE/03-conjecture-rsi.yml .github/ISSUE_TEMPLATE/04-refactor-compress.yml .github/ISSUE_TEMPLATE/config.yml"
   ```
9. Require two Protocol Maintainer approvals, a passing `static-precheck` and a
   passing `verify`; the PR template checklist is mandatory.
10. Merge, then let `attribution-sync` regenerate `AUTHORS.md`, theorem author
    blocks, papers and the SBOM. Record the change in Section 10.7.

### 10.5 Compatibility rules

* A patch release MUST NOT change a mode name, an input name, an output name, a
  frontmatter field, a template field ID or a numeric gate.
* A minor release MAY add optional inputs, optional configuration keys or new
  issue templates without breaking existing artifacts.
* A major release MAY rename or remove modes, inputs, outputs, fields or
  top-level config keys. It MUST ship a migration note that names every file a
  contributor must update.
* Numeric thresholds (`claim_ttl_hours`, `sweep_interval_minutes`,
  `max_human_anchor_distance`, `min_compression_gain`,
  `max_active_claims_per_user`) are protocol parameters, not editorial
  preferences; changing one requires the full procedure whenever the change is
  not purely editorial.

### 10.6 Forbidden changes

* Hand-editing generated artifacts (`AUTHORS.md`, `papers/sbom`,
  generated paper author blocks) or copying values from the action output.
* Adding engine code, a verifier, a bot host, a lock service, a database, a
  scheduler or a vendored action.
* Changing an action reference away from `RosettaLean/rosettalean-action@v1`
  or introducing any other action reference for protocol work.
* Adding label logic, comment parsing, claim TTL arithmetic or attribution math
  to workflow YAML.
* Loosening the anti-mediocrity gates or the never-sorry-for-closed rule without
  a major version bump.
* Editing a theorem statement in place under the same `theorem_id`; a story
  change requires a new node and a deprecation of the old one.

### 10.7 Change log

| Version | Date | Change |
| --- | --- | --- |
| 1.0 | 2026-12-02 | Initial canonical protocol: seven action modes, paired theorem contract, issue task envelope, zero-server claim lock, Proof DAG attribution, CLI contract, evidence report schema and drift control. |

### 10.8 Drift-control checklist for every protocol pull request

* [ ] Section 2 mode table matches every `uses:` step and every `with:` key.
* [ ] Section 3 key table covers every key in the current `rosettalean.toml`.
* [ ] Section 4 frontmatter table matches `[frontmatter].required`.
* [ ] Section 5 field IDs and heading labels match all four templates.
* [ ] Section 6 marker format, TTL and sweep match `[claims]` and the cron.
* [ ] Section 7 node registry matches the four frozen seed node IDs.
* [ ] Section 8 commands match the CLI version pinned by `[protocol]`.
* [ ] Section 9 report fields match the outputs consumed by workflows.
* [ ] All YAML files parse with PyYAML using the Section 10.4 command.
* [ ] No workflow contains a write-enabled fork pull-request event, and no
      workflow grants blanket write permissions.

## Appendix A: conformance statement

A pull request is protocol-conformant when every applicable checklist item
above is satisfied, `static-precheck` passes, `verify` passes, `pair-sync`
passes, and the contribution records the collective-last attribution. The
repository itself remains text-only: RosettaLean performs every verification
and DAG operation, and OpenPolymath stores only the results.
