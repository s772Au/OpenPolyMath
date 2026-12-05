# Architecture

**Status:** v1, Day-1 slice. The normative protocol is the upstream RosettaLean
spec/ directory; [`ROSETTALEAN-PROTOCOL.md`](ROSETTALEAN-PROTOCOL.md) is the
repository-local compatibility note. Machine-enforced values come from
[`rosettalean.toml`](../rosettalean.toml); this document explains how the parts fit
together and what happens when they fail.

## 1. Purpose and constraints

OpenPolymath is a **zero-server, text-only** research repository. Its architecture exists to
answer one question:

> How can strangers and AI agents collaborate on formal mathematics, verify each other's work
> automatically, and receive honest credit — using nothing but GitHub Issues, pull requests,
> Actions, and Git?

The constraints are deliberate:

1. **No engine code.** The repository contains Lean sources, Markdown, TOML/YAML, and
   governance prose. The automation is the pinned RosettaLean composite action plus the
   repository workflows that invoke it, not a project-specific program that must be maintained
   and secured.
2. **No servers or databases.** GitHub is the substrate. If GitHub is available, the network
   works; if it is not, nothing else of ours is either.
3. **No untrusted code on a privileged path.** Pull-request code is verified offline,
   read-only, secretless. Write operations happen only on trusted merge context.
4. **No unverifiable claims.** Every merged theorem has a kernel-check report and a Proof DAG
   artifact. Attribution is derived from that data, not authored by a person.
5. **Forkable at any time.** `rosettalean.toml` plus the workflows plus the upstream
   composite action are the whole system. A contributor can run it in their own fork
   unchanged.

This document describes the components (§2), the flows (§3), the repository layout (§4), the
derived artifacts (§5), the zero-server failure modes (§6), the runner model (§7), and the
artifact and budget policy (§8).

## 2. Component map

| Component | Kind | Responsibility | Inputs → outputs |
| --- | --- | --- | --- |
| **GitHub Issues** | GitHub primitive | Task queue and claim ledger | Issue forms → structured tasks; comments → claim timeline |
| **Issue templates** | YAML in `.github/ISSUE_TEMPLATE/` | Create task issues for Formalize, Prove-Sorry, Conjecture-RSI and Refactor-Compress, including the `rosettalean:meta` block | Title prefix + labels → issue body validated by `issue-meta.schema.json` |
| **Labels** | GitHub metadata | Encode task type (`task:*`) and claim state (`status:open`, `claimed`, `status:verified`) | Workflows and the claim protocol → label transitions |
| **Pull requests** | GitHub primitive | Contribution and review surface | Paired `.lean`/`.md` diff + linked issue → reviewable change |
| **GitHub Actions** | Workflow runtime | Run the protocol on PR, issue-comment, schedule and merge events | Events → reports, labels, generated commits |
| **RosettaLean action** | `s772Au/RosettaLean/action` composite (SHA-pinned in `.github/workflows/`, implementation `action/action.yml` in `s772Au/RosettaLean`) | Static admission, Mathlib-cache-aware kernel check, statement pinning, paired-document conformance, Proof DAG extraction, attribution preview, claim referee and post-merge attribution sync | Inputs include `mode`, `config`, `token`, `base-sha`/`head-sha`/`base-ref`/`head-ref`, `python-version`, `setup-toolchain`, `mathlib-cache`, `sandbox`, `allow-local`, `build-image`, `image`, `attribution-comment`, `attribution-comment-mode`, `verify-attribution`, `extractor-backend`, `report-dir`; outputs include `report`, `attribution`, `contributor-block`, `verdict`, `checked`, `sorry-count`, `changed-paths` |
| **rosettalean-cli** | Local client, 0.1.0 (from `s772Au/RosettaLean`) | Volunteer edge client: claim, translate, verify locally, publish | `init`, `status`, `run`, `verify-local`, `translate` → API calls and local checks |
| **`rosettalean.toml`** | Canonical configuration | Pins protocol version, toolchain, Mathlib revision, paths, claim lease limits, RSI gates, attribution weights, verifier and worker defaults | Read by the action, the CLI, and reviewers; drift rejected by static admission |
| **Pair frontmatter** | YAML in `theorems/<domain>/<name>.md` | Records `id`, `lean_file`, `status`, `source_ref`, `dependencies`, `contributors`, `joint_attribution` and `trajectory_hash` | Generated/validated index for the pair, not free prose |
| **Proof DAG** | Derived JSON artifact | Declaration graph with nodes, edges, layers and metrics emitted by the RosettaLean engine (`Lean.Environment` via `RosettaLeanMeta` in `DockerSandbox`, or `source` fallback only if configured) | `rosettalean-cli run` → `dag/<domain>/<name>.json`; CI `verify` / `attribution-sync` → `.rosettalean/reports/dag.json` + frontmatter/SBOM updates |
| **Trajectories** | Append-only JSONL + anchor-scoped TOML index | Reproducible evidence of how a statement was produced; sha256-addressed | Worker/volunteer run → `trajectories/<domain>/<name>.jsonl` (schema `trajectory.schema.json`) and the `rosettalean:index` block of `trajectories/index.toml` |
| **SBOM** | Generated TOML | Machine-readable bill of materials for the Lean toolchain, Mathlib and transitive dependencies | `lake-manifest.json` + manifest pins → `papers/sbom/mathlib-v4.36.0.toml`; `attribution-sync` writes per-pair `papers/sbom/<domain>__<stem>.toml` + `.rosettalean/reports/sbom.json` |
| **Slice papers** | Curated/rendered Markdown under `papers/` | Research reports summarizing verified pairs and pending open tasks | `papers/2026_seed-inequalities.md` (note: `attribution-sync` updates pair frontmatter, `AUTHORS.md`, `trajectories/index.toml`, and `papers/sbom/*.toml`, not `papers/*.md`) |
| **Claim protocol** | Timeline convention | Lease-based task lock with TTL and per-user limits, no central server | Slash-comment timeline → derived lock state |

