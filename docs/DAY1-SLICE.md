# Day-1 Vertical Slice

**Status:** demonstration slice, 2026-12-02. **Scope:** documentation of the seed state,
not a claim of new mathematics.

The Day-1 vertical slice is the smallest complete run of the OpenPolymath protocol: four
paired seed theorems, one verified and three deliberately open, a connected seed Proof DAG,
six task fixtures, and the generated accounting artifacts that make the state auditable. It
exists to prove that the whole loop works end to end before the repository scales to larger
domains.

> **What this is not.** The slice adds no new mathematical result. Every statement is a
> well-known inequality, restated verbatim in the paired theorem files. The open nodes are
> pending tasks, not results, and their `sorry` clauses are tracked debt, not claims.
> A report may list them only as pending work.

---

## 1. The four paired seed files

Each theorem is a pair: a `.lean` source and a same-stem `.md` with RosettaLean
v1 frontmatter validated against `spec/schemas/frontmatter.schema.json`. The pair
contract is normatively defined by `spec/paired-files.md`.

| Pair id | Lean declarations | Status | `sorry` | Lean file |
| --- | --- | --- | ---: | --- |
| `openpolymath.seed_inequalities.amgm_two` | `sq_add_sq_sub_two_mul` (lemma), `two_mul_mul_le_sq_add_sq` (theorem), `sq_add_sq_ge_two_mul_mul` (theorem) | **verified** | 0 | [`amgm_two.lean`](../theorems/seed_inequalities/amgm_two.lean) |
| `openpolymath.seed_inequalities.cauchy_schwarz` | `cauchy_schwarz_two` (theorem, open target) | `open_sorry` | 1 | [`cauchy_schwarz.lean`](../theorems/seed_inequalities/cauchy_schwarz.lean) |
| `openpolymath.seed_inequalities.three_sq` | `three_sq_inequality` (theorem, open target) | `open_sorry` | 1 | [`three_sq.lean`](../theorems/seed_inequalities/three_sq.lean) |
| `openpolymath.seed_inequalities.reciprocal_sum` | `reciprocal_sum_three` (theorem, open target) | `open_sorry` | 1 | [`reciprocal_sum.lean`](../theorems/seed_inequalities/reciprocal_sum.lean) |

The verified pair is the only verified result in the slice. Its theorem is the two-variable
AM–GM inequality in polynomial form:

~~~lean
theorem two_mul_mul_le_sq_add_sq (x y : ℝ) :
    2 * x * y ≤ x ^ 2 + y ^ 2
~~~

proved by a completing-the-square step (`nlinarith [sq_nonneg (x - y)]`), with the
identity `x^2 + y^2 - 2*x*y = (x-y)^2` exposed as a reusable `ring` lemma and
the symmetric orientation exposed as a second theorem. The three open targets are the
two-dimensional Cauchy–Schwarz inequality, the three-variable quadratic-mean inequality, and
the positive-real reciprocal-sum inequality.

Every pair carries the required frontmatter fields `id`, `lean_file`,
`status`, `source_ref`, `dependencies`, `contributors`,
`joint_attribution` and `trajectory_hash`. Only the verified pair carries a
`sha256:...` trajectory hash; the `open_sorry` pairs carry
`trajectory_hash: ""`. The exact local verification commands, environment, and
reproduction steps are recorded in [`VERIFICATION.md`](VERIFICATION.md).

---

## 2. The seed pair graph

The seed pairs form one connected component with a root and three children. Edge direction
follows the `dependencies` frontmatter: the root has only the Mathlib infrastructure
dependency, and each open pair lists the verified root theorem as a **project** dependency.

~~~text
openpolymath.seed_inequalities.amgm_two            verified, 0 sorry
├── openpolymath.seed_inequalities.cauchy_schwarz  open_sorry, 1 sorry
├── openpolymath.seed_inequalities.three_sq        open_sorry, 1 sorry
└── openpolymath.seed_inequalities.reciprocal_sum  open_sorry, 1 sorry
~~~

| Edge | Parent pair | Child pair | Why the dependency exists |
| --- | --- | --- | --- |
| 1 | `amgm_two` | `cauchy_schwarz` | Cauchy–Schwarz reduces to the root identity after substituting `u = ac + bd`, `v = ad - bc` |
| 2 | `amgm_two` | `three_sq` | The quadratic-mean inequality sums pairwise instances of the root inequality |
| 3 | `amgm_two` | `reciprocal_sum` | The reciprocal-sum proof uses the same cyclic completing-the-square style |

