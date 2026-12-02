# Contributing to OpenPolymath

Thank you for helping turn human mathematical literature into verified Lean 4
knowledge. OpenPolymath is a zero-server, GitHub-native collaboration: there is
no mailing list, no application form, and no private server to join. You claim
a public task, do the work, and land it through a pull request.

Before your first pull request, read:

- [`GOVERNANCE.md`](GOVERNANCE.md) — roles, authorship, claim locks, security
  red lines, and the anti-mediocrity gates.
- [`docs/ROSETTALEAN-PROTOCOL.md`](docs/ROSETTALEAN-PROTOCOL.md) — the
  normative protocol: schemas, action modes, claim markers, and verification.
- [`docs/ONBOARDING.md`](docs/ONBOARDING.md) — the step-by-step volunteer
  guide with copy-paste commands.
- [`SECURITY.md`](SECURITY.md) — threat model and how to report a
  vulnerability privately.

If you only remember one thing: **do not open a pull request for a task nobody
claimed.** Claim first, then work. It keeps two volunteers from burning a
weekend on the same proof.

---

## 1. Choose a task

Tasks are GitHub issues created from four issue forms. The title prefix selects
the template, the label selects the workstream.

| Template | Title prefix | Label | What it asks for |
| --- | --- | --- | --- |
| Formalize | `[Formalize]` | `task:formalize` | Add a human-anchored theorem as a paired Lean + Markdown file, with a `sorry` decomposition plan |
| Prove-Sorry | `[Prove-Sorry]` | `task:prove-sorry` | Close one tracked `sorry` in an existing paired file |
| Conjecture-RSI | `[Conjecture-RSI]` | `task:conjecture-rsi` | Propose an autonomous-track subject that clears all three anti-mediocrity gates |
| Refactor-Compress | `[Refactor-Compress]` | `task:refactor-compress` | Compress a proof pattern into a reusable abstraction without losing verification |

List open work with the CLI:

    rosettalean-cli task list --label task:prove-sorry --status open
    rosettalean-cli task list --label task:formalize --status open

Or browse the issue list in the browser and filter by the same labels. Good
first tasks are marked `good first issue` in addition to their task label.

Pick a task you can finish inside the claim window (2 hours for the first
submission), or one small enough to finish before the lease expires.
If a task looks mis-scoped, comment on the issue instead of claiming it.

---

## 2. Claim it

Comment `/claim` on the issue. The RosettaLean `claim` action checks and sets
the claim atomically, applies the `claimed` label, writes a hidden marker
comment, and posts a confirmation with the expiry time. The CLI wraps the same
protocol:

    rosettalean-cli task claim --issue 42

Claim rules that you are agreeing to:

- **TTL is 2 hours.** Your claim expires 2 hours after it is taken unless you
  take it again. A duplicate `/claim` during the lease is idempotent and does not extend the expiry; after expiry, re-claim to start a new lease if the issue is still available.
- **At most 3 active claims per GitHub account.** Finish or release one before
  claiming a fourth.
- **Garbage collection runs every 30 minutes** and releases expired claims with
  no linked pull request. A linked pull request buys a 120-minute grace window
  so review does not steal the task from under you.
- **Release the claim** if you change your mind: close the pull request
  unmerged, or ask a maintainer to remove the `claimed` label; the next sweep
  reconciles the marker. Closing the issue also ends the task.
- **Do not force a live claim.** Wait for expiry, pick another task, or ask a
  maintainer. A maintainer can override a stale claim, and the override is
  recorded publicly.

Claiming is not ownership of the mathematical result, but it is ownership of
the current attempt. Do not claim to block someone else.

---

## 3. Set up Lean locally

You need Git, a terminal, about 8 GB of free disk for the Mathlib cache, and
patience on the first download.

1. **Install `elan`** (the Lean toolchain manager), then let the repository
   pick the pinned toolchain from `lean-toolchain`:

       curl https://elan.lean-lang.org/elan-init.sh -sSf | sh
       # Windows (PowerShell): irm https://elan.lean-lang.org/elan-init.ps1 | iex

   Re-open the shell, then:

       elan --version
       lean --version    # expect Lean 4.36.0 after step 2

2. **Clone and restore the Mathlib cache.** The first `lake exe cache get`
   downloads prebuilt oleans for the pinned Mathlib revision and saves hours of
   compilation:

       git clone https://github.com/OpenPolymath/OpenPolymath
       cd OpenPolymath
       lake exe cache get
       lake build

3. **Compile a single file while you work** — this is the loop you will live
   in:

       lake env lean theorems/seed_inequalities/cauchy_schwarz.lean

   When the file has no `sorry`, it must exit 0 with no warnings about
   `declaration uses 'sorry'`. When it is an open task, exactly one such
   warning is expected.

