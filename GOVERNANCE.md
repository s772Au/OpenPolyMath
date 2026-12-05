# OpenPolymath Governance

> **Version:** 1.0 — effective 2026-12-02.
> **Normative companions:** [`rosettalean.toml`](rosettalean.toml),
> [`docs/ROSETTALEAN-PROTOCOL.md`](docs/ROSETTALEAN-PROTOCOL.md),
> [`CONTRIBUTING.md`](CONTRIBUTING.md), [`SECURITY.md`](SECURITY.md),
> [`AUTHORS.md`](AUTHORS.md), [`LICENSE-CODE`](LICENSE-CODE), [`LICENSE-DOCS`](LICENSE-DOCS).
> Where this document and `rosettalean.toml` disagree on a machine-enforced
> value (claim TTL, gate thresholds, attribution weights), the configuration
> file is authoritative and this document is defective; send a pull request.
> The upstream RosettaLean `spec/` directory is the normative protocol;
> this repository note never overrides it.

OpenPolymath is a zero-server, GitHub-native research network that turns human
mathematical literature into verified, paired Lean 4 + natural-language
knowledge. Governance exists to protect three things that make that possible:
**correctness**, **honest attribution**, and **the absence of gatekeepers
standing between a volunteer and a task**.

---

## 1. Scope and values

This document governs every artifact in the repository: theorem pairs under
`theorems/`, generated papers and SBOMs under `papers/`, trajectories under
`trajectories/`, seed-issue fixtures under `docs/seed_issues/`, protocol
configuration, workflows, and the documentation set itself. It applies equally
to human contributors, AI agents, and the operators who run them.

The values below are normative. They are written as obligations, not slogans.

1. **Verification over persuasion.** A theorem is part of the knowledge base
   only when the RosettaLean kernel check accepts it with the pinned Lean
   toolchain and Mathlib revision. No exception, no "trust me".
2. **Attribution over anonymity.** Every verified contribution has a
   machine-computable contributor ordering derived from the Proof DAG. Credit
   is not negotiated after the fact and is not gifted.
3. **Literature anchoring over novelty theatre.** Formalizations must trace
   back to real mathematical literature through the frontmatter `source_ref`
   field. The RSI gates exist to stop the network from generating
   impressive-looking noise.
4. **Zero-server resilience.** State lives in GitHub Issues, labels, pull
   requests, and Git history. There is no database, daemon, or private server
   whose outage can pause the project or whose operator can capture it.
5. **Openness with a floor.** Anyone may claim a task, review a pull request,
   or propose an RSI subject. Nobody may bypass the gates, the licenses, or the
   security red lines in §8 by calling it "openness".
6. **Kindness is part of rigor.** Reviews attack proofs, not people. A
   contributor who makes a mistake and corrects it is treated better than one
   who hides a mistake.

---

## 2. Roles

Roles are capabilities, not ranks. A contributor may hold several at once.
Every role is revocable under §10.

| Role | Who | Responsibilities | Powers and limits |
| --- | --- | --- | --- |
| **Maintainer** | Long-standing reviewers appointed by maintainer consensus and recorded in the appointing pull request | Protect `main`, manage labels, approve governance/security changes, appoint domain curators, adjudicate attribution disputes, run sanctions | May merge pull requests and close abandoned tasks with a recorded reason. Cannot merge without a green kernel check, cannot self-approve their own security-sensitive change, cannot grant authorship |
| **Domain curator** | One or more maintainers per mathematical domain (for example `seed_inequalities`) | Triage template-based issues for the domain, check literature-reference quality, route `[Refactor-Compress]` targets, keep the domain's Proof DAG coherent, recruit solvers | May edit domain metadata and reject an out-of-scope proposal with a written reason. Cannot change attribution weights or the license model |
| **Volunteer solver** | Anyone with a GitHub account | Claim a task, submit a proof or formalization as a pull request, respond to review, disclose AI assistance | May hold up to 3 active claims and submit pull requests. May not claim work they cannot deliver within the lease, and may not resell or relicense other contributors' text |
| **AI-agent operator** | The human accountable for an automated agent | Run agents that draft proofs, search Mathlib, or propose RSI subjects; disclose the agent's identity and the operator's GitHub handle; ensure no spam, no fabricated evidence, no secret exfiltration | Agents may hold claims and open pull requests exactly like humans, but the **human operator is accountable** for content, licensing, and conduct. An agent must never impersonate a human contributor |
| **Reviewer** | Any contributor invited to review, plus maintainers | Independently review proofs, paired Markdown, RSI gate evidence, and license/security compliance; record the review so attribution can score it | Reviews earn score and must be substantive. A reviewer cannot review their own pull request or a pull request they co-authored |

