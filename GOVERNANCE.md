# OpenPolymath Governance

> **Version:** 1.0 — effective 2026-12-02.
> **Normative companions:** [`rosettalean.toml`](rosettalean.toml),
> [`docs/ROSETTALEAN-PROTOCOL.md`](docs/ROSETTALEAN-PROTOCOL.md),
> [`CONTRIBUTING.md`](CONTRIBUTING.md), [`SECURITY.md`](SECURITY.md),
> [`AUTHORS.md`](AUTHORS.md), [`LICENSE-CODE`](LICENSE-CODE), [`LICENSE-DOCS`](LICENSE-DOCS).
> Where this document and `rosettalean.toml` disagree on a machine-enforced
> value (claim TTL, gate thresholds, attribution weights), the configuration
> file is authoritative and this document is defective; send a pull request.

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
   only when RosettaLean's offline, no-network `verify` mode accepts it with
   the pinned Lean toolchain and Mathlib revision. No exception, no "trust me".
2. **Attribution over anonymity.** Every verified contribution has a
   machine-computable author ordering derived from the Proof DAG. Credit is not
   negotiated after the fact and is not gifted.
3. **Human anchoring over novelty theatre.** Formalizations must trace back to
   real mathematical literature through the `human_anchors` field. The RSI
   gates exist to stop the network from generating impressive-looking noise.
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
| **Maintainer** | Long-standing reviewers appointed by maintainer consensus and recorded in the appointing pull request | Protect `main`, manage labels, approve governance/security changes, appoint branch curators, adjudicate attribution disputes, run sanctions | May merge pull requests and override a stale claim with a recorded reason. Cannot merge without green verification, cannot self-approve their own security-sensitive change, cannot grant authorship |
| **Branch curator** | One or more maintainers per mathematical branch (for example `seed_inequalities`) | Triage template-based issues for the branch, check human-anchor quality, route `[Refactor-Compress]` targets, keep the branch's Proof DAG coherent, recruit solvers | May edit branch metadata and reject an out-of-anchor proposal with a written reason. Cannot change attribution weights or the license model |
| **Volunteer solver** | Anyone with a GitHub account | Claim a task, submit a proof or formalization as a pull request, respond to review, disclose AI assistance | May claim up to 3 active tasks and submit pull requests. May not claim work they cannot deliver within the TTL, and may not resell or relicense other contributors' text |
| **AI-agent operator** | The human accountable for an automated agent | Run agents that draft proofs, search Mathlib, or propose RSI subjects; disclose the agent's identity and the operator's GitHub handle; ensure no spam, no fabricated evidence, no secret exfiltration | Agents may hold claims and open pull requests exactly like humans, but the **human operator is accountable** for content, licensing, and conduct. An agent must never impersonate a human contributor |
| **Reviewer** | Any contributor invited to review, plus maintainers | Independently review proofs, paired Markdown, RSI gate evidence, and license/security compliance; record the review so attribution can credit it | Reviews earn `independent_review` weight and must be substantive. A reviewer cannot review their own pull request or a pull request they co-authored |

Role assignment is public. Maintainers record new maintainers and branch
curators in the pull request that appoints them; no private cabals, no
side channels.

---

## 3. Contributions, licensing, and the DCO

### 3.1 Dual-license, inbound = outbound

OpenPolymath uses a deliberate split:

- **Code, configuration, and workflows** (files matching `*.lean`,
  `*.toml`, `*.yml`, `*.yaml`, `lakefile*`, `lean-toolchain`,
  `OpenPolymath.lean`) are licensed **Apache-2.0** under
  [`LICENSE-CODE`](LICENSE-CODE).
- **Documentation, papers, and trajectories** (files matching `*.md`,
  `trajectories/*.toml`) are licensed **CC-BY-4.0** under
  [`LICENSE-DOCS`](LICENSE-DOCS).

By submitting a pull request you agree that your contribution is licensed to
the project and to every downstream consumer under **the license of the file
you touched**, inbound matching outbound. Do not contribute text or code whose
license cannot be reconciled with that file's license.

