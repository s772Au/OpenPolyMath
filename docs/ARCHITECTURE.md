# Architecture

**Status:** v1, Day-1 slice. Normative protocol: [`ROSETTALEAN-PROTOCOL.md`](ROSETTALEAN-PROTOCOL.md).
Machine-enforced values come from [`rosettalean.toml`](../rosettalean.toml); this document
explains how the parts fit together and what happens when they fail.

## 1. Purpose and constraints

OpenPolymath is a **zero-server, text-only** research repository. Its architecture exists to
answer one question:

> How can strangers and AI agents collaborate on formal mathematics, verify each other's work
> automatically, and receive honest credit — using nothing but GitHub Issues, pull requests,
> Actions, and Git?

The constraints are deliberate:

1. **No engine code.** The repository contains Lean sources, Markdown, TOML/YAML, and
   governance prose. The automation is a pinned composite action, not a project-specific
   program that must be maintained and secured.
2. **No servers or databases.** GitHub is the substrate. If GitHub is available, the network
   works; if it is not, nothing else of ours is either.
3. **No untrusted code on a privileged path.** Pull-request code is verified offline,
   read-only, secretless. Write operations happen only on trusted merge context.
4. **No unverifiable claims.** Every merged theorem has a report from the `verify` mode and a
   Proof DAG node. Attribution is derived from that data, not authored by a person.
5. **Forkable at any time.** `rosettalean.toml` plus the workflows plus the composite action
   are the whole system. A contributor can run it in their own fork unchanged.

This document describes the components (§2), the flows (§3), the repository layout (§4), the
deterministic Proof DAG (§5), the zero-server failure modes (§6), the runner model (§7), and the
artifact and budget policy (§8).

## 2. Component map

| Component | Kind | Responsibility | Inputs → outputs |
| --- | --- | --- | --- |
| **GitHub Issues** | GitHub primitive | Task queue and claim ledger | Issue forms → structured tasks; comments → claim markers |
| **Issue templates** | YAML in `.github/ISSUE_TEMPLATE/` | Create `openpolymath-task/v1` envelopes for Formalize, Prove-Sorry, Conjecture-RSI, Refactor-Compress | Title prefix + labels → issue body with required fields |
| **Labels** | GitHub metadata | Encode task type (`task:*`) and claim state (`claimed`, `claim-expired`) | Actions → label transitions |
| **Pull requests** | GitHub primitive | Contribution and review surface | Paired `.lean`/`.md` diff + linked issue → reviewable change |
| **GitHub Actions** | Workflow runtime | Run the protocol on PR, issue-comment, merge, and schedule events | Events → reports, labels, generated commits |
| **RosettaLean action** | `RosettaLean/rosettalean-action@v1` composite | Execute protocol modes: `static-precheck`, `mathlib-cache`, `verify`, `pair-sync`, `claim`, `claim-gc`, `attribution-sync` | Config + refs → `verdict`/`claimed`/`author-order` and a report file |
| **rosettalean-cli** | Local client, v1.x | Volunteer-facing wrapper: auth, task list, claim, context, local verify, submit | Commands → API calls and local checks |
| **`rosettalean.toml`** | Canonical configuration | Pins protocol, action, schemas, paths, TTLs, gates, weights, toolchain, security policy | Read by action, CLI, and reviewers; drift rejected by `static-precheck` |
| **Proof DAG** | Data structure in frontmatter | Theorem dependency graph: node IDs, parents, children, plus descriptive `sorry` subgoal planning labels | Merged pairs → graph used by attribution and RSI gates |
| **SBOM** | Generated TOML | Machine-readable bill of materials for Mathlib, Lean, and transitive dependencies | `lake-manifest.json` + pins → `papers/sbom/*.toml` |
| **Papers generator** | Mode of the action | Emit research reports from verified, merged pairs | Proof DAG + trajectories + SBOM → `papers/*.md` |
| **Claim lock** | Protocol pattern | Atomic task lease with TTL, GC, and per-user limits | `/claim` or CLI → label + hidden marker + expiry |
| **Trajectory index** | Generated TOML | Verified-proof provenance index; only closed proofs enter | Verification reports → `trajectories/index.toml` |

The components have **one-way authority**: `rosettalean.toml` is the only source of
machine-enforced values; the action enforces them; the CLI mirrors them; the documents explain
them. A reviewer who disagrees with a threshold changes configuration by RFC, not by editing
generated output.

## 3. Data flows

### 3.1 Human-literature track