4. **Optionally install `rosettalean-cli` (v1.x)** and authenticate with
   GitHub. The CLI gives you task discovery, claim, context, local verify, and
   submission against the same protocol the CI action enforces:

       rosettalean-cli auth login --github
       rosettalean-cli task list --label task:prove-sorry --status open
       rosettalean-cli task claim --issue 42
       rosettalean-cli context --issue 42
       rosettalean-cli verify --issue 42
       rosettalean-cli submit --issue 42

   `context` prints the target file, the goal state, the human anchors, and the
   Proof DAG neighbourhood; `verify` runs the offline verification locally;
   `submit` prepares the branch and pull request. If the CLI is unavailable,
   the web flow works exactly the same: claim in the issue, then open a pull
   request.

**Offline note.** CI verifies with `network: none` inside a sandbox. Your
local compile may download the cache once, but the proof itself must not
depend on network access at verification time. Do not add dependencies,
post-build scripts, or generated imports to make a proof pass.

---

## 4. The paired-file contract

Every theorem is a **pair** under `theorems/<branch>/`:

- `<topic>.lean` — the Lean source, importing `Mathlib` (or narrower modules).
- `<topic>.md` — the same stem, containing YAML frontmatter followed by the
  natural-language exposition, proof narrative, anchors, and attribution.

`pair-sync` fails the pull request when a `.lean` file has no same-stem
`.md`, or a `.md` has no same-stem `.lean`. There is no exemption directory.

### Frontmatter requirements (schema `openpolymath/v1`)

Every `.md` pair begins with YAML frontmatter containing **all** of these
fields. The protocol document is normative; the subscription below is the
short version.

```yaml
---
schema: openpolymath/v1
theorem_id: seed_inequalities.cauchy_schwarz
title: Two-dimensional Cauchy-Schwarz inequality
branch: seed_inequalities
lean_path: theorems/seed_inequalities/cauchy_schwarz.lean
status: open              # closed | open | draft | deprecated
license: CC-BY-4.0
human_anchors:
  - citation: Hardy, Littlewood & Polya, Inequalities, 2nd ed.
    locator: Chapter II, Section 2.1
    url: https://example.org/anchor
proof_dag:
  node: node:26ec064b9a4e
  parents: [node:bb504201ea31]
  children: []
  sorry_subgoals: [seed_inequalities.cauchy_schwarz.cauchy_schwarz_two]
trajectories: [traj-seed-0001]
authors:
  - name: The OpenPolymath Collaboration
    github: openpolymath
    role: collective
rosettalean:
  verified: false
  verifier: RosettaLean/rosettalean-action@v1
  toolchain: leanprover/lean4:v4.36.0
  mathlib_rev: fc4f59e577feb1a4956671bc04ac18aaaf8cd842
  verified_at: "2026-12-02T06:30:00Z"
  sorry_count: 1
  report_id: local-verify-seed-cauchy-schwarz
---
```

Practical rules:

- **`theorem_id` is branch-qualified**: `<branch>.<topic>`, the stable pair
  identifier. The fully qualified Lean declaration name belongs in the issue
  envelope's `theorem_name` field and in verification reports, not in
  `theorem_id`. The Proof DAG node ID is deterministic: `node:` plus the
  first 12 hex characters of `SHA-256(theorem_id)`. Do not invent node IDs;
  let the action compute them.
- **`sorry_subgoals`** lists descriptive **planning identifiers** of the form
  `theorem_id + '.' + slug` (slug matches `[a-z0-9_-]+`), not Proof DAG node
  IDs. They may materialize into nodes later; closed files carry an empty list.
- **`status`** must be `open` (exactly one tracked `sorry`) or `closed`
  (zero `sorry`) for merged content. `draft` and `deprecated` exist for
  curation but are not merged as verified results.
- **`authors`** is generated by attribution; do not hand-edit the ordering.
  Individual entries require `name`, `github`, and `weight` (`role` is
  optional); the final collective entry requires `role: collective`. For open
  tasks the block is only the collective entry at weight 1.0. For closed tasks
  the first author is the highest Proof DAG weight and the collective entry is
  final.
- **`human_anchors`** must point to real literature: citation, locator
  (chapter/section/page), and a stable URL when one exists. Anchors are the
  link between the formalization and the human knowledge it serves.
- **`rosettalean.verified_at`** is ISO-8601 UTC. Open files carry
  `verified: false` plus the expected `sorry_count: 1`.

The Markdown body follows the frontmatter and must carry the protocol's
required topic sections, in any order: `## Statement`, `## Human anchor and
provenance`, `## Proof idea` (closed) or `## Decomposition plan` (open),
`## Verification` (closed) or `## Verification expectations` (open),
`## Attribution`, and `## License`. Extra sections are allowed; omitted
required sections fail `pair-sync`.