The split exists because Lean proofs and workflow configuration are software
that downstream projects compile, vendor, and patch (Apache-2.0 gives them a
clear patent grant and permissive redistribution), while prose, human anchors,
and research narratives are scholarship that should travel with attribution
(CC-BY-4.0 keeps the credit chain intact wherever the text is reused). Mixing
the two in one license would either force attribution requirements onto
compiled artifacts or strip attribution from literature. One repository, two
licenses, each matched to the artifact's purpose.

### 3.2 Developer Certificate of Origin

Every commit must carry a `Signed-off-by` trailer whose name and email match
the commit author:

    Signed-off-by: Ada Lovelace <ada@example.org>

The sign-off is the contributor's DCO statement: they created the contribution
or have the right to submit it under the file's license, and they understand it
is public and permanent. There is **no CLA**. Contributions are accepted under
the DCO and the repository licenses only.

### 3.3 Disclosure and originality

Pull requests must state:

- whether an AI agent drafted, searched, or edited the content, and which
  operator is accountable (required field in the issue templates and PR
  checklist);
- every third-party source relied on beyond the pinned Mathlib revision and
  the cited human anchors, with license compatibility stated;
- that no proprietary text, paywalled PDF, or scraped dataset was copied into
  the repository.

---

## 4. Authorship and attribution

### 4.1 The rule

Authorship is **computed**, not negotiated. The RosettaLean
`attribution-sync` mode walks the Proof DAG and contribution history, applies
the weights in `[attribution.weights]` from `rosettalean.toml`, and writes:

- the `authors` block of every paired `.md` file,
- [`AUTHORS.md`](AUTHORS.md),
- the authorship of generated papers under `papers/`,
- the SBOM under `papers/sbom/`.

The **first author is the highest-weight contributor**. The final entry is
always the **collective author**, exactly:

```yaml
- name: The OpenPolymath Collaboration
  github: openpolymath
  role: collective
```

Weights (schema `rosettalean/v1`, `[attribution.weights]`):

| Signal | Weight | What it means |
| --- | ---: | --- |
| `proven_node` | 1.00 | Delivering a Proof DAG node that verifies closed with zero `sorry` |
| `closed_sorry` | 0.25 | Closing a tracked `sorry` subgoal, including inside a node owned by another contributor |
| `compression_gain` | 0.50 | Delivering the accepted compression measured by the `[Refactor-Compress]` gates |
| `cross_branch_bridge` | 0.75 | Delivering a bridge edge that connects previously disconnected Proof DAG regions |
| `independent_review` | 0.25 | Producing an independent, substantive review that records a decision |

Additional rules:

- Contributions whose normalized weight is below `min_weight_to_sign`
  (0.05) are acknowledged in the pull request and commit history but do not
  appear as authors of the paired knowledge file.
- Mathlib and other upstream library authors are **never** listed as authors in
  the repository's `authors` blocks. They are cited in the SBOM appendix of
  generated papers, where the dependency and its license belong.
- The collective author is always last and cannot be displaced or reordered.
  When individual authors are present it carries no weight; when it is the sole
  entry (unattributed or open work) it carries weight 1.0. It represents the
  network as a whole and signs the collective paper.
- "Attribution pending" is a first-class state. An open seed (`status: open`,
  one tracked `sorry`) carries only the collective author with weight 1.0
  until it is closed and verified. No individual is credited in advance.

### 4.2 What is not authorship

- Opening an issue, proposing a subject that is rejected, or commenting on a
  pull request is not authorship.
- A maintainer's merge click is not authorship.
- Reformatting, renaming a file, fixing a typo, or regenerating a paper is not
  authorship.
- **No honorary, gift, guest, or "as a thank you" authorship. No authorship
  for funding, hardware donation, or social promotion.** If a contribution
  does not map to a weight signal, it belongs in acknowledgements, not in the
  author list.

### 4.3 Disputes

Attribution disputes have a fixed, evidence-driven path:

1. Open a `attribution-dispute` issue within **30 days** of the merge that set
   the disputed ordering. State the claimed missing signal and attach
   evidence: claim marker, commit hashes, pull request, verification report
   ID, and the Proof DAG nodes affected.
2. The branch curator and **two maintainers with no conflict of interest**
   (neither may be party to the dispute or credited in the paper) review the
   evidence against the weights table.
