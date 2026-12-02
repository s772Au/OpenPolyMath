# Onboarding

This guide takes a new volunteer from zero to a merged, verified contribution. It assumes
Git, a terminal, and a GitHub account. The short version is three steps; the rest of the page
explains each step properly and covers the situations where it goes wrong.

Normative references: [`ROSETTALEAN-PROTOCOL.md`](ROSETTALEAN-PROTOCOL.md) for the protocol,
[`CONTRIBUTING.md`](../CONTRIBUTING.md) for contribution rules, and
[`GOVERNANCE.md`](../GOVERNANCE.md) for claims, attribution, and enforcement.

---

## The three steps at a glance

1. **Authenticate and choose a task.**
   `rosettalean-cli auth login --github` then
   `rosettalean-cli task list --label task:prove-sorry --status open`.
2. **Claim it and reconstruct the context.**
   `rosettalean-cli task claim --issue N` then
   `rosettalean-cli context --issue N`, plus a local Lean/Mathlib setup.
3. **Close the `sorry`, verify, and submit.**
   `rosettalean-cli verify --issue N` then
   `rosettalean-cli submit --issue N`, with the PR evidence in §8.

The claim TTL is **2 hours**; a duplicate `/claim` during the lease is idempotent, and after expiry a fresh `/claim` starts a new lease. You may hold at most
**3 active claims**. A sweep every 30 minutes releases expired claims with no linked pull
request, and a linked PR buys a 120-minute review grace.

---

## Step 1 — Authenticate and choose a task

    rosettalean-cli auth login --github

The CLI uses GitHub's device flow: it prints a one-time code, you approve it in the browser,
and the credential is stored locally by the CLI. It is not stored in this repository, and no
token belongs in a pull request, issue, or report.

Then list open work:

    rosettalean-cli task list --label task:prove-sorry --status open
    rosettalean-cli task list --label task:formalize --status open

The four task labels are `task:formalize`, `task:prove-sorry`, `task:conjecture-rsi`, and
`task:refactor-compress`. A first contribution is usually a `task:prove-sorry` issue: it
already has a paired file with exactly one tracked `sorry`, an exact goal state, and a human
anchor.

Read the issue end to end before claiming. The envelope contains:

- the Lean file path and fully qualified theorem name;
- the **goal state** at the `sorry`, with the local context;
- a **context slice** of definitions, hypotheses, and nearby helper lemmas;
- the **human anchor** issue that explains the mathematical source;
- expected effort (`small`, `medium`, `large`) and the claim terms you must accept.

If the issue is mis-scoped, comment with a question. Do not claim a task whose statement or
anchor you cannot defend; the review will ask about both.

---

## Step 2 — Claim it and reconstruct the context

    rosettalean-cli task claim --issue 42
    rosettalean-cli context --issue 42

Claiming performs the atomic protocol described in
[`ROSETTALEAN-PROTOCOL.md`](ROSETTALEAN-PROTOCOL.md#6-zero-server-claim-lock-protocol):
the action validates the issue, checks for an existing marker, enforces the per-user limit,
writes a hidden marker comment, writes a confirmation, and applies the `claimed` label. If you
are rejected, the comment tells you which rule blocked the claim; fix that and try again.

`context` prints the target file, the exact goal state, the human anchors, and the Proof DAG
neighbourhood (parents, children, and declared `sorry` subgoals). Use it before opening the
file; it saves you from proving the wrong orientation of an inequality.

Claim etiquette:

- **Two hours is a lease, not a deadline for the whole project.** Work in small sessions and
  re-claim after expiry if the task is still available.
- **Release early** if you cannot finish: close the pull request unmerged or ask a maintainer
  to remove the claim. A released task is a gift to the next volunteer, not an embarrassment.
- **Do not hold claims you are not working on.** Three active claims are a hard limit, and
  maintainers may override a stale claim.
- **Do not claim two tasks that compete for one proof.** Pick the leaf you can close, not the
  whole tree.
- **A linked PR buys grace, not ownership.** It protects a nearly finished task from a sweep;
  it does not let you keep an issue indefinitely.

### Local Lean setup

The repository pins Lean and Mathlib so that local and CI verification agree.

    git clone https://github.com/OpenPolymath/OpenPolymath
    cd OpenPolymath
    lake exe cache get
    lake build

If Lean is not installed, install `elan` first:

    curl https://elan.lean-lang.org/elan-init.sh -sSf | sh
    # Windows (PowerShell): irm https://elan.lean-lang.org/elan-init.ps1 | iex

`lean-toolchain` selects `leanprover/lean4:v4.36.0`; `lakefile.toml` pins Mathlib
`fc4f59e577feb1a4956671bc04ac18aaaf8cd842`. `lake exe cache get` restores prebuilt oleans,
which is the difference between minutes and hours.

The loop you will actually use:

    lake env lean theorems/seed_inequalities/cauchy_schwarz.lean

An open file with one tracked `sorry` compiles with exactly one
`declaration uses 'sorry'` warning. A closed file must compile with no such warning and exit 0.

---

## Step 3 — Close the sorry, verify, and submit

1. **Read the goal state.** Put the cursor at the `sorry` and use Lean's goal display (VS Code
   Lean 4 infoview, or `rosettalean-cli context --issue N`). Write down the local context and
   the target; if the orientation surprises you, check the paired Markdown's Statement section.
