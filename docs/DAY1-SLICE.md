# Day-1 Vertical Slice

**Status:** demonstration slice, 2026-12-02. **Scope:** documentation of the seed state,
not a claim of new mathematics.

The Day-1 vertical slice is the smallest complete run of the OpenPolymath protocol: four
paired seed theorems, one closed and three deliberately open, a four-node Proof DAG, six seed
task fixtures, and the generated accounting artifacts that make the state auditable. It exists
to prove that the whole loop works end to end before the repository scales to larger branches.

> **What this is not.** The slice adds no new mathematical result. Every statement is a
> well-known inequality, restated verbatim in the paired theorem files. The open nodes are
> pending tasks, not results, and their `sorry` clauses are tracked debt, not claims. A report
> may list them only as pending work.

---

## 1. The four paired seed files

Each theorem is a pair: a `.lean` source and a same-stem `.md` with `openpolymath/v1`
frontmatter. The pair contract is normative in
[`ROSETTALEAN-PROTOCOL.md`](ROSETTALEAN-PROTOCOL.md#4-paired-theorem-contract-frontmatter-and-sorry-policy).

| Pair | Lean declarations | Status | `sorry` | Proof DAG node | Report ID |
| --- | --- | --- | ---: | --- | --- |
| [`amgm_two.lean`](../theorems/seed_inequalities/amgm_two.lean) / [`.md`](../theorems/seed_inequalities/amgm_two.md) | `sq_add_sq_sub_two_mul` (lemma), `two_mul_mul_le_sq_add_sq` (theorem), `sq_add_sq_ge_two_mul_mul` (theorem) | **closed** | 0 | `node:bb504201ea31` | `local-verify-seed-amgm-two` |
| [`cauchy_schwarz.lean`](../theorems/seed_inequalities/cauchy_schwarz.lean) / [`.md`](../theorems/seed_inequalities/cauchy_schwarz.md) | `cauchy_schwarz_two` (theorem, open target) | open | 1 | `node:26ec064b9a4e` | `local-verify-seed-cauchy-schwarz` |
| [`three_sq.lean`](../theorems/seed_inequalities/three_sq.lean) / [`.md`](../theorems/seed_inequalities/three_sq.md) | `three_sq_inequality` (theorem, open target) | open | 1 | `node:ab0b60eab175` | `local-verify-seed-three-sq` |
| [`reciprocal_sum.lean`](../theorems/seed_inequalities/reciprocal_sum.lean) / [`.md`](../theorems/seed_inequalities/reciprocal_sum.md) | `reciprocal_sum_three` (theorem, open target) | open | 1 | `node:becc8b0d1301` | `local-verify-seed-reciprocal-sum` |

The closed node is the only verified result in the slice. Its theorem is the two-variable
AM–GM inequality in polynomial form:

    theorem two_mul_mul_le_sq_add_sq (x y : ℝ) : 2 * x * y ≤ x ^ 2 + y ^ 2

proved by a completing-the-square step (`nlinarith [sq_nonneg (x - y)]`), with the identity
`x^2 + y^2 - 2*x*y = (x-y)^2` exposed as a reusable `ring` lemma and the symmetric orientation
exposed as a second theorem. The three open targets are the two-dimensional Cauchy–Schwarz
inequality, the three-variable quadratic-mean inequality, and the positive-real reciprocal-sum
inequality.

All four pairs carry `verified_at: 2026-12-02T06:30:00Z`; only the closed one carries
`verified: true` and `sorry_count: 0`. The exact local verification commands, environment, and
source hashes are recorded in [`VERIFICATION.md`](VERIFICATION.md).

---

## 2. The Proof DAG: one root, three children

The seed Proof DAG is a single connected component with four nodes and three edges.

```text
node:bb504201ea31  (amgm_two, closed, 0 sorry)
├── node:26ec064b9a4e  (cauchy_schwarz, open, 1 sorry)
├── node:ab0b60eab175  (three_sq, open, 1 sorry)
└── node:becc8b0d1301  (reciprocal_sum, open, 1 sorry)
```

| Edge | Parent | Child | Why the edge exists |
| --- | --- | --- | --- |
| 1 | `node:bb504201ea31` | `node:26ec064b9a4e` | Cauchy–Schwarz reduces to the root identity after substituting `u = ac + bd`, `v = ad - bc` |
| 2 | `node:bb504201ea31` | `node:ab0b60eab175` | The quadratic-mean inequality sums pairwise instances of the root inequality |
| 3 | `node:bb504201ea31` | `node:becc8b0d1301` | The reciprocal-sum proof uses the same cyclic completing-the-square style |

Node IDs are deterministic: `node:` plus the first 12 hex characters of
`SHA-256(theorem_id)`, with `theorem_id = seed_inequalities.amgm_two` for the root. The
computation is specified in
[`ARCHITECTURE.md`](ARCHITECTURE.md#5-determinism-of-the-proof-dag) and the attribution rules
are normative in
[`ROSETTALEAN-PROTOCOL.md`](ROSETTALEAN-PROTOCOL.md#7-proof-dag-and-attribution-weights).

Why the root is the root: it has no parents, it is the only closed node, and all three children
name its completing-the-square identity as their reduction target. Edge direction follows
consumption — a parent is work a child would otherwise have to re-derive. The frontier is the
three open children. Closing any one of them adds a verified node, but it does not create a new
cross-branch bridge; that is why the Day-1 `[Conjecture-RSI]` fixture targets a reciprocal-node
bridge rather than a generic missing lemma.

---

## 3. The six seed issues

The six task envelopes live as documentation fixtures in
[`docs/seed_issues/`](seed_issues/README.md). They are **not** active issues in this
repository; they are machine-parseable renderings of the issue forms that demonstrate each
workstream. When created in the canonical order they become live issues #1–#6.

| Fixture | Title prefix | Label | Role in the slice |
| --- | --- | --- | --- |
| [`001-formalize-hardy-littlewood-plya.md`](seed_issues/001-formalize-hardy-littlewood-plya.md) | `[Formalize]` | `task:formalize` | Adds the human-anchored Hardy–Littlewood–Pólya AM–GM pair and its `sorry` decomposition; the origin task of the closed root |
| [`002-prove-sorry-cauchy-schwarz.md`](seed_issues/002-prove-sorry-cauchy-schwarz.md) | `[Prove-Sorry]` | `task:prove-sorry` | Closes `cauchy_schwarz_two`; includes goal state, context slice, anchor issue, expected effort |
| [`003-prove-sorry-three-sq.md`](seed_issues/003-prove-sorry-three-sq.md) | `[Prove-Sorry]` | `task:prove-sorry` | Closes `three_sq_inequality`; same envelope shape as 002 |
| [`004-prove-sorry-reciprocal-sum.md`](seed_issues/004-prove-sorry-reciprocal-sum.md) | `[Prove-Sorry]` | `task:prove-sorry` | Closes `reciprocal_sum_three` on positive arguments |
| [`005-conjecture-rsi-reciprocal-bridge.md`](seed_issues/005-conjecture-rsi-reciprocal-bridge.md) | `[Conjecture-RSI]` | `task:conjecture-rsi` | Proposes the reciprocal-to-order bridge with compression and bridge evidence, anchored within two edges of the seed tree |
| [`006-refactor-compress-amgm-helper.md`](seed_issues/006-refactor-compress-amgm-helper.md) | `[Refactor-Compress]` | `task:refactor-compress` | Lifts the completing-the-square helper pattern seen in the closed root into a reusable abstraction |

The envelope schema and required field IDs are normative in
[`ROSETTALEAN-PROTOCOL.md`](ROSETTALEAN-PROTOCOL.md#5-issue-task-envelope); the issue forms
themselves live under `.github/ISSUE_TEMPLATE/`. The fixtures deliberately use the same
`###` heading labels as the forms so that a parser written against the protocol reads them
the same way.

---

## 4. The flywheel demonstrated

The slice is a working example of the dual RSI flywheel, not just a diagram. The sequence the
repository actually supports is:

```mermaid
flowchart LR
    A["Local closure<br/>amgm_two: completing the square"] --> B["AI explores variants<br/>Cauchy–Schwarz, quadratic mean,<br/>reciprocal sum"]
    B --> C["Missing lemma or gap<br/>becomes a new Formalize<br/>or Prove-Sorry issue"]
    C --> D["Compression task<br/>lift the helper pattern<br/>(issue 006)"]
    D --> A
```

Read it against the fixture set:

1. **Local closure.** The root pair closes locally with zero `sorry`, is verified offline, and
   is recorded as trajectory `traj-seed-0001`. This is the human track's output:
   `Formalize` → `sorry` decomposition → `Prove-Sorry` → closed pair.
2. **Agent exploration of variants.** The closed root is the shared reduction target for three
   variants — Cauchy–Schwarz, the quadratic mean, and the reciprocal sum. They are created as
   open pairs with exactly one tracked `sorry` each, which is what makes them claimable
   `[Prove-Sorry]` tasks rather than speculative claims.
3. **Missing lemma becomes new work.** If a variant's proof needs an unformalized step, the
   decomposition plan turns it into a new `[Formalize]` or `[Prove-Sorry]` issue with an
   exact goal state. The flywheel does not allow a gap to be hidden inside a proof; it converts
   the gap into a task.
4. **Compression task.** The completing-the-square helper pattern appears in the root and in
   the children. A `[Refactor-Compress]` proposal lifts it into one reusable abstraction,
   measures the gain in proof lines and WHNF steps, and rechecks the downstream nodes. This is
   the autonomous track returning to the human track with new `sorry` subgoals, which then go
   back to `Prove-Sorry`.

The RSI gates for steps 3 and 4 — compression gain ≥ 0.15, a real cross-branch bridge, and a
human-anchor distance ≤ 2 — are normative in
[`ROSETTALEAN-PROTOCOL.md`](ROSETTALEAN-PROTOCOL.md#5-issue-task-envelope) §5.5 and enforced
by [`GOVERNANCE.md`](../GOVERNANCE.md) §6. A passing proposal creates work; it does not merge
mathematics on its own authority.

---

## 5. Generated artifacts

The slice's state is auditable through generated files that are reproducible from the paired
sources:

| Artifact | What it records |
| --- | --- |
| [`papers/2026_seed-inequalities.md`](../papers/2026_seed-inequalities.md) | Generated research report: one verified result, three pending tasks, the Proof DAG narrative, human anchors, reproduction commands, attribution, SBOM appendix |
| [`papers/sbom/mathlib-v4.36.0.toml`](../papers/sbom/mathlib-v4.36.0.toml) | Machine-readable SBOM: pinned Lean 4.36.0 and Mathlib `fc4f59e...`, their licenses, and the Mathlib citation policy |
| [`trajectories/index.toml`](../trajectories/index.toml) | Verified trajectory `traj-seed-0001`: paths, toolchain, Mathlib revision, proof steps, sorry count, authors, report ID |
| [`AUTHORS.md`](../AUTHORS.md) | Generated contribution ledger: Day-1 Vertical Slice Contributors (0.60), RosettaLean Verification Maintainers (0.40), collective last; open seeds pending attribution |
| [`VERIFICATION.md`](VERIFICATION.md) | Day-1 local verification record: environment, commands, outputs, source hashes, reproduction |

The trajectory policy is in [`trajectories/README.md`](../trajectories/README.md); the paper
generation policy is in [`papers/README.md`](../papers/README.md). Open nodes do not enter
either index as results; they are listed as pending work with their report IDs.

---

## 6. Reproducing the slice

Requirements: `elan`, a terminal, and disk for the Mathlib cache.

    git clone https://github.com/OpenPolymath/OpenPolymath
    cd OpenPolymath
    lake exe cache get
    lake env lean theorems/seed_inequalities/amgm_two.lean
    lake env lean theorems/seed_inequalities/cauchy_schwarz.lean
    lake env lean theorems/seed_inequalities/three_sq.lean
    lake env lean theorems/seed_inequalities/reciprocal_sum.lean
    lake build

Expected result: the closed seed exits 0 with no diagnostics; each open seed exits 0 with
exactly one `declaration uses 'sorry'` warning; `lake build` succeeds with warnings only for
the three intentional `sorry` skeletons. The recorded outputs are in
[`VERIFICATION.md`](VERIFICATION.md).

RosettaLean reruns this for every pull request in
[`mode: verify`](ROSETTALEAN-PROTOCOL.md#2-composite-action-modes) with `offline: "true"`,
`sandbox: "true"`, and `network: "none"`. The CLI mirrors it locally:

    rosettalean-cli auth login --github
    rosettalean-cli task list --label task:prove-sorry --status open
    rosettalean-cli task claim --issue 2
    rosettalean-cli context --issue 2
    rosettalean-cli verify --issue 2
    rosettalean-cli submit --issue 2

See [`ONBOARDING.md`](ONBOARDING.md) for the full volunteer path and
[`ROSETTALEAN-PROTOCOL.md`](ROSETTALEAN-PROTOCOL.md#8-rosettalean-cli-v1-commands) for the
CLI command contract.

---

## 7. What the slice establishes, and what it does not

**Establishes:**

- A complete paired-artifact path: literature anchor → `Formalize` task → paired Lean and
  Markdown → `sorry` decomposition → claimable `Prove-Sorry` tasks.
- Offline, sandboxed, zero-`sorry` verification with a pinned toolchain and Mathlib revision
  (`local-verify-seed-amgm-two`).
- A deterministic four-node Proof DAG with a closed root and three open children, and
  machine-computed attribution with the collective signature last.
- A generated paper, SBOM, and trajectory index that are reproducible from the sources.
- A concrete demonstration of the RSI gates and the claim lifecycle, including the 2-hour TTL
  and 30-minute sweep parameters from `rosettalean.toml`.

**Does not establish:**

- New mathematics. Every statement is a standard, human-anchored inequality.
- That the open `sorry`s are closed. They are pending tasks with claims available; listing
  them here is not a result claim.
- A published, DOI-issued paper. `papers/2026_seed-inequalities.md` is a generated in-repo
  report under CC-BY-4.0.
- A cross-branch bridge. The DAG is a single connected component with one branch; the
  `[Conjecture-RSI]` fixture is a proposal for future work, not an accepted bridge.
- A complete mathematical library. The slice is one vertical, deliberately tiny demonstration.

The next real step is for a volunteer to claim one of the three open `[Prove-Sorry]` tasks and
replace its `sorry` with a kernel-checked proof. When that merges, `attribution-sync` will
recompute the ledger and add the contributor above the collective line — and the flywheel will
have turned once more.