Role assignment is public. Maintainers record new maintainers and domain
curators in the pull request that appoints them; no private cabals, no
side channels.

---

## 3. Contributions, licensing, and the DCO

### 3.1 Dual-license, inbound = outbound

OpenPolymath uses a deliberate split:

- **Code, configuration, and workflows** — files matching `*.lean`,
  project/config `*.toml` (`rosettalean.toml`, `lakefile.toml`), workflow
  configuration `*.yml` / `*.yaml`, `lakefile*`, `lean-toolchain`,
  `lake-manifest.json` and `OpenPolymath.lean` — are licensed **Apache-2.0**
  under [`LICENSE-CODE`](LICENSE-CODE).
- **Documentation, papers, trajectories, and generated SBOMs** — files matching
  `*.md` (including theorem pairs, papers, governance and this document),
  `trajectories/*.jsonl` and `trajectories/index.toml`, and the generated
  TOML files under `papers/sbom/*.toml` — are licensed **CC-BY-4.0** under
  [`LICENSE-DOCS`](LICENSE-DOCS).

The generated SBOM TOMLs under `papers/sbom/` are documentation-adjacent
output, not code: they record third-party software licenses, but the SBOM
document itself is CC-BY-4.0. A pull request that changes `papers/sbom/*.toml`
by hand is a generated-artifact edit, not a configuration change.

By submitting a pull request you agree that your contribution is licensed to
the project and to every downstream consumer under **the license of the file
you touched**, inbound matching outbound. Do not contribute text or code whose
license cannot be reconciled with that file's license.

The split exists because Lean proofs and workflow configuration are software
that downstream projects compile, vendor, and patch (Apache-2.0 gives them a
clear patent grant and permissive redistribution), while prose, literature
references, and research narratives are scholarship that should travel with
attribution (CC-BY-4.0 keeps the credit chain intact wherever the text is
reused). Mixing the two in one license would either force attribution
requirements onto compiled artifacts or strip attribution from literature. One
repository, two licenses, each matched to the artifact's purpose.

### 3.2 Developer Certificate of Origin

Every commit must carry a `Signed-off-by` trailer whose name and email match
the commit author:

~~~text
Signed-off-by: Ada Lovelace <ada@example.org>
~~~

The sign-off is the contributor's DCO statement: they created the contribution
or have the right to submit it under the file's license, and they understand it
is public and permanent. There is **no CLA**. Contributions are accepted under
the DCO and the repository licenses only.

### 3.3 Disclosure and originality

Pull requests must state:

- whether an AI agent drafted, searched, or edited the content, and which
  operator is accountable (a required field in the issue templates and PR
  checklist);
- every third-party source relied on beyond the pinned Mathlib revision and
  the cited literature, with license compatibility stated;
- that no proprietary text, paywalled PDF, or scraped dataset was copied into
  the repository.

---

## 4. Contributors and attribution

### 4.1 The rule

Attribution is **computed**, not negotiated. The RosettaLean Proof DAG and
attribution engine reads the merged Proof DAG and contribution history, applies
the weights in `[attribution.weights]` from `rosettalean.toml`, and writes:

- the `contributors` block of every paired `.md` file,
- the `joint_attribution` line that closes each block,
- [`AUTHORS.md`](AUTHORS.md),
- the contributor attribution of generated papers under `papers/`,
- the SBOM under `papers/sbom/`.

The **first contributor is the highest-scored individual**. The final entry is
always the **project joint attribution**, exactly the value of
`[project].joint_attribution` in `rosettalean.toml`:

~~~text
The OpenPolymath Collaboration
~~~

Weights (from `[attribution.weights]` in `rosettalean.toml`):

| Signal | Weight | What it measures |
| --- | ---: | --- |
| `direct_reference` | 0.25 | Direct citation and use of a declaration's statement or proof in the DAG |
| `compression` | 0.30 | Reuse that compresses repeated proof structure into a shared abstraction |
| `depth` | 0.20 | Project work encapsulated below a declaration in the Proof DAG |
| `reuse` | 0.25 | How widely a project lemma is reused by other project declarations |