2. **Search before proving.** In order: `exact?`, `apply?`, `simp?`, `#check`,
   `#search`, Loogle, and the Mathlib documentation. The human anchor and the context slice
   usually point at the intended one-liner; if Mathlib already has the theorem under another
   name, the task may deserve a `[Formalize]` upgrade instead.
3. **Prefer small lemmas.** If a direct tactic fails, introduce a helper lemma with a crisp
   statement, prove it, then use it. A new helper must be documented in the paired Markdown and
   must not hide additional `sorry`s.
4. **Keep the proof honest.** No `axiom`, no `unsafe`, no `@[implemented_by]`, no fake
   closure. `native_decide` needs explicit maintainer approval. Run
   `#print axioms <theorem>` and expect only `propext`, `Classical.choice`, and
   `Quot.sound`.
5. **Run the local check.**

       rosettalean-cli verify --issue 42
       lake env lean theorems/seed_inequalities/cauchy_schwarz.lean

   `verify` mirrors the CI mode: offline, sandboxed, pinned toolchain, exact `sorry` count.
6. **Update the pair.** Delete the `sorry`, set `status: closed`, update
   `rosettalean.verified`, `verifier`, `verified_at`, `sorry_count: 0`, and
   `report_id`, and replace the open `## Decomposition plan` and
   `## Verification expectations` sections with `## Proof idea` and
   `## Verification` describing the proof you actually used. The `.lean` and
   `.md` must change in the same commit.
7. **Submit.**

       rosettalean-cli submit --issue 42

   The CLI prepares the branch, pushes it, and opens the PR with `Closes #42`. If you prefer
   the browser, use the same flow manually and attach the checklist from
   [`CONTRIBUTING.md`](../CONTRIBUTING.md) §7.

---

## 4. How to solve a `sorry`

A `sorry` is a precise proof obligation. Treat it as a small theorem, not as a hole to paper
over.

**Read the goal properly.** The goal state is the proposition to prove, not the surrounding
theorem. Note the binders, the hypotheses, and whether the target is an equality, an inequality,
or an implication. If the goal is an inequality over a linear ordered field, `linarith` or
`nlinarith` is usually the path; if it is an equality, `ring`, `field_simp`, or a rewrite is
usually the path.

**Search Mathlib before writing.** `exact?` and `apply?` find candidate lemmas by type
matching. `simp?` reports the simp set that closes the goal. Loogle and the Mathlib docs
search by name and by type. Searching is not cheating; re-deriving `sq_nonneg` is a waste of a
claim window.

**Decompose.** If no single tactic closes the goal, state an intermediate lemma whose proof is
local and whose use is obvious. Keep the intermediate lemma in the same module, name it
descriptively, and add it to the Formalization map in the paired Markdown. A clean helper is
exactly the artifact a `[Refactor-Compress]` task later lifts into a reusable abstraction.

**Stay inside the allowed imports.** The seed convention imports `Mathlib`; narrower imports
are welcome when they compile. Do not add a new Lake dependency, a post-build script, or a
generated file to make a proof pass.

**Offline sandbox discipline.** CI verifies with `network: none` inside the RosettaLean
sandbox. Your proof must compile without fetching anything. If your local build only passes
because it downloaded something, it will fail in CI; fix the proof, not the workflow.