```mermaid
sequenceDiagram
    actor V as Volunteer or AI agent
    participant I as Issue (task envelope)
    participant C as rosettalean-cli
    participant A as GitHub Actions
    participant R as RosettaLean action
    participant P as Pull request
    participant M as main branch

    V->>C: auth login --github
    V->>C: task list --label task:prove-sorry --status open
    V->>C: task claim --issue N
    C->>I: atomic claim (label claimed + hidden marker)
    I-->>V: expires_at (TTL 2 h)
    V->>C: context --issue N
    C-->>V: file, goal state, anchors, DAG neighbourhood
    V->>V: edit paired .lean and .md offline
    V->>C: verify --issue N
    C->>R: mode verify (offline, sandbox, network none)
    R-->>C: verdict, sorry-count, report id
    V->>P: submit PR (Closes #N)
    P->>A: pull_request event
    A->>R: static-precheck, pair-sync, verify
    R-->>A: reports
    A-->>P: required checks green
    P->>P: human review, two approvals for sensitive files
    P->>M: squash merge
    M->>A: push event
    A->>R: attribution-sync
    R-->>M: AUTHORS.md, papers/, SBOM, trajectories
```

Key properties:

- Verification is **offline**: the sandbox has no network, so untrusted Lean cannot fetch a
  payload or contact a callback host.
- The **only repository-content write** is `attribution-sync` on trusted `main`; claim
  processing writes issue comments and labels only, and verification, pairing, and static
  precheck are read-only.
- The PR is the review boundary. If it is not a paired diff linked to a claimed issue, it does
  not proceed.

### 3.2 Autonomous RSI track

```mermaid
flowchart LR
    C["[Conjecture-RSI]<br/>issue form 03"] --> S["static-precheck<br/>schema + anti-mediocrity fields"]
    R["[Refactor-Compress]<br/>issue form 04"] --> S
    S -->|gates present and complete| M["Maintainer / curator gate review<br/>recompute the three measurements"]
    S -->|missing evidence| REJ["Reject with a written reason"]
    M -->|fail any gate| REJ
    M -->|pass all gates| T["Task becomes claimable<br/>new Proof DAG node + planning subgoals"]
    T --> PS["Prove-Sorry pipeline<br/>(human track)"]
    REJ --> A["Appeal window 14 days<br/>curator + two uninvolved maintainers"]
    A -->|evidence corrected| M
```

The RSI track does not bypass verification. It creates **new work for the same proof pipeline**.
The three measurements are recomputed against the merged Proof DAG by the action, not trusted
from the issue text; this is what stops a proposal from claiming a bridge or a compression gain
that does not exist.

### 3.3 Attribution flow

```mermaid
flowchart TD
    MERGE["Verified merge on main"] --> DAG["Read Proof DAG<br/>nodes, edges, sorry closures"]
    HIST["Read merged contribution history"] --> DAG
    W["Weights from rosettalean.toml<br/>proven 1.0, sorry 0.25, compression 0.5,<br/>bridge 0.75, review 0.25"] --> CALC
    DAG --> CALC["Sum and normalize per contributor"]
    CALC --> SORT["Sort descending weight<br/>drop below min_weight_to_sign 0.05"]
    SORT --> LEDGER["Write authors blocks<br/>AUTHORS.md<br/>paper authors"]
    LEDGER --> COLL["Append collective author last"]
    COLL --> OUT["Update papers/, papers/sbom/, trajectories/index.toml"]
```

Attribution is a pure function of merged state. Re-running it must produce the same ledger from
the same commit; if it does not, that is a bug, not a negotiation.

### 3.4 Claim lifecycle

```mermaid
stateDiagram-v2
    [*] --> Unclaimed
    Unclaimed --> Claimed: /claim or task claim (atomic CAS)
    Claimed --> Claimed: duplicate /claim (idempotent, expiry unchanged)
    Claimed --> Grace: TTL elapsed with a valid linked PR
    Claimed --> Released: TTL elapsed, no linked PR
    Grace --> Released: grace exhausted or PR closed unmerged
    Released --> Unclaimed: claim-gc sweep every 30 min
    Released --> Claimed: new /claim
    Claimed --> Released: maintainer removes claimed label
    Grace --> Merged: green checks and approval
    Claimed --> Merged: merged before expiry
    Merged --> [*]
```

The hidden marker comment is the source of truth for machine reads; the label is a
human-visible projection. A failed action invocation may leave the label stale, so the claim
mode always checks the marker before granting or releasing. `Released` is the protocol's
`claim-expired` state: the marker is no longer authoritative and a new claim must pass the
same atomic check before the issue is worked on again.

## 4. Repository layout