Scores use RosettaLean's deterministic 0–100 percentage scale (`SCORE_SCALE = 100.0`); the individual scores in a generated block sum to 100.0 after budget normalisation.

Additional rules:

- Entries are sorted by **descending score**; ties are broken by ascending
  casefolded name so the generated block is deterministic.
- Contributors with no measurable signal are acknowledged in the pull request
  and commit history but do not appear in the paired `contributors` block.
- Mathlib and other upstream library authors are **never** listed as
  contributors in the repository's `contributors` blocks. They are cited in
  the SBOM appendix of generated papers, where the dependency and its license
  belong.
- The joint attribution is always last and cannot be displaced or reordered.
  It represents the network as a whole and signs the collective paper.
- "Attribution pending" is a first-class state. An open seed
  (`status: open_sorry`) carries the placeholder contributor entry
  `OpenPolymath Claim Pool` with score 100.0 and the joint attribution line until
  it is closed and verified. No individual is credited in advance.

### 4.2 What is not authorship

- Opening an issue, proposing a subject that is rejected, or commenting on a
  pull request is not authorship.
- A maintainer's merge click is not authorship.
- Reformatting, renaming a file, fixing a typo, or regenerating a paper is not
  authorship.
- **No honorary, gift, guest, or "as a thank you" authorship. No authorship
  for funding, hardware donation, or social promotion.** If a contribution
  does not map to a Proof DAG signal, it belongs in acknowledgements, not in
  the contributor list.

### 4.3 Disputes

Attribution disputes have a fixed, evidence-driven path:

1. Open a `attribution-dispute` issue within **30 days** of the merge that set
   the disputed ordering. State the claimed missing signal and attach
   evidence: claim comments, commit hashes, pull request, verification
   report, and the Proof DAG nodes affected.
2. The domain curator and **two maintainers with no conflict of interest**
   (neither may be party to the dispute or credited in the paper) review the
   evidence against the weights table.
3. A decision is published within **14 days** as a comment on the dispute and
   an errata commit. Attribution history is append-only: corrections update
   `AUTHORS.md`, the paired `contributors` block, and the paper with an
   `attribution_note`, but never rewrite merged history.
4. The claimant may appeal once to a maintainer vote. The vote is public and
   final under this version of the governance.

Deliberately false attribution claims are handled under §10, not under §4.

---

## 5. Claim-lock policy

Claims make one volunteer's work visible to everyone else. They are leases,
not property, and they are defined by the upstream
`spec/claim-protocol.md`. The only shared state is the issue's comment
timeline and its labels, both served by GitHub; there is no claim server and no
central lock database.

### 5.1 Issue precondition

An open task is an issue labelled `[collaboration].open_label` (default
`status:open`) and **not** labelled `[collaboration].claim_label` (default
`claimed`). The issue body contains exactly one metadata block:

~~~html
<!-- rosettalean:meta
theorem_id: openpolymath.seed_inequalities.cauchy_schwarz
lean_file: theorems/seed_inequalities/cauchy_schwarz.lean
statement: "∀ a b c d : ℝ, (a * c + b * d) ^ 2 ≤ (a ^ 2 + b ^ 2) * (c ^ 2 + d ^ 2)"
source_ref: "Hardy, Littlewood & Pólya, Inequalities, 2nd ed. (1952), Chapter II."
-->
~~~

The block is YAML validated against `spec/schemas/issue-meta.schema.json`,
with required `theorem_id`, `lean_file`, `statement` and `source_ref`. Workers
ignore malformed metadata without commenting.

### 5.2 Claim sequence

1. **Announce.** The worker posts one comment whose first line is exactly
   `/claim <worker-id>`, where `<worker-id>` is a stable opaque identifier
   (for example `sha256(host-fingerprint + github-login)` truncated to 12 hex
   characters).
2. **Confirm.** The worker polls the issue comments until one of:
   - a referee-bot comment matches
     `/claimed-by @<our-login> until <ISO-8601 UTC>` and the lease end is still
     in the future — **lock acquired**;
   - a referee-bot comment matches
     `/claimed-by @<other-login> until <...>` with a future lease —
     **lock lost**;
   - no referee comment exists after the full poll window — **degraded mode**
     (see §5.3).
