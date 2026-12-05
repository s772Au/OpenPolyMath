# Contributing to OpenPolymath

Thank you for helping turn human mathematical literature into verified Lean 4
knowledge. OpenPolymath is a zero-server, GitHub-native collaboration: there is
no mailing list, no application form, and no private server to join. You claim
a public task, do the work, and land it through a pull request.

Before your first pull request, read:

- [`GOVERNANCE.md`](GOVERNANCE.md) — roles, attribution, the `/claim` protocol,
  security red lines, and the anti-mediocrity gates.
- [`docs/ROSETTALEAN-PROTOCOL.md`](docs/ROSETTALEAN-PROTOCOL.md) — the
  repository-local compatibility note; the normative contract is the upstream
  RosettaLean `spec/` directory.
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
| Formalize | `[Formalize]` | `task:formalize` | Add a literature-anchored theorem as a paired Lean + Markdown file, with a `sorry` decomposition plan |
| Prove-Sorry | `[Prove-Sorry]` | `task:prove-sorry` | Close one tracked `sorry` in an existing paired file |
| Conjecture-RSI | `[Conjecture-RSI]` | `task:conjecture-rsi` | Propose an autonomous-track subject that clears all three anti-mediocrity gates |
| Refactor-Compress | `[Refactor-Compress]` | `task:refactor-compress` | Compress a proof pattern into a reusable abstraction without losing verification |

List open work with the CLI:

~~~bash
rosettalean-cli status --limit 5
rosettalean-cli run --issue 3 --verifier-backend local --dry-run
~~~

`status` prints your redacted worker configuration and the candidate issues; `run`
selects an issue, claims it, translates the statement and verifies locally
(`--dry-run` stops before publishing). Or browse the issue list in the browser and
filter by the same labels. Good first tasks are marked `good first issue` in
addition to their task label.

An open task is an issue labelled `status:open` and not labelled `claimed`. Its body
contains exactly one machine-readable block:

~~~html
<!-- rosettalean:meta
theorem_id: openpolymath.seed_inequalities.three_sq
lean_file: theorems/seed_inequalities/three_sq.lean
statement: "∀ a b c : ℝ, (a + b + c) ^ 2 ≤ 3 * (a ^ 2 + b ^ 2 + c ^ 2)"
source_ref: "Mitrinović, D. S., Pečarić, J. E., & Volenec, V. — Recent Advances in Inequalities (1993), §1."
-->
~~~

The block validates against `spec/schemas/issue-meta.schema.json`; required fields are
`theorem_id`, `lean_file`, `statement` and `source_ref`, optional fields include
`lean_name`, `title`, `domain`, `dependencies`, `priority` and `claim_timeout_hours`.
Workers ignore malformed metadata without commenting.

Pick a task you can finish inside the claim lease (default **2 hours** for the
first submission), or one small enough to finish before the lease expires. If a
task looks mis-scoped, comment on the issue instead of claiming it.

---

## 2. Claim it

Claims are the protocol defined in the upstream
`spec/claim-protocol.md`. Announce your claim on the issue with a stable,
opaque worker id:

~~~text
/claim <worker-id>
~~~

Wait until one of these appears in the issue comments:

- a referee-bot comment whose first line is
  `/claimed-by @<your-login> until <ISO-8601 UTC>` with a lease that is still in the
  future — the lock is yours;
- `/claimed-by @<another-login> until <...>` with a future lease — the lock is lost;
- no referee comment after the full poll window — the deterministic first-come
  fallback applies: the earliest `/claim` after the most recent `/release` owns the
  issue, with the comment id as the explicit tiebreaker.

Only after confirmation may you start inference, fork, or push. If work exceeds
half the lease, post:

~~~text
/renew <worker-id> [until <ISO-8601 UTC>]
~~~

If you stop, post `/release <worker-id>` to clear your claim immediately. When the pull request
is open, post the terminal comment `/done <PR-number>` and let the maintainer/attribution workflow
update issue labels on merge. The automated worker performs the same sequence (when configured with a translator model):

~~~bash
rosettalean-cli run --issue 3 --verifier-backend local
~~~

Claim rules that you are agreeing to:

- **TTL is 2 hours**, from `[claims].ttl_hours` in `rosettalean.toml`. A lease that
  expires without a `/renew` no longer blocks another claimant; a fresh `/claim`
  starts a new lease.
- **At most 3 active claims per user**, from
  `[claims].max_active_claims_per_user`. The fourth claim is refused until one is
  released or expires.
- **Release the claim** if you change your mind. `/release <worker-id>` clears it immediately; a
  referee bot also removes the label on expiry.
- **Do not force a live claim.** Wait for expiry, pick another task, or comment
  on the issue. The deterministic first-come rule means a lost race is visible,
  not negotiable.
