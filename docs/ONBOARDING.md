# Onboarding

This guide takes a new volunteer from zero to a merged, verified contribution. It assumes
Git, a terminal, and a GitHub account. The short version is three steps; the rest of the page
explains each step properly and covers the situations where it goes wrong.

Normative references: the upstream RosettaLean `spec/` directory for the protocol,
[`CONTRIBUTING.md`](../CONTRIBUTING.md) for contribution rules, and
[`GOVERNANCE.md`](../GOVERNANCE.md) for claims, attribution, and enforcement.

---

## The three steps at a glance

1. **Configure the worker and choose a task.**
   `rosettalean-cli init` with your token and repository,
   then `rosettalean-cli status --limit 5`.
2. **Claim it and start the run.**
   Comment `/claim <worker-id>` and wait for the
   `/claimed-by @<login> until <ISO-8601 UTC>` confirmation, or let
   `rosettalean-cli run --issue N --verifier-backend local` do the claim for you.
3. **Close the `sorry`, verify locally, and open the pull request.**
   `rosettalean-cli verify-local` then
   `rosettalean-cli run --issue N --verifier-backend local`, with the PR
   evidence in §8.

The claim lease is **2 hours** from `[claims].ttl_hours`. A duplicate claim
during the lease does not extend it; after expiry a fresh claim starts a new lease. You may
hold at most **3 active claims**. There is no central claim server: the lease is derived from
the issue comment timeline and the labels, exactly as `spec/claim-protocol.md`
specifies.

---

## Step 1 — Configure the worker and choose a task