---

## 5. The sorry policy

Lean's `sorry` is a tracked hole, not a shortcut. The protocol treats it as
structured debt.

- **`status: open`** files contain **exactly one** top-level `sorry` in the
  target theorem, documented in `proof_dag.sorry_subgoals`. Helper lemmas may
  not hide additional holes, and nested `sorry`s are rejected by review.
- **`status: closed`** files contain **zero** `sorry`. `verify` fails
  otherwise; promising drafts do not merge.
- **No fake closure.** `axiom`, `unsafe`, `@[implemented_by]`, editing the
  toolchain, or opening a new hole under a different name is cheating and is
  sanctionable. Run `#print axioms <theorem>` and paste the output in the
  pull request: no unexpected axioms beyond `propext`, `Classical.choice`,
  and `Quot.sound`.
- **`native_decide`** is not banned outright, but it is trusted code
  generation: it needs explicit maintainer approval in review and a
  justification in the pull request. Prefer tactics that leave a kernel term.
- **Closing a `sorry`** means deleting the `sorry`, ending the proof with a
  kernel-checked term, updating the paired Markdown status and sorry block, and
  linking the task issue. The contributor who closes it earns `closed_sorry`
  weight; the node's owner earns `proven_node` when the node itself verifies
  closed.

If you cannot close a `sorry`, do not fake it. Decompose it: replace the
offending subgoal with a smaller helper lemma that is itself provable, or open
a `[Prove-Sorry]` issue for the missing lemma with a precise goal state. That
is exactly the wheel the protocol is designed to spin.

---

## 6. Submit a proof

1. **Branch** from the latest `main`:

       git switch -c prove-sorry/42-cauchy-schwarz

   Use `prove-sorry/<issue>-<topic>`, `formalize/<topic>`,
   `compress/<topic>`, or `rsi/<topic>`. AI agents use
   `ai/<agent-name>-<issue>`.

2. **Edit the pair.** Change `.lean` and `.md` together. Keep the frontmatter
   valid and the proof narrative current. No unrelated files in the diff.

3. **Verify locally**:

       lake env lean theorems/seed_inequalities/cauchy_schwarz.lean
       rosettalean-cli verify --issue 42

   A clean local verification is not a substitute for CI, but it saves review
   time.

4. **Commit with a sign-off** (see §8):

       git commit -s -m "prove: close cauchy_schwarz_two (issue #42)"

5. **Open the pull request** and fill the checklist in §7. Link the issue with
   `Closes #42`. Describe the proof idea, the exact theorem names, the axioms
   output, and any AI assistance.

6. **Submit with the CLI (optional)**:

       rosettalean-cli submit --issue 42

   The CLI opens the same pull request and attaches the local verification
   report. Do not open two pull requests for one task.

7. **Respond to review.** Push fixups to the same branch; the action re-runs on
   every push. Once green and approved, a maintainer merges and
   `attribution-sync` recomputes the ledger.

---

## 7. Pull request checklist

The repository ships a pull request template at
[`.github/PULL_REQUEST_TEMPLATE.md`](.github/PULL_REQUEST_TEMPLATE.md). Keep
its structure and tick every box that applies. Unchecked items are review
blockers, not suggestions.