- **A lost lease means no PR.** Exit cleanly, delete the local branch, and let
  the winner land the change. The worker reports `CLAIM_LOST` and stays quiet.

Claiming is not ownership of the mathematical result, but it is ownership of the
current attempt. Do not claim to block someone else.

---

## 3. Set up Lean and the worker locally

You need Git, a terminal, about 8 GB of free disk for the Mathlib cache, and
patience on the first download.

1. **Install `elan`** (the Lean toolchain manager), then let the repository
   pick the pinned toolchain from `lean-toolchain`:

   ~~~bash
   curl https://elan.lean-lang.org/elan-init.sh -sSf | sh
   # Windows (PowerShell): irm https://elan.lean-lang.org/elan-init.ps1 | iex
   ~~~

   Re-open the shell, then:

   ~~~bash
   elan --version
   lean --version    # expect Lean 4.36.0 after step 2
   ~~~

2. **Clone and restore the Mathlib cache.** The first `lake exe cache get`
   downloads prebuilt oleans for the pinned Mathlib revision and saves hours of
   compilation:

   ~~~bash
   git clone https://github.com/s772Au/OpenPolyMath
   cd OpenPolyMath
   lake exe cache get
   lake build
   ~~~

3. **Compile a single file while you work** — this is the loop you will live
   in:

   ~~~bash
   lake env lean theorems/seed_inequalities/three_sq.lean
   ~~~

   When the file has no `sorry`, it must exit 0 with no warnings about
   `declaration uses 'sorry'`. When it is an open task, exactly one such
   warning is expected.