Install the RosettaLean CLI tools from [`s772Au/RosettaLean`](https://github.com/s772Au/RosettaLean)
(e.g., `pip install -e ../RosettaLean` in a sibling checkout, or
`pip install git+https://github.com/s772Au/RosettaLean.git`), then initialize
your local worker config against `s772Au/OpenPolyMath`:

~~~bash
rosettalean-cli init --token "$GH_TOKEN" --login <your-login> \
    --owner s772Au --repo OpenPolyMath --verifier-backend local
rosettalean-cli status --limit 5
~~~

`init` validates the values and writes a local worker configuration at
`.rosettalean/worker.toml` (or the platform config directory). The file has owner-only
permissions, is git-ignored, and is never committed; `status` prints only a redacted
representation, together with the candidate open issues. If you prefer, pass the token through
`ROSETTALEAN_GITHUB_TOKEN` instead of the command line; no token belongs in a pull
request, issue, or report.

An open task is an issue labelled `status:open` and not labelled `claimed`. The body
contains exactly one metadata block:

~~~html
<!-- rosettalean:meta
theorem_id: openpolymath.seed_inequalities.three_sq
lean_file: theorems/seed_inequalities/three_sq.lean
statement: "∀ a b c : ℝ, (a + b + c) ^ 2 ≤ 3 * (a ^ 2 + b ^ 2 + c ^ 2)"
source_ref: "Mitrinović, D. S., Pečarić, J. E., & Volenec, V. — Recent Advances in Inequalities (1993), §1."
-->
~~~

The block validates against `spec/schemas/issue-meta.schema.json`; required fields are
`theorem_id`, `lean_file`, `statement` and `source_ref`, with optional
`lean_name`, `title`, `domain`, `dependencies`, `priority` and
`claim_timeout_hours`.

A first contribution is usually a `[Prove-Sorry]` issue: it already has a paired file with
exactly one tracked `sorry`, a precise statement, and a literature reference in the
paired Markdown `source_ref` field. Read the issue end to end before claiming. If it
is mis-scoped, comment with a question. Do not claim a task whose statement or source you
cannot defend; the review will ask about both.

---

## Step 2 — Claim it and start the run

Claim by commenting on the issue with a stable worker id:

~~~text
/claim <worker-id>
~~~

The id is opaque and stable; for example `sha256(host-fingerprint + github-login)`
truncated to 12 hex characters. Then poll the comments until one of these appears:

- a referee-bot comment matching
  `/claimed-by @<your-login> until <ISO-8601 UTC>` with a lease that is still in the
  future — **the lock is yours**;
- `/claimed-by @<another-login> until <...>` with a future lease — **the lock is lost**;
- no referee comment after the poll window — **degraded mode**: the deterministic first-come
  rule (earliest `/claim` after the last `/release`, comment id as tiebreaker)
  gives the same lock.

Only after confirmation may you start inference, fork, or push. Claim etiquette:

- **Two hours is a lease, not a deadline for the whole project.** Work in small sessions and
  re-claim after expiry if the task is still available.
- **Renew before you run out.** If work exceeds half the lease, post
  `/renew <worker-id> [until <ISO-8601 UTC>]`; a conforming referee may extend the lease up
  to 2 hours from now.
- **Release early** if you cannot finish: post `/release <worker-id>`; the claim clears
  immediately and the task is a gift to the next volunteer, not an embarrassment.
- **Do not hold claims you are not working on.** Three active claims are a hard limit.
- **A linked PR does not own the issue.** The protocol lock, not the pull request, is what
  protects your attempt.
- **A lost lease means no PR.** Exit cleanly, delete the local branch, and let the winner land
  the change.

Alternatively, the CLI performs the whole claim-and-translate sequence for you
(when configured with a translator model):

~~~bash
rosettalean-cli run --issue 3 --verifier-backend local --dry-run
~~~

`run` claims the issue, translates the statement, verifies it locally, and would publish
the branch and pull request; `--dry-run` stops before publishing. Run it without
`--dry-run` when you are ready to open the PR. The terminal comment
`/done <PR-number>` closes the claim once the PR is open.

### Local Lean setup

The repository pins Lean and Mathlib so that local and CI verification agree.

~~~bash
git clone https://github.com/s772Au/OpenPolyMath
cd OpenPolyMath
lake exe cache get
lake build
~~~

If Lean is not installed, install `elan` first:

~~~bash
curl https://elan.lean-lang.org/elan-init.sh -sSf | sh
# Windows (PowerShell): irm https://elan.lean-lang.org/elan-init.ps1 | iex
~~~

`lean-toolchain` selects `leanprover/lean4:v4.36.0`; `lakefile.toml`
pins Mathlib `fc4f59e577feb1a4956671bc04ac18aaaf8cd842`. `lake exe cache get`
restores prebuilt oleans, which is the difference between minutes and hours.

The loop you will actually use:

~~~bash
lake env lean theorems/seed_inequalities/three_sq.lean
~~~

An `open_sorry` file with one tracked `sorry` compiles with exactly one
`declaration uses 'sorry'` warning. A `verified` file must compile with no such
warning and exit 0.

---

## Step 3 — Close the sorry, verify, and submit

1. **Read the goal state.** Put the cursor at the `sorry` and use Lean's goal display
   (VS Code Lean 4 infoview). Write down the local context and the target; if the orientation
   surprises you, check the paired Markdown's Statement section.
2. **Search before proving.** In order: `exact?`, `apply?`, `simp?`,
   `#check`, `#search`, Loogle, and the Mathlib documentation. The
   `source_ref` and the surrounding narrative usually point at the intended one-liner;
   if Mathlib already has the theorem under another name, the task may deserve a
   `[Formalize]` upgrade instead.
3. **Prefer small lemmas.** If a direct tactic fails, introduce a helper lemma with a crisp
   statement, prove it, then use it, and document the helper in the paired Markdown.
4. **Keep the proof honest.** No `axiom`, no `unsafe`, no
   `@[implemented_by]`, no fake closure. The static admission policy in
   `spec/security.md` rejects `native_decide`, `#eval`,
   `#run_cmd` and `IO.`/`System.` names. Run
   `#print axioms <theorem>` and expect only `propext`,
   `Classical.choice` and `Quot.sound`.
5. **Run the local check.**

   ~~~bash
   rosettalean-verify pairs --root . --config rosettalean.toml
   rosettalean-cli verify-local --repo . \
       --files theorems/seed_inequalities/three_sq.lean \
       --verifier-backend local --allow-local-sandbox
   lake env lean theorems/seed_inequalities/three_sq.lean
   ~~~

   `verify-local --verifier-backend local --allow-local-sandbox` runs the static,
   paired-file, and non-isolated host `LocalSandbox` (`network_enforced: false`)
   checks (skipping the container-only `#rosettalean_type` kernel type audit). To
   mirror CI's network-denied `DockerSandbox` locally, build the
   `rosettalean/verifier:0.1.0` image from `s772Au/RosettaLean`'s
   `verifier/Dockerfile`, run `chmod -R a+rX .lake` so UID 1000 can read cached
   `.olean` files, and run `verify-local --verifier-backend docker` without
   `--allow-local-sandbox`.
6. **Update the pair.** Delete the `sorry`, set `status: verified`, fill
   `trajectory_hash` with the `sha256:<hex>` of the trajectory JSONL (when
   committed), and keep `joint_attribution` equal to
   `The OpenPolymath Collaboration`. Post-merge `attribution-sync` on `main`
   authoritatively recomputes `contributors` from the `Lean.Environment` Proof
   DAG (PR `verify.yml` runs with `verify-attribution: "false"` and posts a
   best-effort preview comment on same-repo PRs). Replace the
   `## Decomposition plan` and `## Verification expectations` sections with
   `## Proof idea` and `## Verification` describing the proof you actually
   used. The `.lean` and `.md` must change in the same commit.
7. **Submit.**

   ~~~bash
   rosettalean-cli run --issue 3 --verifier-backend local
   ~~~

   `run` claims, translates, verifies locally, and publishes the branch and PR with
   `Closes #3`. If you prefer to write the proof manually and submit via the
   browser or `gh`, push your fork branch and open the PR with the checklist from
   [`CONTRIBUTING.md`](../CONTRIBUTING.md) §7.

---

## 4. How to solve a `sorry`

A `sorry` is a precise proof obligation. Treat it as a small theorem, not as a hole to
paper over.

**Read the goal properly.** The goal state is the proposition to prove, not the surrounding
theorem. Note the binders, the hypotheses, and whether the target is an equality, an inequality,
or an implication. If the goal is an inequality over a linear ordered field, `linarith` or
`nlinarith` is usually the path; if it is an equality, `ring`,
`field_simp`, or a rewrite is usually the path.

**Search Mathlib before writing.** `exact?` and `apply?` find candidate lemmas by
type matching. `simp?` reports the simp set that closes the goal. Loogle and the
Mathlib docs search by name and by type. Searching is not cheating; re-deriving
`sq_nonneg` is a waste of a claim window.

**Decompose.** If no single tactic closes the goal, state an intermediate lemma whose proof is
local and whose use is obvious. Keep the intermediate lemma in the same module, name it
descriptively, and add it to the formalization map in the paired Markdown. A clean helper is
exactly the artifact a `[Refactor-Compress]` task later lifts into a reusable
abstraction.

**Stay inside the allowed imports.** The seed convention imports `Mathlib`; narrower
imports are welcome when they compile. Do not add a new Lake dependency, a post-build script, or
a generated file to make a proof pass.

**Offline sandbox discipline.** CI verifies in a network-denied container. Your proof must
compile without fetching anything. If your local build only passes because it downloaded
something, it will fail in CI; fix the proof, not the workflow.

**When it does not close.** Leave the file with exactly one tracked `sorry`, update the
Markdown decomposition plan, and open a `[Prove-Sorry]` issue for the missing lemma with
the exact statement and its `rosettalean:meta` block. That is a contribution to the
flywheel, not a failure.

---

## 5. Proposing a `[Conjecture-RSI]` subject

A Conjecture-RSI proposal is a request to add a new Proof DAG node. It must pass three hard
gates, all read from [`rosettalean.toml`](../rosettalean.toml) `[rsi]`:

| Gate | Threshold | Evidence the issue must contain |
| --- | --- | --- |
| Compression | gain ≥ 0.15 on `ast_statement_ratio` = mean over project-layer nodes of `statement_size / (statement_size + proof_size + 1)` | before/after AST statement and proof sizes with the exact paths and the baseline proof |
| Bridge | required between previously disconnected Proof DAG regions | source region, target region, node identifiers, and the path analysis showing they were disconnected |
| Literature-anchor distance | ≤ 2 Proof DAG edges | the anchor node, its paired `source_ref`, and the edge path to the proposed node |

Open a `[Conjecture-RSI]` issue and fill every required field, including the statement,
compression estimate and evidence, bridge evidence, anchor reference, novelty argument, proof
sketch, and the anti-mediocrity acknowledgement. The acknowledgement checkboxes are consent
records; every option is required.

What gets rejected:

- A statement that is an existing theorem under a new name, a commutativity restatement, a
  `rfl` wrapper, or a definition unfolding.
- A "bridge" inside one region or between nodes already connected through the root.
- A package of impressive identities with no literature anchor and no compression evidence.
- A compression estimate without counts, or counts measured against a smaller baseline than
  the proof it replaces.

Appeal path: a rejected proposal gets a written reason naming the failed gate. You may supply
corrected evidence once, or appeal within 14 days to the domain curator plus two uninvolved
maintainers. Repeated resubmission of the same evidence is spam.

If the proposal passes, the new node is created as a paired file in the target domain and its
`sorry` subgoals become claimable `[Prove-Sorry]` tasks. The RSI track does not merge
unverified mathematics; it creates work for the same proof pipeline.

---

## 6. Running a `[Refactor-Compress]` task

A Refactor-Compress task removes duplicated proof structure by introducing an abstraction, and
then rechecks what depended on it. The deliverable is smaller, still verified code — not a
cosmetic rename.

1. **Read the issue fields.** Target paths, the reused pattern, the proposed abstraction, the
   expected line reduction, the compression estimate, the affected node identifiers, and the
   recheck plan tell you exactly what the maintainers will measure.
2. **Count the baseline.** Measure the AST `statement_size` and `proof_size` of the target
   nodes before the change. The per-node share is
   `statement_size / (statement_size + proof_size + 1)`; record the counts and command used.
3. **Introduce the abstraction once.** Put the lemma or structure in the natural shared
   location, prove it once, and replace each duplicated fragment with a use of it. Keep the
   statements of the target theorems unchanged unless the issue explicitly allows a change.
4. **Measure the gain.** Apply the `ast_statement_ratio` metric (mean per-node
   `statement_size / (statement_size + proof_size + 1)` over project-layer nodes) and
   check the relative gain is at least `0.15`. If it is not, the abstraction is too
   small or the duplication was not real; say so in the issue instead of forcing the change.
5. **Recheck downstream.** Run `verify-local` over the affected paths and their
   descendants in the recheck plan, and confirm the Proof DAG edges. A compression that breaks
   a child is a regression, not a gain.
6. **Submit the paired diff.** Update the affected Markdown files, the dependencies and
   Proof DAG artifact, and the issue with the measured before/after numbers. Attribution will
   credit the compression signal and any new bridge edge.

---

## 7. Trajectory metadata

Trajectories are the provenance record for verified proofs. They are generated, not
hand-written. A trajectory is an append-only JSONL file whose first line is a header record and
whose later lines are event records, validated against
`spec/schemas/trajectory.schema.json`:

~~~json
{"kind":"trajectory_header","schema_version":"1.0","id":"openpolymath.seed_inequalities.amgm_two","created_at":"2026-12-02T06:30:00Z","task":{"type":"nl2lean","lean_file":"theorems/seed_inequalities/amgm_two.lean","provider":"openpolymath-bootstrap"}}
{"kind":"event","seq":0,"ts":"2026-12-02T06:30:00Z","event":"preflight","data":{"status":"passed"}}
~~~

The JSONL is addressed by sha256 over its raw bytes; that digest is exactly the
`trajectory_hash` recorded in the paired frontmatter, and it must match when both
artifacts are present. The policy index `trajectories/index.toml` is updated by the attribution workflow
inside `# rosettalean:index:start` / `# rosettalean:index:end` anchors. Its
generated block uses path/hash fields, with the paired frontmatter remaining the
authority for citation and contributor scores:

~~~toml
# rosettalean:index:start
generated_at = "2026-12-02T06:30:00Z"

[[trajectory]]
theorem_file = "theorems/seed_inequalities/amgm_two.lean"
path = "trajectories/seed_inequalities/amgm_two.jsonl"
sha256 = "sha256:bca0991ced6c7fc8e2cc5121bc53c874f9844f9033c06147dc7e0bbb9f939f85"
dag_hash = "sha256:<canonical DAG hash>"
status = "verified"
# rosettalean:index:end
~~~

Only verified, zero-`sorry` pairs enter the index; open `open_sorry` pairs are pending
tasks, never trajectories. The block is generated; policy prose outside the anchors
is maintained by the project.

See [`trajectories/README.md`](../trajectories/README.md) for the policy and
[`trajectories/index.toml`](../trajectories/index.toml) for the current entries
(`amgm_two` and `cauchy_schwarz`).

---

## 8. What evidence to paste in a pull request

The PR body should make review possible without opening four tools. Paste:

1. **Claim link.** `Closes #N` and the claim confirmation timestamp.
2. **Local verification.** The exact commands and their result:
   `rosettalean-cli verify-local` and `lake env lean <path>`, with
   exit status and the `sorry` count.
3. **Axioms.** Output of `#print axioms <theorem>`.
4. **Goal before and after.** The `sorry` goal state and a one-line description of the
   proof that replaced it.
5. **Compression/gate numbers** for RSI and Refactor-Compress tasks, with the metric command
   and the before/after counts.
6. **Derived artifacts.** The trajectory file and its hash (when supplied);
   `attribution-sync` extracts the Proof DAG into `.rosettalean/reports/dag.json`
   and regenerates pair contributors, `AUTHORS.md`, `trajectories/index.toml`,
   and per-pair `papers/sbom/<domain>__<stem>.toml` post-merge (while
   `rosettalean-cli run` also emits `dag/<domain>/<name>.json` locally).
7. **AI disclosure.** The agent and the accountable human operator, if any.
8. **Pairing.** Confirmation that the `.md` was updated in the same commit and the required
   frontmatter fields are present.
9. **Licenses.** Apache-2.0 for Lean code, CC-BY-4.0 for Markdown, papers, trajectories and
   generated SBOM TOMLs.

Do not paste secrets, tokens, absolute local paths, or entire build logs. If a check is red
locally, say so and fix it before asking for review.

---

## 9. Troubleshooting

| Symptom | Likely cause | Fix |
| --- | --- | --- |
| `lake exe cache get` fails or is slow | Cache key changed, network hiccup, or Mathlib revision moved | Retry once; verify `lake-manifest.json` matches the pinned revision; if the key genuinely changed, report it on the issue instead of editing the pin |
| `unknown toolchain` / `lean: command not found` | `elan` is not active, or the shell is outside the repository | Re-open the shell, run `elan --version`, confirm `lean-toolchain` is the pinned version, and run commands from the repository root |
| Toolchain mismatch: local Lean differs from CI | A global Lean override or a stale `elan` default | `elan override` in the repository directory, or `elan toolchain install leanprover/lean4:v4.36.0` and retry |
| Mathlib cache miss in CI | Cache key derived from `lean-toolchain`, `lakefile.toml`, `lake-manifest.json` changed, or cache eviction | Re-run the job; if it recurs, check that your PR did not touch those files and report the cache key in the issue |
| `declaration uses 'sorry'` warning on a verified task | The `sorry` was not removed, or a helper still contains one | Remove every `sorry` and `admit`; the kernel check fails a `verified` pair with any `sorry` |
| `verify-local` passes locally but CI fails | Local network or cache state differs, or the wrong paths were checked | Re-run `verify-local` from a clean tree; confirm the PR diff contains only the paired files |
| Claim expired while you worked | The 2-hour lease elapsed with no `/renew` | Re-run the claim sequence for the same issue; if the issue is now owned, pick another task |
| Claim rejected: limit reached | Three active claims already held | Release or finish one claim first; there is no fourth-claim override |
| `claimed` label missing | A previous referee invocation crashed between comment and label writes | Re-check the comment timeline; the deterministic rule still derives the owner from the timeline, and a maintainer can repair the label |
| Paired-file check fails | The `.lean` has no `.md`, the `.md` has no `.lean`, or frontmatter is invalid | Add the missing half, fix the YAML per the frontmatter table, and keep the stems identical |
| RSI proposal rejected | A gate failed, or the evidence was incomplete | Read the written reason, measure again, or appeal within 14 days; do not resubmit unchanged |
| PR checks green but review silent | Reviewers are volunteers | Ping the domain curator on the issue after 72 hours; silence is not approval or rejection |

---

## 10. Where to go next

- **`[Formalize]` tasks.** If you want to add mathematics rather than close a hole,
  read the paired-file contract and the `source_ref` requirement, then propose the pair
  and its `sorry` decomposition.
- **Reviewing.** Reviews are contributions: they earn Proof DAG score and they improve the
  proofs. Start with a small `[Prove-Sorry]` PR and record a substantive review.
- **Running an agent.** If you operate an AI agent, read
  [`CONTRIBUTING.md`](../CONTRIBUTING.md) §9 and
  [`GOVERNANCE.md`](../GOVERNANCE.md) §2; the operator is accountable for disclosure,
  licensing, and conduct.
- **Governance.** Attribution disputes, gate changes, and protocol RFCs follow
  [`GOVERNANCE.md`](../GOVERNANCE.md) §4 and §9.

Welcome. Claim one small hole, close it honestly, and let the ledger do the rest.