| Path | Kind | Notes |
| --- | --- | --- |
| `theorems/<branch>/<topic>.lean` | Authored | Kernel-checked Lean 4 source, paired one-to-one with `.md` |
| `theorems/<branch>/<topic>.md` | Authored | YAML frontmatter + exposition; carries `human_anchors`, Proof DAG, authors |
| `OpenPolymath.lean` | Authored | Library entry point importing every paired module |
| `papers/` | Generated | Research reports; `papers/sbom/` machine-readable SBOMs |
| `trajectories/index.toml` | Generated | Verified closed proofs only; no large logs |
| `docs/seed_issues/` | Authored | Six Day-1 task fixtures, documentation only |
| `docs/*.md` | Authored | Protocol, architecture, onboarding, slice narrative, verification record |
| `.github/workflows/` | Authored | `verify.yml`, `claim-lock.yml`, `attribution-sync.yml` |
| `.github/ISSUE_TEMPLATE/` | Authored | Four issue forms plus `config.yml` |
| `rosettalean.toml` | Authored | Canonical protocol configuration |
| `lean-toolchain`, `lakefile.toml`, `lake-manifest.json` | Authored/generated | Pinned toolchain and dependency manifest |
| `GOVERNANCE.md`, `AUTHORS.md`, `CONTRIBUTING.md`, `SECURITY.md`, `README.md` | Authored/generated | Governance and documentation |

Generated files are rewritten by the action and must not be hand-edited. Authored files follow
the schemas in the protocol document; `pair-sync` and `static-precheck` are the enforcement
layer.

## 5. Determinism of the Proof DAG

Every theorem is a node. The node ID is **derived**, never chosen:

    node_id = "node:" + first_12_hex( SHA-256( theorem_id ) )
    theorem_id = "<branch>.<topic>"   # canonical branch-qualified key, no namespace prefix

