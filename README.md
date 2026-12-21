# OpenPolymath

**Formalize human mathematical literature into paired Lean 4 + natural-language
knowledge — as a zero-server, GitHub-native, human-AI research network.**

[![Verify](https://github.com/s772Au/OpenPolyMath/actions/workflows/verify.yml/badge.svg)](https://github.com/s772Au/OpenPolyMath/actions/workflows/verify.yml)
[![Protocol: RosettaLean v1](https://img.shields.io/badge/protocol-RosettaLean%20v1-4b5563)](docs/ROSETTALEAN-PROTOCOL.md)
[![Code: Apache-2.0](https://img.shields.io/badge/code-Apache--2.0-blue)](LICENSE-CODE)
[![Docs: CC-BY-4.0](https://img.shields.io/badge/docs-CC--BY--4.0-orange)](LICENSE-DOCS)
[![PRs welcome](https://img.shields.io/badge/PRs-welcome-brightgreen)](CONTRIBUTING.md)

OpenPolymath is a downstream formalization network, not another upstream library. We take
mathematics from the literature, pair each result with a kernel-checked Lean 4 proof and a
natural-language exposition, and publish it with machine-computed attribution. Everything runs
on GitHub Issues, pull requests, and Actions: there is no database, no daemon, no private server.

> **Current slice status (post-Issue #4 and #6).** All four seed theorems are closed and
> verified with zero `sorry`: the slice is **four verified / 0 `open_sorry`**. `amgm_two` was the seed in Issue `#1`.
> `cauchy_schwarz` closed in Issue `#2` / PR `#3`; `three_sq` in Issue `#4` / PR `#5`; and
> `reciprocal_sum` in Issue `#6` / PR `#7`. Import `OpenPolymath` to use all six declarations.
> The RSI and compression examples are proposals. See [open issues](https://github.com/s772Au/OpenPolyMath/issues) for live tasks. Read
> [`docs/DAY1-SLICE.md`](docs/DAY1-SLICE.md) and the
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

- **Pair every result.** Each theorem is `theorems/<domain>/<name>.lean` plus a same-stem
  `.md`; the pair checker rejects unpaired work.
- **Anchor every formalization in real literature.** Every pair carries a non-empty
  `source_ref` field: a book, chapter or arXiv identifier. A theorem without a literature
  reference is not admitted.
- **Compute attribution, don't negotiate it.** Proof DAG scores determine contributor order;
  the project joint attribution closes the list.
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
| Unit of work | A definition or theorem added to the library | A **vertical slice**: literature chapter to paired Lean + prose, with a proof plan |
| Boundary | Monorepo, tightly curated | Downstream repository; Mathlib is the **SBOM baseline** and an imported dependency |
| Verification | CI on PRs and community review | RosettaLean offline, sandboxed, no-network verification with the same toolchain and Mathlib pin |
| Attribution | Commit history | **Proof DAG scores**: descending contributor score, project joint attribution last |
| Contributors | Humans | Humans **and** disclosed AI agents through accountable operators |
| Evolution | Fix and extend the library | **Recursive self-improvement (RSI)**: conjecture, compress, bridge, then prove the new subgoals |
| Infrastructure | CI servers, caches, review tooling | GitHub Issues + PRs + Actions only; **zero server** |
| License | Apache-2.0 | Apache-2.0 for code and configuration, CC-BY-4.0 for docs, papers, trajectories and generated SBOMs |
| Direction | Upstream | Downstream; Mathlib remains the dependency and citation baseline |

**Mathlib is the SBOM baseline, not the authority.** The repository pins Mathlib
`fc4f59e577feb1a4956671bc04ac18aaaf8cd842` (`v4.36.0`) in the manifest, the toolchain, and the
generated SBOM under [`papers/sbom/`](papers/sbom/README.md). Upstream authors are cited there
and never inserted into our contributor lists. A vertical slice may use Mathlib freely; it may
not silently fork it.

Why downstream slices:

- **Literature coverage.** Mathlib optimizes for coherence; literature optimizes for importance
  and narrative. Slices formalize results that matter to readers before a library home exists.
- **Low blast radius.** A pair under `theorems/` can be corrected, deprecated, or upstreamed
  without destabilizing a monorepo.
- **Honest credit.** A computable Proof DAG and a small contributor surface make attribution
  credible in a way a giant commit history is not.
- **Agent-sized units.** One `sorry` in one file is a well-scoped task with a clear verification
  signal for a volunteer, an AI agent, or a volunteer-plus-agent pair.

---

## 3. Zero-server architecture

OpenPolymath has no runtime of its own. Four GitHub primitives do all the work:

| Primitive | Role |
| --- | --- |
| **Issues** | Task queue and claim ledger: issue forms create structured tasks, labels encode state (`status:open`, `claimed`), and comments record the `/claim` protocol |
| **Pull requests** | Contribution and review surface: every change is a PR with a linked issue, a paired `.lean`/`.md` diff, and required checks |
| **Actions** | Compute layer: static admission, Mathlib cache restore, offline Lean verification, paired-document conformance, Proof DAG extraction and attribution preview |
| **Git history** | The database: merged state, Proof DAG edits, attribution changes, and generated artifacts are versioned text |

There are **no databases, no daemons, no queues, and no project-operated web service**. The
repository contains only text: Lean sources, Markdown pairs, TOML/YAML configuration, issue
forms, workflow YAML, governance prose, generated TOML SBOMs, and trajectory indexes. There is
no Python/Rust/JS engine code in the repository: the automation invokes the RosettaLean
composite action [`s772Au/RosettaLean/action`](https://github.com/s772Au/RosettaLean/tree/main/action)
(pinned by immutable 40-character commit SHA in `.github/workflows/`, implementation at
`action/action.yml` in `s772Au/RosettaLean`), and the project commits no compiled binary or
`.olean`.

**Runners.** Every workflow runs on GitHub-hosted `ubuntu-latest` by default:

~~~text
runs-on: ${{ vars.ROSETTALEAN_RUNNER || 'ubuntu-latest' }}
~~~

A maintainer who needs a self-hosted runner for heavier or offline jobs sets the repository
variable `ROSETTALEAN_RUNNER` to its label; nothing else changes and the same checks run. It is
the only infrastructure switch in the repository, and it is a label, not a code path.

Why zero-server matters:

1. **No single point of control.** Anyone can fork, run the protocol, and contribute back; no
   private-service account can be revoked to silence a contributor.
2. **No private data store to breach.** Claims, contributors, and proofs are public issues and
   Git history; security work protects workflow trust, not a database.
3. **No operating cost to fail.** Public repositories get free hosted runners, the Mathlib cache
   is restored per job, and reports are small, so the network runs at near-zero marginal cost.
4. **Reproducibility.** A clone plus `lake exe cache get` restores the Mathlib cache for local
   builds, while CI verification builds the network-denied `DockerSandbox` image from
   `s772Au/RosettaLean`; the protocol is a file, not a deployment.

Tradeoffs are documented in [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md): fork-PR security,
runner outages, cache misses, claim races, and action version drift.

---

## 4. The dual RSI flywheel

Two reinforcing loops run at once. The **human-literature track** turns literature-anchored
mathematics into verified pairs. The **autonomous track** proposes conjectures and compressions,
filters them through anti-mediocrity gates, and turns survivors into new `open_sorry` subgoals
that feed the same proof pipeline. Each loop's output is the other's input.

~~~mermaid
flowchart TD
    L[Human mathematical literature] --> F
    subgraph HUMAN["Human-literature track"]
        F["Formalize: paired .lean + .md<br/>source_ref anchor, sorry decomposition"]
        F --> PS["Prove-Sorry tasks<br/>status:open issues, 2 h claim lease"]
        PS --> CP["Closed pair<br/>zero sorry, verified, attributed"]
        CP --> T["Verified trajectory<br/>trajectories/index.toml"]
    end

    CP --> C
    CP --> R

    subgraph RSI["Autonomous RSI track"]
        C["Conjecture-RSI<br/>new statement, bridge evidence"]
        R["Refactor-Compress<br/>reuse an existing pattern"]
        G{"Three hard gates<br/>compression >= 0.15<br/>cross-branch bridge<br/>anchor distance <= 2"}
        C --> G
        R --> G
        G -->|pass| NS["New sorry subgoals<br/>materialize as paired files"]
        G -->|fail| X["Rejected with a written reason"]
    end

    NS --> PS
    CP --> A["Attribution<br/>Proof DAG scores, joint attribution last"]
    A --> P["Generated papers + SBOM<br/>papers/"]
~~~

**Human track.** A contributor takes a cited result, writes the paired Lean skeleton and prose,
decomposes the statement into `sorry` subgoals, and files them as `[Prove-Sorry]` issues.
Volunteers (human or disclosed AI agents) claim and close the holes. A pair with zero `sorry`
and a green offline verification is a **closed pair**: it enters the trajectory index, earns
score, and becomes a paper result when the attribution workflow regenerates the report.

**Autonomous track.** `[Conjecture-RSI]` proposes a new statement with bridge evidence;
`[Refactor-Compress]` proposes a reusable abstraction that shrinks existing proofs. Both must
clear the three hard gates in [`rosettalean.toml`](rosettalean.toml) `[rsi]`:

1. **Compression gain >= 0.15**, measured on `ast_statement_ratio` = mean over project-layer nodes of `statement_size / (statement_size + proof_size + 1)`.
2. **A genuine bridge between disconnected Proof DAG regions** (configuration key
   `require_cross_branch_bridge = true`).
3. **Anchor distance <= 2**, measured from a node whose `source_ref` anchor is recorded in its
   paired Markdown.

A passing proposal creates new `sorry` subgoals that return to the human track as claimable
`[Prove-Sorry]` tasks. Rejected proposals get a written reason and do not become tasks. Trivial
identities and renaming wrappers are rejected by policy, not taste; definitions and the appeal
path are in [`GOVERNANCE.md`](GOVERNANCE.md) §6.

The wheel is self-improving in a checkable sense: accepted compressions make the next proof
cheaper, and accepted bridges make the DAG more connected, which makes the next bridge
measurable. Nothing rewards volume; the gates govern the loop.

---

## 5. Volunteer onboarding in three steps

You need a GitHub account, Git, and a terminal. Full setup and troubleshooting are in
[`docs/ONBOARDING.md`](docs/ONBOARDING.md); this is the shortest path.

### Step 1 — Configure the worker and find a task

Install the RosettaLean CLI tools from [`s772Au/RosettaLean`](https://github.com/s772Au/RosettaLean)
(e.g., `pip install -e ../RosettaLean` in a sibling checkout), then configure the worker against
`s772Au/OpenPolyMath`:

~~~bash
rosettalean-cli init --token "$GH_TOKEN" --login <your-login> \
    --owner s772Au --repo OpenPolyMath --verifier-backend local
rosettalean-cli status --limit 5
~~~

`init` writes a validated local worker configuration to `.rosettalean/worker.toml`
(or the platform config directory), with owner-only permissions; it never enters the repository.
`status` prints that redacted configuration and the candidate open issues. Task issues are
labelled `status:open` and carry one `<!-- rosettalean:meta -->` block validated by
`spec/schemas/issue-meta.schema.json` (required `theorem_id`, `lean_file`, `statement` and
`source_ref`; optional `lean_name`, `title`, `domain`, `dependencies`, `priority` and
`claim_timeout_hours`).

### Step 2 — Claim the issue, then let the worker do the work

Comment on the issue with a stable worker id:

~~~text
/claim <worker-id>
~~~

Wait until the referee (or the deterministic first-come fallback in
`spec/claim-protocol.md`) answers with `/claimed-by @<your-login> until <ISO-8601 UTC>`. Only
then start inference or edits. Leases last **2 hours**; a worker may hold at most **3 active
claims**. Post `/renew <worker-id> [until <ISO-8601 UTC>]` when work runs long and
`/release <worker-id>` if you stop. The automated worker performs the same sequence end to end
(when configured with a translator model):

~~~bash
rosettalean-cli run --issue 3 --verifier-backend local --dry-run
~~~

`run` claims the issue, translates the statement, verifies it locally, and opens the pull
request; `--dry-run` stops before publishing. A terminal `/done <PR-number>` comment closes the
claim when the PR is open.

### Step 3 — Verify and submit

For local proof development (host `LocalSandbox`, `network_enforced: false`):

~~~bash
rosettalean-cli verify-local --repo . \
    --files theorems/seed_inequalities/three_sq.lean \
    --verifier-backend local --allow-local-sandbox
rosettalean-verify pairs --root . --config rosettalean.toml
~~~

If Docker and the `rosettalean/verifier:0.1.0` image (built from `s772Au/RosettaLean`'s
`verifier/Dockerfile`) are available locally, drop `--allow-local-sandbox` and pass
`--verifier-backend docker` (after `chmod -R a+rX .lake` so UID 1000 inside the container can
read cached `.olean`s) to mirror CI's network-denied `DockerSandbox` check. Then open a pull
request from your fork (or via `rosettalean-cli run --issue 3 --verifier-backend local` when using
the translator worker). Local Lean compilation without the CLI:

~~~bash
lake exe cache get
lake env lean theorems/seed_inequalities/three_sq.lean
~~~

A closed task exits 0 with no `sorry` warning. Before submitting, run
`#print axioms <theorem>` and paste the output in the PR — no unexpected axioms, no `axiom`,
no `unsafe`, no fake closure.

**What you get.** A merged, verified contribution, a Proof DAG node or edge, a paper entry, and
machine-computed authorship: descending contributor score, project joint attribution always
last. See [`AUTHORS.md`](AUTHORS.md).

**Have spare AI compute?** OpenPolymath is built to absorb idle agent capacity. Point a
disclosed AI agent, or a small fleet of agents, at a claimed `[Prove-Sorry]` issue through
`rosettalean-cli`: it works against the same two-hour claim lease, the same offline verifier and
the same attribution ledger as a human. Every accepted subgoal closure becomes a Proof DAG node
and feeds the recursive-self-improvement loop, while the agent's human operator remains the
accountable contributor for licensing, disclosure and conduct.

---

## 6. Automatic provenance and attribution

Authorship is a function of the Proof DAG and a published weight table, recomputed by the
repository's attribution workflow on every merge.

- **Proof DAG.** `rosettalean-cli run` emits a Proof DAG per module at
  `dag/<domain>/<name>.json` (schema `dag.schema.json`), while CI's `verify` and
  `attribution-sync` workflows extract the Proof DAG into `.rosettalean/reports/dag.json` using
  the `Lean.Environment` extractor inside `DockerSandbox`. The paired Markdown frontmatter
  records the source reference, layered dependencies and generated `contributors`.
- **Scores.** The engine scores each contributor from the DAG and the git history using the
  weights in [`rosettalean.toml`](rosettalean.toml) `[attribution.weights]`:
  `direct_reference = 0.25`, `compression = 0.30`, `depth = 0.20`, `reuse = 0.25` (sum 1.0).
- **Ordering.** Contributors are sorted by **descending score**, ties by ascending casefolded
  name for determinism; the project joint attribution is mounted after them (e.g., the Day-1
  `amgm_two` block):

~~~yaml
contributors:
  - name: OpenPolymath Bootstrap
    handle: bot
    score: 100.0
joint_attribution: The OpenPolymath Collaboration
~~~

- **Upstream authors stay upstream.** Mathlib and Lean authors are cited in the SBOM appendix,
  never in a `contributors` block. Mathlib is the SBOM baseline and per-pair SBOMs are
  generated by `attribution-sync` under `papers/sbom/`.
- **Papers.** Generated/curated reports under `papers/` list verified closed results with the
  ordered contributor list plus joint attribution; open `sorry`s appear as pending tasks.
- **No honorary authorship.** No gift, guest, funding, or thank-you authorship, and none for
  opening an issue or clicking merge. See [`GOVERNANCE.md`](GOVERNANCE.md) §4.

The ledger is public: [`AUTHORS.md`](AUTHORS.md) is generated, versioned, and diffable, and
every paired `.md` carries its own generated `contributors` block. Disputes follow an
evidence-based path, not whoever is loudest.

---

## 7. Licensing: one repository, two licenses

| Artifact | License | Files | Why |
| --- | --- | --- | --- |
| **Code and configuration** | **Apache-2.0** | `*.lean`, project/config `*.toml` (`rosettalean.toml`, `lakefile.toml`), workflows and other `*.yml`/`*.yaml`, `lean-toolchain`, `lake-manifest.json`, `OpenPolymath.lean` | Permissive reuse, explicit patent grant, compatibility with Mathlib and downstream tooling |
| **Documentation, papers, trajectories, generated SBOMs** | **CC-BY-4.0** | `*.md`, `trajectories/*.jsonl` and `trajectories/index.toml`, papers under `papers/`, and the generated TOML SBOMs under `papers/sbom/` | Attribution travels with scholarship; reuse allowed, credit preserved |

- [`LICENSE-CODE`](LICENSE-CODE) — Apache License 2.0 (full text).
- [`LICENSE-DOCS`](LICENSE-DOCS) — Creative Commons Attribution 4.0 International (legal code).

**Inbound = outbound.** Contributors license their work under the license of the files they
touch and sign the DCO; there is no CLA. Lean proofs and workflows are software people compile,
vendor, and patch — Apache-2.0 keeps that frictionless and matches Mathlib. Prose, source
references, and research narratives are scholarship that must keep its credit chain wherever
reused — CC-BY-4.0 does that. The generated SBOM TOMLs under `papers/sbom/` are
documentation-adjacent output and are CC-BY-4.0, not Apache-2.0: they describe software but
they are not software. One license would either force attribution onto compiled artifacts or
strip it from literature; the split avoids both failures.

---

## 8. Repository map

| Path | Contents | License |
| --- | --- | --- |
| `theorems/<domain>/<name>.lean` | Kernel-checked Lean 4 proof | Apache-2.0 |
| `theorems/<domain>/<name>.md` | Paired exposition, frontmatter, generated contributors | CC-BY-4.0 |
| `papers/`, `papers/sbom/` | Generated research reports and machine-readable SBOMs | CC-BY-4.0 |
| `trajectories/` | Verified-trajectory JSONL records and the `index.toml` policy index | CC-BY-4.0 |
| `docs/seed_issues/` | Six machine-readable Day-1 issue fixtures and a README | CC-BY-4.0 |
| `docs/ROSETTALEAN-PROTOCOL.md` | Repository-local compatibility note for the RosettaLean v1 protocol | CC-BY-4.0 |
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
artifacts stay stable across operating systems.

---

## 9. The vertical slice

The slice is a deliberate **demonstration**, not a claim of new mathematics: all four seed pairs
(`amgm_two` from Day 1; `cauchy_schwarz` closed in Issue `#2` / PR `#3`; `three_sq` in Issue `#4`
/ PR `#5`; `reciprocal_sum` in Issue `#6` / PR `#7`) prove the protocol end-to-end with zero
`sorry`, and no open pair remains claimable.

| Pair id | Lean declaration | Status | Lean file |
| --- | --- | --- | --- |
| `openpolymath.seed_inequalities.amgm_two` | `OpenPolymath.SeedInequalities.two_mul_mul_le_sq_add_sq` | **verified**, zero `sorry` | [`amgm_two.lean`](theorems/seed_inequalities/amgm_two.lean) |
| `openpolymath.seed_inequalities.cauchy_schwarz` | `OpenPolymath.SeedInequalities.cauchy_schwarz_two` | **verified**, zero `sorry` (Issue `#2`) | [`cauchy_schwarz.lean`](theorems/seed_inequalities/cauchy_schwarz.lean) |
| `openpolymath.seed_inequalities.three_sq` | `OpenPolymath.SeedInequalities.three_sq_inequality` | **verified**, zero `sorry` (Issue `#4`) | [`three_sq.lean`](theorems/seed_inequalities/three_sq.lean) |
| `openpolymath.seed_inequalities.reciprocal_sum` | `OpenPolymath.SeedInequalities.reciprocal_sum_three` | **verified**, zero `sorry` (Issue `#6`) | [`reciprocal_sum.lean`](theorems/seed_inequalities/reciprocal_sum.lean) |

- The six task fixtures — a `[Formalize]`, three `[Prove-Sorry]`, a `[Conjecture-RSI]`, and a
  `[Refactor-Compress]` — live in [`docs/seed_issues/`](docs/seed_issues/README.md) (`002`
  corresponds to closed live Issue `#2`).
- Slice report & SBOMs: [`papers/2026_seed-inequalities.md`](papers/2026_seed-inequalities.md),
  baseline SBOM [`papers/sbom/mathlib-v4.36.0.toml`](papers/sbom/mathlib-v4.36.0.toml), and
  per-pair infrastructure SBOMs under [`papers/sbom/`](papers/sbom/README.md); verified
  trajectories are indexed in [`trajectories/index.toml`](trajectories/index.toml).

Read [`docs/DAY1-SLICE.md`](docs/DAY1-SLICE.md) for the full narrative: how the four theorems
form the seed Proof DAG, how the six fixtures map to the flywheel, and what the slice
deliberately does **not** prove.

---

## 10. Safety and security

OpenPolymath is designed for adversarial input: pull requests from strangers, agents acting at
machine speed, and prose that can hide a fake proof.

- **Offline, sandboxed verification.** The RosettaLean action runs the kernel check in a
  network-denied container (`sandbox: docker` in CI) and rejects a `verified` pair whose
  `sorry` count is not zero.
- **Least privilege.** Explicit `permissions:` on every workflow: `verify.yml` runs with
  `contents: read` and `pull-requests: write` (for same-repo attribution preview comments;
  GitHub automatically scopes fork PR `GITHUB_TOKEN`s to read-only, which
  `attribution-comment-mode: "best-effort"` handles gracefully); `claim-lock.yml` uses
  `issues: write`; `attribution-sync.yml` runs only on trusted `main` with `contents: write`
  and `issues: write`. No privileged execution of fork code, no secrets in PR paths,
  `persist-credentials: false` by default.
- **Text-only repository.** No binaries, no engine code, no committed caches or oleans; the
  static admission stage catches unsafe patterns and drift.
- **Protected `main`.** Every change arrives by PR with green checks and human review;
  security-sensitive files need two approvals.
- **Honest provenance.** AI assistance is disclosed with an accountable operator; fabricated
  reports or gate measurements are sanctionable.
- **Private disclosure.** Vulnerabilities go through GitHub Security Advisories, with published
  response targets and a safe-harbor statement.

Read [`SECURITY.md`](SECURITY.md) for the threat model, supported versions, and reporting
process.

---

## 11. Sustainability, donations, and infrastructure

OpenPolymath is built to survive its own popularity without a budget.

- **Public repositories + hosted runners.** Standard `ubuntu-latest` runners are free for public
  repositories; jobs are short, capped at `timeout-minutes: 60`, and concurrency-limited.
- **Mathlib cache, not recompiles.** `lake exe cache get` restores prebuilt oleans for the
  pinned revision; verification compiles only touched paths, so CI cost stays roughly constant
  as knowledge grows.
- **No servers, database, or bandwidth bill.** The only infrastructure operated by the project
  is a repository; nothing to keep warm, back up, or patch.
- **Small artifacts.** Reports are text with short retention; growth is dominated by small Lean
  and Markdown sources.
- **Optional self-hosted capacity.** A contributor may donate compute by registering a
  self-hosted runner and setting the `ROSETTALEAN_RUNNER` variable — opt-in, auditable, required
  by nothing.
- **Optional sponsorship.** GitHub Sponsors and similar channels may cover runner minutes or
  bounties; sponsorship is disclosed and never buys authorship, priority review, or license
  changes; funding is not a governance input.
- **Forkability as a cost model.** The protocol is public text, so anyone can run a copy at
  near-zero marginal cost — the ultimate sustainability backstop.

There is no server SLA because there is no server. The work remains reproducible from a GitHub
clone with free-tier CI.

---

## 12. Documentation index

- [`GOVERNANCE.md`](GOVERNANCE.md) — roles, attribution, claim protocol, anti-mediocrity gates,
  security red lines, RFCs, sanctions.
- [`CONTRIBUTING.md`](CONTRIBUTING.md) — task selection, claims, paired-file contract, sorry
  policy, PR checklist, review, commit style, AI rules.
- [`AUTHORS.md`](AUTHORS.md) — generated ledger, joint attribution, pending attribution,
  acknowledgements, paper signature policy.
- [`SECURITY.md`](SECURITY.md) — supported versions, threat model, least-privilege design,
  reporting, safe harbor.
- [`docs/ROSETTALEAN-PROTOCOL.md`](docs/ROSETTALEAN-PROTOCOL.md) — repository-local compatibility
  note pointing at the normative RosettaLean spec.
- [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) — component map, data flows, zero-server
  failure modes, runner extension, determinism, budgets.
- [`docs/ONBOARDING.md`](docs/ONBOARDING.md) — three-step volunteer guide, sorry solving, RSI
  proposals, trajectory metadata, troubleshooting.
- [`docs/DAY1-SLICE.md`](docs/DAY1-SLICE.md) — seed slice and flywheel;
  [`docs/VERIFICATION.md`](docs/VERIFICATION.md) — local verification record.
- [`papers/README.md`](papers/README.md) — paper policy, schema, SBOM, authorship, reproduction;
  [`trajectories/README.md`](trajectories/README.md) — trajectory index policy.
- [`docs/seed_issues/README.md`](docs/seed_issues/README.md) — six seed task fixtures;
  [`LICENSE-CODE`](LICENSE-CODE) and [`LICENSE-DOCS`](LICENSE-DOCS) — license texts.

**Getting started** · Check the [issue queue](https://github.com/s772Au/OpenPolyMath/issues)
for an unclaimed task. If the queue is empty, propose a literature-backed theorem
with the [Formalize form](https://github.com/s772Au/OpenPolyMath/issues/new?template=01-formalize.yml).