3. **Work.** Only after confirmation may the worker start inference. No
   inference, no fork, no push before the lock is confirmed.
4. **Renew.** If work exceeds half the lease, the worker posts
   `/renew <worker-id> [until <ISO-8601 UTC>]`; a conforming referee may extend the
   lease up to `[claims].ttl_hours` (2 hours) from now.
5. **Finish.** When the pull request is open, the worker posts the terminal
   comment `/done <PR-number>`; the referee removes the `claimed` label on
   merge (or `attribution-sync` reconciles labels when closing the issue). A
   `/release <worker-id>` comment by the current owner clears the claim
   immediately.

### 5.3 Deterministic degraded mode

Repositories that do not run a referee bot still work, because the lock is
derivable from the timeline alone:

- Let `C` be the sequence of `/claim` comments whose timestamps are after the
  last `/release` comment (or the issue creation time if none).
- The owner is the **earliest** comment in `C`, comparing
  `(created_at, comment_id)`; the comment id is the explicit tiebreaker for
  offline mirrors.
- The lease ends at `created_at + [claims].ttl_hours`. After expiry an older
  claim no longer blocks a newer one.
- A `/release` comment by the current owner clears its claim immediately.

A referee bot is optional but recommended. When present it must add the
`claimed` label on a successful `/claim`, comment
`/claimed-by @<login> until <ISO-8601 UTC>`, remove the label on `/release` or
expiry, never grant two leases at once, and be idempotent because GitHub may
deliver the same webhook twice.

### 5.4 Limits and failure handling

- **TTL: `[claims].ttl_hours` = 2 hours.** A claim expires two hours after it
  is taken. A duplicate `/claim` during the lease does not extend it; after
  expiry a fresh `/claim` starts a new lease if the issue is still available.
- **Maximum active claims: `[claims].max_active_claims_per_user` = 3** per
  GitHub account, including operator accounts for AI agents. A fourth active
  claim must be refused until one is released or expires.
- **Release.** `/release <worker-id>` clears the claim immediately; closing the issue or
  closing the pull request unmerged also ends the task.
- **No forcing a live claim.** A second claimant waits for expiry, picks
  another task, or comments on the issue. The deterministic rule makes a lost
  race visible.
- **A lost lease means no pull request.** The worker exits `CLAIM_LOST`,
  deletes the local branch, and does not push.
- **Maintainer escalation.** A maintainer may close an abandoned issue with a
  recorded reason; this removes the task, it does not mint a lease or alter the
  comment timeline.
- **Abuse.** Claiming tasks to block others, mass-claiming, or claiming work
  that is already merged is a sanctionable offence under §10.

| Situation | Worker behaviour |
| --- | --- |
| Lease lost to another worker | Exit `CLAIM_LOST`, delete the local branch, no PR |
| Lease expires while working | Re-run the claim sequence for the same issue; abort if lost |
| Metadata invalid | Skip the issue and try the next candidate |
| GitHub API rate limit / 5xx | Exponential backoff with jitter, bounded retries; the claim is idempotent |
| Worker crash after push | The PR remains; no automatic `/release`, PR review detects the abandoned claim |

---

## 6. Anti-mediocrity governance

The RSI tracks are not allowed to produce impressive-sounding filler. Every
`[Conjecture-RSI]` and `[Refactor-Compress]` proposal must clear three hard
gates before it can become a task, and the same three gates are re-checked at
review. All three are required; failing any one rejects the proposal.

### 6.1 Gate 1 — compression gain ≥ 0.15

Measured with `compression_metric = "ast_statement_ratio"`, the deterministic AST
metric implemented by RosettaLean and scoped by
`[rsi].applies_to_labels = ["task:conjecture-rsi", "task:refactor-compress"]`:

~~~text
statement_share(node) = statement_size / (statement_size + proof_size + 1)
ast_statement_ratio    = mean(statement_share(node) for project-layer nodes)
gain                   = (ratio_after - ratio_before) / ratio_before
~~~