3. A decision is published within **14 days** as a comment on the dispute and
   an errata commit. Attribution history is append-only: corrections update
   `AUTHORS.md`, the paired `.md` authors, and the paper with an
   `attribution_note`, but never rewrite merged history.
4. The claimant may appeal once to a maintainer vote. The vote is public and
   final under this version of the governance.

Deliberately false attribution claims are handled under §10, not under §4.

---

## 5. Claim-lock policy

Claims make one volunteer's work visible to everyone else. They are leases,
not property.

- **How to claim.** Comment `/claim` on an unclaimed issue, or run
  `rosettalean-cli task claim --issue N`. The `claim` action performs an
  atomic check-and-set: it applies the `claimed` label, writes a hidden
  marker comment with issue, claimant, `claimed_at`, `expires_at`, and
  `ttl_hours = 2`, then posts a confirmation comment.
- **TTL: 2 hours.** A claim expires 2 hours after it is taken. A duplicate
  `/claim` during the lease is idempotent and does not extend the expiry; after
  expiry, a fresh `/claim` starts a new 2-hour lease if the issue is available.
- **Garbage collection: every 30 minutes.** The `claim-gc` mode sweeps
  expired claims with no valid linked pull request and applies
  `claim-expired`.
- **Accepted-PR grace: 120 minutes.** Once a pull request exists and is
  linked to the issue, the claim is retained through the review window for up
  to 120 minutes past expiry before collection, so a merger does not lose a
  nearly finished claim to a timer.
- **Maximum 3 active claims per user** (GitHub account, including operator
  accounts for AI agents). The fourth claim is refused until one is released
  or expires.
- **Release.** Closing the issue or closing the pull request unmerged releases
  the claim; a maintainer may also remove the `claimed` label directly, which
  the next sweep reconciles to the released state. Merging completes the task
  and removes the label.
- **Stale claims.** A claim with no linked pull request and no re-claim after
  expiry is released at the next sweep. A second claimant may not force a live claim;
  they wait, pick another task, or ask a maintainer.
- **Maintainer override.** A maintainer may release a claim immediately for
  abuse, inactivity, or a security concern. The override is recorded as a
  comment with the reason and the maintainer's handle. Overrides are audited in
  the next governance review.
- **Abuse.** Claiming tasks to block others, mass-claiming, or claiming work
  that is already merged is a sanctionable offence under §10.

Claim state is visible in labels and in the hidden marker comment. Any tooling
that computes state must use the marker as the source of truth, not the label
alone, because the label can lag a failed action invocation.

---

## 6. Anti-mediocrity governance

The RSI tracks are not allowed to produce impressive-sounding filler. Every
`[Conjecture-RSI]` and `[Refactor-Compress]` proposal must clear three hard
gates before it can become a task, and the same three gates are re-checked at
review. All three are required; failing any one rejects the proposal.

### 6.1 Gate 1 — compression gain ≥ 0.15

Measured with `compression_metric = "proof_lines_and_whnf_steps"`:

    gain = 1 - (new_proof_lines + new_whnf_steps) / (old_proof_lines + old_whnf_steps)

The denominator is the baseline path the proposal replaces or generalizes
(usually the existing proof of the closed node). A gain below
`min_compression_gain = 0.15` is rejected. Hard-coding a smaller baseline,
splitting a proof into unmeasured helper files, or counting generated
`simp`-only proofs is considered evidence fabrication.

### 6.2 Gate 2 — a real cross-branch bridge

The proposal must add a Proof DAG edge between two previously disconnected
regions: branches, sub-branches, or proof clusters with no existing path
between them. "Bridge evidence" is the pair of node IDs, the path analysis
showing no prior connection, and the new edge. A bridge inside one branch, or
between nodes that were already connected through the root, fails
`require_cross_branch_bridge = true`.

### 6.3 Gate 3 — human-anchor distance ≤ 2

Proposed RSI work must be at most `max_human_anchor_distance = 2` Proof DAG
edges from a node whose `human_anchors` list is non-empty. A conjecture floating
two hops past the literature is measurement without meaning; it is rejected.
Distance is recomputed by `attribution-sync` from the merged DAG, not trusted
from the issue text.