4. **Optionally install the RosettaLean CLI tools** (`rosettalean-cli` and
   `rosettalean-verify`) from [`s772Au/RosettaLean`](https://github.com/s772Au/RosettaLean)
   (e.g., `pip install -e ../RosettaLean` from a sibling checkout, or
   `pip install git+https://github.com/s772Au/RosettaLean.git`). The worker
   configuration is local-only and redacted when printed:

   ~~~bash
   rosettalean-cli init --token "$GH_TOKEN" --login <your-login> \
       --owner s772Au --repo OpenPolyMath --verifier-backend local
   rosettalean-cli status --limit 5
   rosettalean-cli verify-local --repo . \
       --files theorems/seed_inequalities/three_sq.lean \
       --verifier-backend local --allow-local-sandbox
   ~~~

   `verify-local` with `--verifier-backend local --allow-local-sandbox` runs the
   static, pair, and host `LocalSandbox` (`network_enforced: false`) checks as a
   fast local feedback loop (skipping the container-only `#rosettalean_type`
   audit). To mirror CI's network-denied `DockerSandbox` locally, build the
   `rosettalean/verifier:0.1.0` image from `s772Au/RosettaLean`'s
   `verifier/Dockerfile`, run `chmod -R a+rX .lake` so UID 1000 can read cached
   `.olean` files, and invoke `verify-local --verifier-backend docker` without
   `--allow-local-sandbox`. If the CLI is unavailable, the browser flow works
   too: claim in the issue, then open a pull request from your fork.

**Offline note.** CI verifies with a network-denied sandbox. Your local compile
may download the cache once, but the proof itself must not depend on network
access at verification time. Do not add dependencies, post-build scripts, or
generated imports to make a proof pass.

---

## 4. The paired-file contract

Every theorem is a **pair** under `theorems/<domain>/`:

- `<name>.lean` — the Lean source, importing `Mathlib` (or narrower modules).
- `<name>.md` — the same stem, containing YAML frontmatter followed by the
  natural-language exposition, proof narrative, source reference, and attribution.

The pair checker fails the pull request when a `.lean` file has no same-stem
`.md`, or a `.md` has no same-stem `.lean`. There is no exemption directory. The
check is:

~~~bash
rosettalean-verify pairs --root . --config rosettalean.toml
~~~

### Frontmatter requirements

Every `.md` pair begins with YAML frontmatter validated against
`spec/schemas/frontmatter.schema.json`. **All** of these fields are
required:

| Field | Rule |
| --- | --- |
| `id` | `<project>.<domain>.<name>` in lowercase, e.g. `openpolymath.seed_inequalities.cauchy_schwarz` |
| `lean_file` | Repository-relative path of the paired `.lean` file |
| `status` | `open_sorry` while a placeholder proof remains; `verified` once kernel-checked |
| `source_ref` | Human literature reference (book/section or arXiv id); never empty |
| `dependencies` | Flat list of `{name, layer}` with `layer` in `infrastructure` or `project`; optional `module` and `kind` |
| `contributors` | Generated, score-descending list of individuals with `name` and `score` |
| `joint_attribution` | Exactly `project.joint_attribution` from `rosettalean.toml`; mounted after the individuals |
| `trajectory_hash` | `sha256:<64 hex>` of the trajectory JSONL, or an empty string while `open_sorry` |

Optional fields are `schema_version` (integer `1` is canonical), `title`, `domain`,
`formal_statement`, `dag_hash`, `created_at` and `updated_at`.

A realistic open-task frontmatter block:

~~~yaml
---
schema_version: 1
id: openpolymath.seed_inequalities.three_sq
title: Three-variable quadratic-mean inequality
domain: seed_inequalities
lean_file: theorems/seed_inequalities/three_sq.lean
status: open_sorry
source_ref: "Mitrinović, D. S., Pečarić, J. E., & Volenec, V. — Recent Advances in Inequalities (1993), §1."
formal_statement: "∀ a b c : ℝ, (a + b + c) ^ 2 ≤ 3 * (a ^ 2 + b ^ 2 + c ^ 2)"
dependencies:
  - name: Mathlib
    layer: infrastructure
  - name: OpenPolymath.SeedInequalities.two_mul_mul_le_sq_add_sq
    layer: project
    module: theorems.seed_inequalities.amgm_two
contributors:
  - name: OpenPolymath Claim Pool
    handle: openpolymath
    score: 100.0
joint_attribution: The OpenPolymath Collaboration
trajectory_hash: ""
---
~~~

Practical rules:

- **`id` and `lean_file` must agree with the path.** The id mirrors
  `theorems/<domain>/<name>.lean` and is stable once merged. Renaming a theorem
  is a protocol change, not an edit.
- **`status` only moves forward.** `open_sorry` becomes `verified` after a
  kernel check and an empty `sorry` set; a pull request that turns a verified
  pair back into `open_sorry` fails admission.
- **`contributors` is generated.** Do not hand-edit the ordering; the attribution
  engine writes it from the Proof DAG and the git history, sorts by descending
  score, breaks ties by ascending casefolded name, and appends
  `project.joint_attribution`. Hand editing fails CI.
- **`trajectory_hash` is exact.** It must equal the sha256 of
  `trajectories/<domain>/<name>.jsonl` when that file is present.
- **`source_ref` is a real citation.** Not a placeholder, not a bare URL;
  give the literature and the locator.

The body after the frontmatter is the human narrative. House style sections are
`## Statement`, `## Source reference`, `## Proof idea` (`verified`) or
`## Decomposition plan` (`open_sorry`), `## Verification`, `## Attribution` and
`## License`. The body must not be a raw tactic transcript: explain the
mathematics, the proof shape and the provenance.

---

## 5. The sorry policy

Lean's `sorry` is a tracked hole, not a shortcut. The protocol treats it as
structured debt.

- **`status: open_sorry`** files contain **exactly one** top-level `sorry` in
  the target theorem, documented in the paired Markdown decomposition plan.
- **`status: verified`** files contain **zero** `sorry`. The kernel check fails
  otherwise; promising drafts do not merge.
- **No fake closure.** `axiom`, `unsafe`, `opaque`, `partial`,
  `@[implemented_by]`, `native_decide`, `unsafeCast`, `#eval`,
  `#run_cmd` and `IO.`/`System.` names are rejected by the static admission
  policy in `spec/security.md`. Run `#print axioms <theorem>` and paste the
  output in the pull request: no unexpected axioms beyond `propext`,
  `Classical.choice` and `Quot.sound`.
- **Closing a `sorry`** means deleting it, ending the proof with a kernel-checked
  term, updating the paired Markdown status and decomposition plan, and linking
  the task issue. The contributor who closes it earns Proof DAG score.

If you cannot close a `sorry`, do not fake it. Decompose it: replace the offending
subgoal with a smaller helper lemma that is itself provable, or open a
`[Prove-Sorry]` issue for the missing lemma with a precise goal state. That is
exactly the wheel the protocol is designed to spin.

---

## 6. Submit a proof

1. **Branch** from the latest `main`:

   ~~~bash
   git switch -c prove-sorry/3-three-sq
   ~~~

   Use `prove-sorry/<issue>-<topic>`, `formalize/<topic>`,
   `compress/<topic>`, or `rsi/<topic>`. AI agents use
   `ai/<agent-name>-<issue>`.

2. **Edit the pair.** Change `.lean` and `.md` together. Keep the frontmatter
   valid and the proof narrative current. No unrelated files in the diff.

3. **Verify locally:**

   ~~~bash
   lake env lean theorems/seed_inequalities/three_sq.lean
   rosettalean-verify pairs --root . --config rosettalean.toml
   rosettalean-cli verify-local --repo . \
       --files theorems/seed_inequalities/three_sq.lean \
       --verifier-backend local --allow-local-sandbox
   ~~~

   A clean local verification (`LocalSandbox`) is a fast preflight check, not a
   substitute for CI's network-denied `DockerSandbox` check (or pass
   `--verifier-backend docker` locally if you have built the verifier image).