The denominator is the baseline path the proposal replaces or generalizes
(usually the existing proof of the closed node). A gain below
`min_compression_gain = 0.15` is rejected. Hard-coding a smaller baseline,
splitting a proof into unmeasured helper files, or counting generated
`simp`-only proofs is considered evidence fabrication. These gates apply only
to tasks labelled `task:conjecture-rsi` or `task:refactor-compress`; ordinary
`prove-sorry` closure of the Day-1 seed theorems is not blocked by them.

### 6.2 Gate 2 — a real bridge between disconnected DAG regions

The proposal must add a Proof DAG edge between two previously disconnected
regions: domains, sub-domains, or proof clusters with no existing path
between them. "Bridge evidence" is the pair of node identifiers, the path
analysis showing no prior connection, and the new edge. A bridge inside one
domain, or between nodes that were already connected through the root, fails
`require_cross_branch_bridge = true`.

### 6.3 Gate 3 — literature anchor distance ≤ 2

Proposed RSI work must be at most `max_human_anchor_distance = 2` Proof DAG
edges from a node whose paired Markdown carries a real `source_ref`
literature citation. A conjecture floating two hops past the literature is
measurement without meaning; it is rejected. Distance is recomputed from the
merged DAG, not trusted from the issue text.

### 6.4 Trivial identities are rejected

A proposal is a **trivial identity** when its statement is equal to an existing
theorem up to variable renaming, definition unfolding, or wrapping
(`f x = f x`, `a ≤ b → a ≤ b`), or when its proof is a one-line application
of an existing theorem with no abstraction, no compression, and no bridge. The
`trivial_identity_policy` is `reject`. Dressing a rename in a new namespace
or new theorem name does not change the outcome.

### 6.5 Rejection and appeal

- A rejected proposal receives a written reason naming the failed gate and the
  measured value.
- The proposer may supply corrected evidence once; resubmission with the same
  evidence is spam under §10.
- Appeals go to the domain curator plus two uninvolved maintainers within
  **14 days**. Their gate re-measurement is final for that proposal.
- Gate thresholds change only by RFC (§9) and only with fresh measurements
  from at least three merged tasks.

---

## 7. Papers and SBOM policy

- **Papers are generated, not hand-written.** The attribution workflow builds
  the research reports under `papers/` from merged, verified theorem pairs.
  A hand-edited paper is a defect and will be reverted.
- **Only verified results appear in a paper's results table.** Open nodes
  (`open_sorry`) are listed as *pending tasks* in a separate section with
  their issue links; they are never presented as results, however promising.
- **Attribution** follows §4: descending contributor score, joint attribution
  last. Papers are collective-signed; the joint attribution is required and
  final.
- **License:** papers, prose and generated SBOM TOMLs under
  `papers/sbom/` are **CC-BY-4.0**. The reproducibility appendix may
  quote Lean source under Apache-2.0 with attribution.
- **SBOM:** every paper carries an SBOM appendix generated from the pinned
  toolchain and `lake-manifest.json` under `papers/sbom/`. The SBOM lists
  the Lean toolchain, Mathlib, and the **8 transitive packages actually
  resolved by `lake-manifest.json`**: `plausible`, `LeanSearchClient`,
  `importGraph`, `proofwidgets`, `aesop`, `Qq`, `batteries` and `Cli`.
  Upstream authors appear **only** in the SBOM appendix, never in the paper's
  contributor list. Hand-editing the SBOM is prohibited.
- **Signed papers are immutable in substance.** A correction requires a new
  `errata` section in a follow-up generated report and an updated
  `AUTHORS.md`, not a silent edit of a signed paper.

---

## 8. Security red lines

These are non-negotiable. A pull request that violates any of them is closed
without merge and may trigger §10.

1. **No privileged fork triggers.** A workflow must never execute code from a
   fork with base-repository secrets, a write-scoped token, or privileged
   runner context. Pull-request verification runs with `contents: read`,
   `pull-requests: write` for same-repo attribution preview comments (which
   GitHub automatically scopes to read-only on fork PRs), and no secrets.
2. **No secrets in pull-request paths.** No token, key, webhook URL, or
   environment dump may appear in a diff, log, issue, or generated report.
3. **Offline, no-network verification.** The kernel check compiles untrusted
   Lean in a network-denied container (`sandbox: docker` in CI). Network
   access during verification is a security defect, not a performance choice.
4. **No engine code, no binary artifacts.** The repository is text: Lean
   sources, Markdown, TOML/YAML configuration, workflows, governance
   documents. No Python/Rust/JS engine, no compiled binary, no `*.olean` in a
   commit.