### 6.4 Trivial identities are rejected

A proposal is a **trivial identity** when its statement is equal to an existing
theorem up to variable renaming, definition unfolding, or wrapping
(`f x = f x`, `a ≤ b → a ≤ b`), or when its proof is a one-line application of
an existing theorem with no abstraction, no compression, and no bridge. The
`trivial_identity_policy` is `reject`. Dressing a rename in a new namespace or
new theorem name does not change the verdict.

### 6.5 Rejection and appeal

- A rejected proposal receives a written reason naming the failed gate and the
  measured value.
- The proposer may supply corrected evidence once; resubmission with the same
  evidence is spam under §10.
- Appeals go to the branch curator plus two uninvolved maintainers within
  **14 days**. Their gate re-measurement is final for that proposal.
- Gate thresholds change only by RFC (§9) and only with fresh measurements
  from at least three merged tasks.

---

## 7. Papers and SBOM policy

- **Papers are generated, not hand-written.** `attribution-sync` builds the
  research reports under `papers/` from merged, verified theorem pairs. A
  hand-edited paper is a defect and will be reverted.
- **Only closed, verified results appear in a paper's results table.** Open
  nodes are listed as *pending tasks* in a separate section with their issue
  links; they are never presented as results, however promising.
- **Authorship** follows §4: Proof DAG weight order, collective last. Papers
  are collective-signed; the collective author is required and final.
- **License:** papers and documentation are CC-BY-4.0. The reproducibility
  appendix may quote Lean source under Apache-2.0 with attribution.
- **SBOM:** every paper carries an SBOM appendix generated from the pinned
  toolchain and `lake-manifest.json` under `papers/sbom/`. The SBOM lists
  Mathlib and its dependencies, their licenses, and the exact revision.
  Upstream authors appear **only** in the SBOM appendix, never in the paper's
  author list. Hand-editing the SBOM is prohibited.
- **Signed papers are immutable in substance.** A correction requires a new
  `errata` section in a follow-up generated report and an updated
  `AUTHORS.md`, not a silent edit of a signed paper.

---

## 8. Security red lines

These are non-negotiable. A pull request that violates any of them is closed
without merge and may trigger §10.

1. **No privileged fork triggers.** A workflow must never execute code from a
   fork with base-repository secrets, a write-scoped token, or privileged
   runner context. Pull-request verification runs with read-only permissions
   and no secrets.
2. **No secrets in pull-request paths.** No token, key, webhook URL, or
   environment dump may appear in a diff, log, issue, or generated report.
3. **Offline, no-network verification.** `verify` compiles untrusted Lean in a
   sandbox with `network: none`. Network access during verification is a
   security defect, not a performance choice.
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
   files together: `docs/ROSETTALEAN-PROTOCOL.md`, `rosettalean.toml`, and
   this document when relevant. Drift between them is rejected by
   `static-precheck`.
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

- **Outbound:** Apache-2.0 for code, configuration, workflows; CC-BY-4.0 for
  documentation, papers, trajectories.
- **Inbound:** contributions must be original or compatibly licensed. By
  signing off under the DCO the contributor certifies both.
- **Upstream dependencies:** Mathlib and the Lean toolchain are Apache-2.0;
  their authors are cited in the SBOM. Adding a dependency requires a license
  check in the pull request: no copyleft or source-available license may be
  introduced into code paths without an RFC and maintainer approval.
- **Text reuse:** quoted human literature must be short, cited in
  `human_anchors`, and never copied at length from a copyrighted source. The
  anchor is a pointer plus the mathematical statement, not a scanned page.
- **Attribution preservation:** CC-BY-4.0 requires downstream users to credit
  the authors. Generated papers include the ordered author list and the
  collective author precisely to make that mechanical.

---

## 12. Amendments

This document is versioned. Amendments are RFCs under §9, land on `main` with
the same pull request as any changed machine-enforced value, and take effect
when merged. The effective date of the new version is the merge date in UTC.

Questions about governance that are not covered here belong in a public issue
with the `governance` label; a maintainer answers within seven days, and the
answer becomes precedent only after it is written into the next RFC.