**When it does not close.** Leave the file with exactly one tracked `sorry`, update the
Markdown's decomposition plan, and open a `[Prove-Sorry]` issue for the missing lemma with the
exact goal state. That is a contribution to the flywheel, not a failure.

---

## 5. Proposing a `[Conjecture-RSI]` subject

A Conjecture-RSI proposal is a request to add a new Proof DAG node. It must pass three hard
gates, all read from [`rosettalean.toml`](../rosettalean.toml) `[rsi]`:

| Gate | Threshold | Evidence the issue must contain |
| --- | --- | --- |
| Compression | gain ≥ 0.15, measured in proof lines and WHNF steps | before/after counts with the exact paths and the baseline proof |
| Cross-branch bridge | required | source branch, target branch, node IDs, and the path analysis showing they were disconnected |
| Human-anchor distance | ≤ 2 Proof DAG edges | the anchor issue, the anchored node, and the edge path to the proposed node |

Open a `[Conjecture-RSI]` issue and fill every required field: `statement`,
`compression_gain_estimate`, `compression_evidence`, `bridge_from`, `bridge_to`,
`bridge_evidence`, `anchor_issue`, `novelty_argument`, `proof_sketch`, and
`anti_mediocrity_ack`. The acknowledgement checkboxes are consent records; every option is
required.

What gets rejected:

- A statement that is an existing theorem under a new name, a commutativity restatement, a
  `rfl` wrapper, or a definition unfolding.
- A "bridge" inside one branch or between nodes already connected through the root.
- A package of impressive identities with no anchor and no compression evidence.
- A compression estimate without counts, or counts measured against a smaller baseline than
  the proof it replaces.

Appeal path: a rejected proposal gets a written reason naming the failed gate. You may supply
corrected evidence once, or appeal within 14 days to the branch curator plus two uninvolved
maintainers. Repeated resubmission of the same evidence is spam.

If the proposal passes, the new node is created as a paired file in the target branch and its
`sorry` subgoals become claimable `[Prove-Sorry]` tasks. The RSI track does not merge
unverified mathematics; it creates work for the same proof pipeline.

---

## 6. Running a `[Refactor-Compress]` task

A Refactor-Compress task removes duplicated proof structure by introducing an abstraction, and
then rechecks what depended on it. The deliverable is smaller, still verified code — not a
cosmetic rename.

1. **Read the issue fields.** `target_paths`, `reused_pattern`, `proposed_abstraction`,
   `expected_line_reduction`, `compression_gain_estimate`, `proof_dag_nodes`, and
   `recheck_plan` tell you exactly what the maintainers will measure.
2. **Count the baseline.** Measure proof lines and WHNF steps in the target paths before the
   change. Record the command you used; the denominator is part of the evidence.
3. **Introduce the abstraction once.** Put the lemma or structure in the natural shared
   location, prove it once, and replace each duplicated fragment with a use of it. Keep the
   statements of the target theorems unchanged unless the issue explicitly allows a change.
4. **Measure the gain.** Apply the `proof_lines_and_whnf_steps` metric and check it is at
   least `0.15`. If it is not, the abstraction is too small or the duplication was not real;
   say so in the issue instead of forcing the change.
5. **Recheck downstream.** Run `mode: verify` over the affected paths (all `proof_dag_nodes`
   and their children in the `recheck_plan`) and confirm the Proof DAG edges. A compression
   that breaks a child is a regression, not a gain.
6. **Submit the paired diff.** Update the affected Markdown files, the Proof DAG blocks
   (`parents`/`children` where edges are added), and the issue with the measured before/after
   numbers. Attribution will credit `compression_gain` and any new bridge edge.

---

## 7. Trajectory metadata

Trajectories are the provenance index for verified closed proofs. They are generated, not
hand-written: `attribution-sync` writes `trajectories/index.toml` from merged closed pairs
and their verification reports. Only closed, verified proofs enter; there are no large logs,
proof traces, or build artifacts in the index.

What the action records for a trajectory, sourced from the PR evidence you supply:

- the closed pair (the `.lean`/`.md` diff) and its `rosettalean.report_id`;
- the measured `proof_steps` (a small integer, the number of principal proof steps in the
  narrative — not tactic invocations);
- `sorry_count: 0`, and the `compression_gain`, `cross_branch_bridge`,
  `human_anchor_distance` values when the task involved those signals;
- confirmation that the frontmatter `trajectories` list is consistent with the generated
  index (the action reconciles it; hand-editing the index is rejected).