4. **Commit with a sign-off** (see §8):

   ~~~bash
   git commit -s -m "prove: close three_sq_inequality (issue #3)"
   ~~~

5. **Open the pull request** and fill the checklist in §7. Link the issue with
   `Closes #3`. Describe the proof idea, the exact theorem names, the axioms
   output, and any AI assistance.

6. **Submit with the worker (optional):**

   ~~~bash
   rosettalean-cli run --issue 3 --verifier-backend local
   ~~~

   `run` claims, translates, verifies locally and opens the pull request. Do
   not open two pull requests for one task.

7. **Respond to review.** Push fixups to the same branch; the action re-runs on
   every push. Once green and approved, a maintainer merges and the attribution
   workflow recomputes the ledger.

---

## 7. Pull request checklist

The repository ships a pull request template at
[`.github/PULL_REQUEST_TEMPLATE.md`](.github/PULL_REQUEST_TEMPLATE.md). Keep
its structure and tick every box that applies. Unchecked items are review
blockers, not suggestions.

~~~markdown
- [ ] Linked task issue (Closes #N) and the claim is mine
- [ ] Paired .md exists with valid RosettaLean v1 frontmatter
- [ ] Lean file compiles offline with the pinned toolchain (4.36.0)
- [ ] Verified pair: zero `sorry`; open pair: exactly one documented `sorry`
- [ ] `#print axioms` pasted; no unexpected axioms
- [ ] Proof DAG artifact regenerated; `contributors` and `joint_attribution` current
- [ ] License acknowledged: Apache-2.0 for .lean/config, CC-BY-4.0 for .md
- [ ] DCO sign-off present (`git commit -s`)
- [ ] AI assistance disclosed, with the accountable operator's GitHub handle
- [ ] No binaries, no `.lake/`, no generated oleans, no secrets in the diff
- [ ] No changes to `.github/`, `rosettalean.toml`, or security files without maintainer review
- [ ] `source_ref` is a real citation, not a placeholder
~~~

Likely checks on the pull request:

| Check | Failure means |
| --- | --- |
| Static admission | Unsafe workflow change, config drift, frontmatter drift, or a forbidden path/secret pattern |
| Paired-document conformance | `.lean` and `.md` pairing is broken or frontmatter is invalid |
| Kernel check | The proof does not compile offline, or the `sorry` count does not match `status` |
| Attribution refresh | Generated contributor block, ledger or SBOM could not be regenerated consistently |

All are required. Verification runs on GitHub-hosted runners by default, or on
a maintainer-approved self-hosted runner when the `ROSETTALEAN_RUNNER`
repository variable is set. The same image and toolchain are used either way;
the result is not more lenient because a runner is faster.

---

## 8. Review process and commit style

### Review

- Reviewers are other contributors, domain curators, and maintainers. Anyone
  with write access may request changes; a maintainer records the final
  decision.
- Reviews are substantive: check the proof argument, not just CI. A review that
  only says "LGTM" does not earn score.
- Review targets: correctness, paired-content coherence, literature references,
  license and provenance, claim linkage, gate evidence for RSI tasks, and
  security.
- The review target is **72 hours** for a first response. If nobody responds,
  ping the curator on the issue; silence is not a rejection.
- Changes touching `.github/workflows/`, `.github/ISSUE_TEMPLATE/`,
  `rosettalean.toml`, `SECURITY.md`, or governance files need **two
  approvals** and cannot be self-approved.
- Do not merge a red kernel check. Do not merge a green check whose proof you
  believe is an axiom trick. The action checks the kernel; humans check the
  honesty.

### Commit style

One logical change per commit; the subject line follows:

~~~text
<type>: <short imperative summary> (issue #N)
~~~

`type` is one of `formalize`, `prove`, `compress`, `rsi`, `docs`,
`fix`, `protocol`, or `chore`. Keep the subject under 72 characters, use
the imperative mood, and include the issue number. Examples:

~~~text
prove: close cauchy_schwarz_two via completing the square (issue #42)
formalize: add Hardy-Littlewood-Polya rearrangement anchor (issue #1)
compress: lift amgm helper into square_sub_nonneg (issue #6)
~~~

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
- Agents must not fabricate verification reports, gate measurements, or
  literature references. Faked evidence is a security-adjacent violation under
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
- **Governance and attribution:** [`GOVERNANCE.md`](GOVERNANCE.md) §4 and
  §9, then an issue with the `governance` label.

Welcome to the collaboration. The best first pull request is a small, honest
proof that closes one tracked hole.