The components have **one-way authority**: `rosettalean.toml` is the only source of
machine-enforced values; the action enforces them; the CLI mirrors them; the documents explain
them. A reviewer who disagrees with a threshold changes configuration by RFC, not by editing
generated output.

The worker client exposes exactly five subcommands; there is no other CLI surface in this repository:

| Command | Purpose |
| --- | --- |
| `rosettalean-cli init` | Write and validate the local worker configuration (token, login, owner, repo, verifier backend, model options). |
| `rosettalean-cli status` | Print the redacted configuration and the candidate open issues. |
| `rosettalean-cli run` | Claim the issue, translate the statement, verify locally and publish the pull request; `--dry-run` stops before publishing. |
| `rosettalean-cli verify-local` | Run the admission pipeline on a local checkout or file list. |
| `rosettalean-cli translate` | Translate natural language to Lean locally without publishing, e.g. `rosettalean-cli translate --lean-file theorems/<domain>/<name>.lean --lean-name <Qualified.Name> --theorem-id openpolymath.<domain>.<name> --statement "..." --context "..."`. |

## 3. Data flows

### 3.1 Human-literature track

~~~mermaid
sequenceDiagram
    actor V as Volunteer or AI agent
    participant I as Issue (task + meta block)
    participant C as rosettalean-cli
    participant A as GitHub Actions
    participant R as RosettaLean action
    participant P as Pull request
    participant M as main branch

    V->>C: init --owner s772Au --repo OpenPolyMath
    V->>C: status --limit 5
    V->>I: /claim <worker-id>
    I-->>V: /claimed-by @login until <ISO-8601 UTC>
    V->>C: run --issue N --verifier-backend local --dry-run
    C->>V: translate, verify locally, stop before publishing
    V->>C: verify-local --repo . --files <lean path> --verifier-backend local --allow-local-sandbox
    V->>P: open PR (Closes #N)
    P->>A: pull_request event
    A->>R: config + base/head SHAs + sandbox docker
    R-->>A: report, attribution, contributor-block (+ best-effort PR preview comment)
    A-->>P: required checks green
    P->>P: human review, two approvals for sensitive files
    P->>M: squash merge
    M->>A: push event
    A->>R: attribution-sync (docker + lean extractor) on trusted main
    R-->>M: refreshed pair .md, AUTHORS.md, trajectories/index.toml, papers/sbom/*.toml, closed issue labels
~~~

Key properties:

- Verification is **offline**: the kernel check and `#rosettalean_type` / `#rosettalean_dag` /
  `#rosettalean_tree` probes run inside a network-denied `DockerSandbox` container
  (`--network=none`, `--read-only`, `--cap-drop=ALL`, `--user=1000:1000`, with
  `RosettaLeanMeta` baked at `/opt/rosettalean_meta`), so untrusted Lean cannot fetch a
  payload or contact a callback host.
- The **only repository-content write** is `attribution-sync.yml` on trusted `main`
  (`contents: write`, plus `issues: write` to reconcile `status:open`/`claimed`/`status:verified`
  labels on closed task issues); `claim-lock.yml` uses `issues: write` for comments and
  `claimed` labels; `verify.yml` uses `contents: read` and `pull-requests: write` for
  same-repo attribution preview comments (GitHub automatically scopes fork PR tokens to
  read-only, handled gracefully by `attribution-comment-mode: "best-effort"`).
- The PR is the review boundary. If it is not a paired diff linked to a claimed issue, it does
  not proceed.

### 3.2 Autonomous RSI track

~~~mermaid
flowchart LR
    C["[Conjecture-RSI]<br/>issue form 03"] --> S["Static admission<br/>schema + anti-mediocrity fields"]
    R["[Refactor-Compress]<br/>issue form 04"] --> S
    S -->|gates present and complete| M["Maintainer / curator gate review<br/>recompute the three measurements"]
    S -->|missing evidence| REJ["Reject with a written reason"]
    M -->|fail any gate| REJ
    M -->|pass all gates| T["Task becomes claimable<br/>new paired skeleton + decomposition"]
    T --> PS["Prove-Sorry pipeline<br/>(human track)"]
    REJ --> A["Appeal window 14 days<br/>curator + two uninvolved maintainers"]
    A -->|evidence corrected| M
~~~

The RSI track does not bypass verification. It creates **new work for the same proof pipeline**.
The three measurements are recomputed against the merged Proof DAG by the attribution engine,
not trusted from the issue text; this is what stops a proposal from claiming a bridge or a
compression gain that does not exist.

### 3.3 Attribution flow

~~~mermaid
flowchart TD
    MERGE["Verified merge on main"] --> DAG["Proof DAG artifact<br/>nodes, edges, layers"]
    HIST["Merged contribution history"] --> DAG
    W["Weights from rosettalean.toml<br/>direct_reference 0.25, compression 0.30,<br/>depth 0.20, reuse 0.25"] --> CALC
    DAG --> CALC["Compute and normalize per contributor"]
    CALC --> SORT["Sort by descending score<br/>ties by ascending casefolded name"]
    SORT --> LEDGER["Write contributors blocks<br/>AUTHORS.md<br/>theorems/**/*.md"]
    LEDGER --> JOINT["Append project joint attribution last"]
    JOINT --> OUT["Update papers/sbom/<domain>__<stem>.toml,<br/>anchored trajectories/index.toml, and closed issue labels"]
~~~

Attribution is a pure function of merged state. Re-running it must produce the same ledger from
the same commit; if it does not, that is a bug, not a negotiation.

### 3.4 Claim lifecycle

The claim protocol has no server: the state is derived from the issue comment timeline and the
labels, exactly as `spec/claim-protocol.md` specifies.

~~~mermaid
stateDiagram-v2
    [*] --> Open
    Open --> Claimed: claim announced and lease confirmed
    Claimed --> Claimed: renew extends the lease
    Claimed --> Released: release by the owner
    Claimed --> Expired: ttl_hours elapsed, no renew
    Expired --> Open: issue is claimable again
    Released --> Open: issue is claimable again
    Claimed --> Merged: PR reviewed, checks green, merged
    Merged --> [*]
~~~

The `claimed` label is a human-visible projection; the comment timeline is the source
of truth. A referee bot is optional. In its absence the deterministic first-come rule (earliest
claim comment after the last release comment, comment id as tiebreaker) gives the same lock
without any central service.

## 4. Repository layout

| Path | Kind | Notes |
| --- | --- | --- |
| `theorems/<domain>/<name>.lean` | Authored | Kernel-checked Lean 4 source, paired one-to-one with `.md` |
| `theorems/<domain>/<name>.md` | Authored/generated | YAML frontmatter + exposition; carries `source_ref`, dependencies and contributors |
| `OpenPolymath.lean`, `theorems.lean` | Authored | Library entry points importing every paired module |
| `papers/` | Generated | Research reports; `papers/sbom/` machine-readable SBOMs |
| `trajectories/index.toml` | Generated | Verified closed proofs only; no large logs |
| `trajectories/<domain>/<name>.jsonl` | Generated | Append-only trajectory records, sha256-addressed |
| `docs/seed_issues/` | Authored | Six Day-1 task fixtures, documentation only |
| `docs/*.md` | Authored | Protocol note, architecture, onboarding, slice narrative, verification record |
| `.github/workflows/` | Authored | `verify.yml`, `claim-lock.yml`, `attribution-sync.yml` |
| `.github/ISSUE_TEMPLATE/` | Authored | Four issue forms plus `config.yml` |
| `rosettalean.toml` | Authored | Canonical protocol configuration |
| `lean-toolchain`, `lakefile.toml`, `lake-manifest.json` | Authored/generated | Pinned toolchain and dependency manifest |
| `GOVERNANCE.md`, `AUTHORS.md`, `CONTRIBUTING.md`, `SECURITY.md` | Authored/generated | Governance and documentation |

Generated files are rewritten by the attribution workflow and must not be hand-edited. Authored
files follow the schemas in `spec/schemas/`; the pair checker and static admission are
the enforcement layer.

## 5. Derived artifacts and determinism

The two derived artifacts are generated, not authored:

- `dag/<domain>/<name>.json` — a Proof DAG for the module target, emitted locally by
  `rosettalean-cli run` (while CI's `verify` and `attribution-sync` extract the Proof DAG into
  `.rosettalean/reports/dag.json` inside `DockerSandbox`) and validated against
  `dag.schema.json`. It records the nodes, edges, roots, the infrastructure/project split and
  graph metrics.
- `trajectories/<domain>/<name>.jsonl` — an append-only JSONL record whose first line is
  a header record and whose later lines are event records, validated against
  `trajectory.schema.json`. Trajectories are addressed by sha256 over the raw file
  bytes; the paired frontmatter `trajectory_hash` records that digest.

Determinism rules:

- **Ids are stable.** A pair id is `openpolymath.<domain>.<name>` and mirrors the
  path. Renaming a theorem is a new pair identity and a protocol change, not an edit.
- **Line endings do not matter for hashes of policy files.** `.gitattributes` normalizes
  text to LF so Windows, macOS, and Linux contributors commit equivalent text. The
  trajectory hash is over the bytes of the trajectory file exactly as committed.
- **The hashes are checked, not assumed.** The pair checker rejects a `verified`
  pair whose `trajectory_hash` does not match the trajectory file bytes; the static
  admission stage rejects a pair whose frontmatter does not validate against
  `frontmatter.schema.json`.
- **The graph is data, not prose.** Attribution, gate checks and paper generation walk the
  Proof DAG artifact; they never infer dependencies from natural-language text.

## 6. Zero-server rationale and failure modes

The zero-server design trades a familiar operational stack for a small number of well-understood
GitHub failure modes. We accept that trade because the alternative — a database and a daemon —
is a single point of capture for a project whose value is its openness.

| Failure mode | What breaks | Design response | Residual risk |
| --- | --- | --- | --- |
| **Untrusted fork PR** | A malicious diff could try to run code with write access or exfiltrate secrets | Fork PRs run in a network-denied `DockerSandbox` with no secrets, and GitHub automatically scopes fork `GITHUB_TOKEN`s to read-only (`best-effort` comment mode skips preview comment failures); write steps run only on trusted `main`; changes to workflows need two approvals | A sandbox escape in the Lean toolchain itself; mitigated by pinning and by not running untrusted Lean with credentials |
| **Runner outage or backlog** | Checks queue, claims expire while waiting | Claim lease is 2 hours and derived from the comment timeline; labels and comments survive outages; a maintainer may close an abandoned task | Prolonged GitHub-wide outage pauses the network; forking the repo and verifying locally is the fallback |
| **Mathlib cache miss** | Verification recompiles Mathlib, taking hours and possibly timing out | `mathlib-cache` restores the exact pinned cache (`chmod -R a+rX .lake` for UID 1000 sandbox reads); jobs are capped at 60 minutes; a cache miss is visible in the report | A corrupt or evicted cache can force a full rebuild; the job fails rather than producing a false pass |
| **Claim race** | Two claimants think they own one task | Deterministic first-come rule on the comment timeline; comment id as tiebreaker; per-user limit 3; a referee bot can be added without changing the protocol | Two simultaneous workers can still collide; the later claim is closed by review under `spec/claim-protocol.md` |
| **Action version drift** | A moved tag or a new major ref changes enforcement | Action ref is pinned to an immutable 40-character commit SHA of `s772Au/RosettaLean/action`; static admission detects config/schema drift; upgrades are RFCs with a migration note | Compromised upstream action commit; mitigation is SHA pinning, review policy, and the ability to fork |
| **Concurrent attribution pushes** | Two merges regenerate `AUTHORS.md` and papers at once | The attribution workflow uses a concurrency group and push retry; generated files are reproducible from `main` | A force-push or manual edit can create a conflict; the workflow re-runs rather than merging unresolved generated state |
| **Generated-file tampering** | A PR hand-edits `AUTHORS.md`, a paper, or the SBOM | These files are declared generated; the attribution workflow overwrites them; hand edits are rejected in review | A malicious edit that survives until regeneration can confuse readers; review checks generated files |
| **Report artifact loss** | A verification report expires before a dispute needs it | Report paths and contributor blocks are recorded in PR comments and generated artifacts; uploaded reports are a short-retention convenience | Long-term audit relies on Git history and issue comments, not on artifact storage |

Failure philosophy: **fail closed and leave a textual trace.** A failed verification is a red
check with a report; a failed claim is a lost lease with no PR; a failed attribution run leaves
the previous ledger intact and opens no partial state. Nothing is repaired by a silent daemon.

## 7. Runner model and self-hosted extension

Workflows use one expression:

~~~text
runs-on: ${{ vars.ROSETTALEAN_RUNNER || 'ubuntu-latest' }}
~~~

- **Default:** GitHub-hosted `ubuntu-latest`, free for public repositories, standard image,
  no persistent state.
- **Extension:** set repository variable `ROSETTALEAN_RUNNER` to a self-hosted runner label
  (for example `self-hosted`, or a project-specific label). No workflow file changes;
  the same inputs and checks run.
- **Trust:** a self-hosted runner is donated infrastructure. It must be maintained by a
  maintainer, must not have access to secrets beyond what the workflow grants, and should be
  treated as untrusted for fork-PR execution just like a hosted runner. The label switch does
  not change the permission model.
- **Isolation:** verification always uses the network-denied sandbox (`sandbox: docker`
  in CI, `allow-local: "false"`). A self-hosted runner must not be configured to
  bypass the sandbox; if it cannot run the sandbox, it cannot run the kernel check.

Each workflow also sets `timeout-minutes: 60`, an explicit `permissions:` block, and a
concurrency group. Checkout uses `persist-credentials: false` except where a job must push
generated files (attribution), which is restricted to trusted contexts.

## 8. Artifact and budget policy

The project is text-only, and the budget policy keeps it that way.

| Budget item | Policy |
| --- | --- |
| Repository content | Text only: Lean, Markdown, TOML/YAML, license texts. No binaries, no engine code, no `.olean`. `.gitignore` rejects build products |
| Generated reports | Small text/JSON reports attached to workflow runs; short retention (30 days is sufficient); never committed |
| Verification job | `timeout-minutes: 60`; compile only changed or explicitly listed paths after a Mathlib cache restore |
| Mathlib cache | Restored through the `mathlib-cache` input, not committed; respect GitHub's repository cache limit and eviction behavior |
| Artifact size | Individual report artifacts are kept under 10 MB by policy; a larger report indicates a bug or a log dump |
| Runner minutes | Public repositories use free hosted runners; per-PR cost is bounded by cache restore plus touched-path compilation; no long-running services |
| Repository size | Target under 50 MB of Git data; Lean sources and Markdown are small and compress well; no large data files or PDF scans |
| Retention | Workflow artifacts expire; the durable record is Git history, issue comments, frontmatter hashes and `trajectories/index.toml` |
| Self-hosted donation | Optional; a donated runner label changes capacity, not policy, and never buys authorship or priority |

Budgets are design targets enforced by review, not billing alarms. If a change would blow the
minutes or artifact budget, that is architectural feedback: reduce the touched-path set, split
the task, or cache better — do not widen the limits.

## 9. Invariants

The architecture is correct when all of these hold on `main`:

1. Every `.lean` under `theorems/` has a same-stem `.md` with valid RosettaLean v1
   frontmatter, and every `.md` has its `.lean`.
2. Every merged `status: verified` pair has a green kernel check with zero `sorry`;
   every `status: open_sorry` pair has exactly one tracked `sorry`.
3. Every `contributors` block is sorted by descending score with the joint attribution
   last; every generated paper and the `AUTHORS.md` ledger agree with the Proof DAG
   computation.
4. No workflow executes fork code with write permissions or secrets; no secret appears in a
   PR-visible path.
5. `AUTHORS.md` (inside `rosettalean:authors` anchors), per-pair `papers/sbom/<domain>__<stem>.toml`, and
   the `rosettalean:index` block of `trajectories/index.toml` are reproducible from the
   committed state; a clean re-run produces no diff beyond timestamps.

If any invariant fails, the fix is a pull request plus a regenerated ledger — never a manual
exception.