```markdown
- [ ] Linked task issue (Closes #N) and the claim is mine
- [ ] Paired .md exists with valid openpolymath/v1 frontmatter
- [ ] Lean file compiles offline with the pinned toolchain (4.36.0)
- [ ] Closed task: zero `sorry`; open task: exactly one documented `sorry`
- [ ] `#print axioms` pasted; no unexpected axioms
- [ ] Proof DAG node/parents/children updated; node ID matches SHA-256 rule
- [ ] License acknowledged: Apache-2.0 for .lean/config, CC-BY-4.0 for .md
- [ ] DCO sign-off present (`git commit -s`)
- [ ] AI assistance disclosed, with the accountable operator's GitHub handle
- [ ] No binaries, no `.lake/`, no generated oleans, no secrets in the diff
- [ ] No changes to `.github/`, `rosettalean.toml`, or security files without maintainer review
- [ ] Human anchors are real citations, not placeholders
```

Likely CI modes on the pull request:

| Mode | Failure means |
| --- | --- |
| `static-precheck` | Unsafe workflow change, config drift, frontmatter drift, or forbidden path/secret pattern |
| `pair-sync` | `.lean` and `.md` pairing is broken or frontmatter is invalid |
| `verify` | The proof does not compile offline, or the `sorry` count does not match `status` |
| `attribution-sync` | Authors/papers/SBOM could not be regenerated consistently |

All are required. Verification runs on GitHub-hosted runners by default, or on
a maintainer-approved self-hosted runner when the `ROSETTALEAN_RUNNER`
repository variable is set. The same image and toolchain are used either way;
the result is not more lenient because a runner is faster.

---

## 8. Review process and commit style

### Review

- Reviewers are other contributors, branch curators, and maintainers. Anyone
  with write access may request changes; a maintainer records the final
  decision.
- Reviews are substantive: check the proof argument, not just CI. A review that
  only says "LGTM" does not earn `independent_review` credit.
- Review targets: correctness, paired-content coherence, human anchors, license
  and provenance, claim linkage, gate evidence for RSI tasks, and security.
- The review target is **72 hours** for a first response. If nobody responds,
  ping the branch curator on the issue; silence is not a rejection.
- Changes touching `.github/workflows/`, `.github/ISSUE_TEMPLATE/`,
  `rosettalean.toml`, `SECURITY.md`, or governance files need **two
  approvals** and cannot be self-approved.
- Do not merge a red `verify`. Do not merge a green `verify` whose proof you
  believe is an axiom trick. The bot checks the kernel; humans check the
  honesty.

### Commit style

One logical change per commit; the subject line follows:

    <type>: <short imperative summary> (issue #N)

`type` is one of `formalize`, `prove`, `compress`, `rsi`, `docs`,
`fix`, `protocol`, or `chore`. Keep the subject under 72 characters, use
the imperative mood, and include the issue number. Examples:

    prove: close cauchy_schwarz_two via completing the square (issue #42)
    formalize: add Hardy-Littlewood-Polya rearrangement anchor (issue #1)
    compress: lift amgm helper into square_sub_nonneg (issue #6)

Squash-merging is the default. The pull request title becomes the squash
subject; make it follow the same rule.

---

## 9. AI agents

OpenPolymath is built for human-AI collaboration. Agents are first-class
contributors **through a human operator**, never as anonymous fire-and-forget
accounts.

- An AI agent may draft proofs, search Mathlib, propose Conjecture-RSI
  subjects, and open pull requests. The operator named in the pull request is
  accountable for every line.
- Disclose the agent (model/version/name if you have one) and the operator in
  the pull request body. Undisclosed agent work is a review blocker.
- Agents hold claims like humans: 2-hour TTL, 3 active claims maximum, no
  claim hoarding, no bulk speculative pull requests. One task, one pull
  request, unless a maintainer asks for a batch.
- Agents must not fabricate verification reports, gate measurements, or human
  anchors. Faked evidence is a security-adjacent violation under
  [`GOVERNANCE.md`](GOVERNANCE.md) §10.
- Agents must not exfiltrate repository content, secrets, or contributor data,
  and must not attempt to influence other contributors' claims.
- Machine-generated text in the paired Markdown is fine when it is accurate;
  the human operator signs off on it with the DCO. Regulation without
  accountability is what we are avoiding, not machines.

---

## 10. Code of Conduct expectations

These expectations are enforceable under [`GOVERNANCE.md`](GOVERNANCE.md) §10
and apply to issues, pull requests, reviews, and any repository-adjacent space.

- Be precise and kind. Critique the proof, the evidence, or the measurement —
  never the person.
- Assume good faith first, but do not accept fabricated evidence. "They worked
  hard" does not make a theorem true.
- No harassment, doxxing, discriminatory language, or sexualized content.
- No spam: no duplicate issues, no mass claims, no AI-generated review
  flooding, no reopening rejected proposals without new evidence.
- Respect confidentiality: security reports stay private until coordinated
  disclosure; private contributor information stays private.
- Give credit accurately. Do not claim another contributor's proof, do not
  strip attribution from reused text, and do not sign a collective paper on
  behalf of the network.
- If you are unsure whether something is acceptable, ask in the issue before
  doing it. A question is cheaper than a revert.

Reports of conduct violations go to the maintainers through a private GitHub
Security Advisory if they involve a person's safety or private data, or a
public issue with the `governance` label otherwise. Retaliation against a
reporter is itself a violation.

---

## 11. Where to get help

- **Protocol questions, CI failures, pairing errors:**
  [`docs/ROSETTALEAN-PROTOCOL.md`](docs/ROSETTALEAN-PROTOCOL.md) and
  [`docs/ONBOARDING.md`](docs/ONBOARDING.md) first, then a comment on the
  issue.
- **Stuck on a proof:** comment the goal state and what you tried on the issue.
  Someone may know the one Mathlib lemma. That is not cheating; that is the
  network working.
- **Security:** [`SECURITY.md`](SECURITY.md) — private advisories only.
- **Governance and attribution:** [`GOVERNANCE.md`](GOVERNANCE.md) §4.3 and
  §9, then an issue with the `governance` label.

Welcome to the collaboration. The best first pull request is a small, honest
proof that closes one tracked hole.