5. **Protected `main`.** Direct pushes are disabled; every change arrives by
   pull request with green automated checks.
6. **Least privilege.** Every workflow declares explicit `permissions`;
   default write access is never granted; `persist-credentials: false` is the
   default checkout setting.
7. **Two-person review** is required for anything touching security-sensitive
   surfaces: `.github/workflows/`, `.github/ISSUE_TEMPLATE/`,
   `rosettalean.toml`, `SECURITY.md`, or a protected-branch configuration.
   One of the two reviewers must be a maintainer not involved in authoring the
   change.
8. **Private vulnerability disclosure.** Security reports go through GitHub
   Security Advisories, never a public issue. See [`SECURITY.md`](SECURITY.md).

---

## 9. RFC and change process

Any change to the protocol, configuration schema, attribution weights, gate
thresholds, workflow permissions, or this document is an **RFC**.

1. Open a pull request titled `[RFC] <short title>` that changes the normative
   files together: `rosettalean.toml`, the affected paired files and
   workflows, and this document when relevant. Drift between them is rejected
   by review and static admission.
2. The RFC body states the problem, the exact fields or thresholds changed,
   the migration impact on existing merged tasks, and the rollback plan.
3. The comment period is **7 days** after the last substantive revision.
   Discussion happens in the pull request, in public.
4. Merge requires **two maintainer approvals**, at least one of whom did not
   author the RFC. Governance-document changes additionally require **two-thirds
   of active maintainers** to approve.
5. Attribution weight and gate-threshold changes are never bundled with
   unrelated changes and never applied retroactively to already merged tasks
   without a separate migration RFC.
6. Emergency security fixes may merge with one maintainer approval and a
   documented reason; a retrospective review happens within 48 hours, and the
   normal process resumes.

---

## 10. Enforcement and sanctions

Violations are handled in public where possible and in private only where the
report concerns a person's safety or an unpatched vulnerability.

The ladder:

1. **Written correction.** A maintainer explains the violated rule and the
   required remedy. Most issues end here.
2. **Review and claim suspension.** Repeated or substantive violations
   (fabricated evidence, gate gaming, claim abuse, license violation) suspend
   review rights and active claims for 7–30 days, recorded in the issue.
3. **Reversion.** Content that cannot be repaired is reverted. Reversion of a
   merged task is accompanied by a note in the linked issue and an updated
   attribution ledger if credit was affected.
4. **Ban.** Harassment, doxxing, secret exfiltration, deliberate plagiarism, or
   impersonation of another contributor results in a permanent ban from the
   repository and its collective signature. The decision is recorded with
   reasons and evidence.
5. **Appeal.** Every sanction above a written correction can be appealed once
   to the maintainer body within 14 days. The maintainer vote is final.

Sanctions apply to human accounts and to AI-agent operators. An agent that
violates the rules is suspended through its operator account; the operator
cannot avoid the sanction by rotating agent names.

---

## 11. License compatibility

- **Outbound:** Apache-2.0 for code, configuration, and workflows; CC-BY-4.0
  for documentation, papers, trajectories and generated SBOM TOMLs.
- **Inbound:** contributions must be original or compatibly licensed. By
  signing off under the DCO the contributor certifies both.
- **Upstream dependencies:** Mathlib and the Lean toolchain are Apache-2.0;
  their authors are cited in the SBOM. Adding a dependency requires a license
  check in the pull request: no copyleft or source-available license may be
  introduced into code paths without an RFC and maintainer approval.
- **Text reuse:** quoted human literature must be short, cited in `source_ref`
  and in the paired narrative, and never copied at length from a copyrighted
  source. The reference is a pointer plus the mathematical statement, not a
  scanned page.
- **Attribution preservation:** CC-BY-4.0 requires downstream users to credit
  the contributors. Generated papers include the ordered contributor list and
  the joint attribution precisely to make that mechanical.

---

## 12. Amendments

This document is versioned. Amendments are RFCs under §9, land on `main` with
the same pull request as any changed machine-enforced value, and take effect
when merged. The effective date of the new version is the merge date in UTC.

Questions about governance that are not covered here belong in a public issue
with the `governance` label; a maintainer answers within seven days, and the
answer becomes precedent only after it is written into the next RFC.
