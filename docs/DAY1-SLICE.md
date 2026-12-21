# Day-1 Vertical Slice

**Status:** demonstration slice, **four verified / 0 `open_sorry`** (2026-12-02 Day-1 baseline;
updated post-Issue `#6`: Issues `#2`, `#4` and `#6` are all closed).
**Scope:** documentation of the seed slice, not a claim of new mathematics.

The Day-1 vertical slice is the smallest complete run of the OpenPolymath protocol: four
paired seed theorems, all **verified** — `amgm_two` (Day-1 root), `cauchy_schwarz` (Issue `#2` /
PR `#3` / `69202e8`), `three_sq` (Issue `#4` / PR `#5` / `7ca55d5`) and `reciprocal_sum`
(Issue `#6` / PR `#7` / `b32b841`) — together with six task fixtures and the accounting
artifacts that make the state auditable. It exists to prove that the whole loop works end to end
before the repository scales to larger domains.

> **What this is not.** The slice adds no new mathematical result. Every statement is a
> well-known inequality, restated verbatim in the paired theorem files. All four nodes are now
> closed zero-`sorry` results; the remaining fixtures are proposals, not results.

---

## 1. The four paired seed files

Each theorem is a pair: a `.lean` source and a same-stem `.md` with RosettaLean
v1 frontmatter validated against `spec/schemas/frontmatter.schema.json`. The pair
contract is normatively defined by `spec/paired-files.md`.

| Pair id | Lean declarations | Status | `sorry` | Lean file |
| --- | --- | --- | ---: | --- |
| `openpolymath.seed_inequalities.amgm_two` | `sq_add_sq_sub_two_mul` (lemma), `two_mul_mul_le_sq_add_sq` (theorem), `sq_add_sq_ge_two_mul_mul` (theorem) | **verified** | 0 | [`amgm_two.lean`](../theorems/seed_inequalities/amgm_two.lean) |
| `openpolymath.seed_inequalities.cauchy_schwarz` | `cauchy_schwarz_two` (theorem) | **verified** (Issue `#2`) | 0 | [`cauchy_schwarz.lean`](../theorems/seed_inequalities/cauchy_schwarz.lean) |
| `openpolymath.seed_inequalities.three_sq` | `three_sq_inequality` (theorem) | **verified** (Issue `#4`) | 0 | [`three_sq.lean`](../theorems/seed_inequalities/three_sq.lean) |
| `openpolymath.seed_inequalities.reciprocal_sum` | `reciprocal_sum_three` (theorem) | **verified** (Issue `#6`) | 0 | [`reciprocal_sum.lean`](../theorems/seed_inequalities/reciprocal_sum.lean) |

Initially, `amgm_two` was the sole verified root in the slice. Its theorem is the two-variable
AM–GM inequality in polynomial form:

~~~lean
theorem two_mul_mul_le_sq_add_sq (x y : ℝ) :
    2 * x * y ≤ x ^ 2 + y ^ 2
~~~

proved by a completing-the-square step (`nlinarith [sq_nonneg (x - y)]`), with the
identity `x^2 + y^2 - 2*x*y = (x-y)^2` exposed as a reusable `ring` lemma and
the symmetric orientation exposed as a second theorem. In PR `#3` (`69202e8`,
Issue `#2`), `cauchy_schwarz_two` was proved and verified with zero `sorry` via
`(a^2+b^2)(c^2+d^2) - (ac+bd)^2 = (ad-bc)^2`. The two former open targets then closed as
well: `three_sq_inequality` in PR `#5` (`7ca55d5`) by summing three pairwise instances of the
root inequality, and `reciprocal_sum_three` in PR `#7` (`b32b841`) via a cyclic
completing-the-square identity. All four pairs now carry zero `sorry`.

Every pair carries the required frontmatter fields `id`, `lean_file`,
`status`, `source_ref`, `dependencies`, `contributors`,
`joint_attribution` and `trajectory_hash`. All four verified pairs carry
`sha256:...` trajectory hashes that match their JSONL records byte-for-byte, and
`trajectories/index.toml` indexes all four. The exact local verification commands,
environment, and reproduction steps are recorded in
[`VERIFICATION.md`](VERIFICATION.md).