The rule is normative in
[`ROSETTALEAN-PROTOCOL.md`](ROSETTALEAN-PROTOCOL.md#7-proof-dag-and-attribution-weights)
§7.2. The four Day-1 node IDs are frozen bootstrap registry constants and are used verbatim;
new nodes are minted by `attribution-sync`.

Examples from the Day-1 slice:

| `theorem_id` | SHA-256 prefix (12 hex) | Node ID |
| --- | --- | --- |
| `seed_inequalities.amgm_two` | `bb504201ea31` | `node:bb504201ea31` |
| `seed_inequalities.cauchy_schwarz` | `26ec064b9a4e` | `node:26ec064b9a4e` |
| `seed_inequalities.three_sq` | `ab0b60eab175` | `node:ab0b60eab175` |
| `seed_inequalities.reciprocal_sum` | `becc8b0d1301` | `node:becc8b0d1301` |

Consequences:

- **Renaming is a new node.** Changing `theorem_id` changes the hash and therefore the
  identity. A paired file may keep its path, but the frontmatter must record the new node; the
  old node is marked `deprecated` with a redirect edge so attribution history is not silently
  rewritten.
- **Line endings do not matter.** The hash is over the logical `theorem_id` string, and
  `.gitattributes` normalizes text to LF, so Windows, macOS, and Linux contributors compute
  identical IDs.
- **Collisions are checked, not assumed away.** Twelve hex characters give 48 bits of space.
  For a registry of `n` nodes the birthday probability is roughly `n² / 2⁴⁹`; even at 100,000
  nodes it is under 0.02%, but `static-precheck` still rejects a duplicate node ID on merge and
  the maintainer resolves it by choosing a different topic name.
- **The graph is data, not prose.** `parents` and `children` are YAML lists of node IDs;
  `sorry_subgoals` are descriptive planning identifiers (`theorem_id` + `.` + slug), not
  nodes, until a subgoal is materialized into its own pair. Attribution, gate checks, and
  paper generation can therefore walk the graph without natural-language inference.

## 6. Zero-server rationale and failure modes

The zero-server design trades a familiar operational stack for a small number of well-understood
GitHub failure modes. We accept that trade because the alternative — a database and a daemon —
is a single point of capture for a project whose value is its openness.

| Failure mode | What breaks | Design response | Residual risk |
| --- | --- | --- | --- |
| **Untrusted fork PR** | A malicious diff could try to run code with write access or exfiltrate secrets | Fork PRs verify read-only with `network: none`, no secrets, sandboxed Lean; write steps run only on trusted `main`; changes to workflows need two approvals | A sandbox escape in the Lean toolchain itself; mitigated by pinning and by not running untrusted Lean with credentials |
| **Runner outage or backlog** | Checks queue, claims expire while waiting | Claim TTL is 2 h with a 120-minute accepted-PR grace; labels and markers survive outages; a maintainer can override a stale claim | Prolonged GitHub-wide outage pauses the network; forking the repo and re-running locally is the fallback |
| **Mathlib cache miss** | Verification recompiles Mathlib, taking hours and possibly timing out | `mathlib-cache` mode restores the exact pinned cache; jobs are capped at 60 minutes; a cache miss is visible in the report | A corrupt or evicted cache can force a full rebuild; the job fails rather than producing a false pass |
| **Claim race** | Two claimants think they own one task | `claim` performs an atomic check-and-set on the marker; per-user limit 3; sweep every 30 min; hidden marker is source of truth | Two rapid comments can still race presentation, but only one marker wins; the loser gets a clear denial |
| **Action version drift** | A moved tag or a new major ref changes enforcement | Action ref is pinned to `RosettaLean/rosettalean-action@v1`; `static-precheck` detects config/schema drift; upgrades are RFCs with a migration note | A compromised upstream action or moved tag is a supply-chain risk; mitigation is review, pinning policy, and the ability to fork |
| **Concurrent attribution pushes** | Two merges regenerate `AUTHORS.md` and papers at once | `attribution-sync` uses a concurrency group and push retry; generated files are reproducible from `main` | A force-push or manual edit can create a conflict; the workflow re-runs rather than merging unresolved generated state |
| **Generated-file tampering** | A PR hand-edits `AUTHORS.md`, a paper, or the SBOM | These files are declared generated; `attribution-sync` overwrites them; hand edits are rejected in review | A malicious edit that survives until regeneration can confuse readers; review checks generated files |
| **Report artifact loss** | A verification report expires before a dispute needs it | Report IDs and verdicts are recorded in frontmatter and PR comments; artifacts are short-retention convenience, not the ledger | Long-term audit relies on Git history and issue comments, not on artifact storage |

Failure philosophy: **fail closed and leave a textual trace.** A failed verification is a red
check with a report; a failed claim is a denial comment; a failed attribution run leaves the
previous ledger intact and opens no partial state. Nothing is repaired by a silent daemon.

## 7. Runner model and self-hosted extension

Workflows use one expression:

    runs-on: ${{ vars.ROSETTALEAN_RUNNER || 'ubuntu-latest' }}

- **Default:** GitHub-hosted `ubuntu-latest`, free for public repositories, standard image,
  no persistent state.
- **Extension:** set repository variable `ROSETTALEAN_RUNNER` to a self-hosted runner label
  (for example `self-hosted`, or a project-specific label). No workflow file changes; the same
  modes, inputs, and checks run.
- **Trust:** a self-hosted runner is donated infrastructure. It must be maintained by a
  maintainer, must not have access to secrets beyond what the workflow grants, and should be
  treated as untrusted for fork-PR execution just like a hosted runner. The label switch does
  not change the permission model.
- **Isolation:** verification always uses `network: none` and `sandbox: true`. A self-hosted
  runner must not be configured to bypass the sandbox; if it cannot run the sandbox, it cannot
  run `verify`.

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
| Mathlib cache | Restored through `mathlib-cache`, not committed; respect GitHub's repository cache limit and eviction behavior |
| Artifact size | Individual report artifacts are kept under 10 MB by policy; a larger report indicates a bug or a log dump |
| Runner minutes | Public repositories use free hosted runners; per-PR cost is bounded by cache restore plus touched-path compilation; no long-running services |
| Repository size | Target under 50 MB of Git data; Lean sources and Markdown are small and compress well; no large data files or PDF scans |
| Retention | Workflow artifacts expire; the durable record is Git history, issue comments, frontmatter report IDs, and `trajectories/index.toml` |
| Self-hosted donation | Optional; a donated runner label changes capacity, not policy, and never buys authorship or priority |

Budgets are design targets enforced by review, not billing alarms. If a change would blow the
minutes or artifact budget, that is architectural feedback: reduce the touched-path set, split
the task, or cache better — do not widen the limits.

## 9. Invariants

The architecture is correct when all of these hold on `main`:

1. Every `.lean` under `theorems/` has a same-stem `.md` with valid `openpolymath/v1`
   frontmatter, and every `.md` has its `.lean`.
2. Every merged `status: closed` pair has a green `verify` report with `sorry-count = 0`;
   every `status: open` pair has exactly one tracked `sorry`.
3. Every node ID equals the deterministic hash of its `theorem_id`, and no two nodes collide.
4. Every `authors` block is sorted by descending weight with the collective entry last; every
   generated paper and the `AUTHORS.md` ledger agree with the Proof DAG computation.
5. No workflow executes fork code with write permissions or secrets; no secret appears in a
   PR-visible path.
6. `AUTHORS.md`, `papers/`, `papers/sbom/`, and `trajectories/index.toml` are reproducible
   from the committed state; a clean re-run produces no diff beyond timestamps.

If any invariant fails, the fix is a pull request plus a regenerated ledger — never a manual
exception.
