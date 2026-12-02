# OpenPolymath

**Formalize human mathematical literature into paired Lean 4 + natural-language
knowledge — as a zero-server, GitHub-native, human-AI research network.**

[![Verify](https://github.com/OpenPolymath/OpenPolymath/actions/workflows/verify.yml/badge.svg)](https://github.com/OpenPolymath/OpenPolymath/actions/workflows/verify.yml)
[![Protocol: RosettaLean v1](https://img.shields.io/badge/protocol-RosettaLean%20v1-4b5563)](docs/ROSETTALEAN-PROTOCOL.md)
[![Code: Apache-2.0](https://img.shields.io/badge/code-Apache--2.0-blue)](LICENSE-CODE)
[![Docs: CC-BY-4.0](https://img.shields.io/badge/docs-CC--BY--4.0-orange)](LICENSE-DOCS)
[![PRs welcome](https://img.shields.io/badge/PRs-welcome-brightgreen)](CONTRIBUTING.md)

OpenPolymath is a downstream formalization network, not another upstream library. We take
mathematics from the literature, pair each result with a kernel-checked Lean 4 proof and a
natural-language exposition, and publish it with machine-computed attribution. Everything runs
on GitHub Issues, pull requests, and Actions: there is no database, no daemon, no private server.

> **Day-1 status (2026-12-02).** The vertical slice is live: one closed seed theorem with zero
> `sorry` (`amgm_two`) and three open, claimable `[Prove-Sorry]` seeds (`cauchy_schwarz`,
> `three_sq`, `reciprocal_sum`). Read [`docs/DAY1-SLICE.md`](docs/DAY1-SLICE.md) and the
> [verification record](docs/VERIFICATION.md).

---

## 1. Vision and mission

Mathematics is written for humans and checked, increasingly, by machines. The two records have
drifted apart: a paper states a theorem in prose, a Lean library restates it with different
vocabulary and a different proof, and neither points reliably at the other. That is a
knowledge-representation gap, not merely a tooling gap.

**Vision.** Every significant piece of human mathematical literature has a machine-checkable
counterpart, the translation is itself verifiable, and the people and machines who built the
bridge are credited automatically and permanently.

**Mission.** Build the downstream formalization layer:

- **Pair every result.** Each theorem is `theorems/<branch>/<topic>.lean` plus a same-stem
  `.md`; `pair-sync` rejects unpaired work.
- **Anchor every formalization in real literature.** The `human_anchors` frontmatter lists
  citations, locators, and links; a theorem without a human anchor is not admitted.
- **Compute attribution, don't negotiate it.** Proof DAG weights determine author order; the
  collective signature closes the list.
- **Let volunteers and agents work in public.** Any GitHub account can claim a task and submit
  a PR; disclosed AI agents are welcome through an accountable human operator.
- **Keep the infrastructure free and forkable.** The repository is text and the protocol is
  public, so there is no server to rent, defend, or capture.

OpenPolymath does **not** try to replace Mathlib. It makes Mathlib usable as the substrate for
literature: it cites and imports Mathlib, and contributes literature-anchored theorems without
asking volunteers to maintain an upstream library.

---

## 2. How OpenPolymath differs from Mathlib and upstream libraries

Mathlib is a general-purpose, monolithic library curated by a tight community. OpenPolymath is
a **downstream, vertical-slice** network: it starts from literature, formalizes the result and
its context, and only later upstreams what belongs upstream.

| Dimension | Mathlib / upstream libraries | OpenPolymath |
| --- | --- | --- |
| Primary goal | One coherent library covering mathematics | Formalize selected literature into paired knowledge |
| Unit of work | A definition or theorem added to the library | A **vertical slice**: literature chapter → paired Lean + prose, with a proof plan |
| Boundary | Monorepo, tightly curated | Downstream repository; Mathlib is the **SBOM baseline** and an imported dependency |
| Verification | CI on PRs and community review | RosettaLean offline, sandboxed, no-network verification with the same toolchain and Mathlib pin |
| Attribution | Commit history | **Proof DAG weights**: first author highest weight, collective final |
| Contributors | Humans | Humans **and** disclosed AI agents through accountable operators |
| Evolution | Fix and extend the library | **Recursive self-improvement (RSI)**: conjecture, compress, bridge, then prove the new subgoals |
| Infrastructure | CI servers, caches, review tooling | GitHub Issues + PRs + Actions only; **zero server** |
| License | Apache-2.0 | Apache-2.0 for code, CC-BY-4.0 for docs and papers |
| Direction | Upstream | Downstream; Mathlib remains the dependency and citation baseline |

**Mathlib is the SBOM baseline, not the authority.** The repository pins Mathlib
`fc4f59e577feb1a4956671bc04ac18aaaf8cd842` (`v4.36.0`) in the toolchain, the configuration,
and every generated paper's SBOM appendix. Upstream authors are cited there and never inserted
into our author lists. A vertical slice may use Mathlib freely; it may not silently fork it.

Why downstream slices:

- **Literature coverage.** Mathlib optimizes for coherence; literature optimizes for importance
  and narrative. Slices formalize results that matter to readers before a library home exists.
- **Low blast radius.** A pair under `theorems/` can be corrected, deprecated, or upstreamed
  without destabilizing a monorepo.
- **Honest credit.** A computable Proof DAG and a small author surface make attribution credible
  in a way a giant commit history is not.
- **Agent-sized units.** One `sorry` in one file is a well-scoped task with a clear verification
  signal for a volunteer, an AI agent, or a volunteer-plus-agent pair.

---

## 3. Zero-server architecture

OpenPolymath has no runtime of its own. Four GitHub primitives do all the work:

| Primitive | Role |
| --- | --- |
| **Issues** | Task queue and claim ledger: four issue forms create structured tasks, labels encode type and claim state, comments record claims and release sweeps |
| **Pull requests** | Contribution and review surface: every change is a PR with a linked issue, a paired `.lean`/`.md` diff, and required checks |
| **Actions** | Compute layer: static precheck, Mathlib cache restore, offline Lean verification, pair sync, claim lock/GC, attribution and paper generation |
| **Git history** | The database: merged state, Proof DAG edits, attribution changes, and generated artifacts are versioned text |

There are **no databases, no daemons, no queues, and no project-operated web service**. The
repository contains only text: Lean sources, Markdown pairs, TOML/YAML configuration, issue
forms, workflow YAML, governance prose, generated TOML SBOMs, and trajectory indexes. There is
no Python/Rust/JS engine code (the automation calls the pinned
`RosettaLean/rosettalean-action@v1` composite action) and no compiled binary or `.olean` in Git.

**Runners.** Every workflow runs on GitHub-hosted `ubuntu-latest` by default:

    runs-on: ${{ vars.ROSETTALEAN_RUNNER || 'ubuntu-latest' }}

A maintainer who needs a self-hosted runner for heavier or offline jobs sets the repository
variable `ROSETTALEAN_RUNNER` to its label; nothing else changes and the same modes and checks
run. It is the only infrastructure switch in the repository, and it is a label, not a code path.

Why zero-server matters:

1. **No single point of control.** Anyone can fork, run the protocol, and contribute back; no
   private-service account can be revoked to silence a contributor.
2. **No private data store to breach.** Claims, authors, and proofs are public issues and Git
   history; security work protects workflow trust, not a database.
3. **No operating cost to fail.** Public repositories get free hosted runners, the Mathlib cache
   is restored per job, and reports are small, so the network runs at near-zero marginal cost.
4. **Reproducibility.** A clone plus `lake exe cache get` recreates the verification
   environment; the protocol is a file, not a deployment.

Tradeoffs are documented in [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md): fork-PR security,
runner outages, cache misses, claim races, and action version drift.

---

## 4. The dual RSI flywheel

Two reinforcing loops run at once. The **human-literature track** turns anchored mathematics
into verified pairs. The **autonomous track** proposes conjectures and compressions, filters
them through anti-mediocrity gates, and turns survivors into new `sorry` subgoals that feed the
same proof pipeline. Each loop's output is the other's input.

```mermaid
flowchart TD
    L[Human mathematical literature] --> F
    subgraph HUMAN["Human-literature track"]
        F["Formalize: paired .lean + .md<br/>human anchors, sorry decomposition"]
        F --> PS["Prove-Sorry tasks<br/>claimable issues, 2 h claim TTL"]
        PS --> CP["Closed pair<br/>zero sorry, verified, attributed"]
        CP --> T["Verified trajectory<br/>trajectories/index.toml"]
    end

    CP --> C
    CP --> R

    subgraph RSI["Autonomous RSI track"]
        C["Conjecture-RSI<br/>new statement, bridge evidence"]
        R["Refactor-Compress<br/>reuse an existing pattern"]
        G{"Three hard gates<br/>compression >= 0.15<br/>cross-branch bridge<br/>human-anchor distance <= 2"}
        C --> G
        R --> G
        G -->|pass| NS["New sorry subgoals<br/>materialize as Proof DAG nodes"]
        G -->|fail| X["Rejected with a written reason"]
    end

    NS --> PS
    CP --> A["Attribution<br/>Proof DAG weights, collective last"]
    A --> P["Generated papers + SBOM<br/>papers/"]
```

**Human track.** A contributor takes a cited result, writes the paired Lean skeleton and prose,
decomposes the statement into `sorry` subgoals, and files them as `[Prove-Sorry]` issues.
Volunteers (human or disclosed AI agents) claim and close the holes. A node with zero `sorry`
and a green offline verification is a **closed pair**: it enters the trajectory index, earns
weight, and becomes a paper result when `attribution-sync` regenerates the report.

**Autonomous track.** `[Conjecture-RSI]` proposes a new statement with bridge evidence;
`[Refactor-Compress]` proposes a reusable abstraction that shrinks existing proofs. Both must
clear the three hard gates in [`rosettalean.toml`](rosettalean.toml) `[rsi]`:

1. **Compression gain ≥ 0.15**, measured in proof lines and WHNF steps.
2. **A genuine cross-branch bridge**, connecting previously disconnected Proof DAG regions.
3. **Human-anchor distance ≤ 2**, measured from an anchored node in the Proof DAG.

A passing proposal creates new `sorry` subgoals — planning labels that may materialize as
new Proof DAG nodes — which return to the human track as claimable `[Prove-Sorry]` tasks. Rejected proposals get a written reason and do
not become tasks. Trivial identities and renaming wrappers are rejected by policy, not taste;
definitions and the appeal path are in [`GOVERNANCE.md`](GOVERNANCE.md) §6.

The wheel is self-improving in a checkable sense: accepted compressions make the next proof
cheaper, and accepted bridges make the DAG more connected, which makes the next bridge
measurable. Nothing rewards volume; the gates govern the loop.

---

## 5. Volunteer onboarding in three steps

You need a GitHub account, Git, and a terminal. Full setup and troubleshooting are in
[`docs/ONBOARDING.md`](docs/ONBOARDING.md); this is the shortest path.

### Step 1 — Authenticate and find a task

    rosettalean-cli auth login --github
    rosettalean-cli task list --label task:prove-sorry --status open

The first command authenticates the CLI against GitHub (device flow, no password stored). The
second lists open `[Prove-Sorry]` tasks: issues where a paired file has exactly one tracked
`sorry` and the goal state is specified. The issue text contains the Lean path, theorem name,
goal state, context slice, human anchor, and claim terms.

### Step 2 — Claim it, then read the context

    rosettalean-cli task claim --issue 42
    rosettalean-cli context --issue 42

Claiming applies the `claimed` label through an atomic check-and-set and starts a **2-hour
TTL**. A duplicate `/claim` during the lease is idempotent; after expiry, re-claim to start a new lease. You may hold at most **3 active claims**. A
sweep every 30 minutes releases expired claims with no linked pull request, and a linked PR buys
a 120-minute review grace. `context` prints the target file, exact goal state, human anchors,
and Proof DAG neighbourhood, so you start with the right imports and lemmas. Browser flow is
the same protocol: comment `/claim` on the issue, then open a PR.

### Step 3 — Verify and submit

    rosettalean-cli verify --issue 42
    rosettalean-cli submit --issue 42

`verify` runs the same offline check CI runs: pinned Lean, pinned Mathlib, no network, and zero
`sorry` required for completion. `submit` pushes your branch and opens the PR with the required
checklist. The paired `.md` must change in the same commit; `pair-sync` rejects a lone
`.lean` edit. Local verification without the CLI:

    lake exe cache get
    lake env lean theorems/seed_inequalities/cauchy_schwarz.lean

A closed task exits 0 with no `sorry` warning. Before submitting, run
`#print axioms <theorem>` and paste the output in the PR — no unexpected axioms, no `axiom`,
no `unsafe`, no fake closure.

**What you get.** A merged, verified contribution, a Proof DAG node or edge, a paper entry, and
machine-computed authorship: highest weight first, collective always last. See
[`AUTHORS.md`](AUTHORS.md).

**Have spare AI compute?** OpenPolymath is built to absorb idle agent capacity. Point a
disclosed AI agent, or a small fleet of agents, at a claimed `[Prove-Sorry]` issue through
`rosettalean-cli`: it works against the same two-hour claim, the same offline verifier and the
same attribution ledger as a human. Every accepted subgoal closure becomes a Proof DAG node and
feeds the recursive-self-improvement loop, while the agent's human operator remains the
accountable contributor for licensing, disclosure and conduct.

---

## 6. Automatic provenance and attribution

Authorship is a function of the Proof DAG and a published weight table, recomputed by
`attribution-sync` on every merge.

- **Proof DAG.** Every theorem is a node. IDs are deterministic: `node:` plus the first 12
  hex characters of `SHA-256(theorem_id)`, where `theorem_id` is the canonical
  branch-qualified key `<branch>.<topic>` (for example `seed_inequalities.amgm_two` →
  `node:bb504201ea31`; the Day-1 IDs are frozen bootstrap constants). Parents, children,
  and `sorry_subgoals` are recorded in the paired Markdown frontmatter.
- **Weights.** `proven_node = 1.00`, `closed_sorry = 0.25`, `compression_gain = 0.50`,
  `cross_branch_bridge = 0.75`, `independent_review = 0.25`, all read from
  [`rosettalean.toml`](rosettalean.toml).
- **Ordering.** Descending weight; first author is highest; contributions below
  `min_weight_to_sign = 0.05` are acknowledged but not signed; the collective author is final:

  ```yaml
  - name: The OpenPolymath Collaboration
    github: openpolymath
    role: collective
  ```

- **Upstream authors stay upstream.** Mathlib and Lean authors are cited in the SBOM appendix,
  never in an `authors` block. Mathlib is the SBOM baseline and the SBOM is generated.
- **Papers.** Generated reports under `papers/` are signed by the ordered ledger plus the
  collective and list only verified closed results; open `sorry`s appear as pending tasks.
- **No honorary authorship.** No gift, guest, funding, or thank-you authorship, and none for
  opening an issue or clicking merge. See [`GOVERNANCE.md`](GOVERNANCE.md) §4.

The ledger is public: [`AUTHORS.md`](AUTHORS.md) is generated, versioned, and diffable, and
every paired `.md` carries its own `authors` block. Disputes follow an evidence-based path,
not whoever is loudest.

---

## 7. Licensing: one repository, two licenses

| Artifact | License | Files | Why |
| --- | --- | --- | --- |
| **Code and configuration** | **Apache-2.0** | `*.lean`, `*.toml`, `*.yml`, `*.yaml`, `lakefile*`, `lean-toolchain`, `OpenPolymath.lean` | Permissive reuse, explicit patent grant, compatibility with Mathlib and downstream tooling |
| **Documentation, papers, trajectories** | **CC-BY-4.0** | `*.md`, `trajectories/*.toml`, generated papers and SBOM prose | Attribution travels with scholarship; reuse allowed, credit preserved |

- [`LICENSE-CODE`](LICENSE-CODE) — Apache License 2.0 (full text).
- [`LICENSE-DOCS`](LICENSE-DOCS) — Creative Commons Attribution 4.0 International (legal code).

**Inbound = outbound.** Contributors license their work under the license of the files they
touch and sign the DCO; there is no CLA. Lean proofs and workflows are software people compile,
vendor, and patch — Apache-2.0 keeps that frictionless and matches Mathlib. Prose, anchors, and
research narratives are scholarship that must keep its credit chain wherever reused —
CC-BY-4.0 does that. One license would either force attribution onto compiled artifacts or
strip it from literature; the split avoids both failures.

---

## 8. Repository map

| Path | Contents | License |
| --- | --- | --- |
| `theorems/<branch>/<topic>.lean` | Kernel-checked Lean 4 proof | Apache-2.0 |
| `theorems/<branch>/<topic>.md` | Paired exposition, frontmatter, anchors, attribution | CC-BY-4.0 |
| `papers/`, `papers/sbom/` | Generated research reports and machine-readable SBOMs | CC-BY-4.0 |
| `trajectories/` | Verified-trajectory index (`index.toml`) and policy; no large logs | CC-BY-4.0 |
| `docs/seed_issues/` | Six machine-readable Day-1 issue fixtures and a README | CC-BY-4.0 |
| `docs/ROSETTALEAN-PROTOCOL.md` | Normative protocol: schemas, modes, claim marker, verification | CC-BY-4.0 |
| `docs/ARCHITECTURE.md` | Component map, data flows, failure modes, budgets | CC-BY-4.0 |
| `docs/ONBOARDING.md` | Volunteer guide, sorry solving, RSI proposals, troubleshooting | CC-BY-4.0 |
| `docs/DAY1-SLICE.md` | Seed slice: files, Proof DAG, issues, demonstrated flywheel | CC-BY-4.0 |
| `docs/VERIFICATION.md` | Day-1 local verification record and reproduction commands | CC-BY-4.0 |
| `.github/workflows/` | `verify.yml`, `claim-lock.yml`, `attribution-sync.yml` | Apache-2.0 |
| `.github/ISSUE_TEMPLATE/` | Four issue forms and `config.yml` | Apache-2.0 |
| `rosettalean.toml` | Canonical protocol configuration (schema `1.0`) | Apache-2.0 |
| `lean-toolchain`, `lakefile.toml`, `lake-manifest.json` | Pinned Lean 4.36.0 + Mathlib build | Apache-2.0 |
| `GOVERNANCE.md`, `AUTHORS.md`, `CONTRIBUTING.md`, `SECURITY.md` | Governance, ledger, contribution rules, security policy | CC-BY-4.0 |
| `LICENSE-CODE`, `LICENSE-DOCS` | License texts | — |

The repository is text only: `.gitignore` rejects build products, caches, and local
environment files, and `.gitattributes` normalizes line endings to LF so hashes and generated
node IDs stay stable across operating systems.

---

## 9. The Day-1 vertical slice

The slice is a deliberate **demonstration**, not a claim of new mathematics: one completed pair
proves the protocol end-to-end, and three open pairs make the wheel claimable.

| Seed | Lean theorem | Status | Proof DAG node |
| --- | --- | --- | --- |
| `amgm_two` | `OpenPolymath.SeedInequalities.two_mul_mul_le_sq_add_sq` | **closed**, zero `sorry` | `node:bb504201ea31` (root) |
| `cauchy_schwarz` | `OpenPolymath.SeedInequalities.cauchy_schwarz_two` | open, one `sorry` | `node:26ec064b9a4e` |
| `three_sq` | `OpenPolymath.SeedInequalities.three_sq_inequality` | open, one `sorry` | `node:ab0b60eab175` |
| `reciprocal_sum` | `OpenPolymath.SeedInequalities.reciprocal_sum_three` | open, one `sorry` | `node:becc8b0d1301` |

- Pairs: [`amgm_two.lean`](theorems/seed_inequalities/amgm_two.lean), [`cauchy_schwarz.lean`](theorems/seed_inequalities/cauchy_schwarz.lean), [`three_sq.lean`](theorems/seed_inequalities/three_sq.lean), [`reciprocal_sum.lean`](theorems/seed_inequalities/reciprocal_sum.lean).
- The six task fixtures — a `[Formalize]`, three `[Prove-Sorry]`, a `[Conjecture-RSI]`, and a `[Refactor-Compress]` — live in [`docs/seed_issues/`](docs/seed_issues/README.md).
- Generated outputs: [`papers/2026_seed-inequalities.md`](papers/2026_seed-inequalities.md) with the SBOM at [`papers/sbom/mathlib-v4.36.0.toml`](papers/sbom/mathlib-v4.36.0.toml); the trajectory is in [`trajectories/index.toml`](trajectories/index.toml).

Read [`docs/DAY1-SLICE.md`](docs/DAY1-SLICE.md) for the full narrative: why the four theorems
form the root and children of the seed Proof DAG, how the six issues map to the flywheel, and
what the slice deliberately does **not** prove.

---

## 10. Safety and security

OpenPolymath is designed for adversarial input: pull requests from strangers, agents acting at
machine speed, and prose that can hide a fake proof.

- **Offline, sandboxed verification.** Lean compiles with `network: none`; the verifier rejects zero-`sorry` mismatches and reports per-path results.
- **Least privilege.** Explicit `permissions:` on every workflow, no privileged execution of fork code, no secrets in PR paths, `persist-credentials: false` by default.
- **Text-only repository.** No binaries, no engine code, no committed caches or oleans; `static-precheck` catches unsafe patterns and drift.
- **Protected `main`.** Every change arrives by PR with green checks and human review; security-sensitive files need two approvals.
- **Honest provenance.** AI assistance is disclosed with an accountable operator; fabricated reports or gate measurements are sanctionable.
- **Private disclosure.** Vulnerabilities go through GitHub Security Advisories, with published response targets and a safe-harbor statement.

Read [`SECURITY.md`](SECURITY.md) for the threat model, supported versions, and reporting
process.

---

## 11. Sustainability, donations, and infrastructure

OpenPolymath is built to survive its own popularity without a budget.

- **Public repositories + hosted runners.** Standard `ubuntu-latest` runners are free for public repositories; jobs are short, capped at `timeout-minutes: 60`, and concurrency-limited.
- **Mathlib cache, not recompiles.** `lake exe cache get` restores prebuilt oleans for the pinned revision; verification compiles only touched paths, so CI cost stays roughly constant as knowledge grows.
- **No servers, database, or bandwidth bill.** The only infrastructure operated by the project is a repository; nothing to keep warm, back up, or patch.
- **Small artifacts.** Reports are text with short retention; growth is dominated by small Lean and Markdown sources.
- **Optional self-hosted capacity.** A contributor may donate compute by registering a self-hosted runner and setting the `ROSETTALEAN_RUNNER` variable — opt-in, auditable, required by nothing.
- **Optional sponsorship.** GitHub Sponsors and similar channels may cover runner minutes or bounties; sponsorship is disclosed and never buys authorship, priority review, or license changes; funding is not a governance input.
- **Forkability as a cost model.** The protocol is public text, so anyone can run a copy at near-zero marginal cost — the ultimate sustainability backstop.

There is no server SLA because there is no server. The work remains reproducible from a GitHub
clone with free-tier CI.

---

## 12. Documentation index

- [`GOVERNANCE.md`](GOVERNANCE.md) — roles, authorship weights, claim locks, anti-mediocrity gates, security red lines, RFCs, sanctions.
- [`CONTRIBUTING.md`](CONTRIBUTING.md) — task selection, claims, paired-file contract, sorry policy, PR checklist, review, commit style, AI rules.
- [`AUTHORS.md`](AUTHORS.md) — generated ledger, collective signature, pending attribution, acknowledgements, paper signature policy.
- [`SECURITY.md`](SECURITY.md) — supported versions, threat model, least-privilege design, reporting, safe harbor.
- [`docs/ROSETTALEAN-PROTOCOL.md`](docs/ROSETTALEAN-PROTOCOL.md) — normative protocol: config schema, action modes, claim marker, task envelopes, frontmatter, verification.
- [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) — component map, data flows, zero-server failure modes, runner extension, determinism, budgets.
- [`docs/ONBOARDING.md`](docs/ONBOARDING.md) — three-step volunteer guide, sorry solving, RSI proposals, trajectory metadata, troubleshooting.
- [`docs/DAY1-SLICE.md`](docs/DAY1-SLICE.md) — seed slice and flywheel; [`docs/VERIFICATION.md`](docs/VERIFICATION.md) — local verification record.
- [`papers/README.md`](papers/README.md) — paper policy, schema, SBOM, authorship, reproduction; [`trajectories/README.md`](trajectories/README.md) — trajectory index policy.
- [`docs/seed_issues/README.md`](docs/seed_issues/README.md) — six seed task fixtures; [`LICENSE-CODE`](LICENSE-CODE) and [`LICENSE-DOCS`](LICENSE-DOCS) — license texts.

**Start here if you want to contribute:** claim one `[Prove-Sorry]` issue, close one `sorry`,
and let the pipeline do the rest. The network is the product; the repository is the record.