---

## 2. The seed pair graph

On Day 1, the seed pairs formed a root and three open children. All four nodes are now
verified: `cauchy_schwarz` closed directly via `(ad-bc)^2` in Issue `#2`, while `three_sq` and
`reciprocal_sum` list `amgm_two` as their project dependency and closed in Issues `#4` and `#6`:

~~~text
openpolymath.seed_inequalities.amgm_two            verified, 0 sorry
├── openpolymath.seed_inequalities.three_sq        verified, 0 sorry (Issue #4 / PR #5)
└── openpolymath.seed_inequalities.reciprocal_sum  verified, 0 sorry (Issue #6 / PR #7)

openpolymath.seed_inequalities.cauchy_schwarz      verified, 0 sorry (Issue #2 / PR #3)
~~~

| Edge / Node | Parent pair | Child pair | Notes |
| --- | --- | --- | --- |
| 1 (closed) | `Mathlib` (infrastructure) | `cauchy_schwarz` | Closed directly via `(a^2+b^2)(c^2+d^2) - (ac+bd)^2 = (ad-bc)^2`, mirroring the completing-the-square family |
| 2 (closed) | `amgm_two` | `three_sq` | Closed in PR `#5`; the quadratic-mean inequality sums pairwise instances of the root inequality |
| 3 (closed) | `amgm_two` | `reciprocal_sum` | Closed in PR `#7`; the reciprocal-sum proof uses the same cyclic completing-the-square style |

Locally, `rosettalean-cli run` writes a module Proof DAG to `dag/<domain>/<name>.json`,
validated against `spec/schemas/dag.schema.json`; in CI, `verify` and `attribution-sync`
extract the Proof DAG into `.rosettalean/reports/dag.json` using `Lean.Environment` inside
`DockerSandbox` and update frontmatter/SBOM artifacts from those edges rather than the prose.
The four-node seed graph is closed. The next frontier is the Day-1 `[Conjecture-RSI]` fixture
(a cross-branch bridge rather than a generic missing lemma) and the `[Refactor-Compress]` helper
lift; neither merges mathematics without review.

---

## 3. The six seed issues

The six task fixtures live as documentation in
[`docs/seed_issues/`](seed_issues/README.md). They are **not** active issues in this
repository; they are machine-readable renderings of the issue forms that demonstrate each
workstream. A fixture becomes a real task only when a maintainer files it through the
corresponding issue form; a live task then carries the `rosettalean:meta` block
validated by `spec/schemas/issue-meta.schema.json` and is claimable under the
`/claim` protocol once labelled `status:open`.

| Fixture | Title prefix | Task label | Role in the slice |
| --- | --- | --- | --- |
| [`001-formalize-hardy-littlewood-plya.md`](seed_issues/001-formalize-hardy-littlewood-plya.md) | `[Formalize]` | `task:formalize` | Adds the literature-anchored Hardy–Littlewood–Pólya AM–GM pair and its `sorry` decomposition; the origin task of the verified root |
| [`002-prove-sorry-cauchy-schwarz.md`](seed_issues/002-prove-sorry-cauchy-schwarz.md) | `[Prove-Sorry]` | `task:prove-sorry` | Closed `cauchy_schwarz_two` (filed and closed as live Issue `#2` / PR `#3`) |
| [`003-prove-sorry-three-sq.md`](seed_issues/003-prove-sorry-three-sq.md) | `[Prove-Sorry]` | `task:prove-sorry` | Closes `three_sq_inequality`; same envelope shape as 002 |
| [`004-prove-sorry-reciprocal-sum.md`](seed_issues/004-prove-sorry-reciprocal-sum.md) | `[Prove-Sorry]` | `task:prove-sorry` | Closes `reciprocal_sum_three` on positive arguments |
| [`005-conjecture-rsi-reciprocal-bridge.md`](seed_issues/005-conjecture-rsi-reciprocal-bridge.md) | `[Conjecture-RSI]` | `task:conjecture-rsi` | Proposes a bridge connecting the reciprocal node to the rest of the seed graph, with compression and bridge evidence |
| [`006-refactor-compress-amgm-helper.md`](seed_issues/006-refactor-compress-amgm-helper.md) | `[Refactor-Compress]` | `task:refactor-compress` | Lifts the completing-the-square helper pattern seen in the verified root into a reusable abstraction |

The issue-meta block and its required fields are defined by
`spec/schemas/issue-meta.schema.json`; the issue forms themselves live under
`.github/ISSUE_TEMPLATE/`. The fixtures deliberately use the headings of those
forms so a maintainer can paste a body into the form without rewriting it.

---

## 4. The flywheel demonstrated

The slice is a working example of the dual RSI flywheel, not just a diagram. The sequence the
repository actually supports is:

~~~mermaid
flowchart LR
    A["Local closure<br/>amgm_two: completing the square"] --> B["Explore variants<br/>Cauchy–Schwarz, quadratic mean,<br/>reciprocal sum"]
    B --> C["Missing lemma or gap<br/>becomes a new Formalize<br/>or Prove-Sorry issue"]
    C --> D["Compression task<br/>lift the helper pattern<br/>(fixture 006)"]
    D --> A
~~~

Read it against the fixture set:

1. **Local closure.** The root pair closes locally with zero `sorry`, is verified
   offline, and is recorded as a verified trajectory. This is the human track's output:
   Formalize, then `sorry` decomposition, then Prove-Sorry, then a verified pair.
2. **Exploration of variants.** On Day 1, Cauchy–Schwarz, the quadratic mean and the reciprocal sum
   were created as open pairs with exactly one tracked `sorry` each, which made them claimable
   `[Prove-Sorry]` tasks rather than speculative claims. The quadratic-mean and reciprocal-sum
   variants consume the verified root as a project dependency, while Cauchy–Schwarz closes
   independently over Mathlib. All three have since closed (Issues `#2`, `#4` and `#6`).
3. **Missing lemma becomes new work.** If a variant's proof needs an unformalized step, the
   decomposition plan turns it into a new `[Formalize]` or
   `[Prove-Sorry]` issue with an exact statement. The flywheel does not allow a gap
   to be hidden inside a proof; it converts the gap into a task.
4. **Compression task.** The completing-the-square helper pattern appears in the root and in
   the children. A `[Refactor-Compress]` proposal lifts it into one reusable
   abstraction, measures the gain on the deterministic `ast_statement_ratio` metric, and rechecks the downstream
   nodes. This is the autonomous track returning to the human track with new
   `sorry` subgoals, which then go back to Prove-Sorry.

The RSI gates for steps 3 and 4 — compression gain ≥ 0.15, a real bridge between disconnected
Proof DAG regions, and a literature-anchor distance ≤ 2 — are configured in
[`rosettalean.toml`](../rosettalean.toml) `[rsi]` and enforced by
[`GOVERNANCE.md`](../GOVERNANCE.md) §6. A passing proposal creates work; it does not
merge mathematics on its own authority.

---

## 5. Generated artifacts

The slice's state is auditable through generated files that are reproducible from the paired
sources:

| Artifact | What it records |
| --- | --- |
| [`papers/2026_seed-inequalities.md`](../papers/2026_seed-inequalities.md) | Slice research report: four verified results (`amgm_two`, `cauchy_schwarz`, `three_sq`, `reciprocal_sum`), Proof DAG narrative, literature references, reproduction commands, attribution, SBOM appendix |
| [`papers/sbom/mathlib-v4.36.0.toml`](../papers/sbom/mathlib-v4.36.0.toml) | Baseline SBOM + per-pair `papers/sbom/<domain>__<stem>.toml`: pinned Lean 4.36.0 and Mathlib `fc4f59e...`, licenses, the 8 transitive packages, and per-pair infrastructure nodes |
| [`trajectories/index.toml`](../trajectories/index.toml) | Anchor-scoped generated index: all four verified lean files, trajectory paths/hashes, Proof DAG hashes and status |
| [`AUTHORS.md`](../AUTHORS.md) | Generated contribution ledger inside anchors: aggregated scores across all four verified pairs, joint attribution last |
| [`VERIFICATION.md`](VERIFICATION.md) | Verification record: environment, commands, outputs, source hashes, reproduction |

The trajectory policy is in [`trajectories/README.md`](../trajectories/README.md);
the paper generation policy is in [`papers/README.md`](../papers/README.md). Open
nodes do not enter either index as results; they are listed as pending work with their issue
links.

---

## 6. Reproducing the slice

Requirements: `elan`, a terminal, and disk for the Mathlib cache.

~~~bash
git clone https://github.com/s772Au/OpenPolyMath
cd OpenPolyMath
lake exe cache get
lake env lean theorems/seed_inequalities/amgm_two.lean
lake env lean theorems/seed_inequalities/cauchy_schwarz.lean
lake env lean theorems/seed_inequalities/three_sq.lean
lake env lean theorems/seed_inequalities/reciprocal_sum.lean
lake build
~~~

Expected result: all four files exit 0 with no diagnostics (zero `sorry`); `lake build`
completes successfully (18263 jobs). The only build-level warning is the upstream
`module`-system advisory on `import Mathlib`, which is informational and does not affect
admission. The recorded verification outputs, including the `#print axioms` audit, are in
[`VERIFICATION.md`](VERIFICATION.md).

The same static/pair and local admission checks can be run using the CLI installed from
`s772Au/RosettaLean`:

~~~bash
rosettalean-verify manifest --config rosettalean.toml
rosettalean-verify pairs --root . --config rosettalean.toml
rosettalean-cli init --token "$GH_TOKEN" --login <your-login> \
    --owner s772Au --repo OpenPolyMath --verifier-backend local
rosettalean-cli status --limit 5
rosettalean-cli verify-local --repo . \
    --files theorems/seed_inequalities/amgm_two.lean \
    --verifier-backend local --allow-local-sandbox
rosettalean-cli run --issue 3 --verifier-backend local --dry-run
~~~

See [`ONBOARDING.md`](ONBOARDING.md) for the full volunteer path and the
repository-local protocol note
[`ROSETTALEAN-PROTOCOL.md`](ROSETTALEAN-PROTOCOL.md) §6 for the CLI contract.

---

## 7. What the slice establishes, and what it does not

**Establishes:**

- A complete paired-artifact path: literature reference → `[Formalize]` task → paired
  Lean and Markdown → `sorry` decomposition → claimable
  `[Prove-Sorry]` tasks.
- Offline, sandboxed, zero-`sorry` verification with a pinned toolchain and Mathlib
  revision.
- A deterministic seed pair graph with four verified nodes, and
  machine-computed attribution with the joint attribution last.
- A generated paper, SBOM, trajectory record and traversal policy that are reproducible from
  the sources.
- A concrete demonstration of the RSI gates and the claim protocol, including the 2-hour lease
  and the 3-active-claim limit from `rosettalean.toml`.

**Does not establish:**

- New mathematics. Every statement is a standard, literature-anchored inequality.
- A published, DOI-issued paper. `papers/2026_seed-inequalities.md` is a generated
  in-repo report under CC-BY-4.0.
- A cross-region bridge. The seed graph is a single connected component; the
  `[Conjecture-RSI]` fixture is a proposal for future work, not an accepted bridge.
- A complete mathematical library. The slice is one vertical, deliberately tiny demonstration.

With all four seed pairs closed, the next real step is either a new literature-anchored pair or
an accepted `[Conjecture-RSI]` / `[Refactor-Compress]` proposal. When such work merges,
`attribution-sync` extracts the Proof DAG in `DockerSandbox`, recomputes the ledger, and adds
the contributor — spinning the flywheel once more.