The generated Proof DAG artifact for each pair is `dag/<domain>/<name>.json`, validated
against `spec/schemas/dag.schema.json`; the attribution engine walks those edges
rather than the prose. The root is the root because it has no project dependency, it is the
only verified pair, and all three children list its theorem as their project dependency. The
frontier is the three open children. Closing any one of them adds a verified node, but it does
not create a new cross-region bridge; that is why the Day-1 `[Conjecture-RSI]` fixture
targets a bridge proposal rather than a generic missing lemma.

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
| [`002-prove-sorry-cauchy-schwarz.md`](seed_issues/002-prove-sorry-cauchy-schwarz.md) | `[Prove-Sorry]` | `task:prove-sorry` | Closes `cauchy_schwarz_two`; includes the statement, context, source reference and expected effort |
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
2. **Exploration of variants.** The verified root is the shared dependency for three variants —
   Cauchy–Schwarz, the quadratic mean, and the reciprocal sum. They are created as open pairs
   with exactly one tracked `sorry` each, which is what makes them claimable
   `[Prove-Sorry]` tasks rather than speculative claims.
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
| [`papers/2026_seed-inequalities.md`](../papers/2026_seed-inequalities.md) | Generated research report: one verified result, three pending tasks, the Proof DAG narrative, literature references, reproduction commands, contributor attribution, SBOM appendix |
| [`papers/sbom/mathlib-v4.36.0.toml`](../papers/sbom/mathlib-v4.36.0.toml) | Machine-readable SBOM: pinned Lean 4.36.0 and Mathlib `fc4f59e...`, their licenses, the 8 transitive packages, and the citation policy |
| [`trajectories/index.toml`](../trajectories/index.toml) | Anchor-scoped generated index: verified lean file, trajectory path/hash, Proof DAG hash and status |
| [`AUTHORS.md`](../AUTHORS.md) | Generated contribution ledger: Day-1 Vertical Slice Contributors (60.0), RosettaLean Verification Maintainers (40.0), joint attribution last; open seeds pending attribution |
| [`VERIFICATION.md`](VERIFICATION.md) | Day-1 local verification record: environment, commands, outputs, source hashes, reproduction |

The trajectory policy is in [`trajectories/README.md`](../trajectories/README.md);
the paper generation policy is in [`papers/README.md`](../papers/README.md). Open
nodes do not enter either index as results; they are listed as pending work with their issue
links.

---

## 6. Reproducing the slice

Requirements: `elan`, a terminal, and disk for the Mathlib cache.

~~~bash
git clone https://github.com/OpenPolymath/OpenPolyMath
cd OpenPolyMath
lake exe cache get
lake env lean theorems/seed_inequalities/amgm_two.lean
lake env lean theorems/seed_inequalities/cauchy_schwarz.lean
lake env lean theorems/seed_inequalities/three_sq.lean
lake env lean theorems/seed_inequalities/reciprocal_sum.lean
lake build
~~~

Expected result: the verified seed exits 0 with no diagnostics; each open seed exits 0 with
exactly one `declaration uses 'sorry'` warning; `lake build` succeeds with
warnings only for the three intentional `sorry` skeletons. The recorded outputs are in
[`VERIFICATION.md`](VERIFICATION.md).

The same admission pipeline can be run locally with the worker:

~~~bash
rosettalean-cli init --token "$GH_TOKEN" --login <your-login> \
    --owner OpenPolymath --repo OpenPolyMath --verifier-backend local
rosettalean-cli status --limit 5
rosettalean-cli verify-local --repo . \
    --files theorems/seed_inequalities/amgm_two.lean \
    --verifier-backend local --allow-local-sandbox
rosettalean-cli run --issue 2 --verifier-backend local --dry-run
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
- A deterministic seed pair graph with a verified root and three open children, and
  machine-computed attribution with the joint attribution last.
- A generated paper, SBOM, trajectory record and traversal policy that are reproducible from
  the sources.
- A concrete demonstration of the RSI gates and the claim protocol, including the 2-hour lease
  and the 3-active-claim limit from `rosettalean.toml`.

**Does not establish:**

- New mathematics. Every statement is a standard, literature-anchored inequality.
- That the open `sorry`s are closed. They are pending tasks with claims available;
  listing them here is not a result claim.
- A published, DOI-issued paper. `papers/2026_seed-inequalities.md` is a generated
  in-repo report under CC-BY-4.0.
- A cross-region bridge. The seed graph is a single connected component; the
  `[Conjecture-RSI]` fixture is a proposal for future work, not an accepted bridge.
- A complete mathematical library. The slice is one vertical, deliberately tiny demonstration.

The next real step is for a volunteer to claim one of the three open `[Prove-Sorry]`
tasks and replace its `sorry` with a kernel-checked proof. When that merges, the
attribution workflow will recompute the ledger and add the contributor above the joint
attribution line — and the flywheel will have turned once more.