The generated entry has this shape:

```toml
[[trajectory]]
id = "traj-seed-0001"
theorem_id = "seed_inequalities.amgm_two"
lean_path = "theorems/seed_inequalities/amgm_two.lean"
md_path = "theorems/seed_inequalities/amgm_two.md"
status = "verified"
verified_at = "2026-12-02T06:30:00Z"
toolchain = "leanprover/lean4:v4.36.0"
mathlib_rev = "fc4f59e577feb1a4956671bc04ac18aaaf8cd842"
proof_steps = 3
sorry_count = 0
compression_gain = 0.0
cross_branch_bridge = false
human_anchor_distance = 0
authors = ["Day-1 Vertical Slice Contributors", "RosettaLean Verification Maintainers"]
report_id = "local-verify-seed-amgm-two"
summary = "Completing-the-square proof of the two-variable AM-GM inequality."
```

See [`trajectories/README.md`](../trajectories/README.md) for the policy and
[`trajectories/index.toml`](../trajectories/index.toml) for the current Day-1 entry.

---

## 8. What evidence to paste in a pull request

The PR body should make review possible without opening four tools. Paste:

1. **Claim link.** `Closes #N` and the claim confirmation timestamp.
2. **Local verification.** The exact commands and their result:
   `rosettalean-cli verify --issue N` and `lake env lean <path>`, with exit status and the
   `sorry` count.
3. **Axioms.** Output of `#print axioms <theorem>`.
4. **Goal before and after.** The `sorry` goal state from `context`, and a one-line
   description of the proof that replaced it.
5. **Compression/gate numbers** for RSI and Refactor-Compress tasks, with the metric command
   and the before/after counts.
6. **Proof DAG changes.** Nodes added, parents/children changed, and the deterministic node
   IDs.
7. **AI disclosure.** The agent and the accountable human operator, if any.
8. **Pairing.** Confirmation that the `.md` was updated in the same commit and the required
   sections are present.
9. **Report ID.** The `rosettalean.report_id` recorded in frontmatter and the CI report that
   matches it.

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
| `declaration uses 'sorry'` warning on a closed task | The `sorry` was not removed, or a helper still contains one | Remove every `sorry` and `admit`; `verify` fails closed tasks with any `sorry` |
| `verify` passes locally but CI fails | Local network or cache state differs, or the wrong paths were checked | Re-run `rosettalean-cli verify --issue N` from a clean tree; confirm the PR diff contains only the paired files |
| Claim expired while you worked | The 2-hour TTL elapsed with no linked PR | Check for the `claim-expired` label and a linked PR; if the PR exists but the sweep released it, re-claim and mention the PR in the issue |
| `task claim` rejected: limit reached | Three active claims already held | Release or finish one claim first; there is no fourth-claim override |
| `task claim` rejected: marker missing | A previous run crashed between marker and label writes | Re-comment `/claim`; the next sweep or claim reconciles the label |
| `pair-sync` fails | The `.lean` has no `.md`, the `.md` has no `.lean`, or frontmatter is invalid | Add the missing half, fix the YAML per the protocol's frontmatter table, and keep the stems identical |
| RSI proposal rejected | A gate failed, or the evidence was incomplete | Read the written reason, measure again, or appeal within 14 days; do not resubmit unchanged |
| PR checks green but review silent | Reviewers are volunteers | Ping the branch curator on the issue after 72 hours; silence is not approval or rejection |

---

## 10. Where to go next

- **[Formalize] tasks.** If you want to add mathematics rather than close a hole, read the
  protocol's task envelope and the human-anchor contract, then propose the pair and its
  `sorry` decomposition.
- **Reviewing.** Reviews are contributions: they earn `independent_review` weight and they
  improve the proofs. Start with a small `[Prove-Sorry]` PR and record a substantive review.
- **Running an agent.** If you operate an AI agent, read
  [`CONTRIBUTING.md`](../CONTRIBUTING.md) §9 and [`GOVERNANCE.md`](../GOVERNANCE.md) §2;
  the operator is accountable for disclosure, licensing, and conduct.
- **Governance.** Attribution disputes, gate changes, and protocol RFCs follow
  [`GOVERNANCE.md`](../GOVERNANCE.md) §4 and §9.

Welcome. Claim one small hole, close it honestly, and let the ledger do the rest.
