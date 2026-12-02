# Authors

> **Generated file — do not edit manually.**
> This file is produced and refreshed by
> [`.github/workflows/attribution-sync.yml`](.github/workflows/attribution-sync.yml)
> from the Proof DAG, merged contribution history, and the weights in
> [`rosettalean.toml`](rosettalean.toml). The current snapshot reflects the
> Day-1 vertical slice. Hand edits are overwritten and will be treated as a
> defect under [`GOVERNANCE.md`](GOVERNANCE.md) §7.

This is the canonical contribution ledger of OpenPolymath. Attribution is
computed, not negotiated: the RosettaLean Proof DAG and attribution engine sums
each contributor's Proof DAG score signals, normalizes the result, orders the
remainder by **descending score** (ties by ascending casefolded name), and
appends the project joint attribution as the final entry. The highest-scored
contributor is first. The individual entries live in the paired Markdown
`contributors` field; the joint attribution is a separate final line.

**The joint attribution is mandatory and always final.** Its exact value is the
`[project].joint_attribution` value from
[`rosettalean.toml`](rosettalean.toml):

~~~text
The OpenPolymath Collaboration
~~~

The joint signature is how an order-independent, zero-server network signs its
output: no single maintainer holds a signing key, and no paper can be published
under the network's name without the ordered individual ledger above it. The
joint attribution carries no individual score and cannot be displaced,
reordered, or omitted.

---

## Contribution ledger

The table below is the generated ledger for the Day-1 vertical slice
(`domain = seed_inequalities`, verified pair
`openpolymath.seed_inequalities.amgm_two`). It is reproduced from the ledger
emitted by the attribution workflow at `2026-12-02T06:30:00Z`; downstream
tooling parses the table, so its columns and ordering are stable.

| Name | GitHub | Score | Position | Contribution |
| --- | --- | ---: | --- | --- |
| Day-1 Vertical Slice Contributors | @OpenPolymath | 0.60 | First contributor | Closed the seed `amgm_two` and delivered the Day-1 vertical slice |
| RosettaLean Verification Maintainers | @RosettaLean | 0.40 | Second contributor | Verification protocol and Day-1 verification |
| The OpenPolymath Collaboration | @openpolymath | — (joint attribution) | Final line (joint) | Joint signature; represents and credits the network as a whole |

Machine-readable form of the same ledger, as embedded in the closed paired
Markdown and in `papers/2026_seed-inequalities.md`:

~~~yaml
contributors:
  - name: Day-1 Vertical Slice Contributors
    handle: OpenPolymath
    score: 0.6
  - name: RosettaLean Verification Maintainers
    handle: RosettaLean
    score: 0.4
joint_attribution: The OpenPolymath Collaboration
~~~

### How a contribution becomes a row

- Direct citation and use of a declaration in the Proof DAG contributes
  `direct_reference` score, weight 0.25.
- A reuse that compresses repeated proof structure contributes
  `compression` score, weight 0.30.
- Project work encapsulated below a declaration contributes `depth` score,
  weight 0.20.
- Wide reuse of a project lemma by other project declarations contributes
  `reuse` score, weight 0.25.
- Scores are computed per module and are summed over the tasks a contributor
  completed; the ledger presents the resulting order.
- Upstream library authors (Mathlib and the Lean toolchain) are **not**
  contributors here. They are cited in the SBOM appendix of every generated
  paper.

---

## Pending attribution

Open work is deliberately uncredited until it is closed and verified. Each of
these Day-1 seed tasks is currently `status: open_sorry` with exactly one
tracked `sorry`; the paired file carries the placeholder contributor
`OpenPolymath Claim Pool` with score 1.0 and the joint attribution line, and
no individual will be added until the attribution workflow recomputes the
Proof DAG after a verified merge.

| Seed | Status | Contributors today | Claim state |
| --- | --- | --- | --- |
| `cauchy_schwarz` | `open_sorry`, 1 `sorry` | Claim Pool (1.0) + joint attribution | Unclaimed — awaiting a solver |
| `three_sq` | `open_sorry`, 1 `sorry` | Claim Pool (1.0) + joint attribution | Unclaimed — awaiting a solver |
| `reciprocal_sum` | `open_sorry`, 1 `sorry` | Claim Pool (1.0) + joint attribution | Unclaimed — awaiting a solver |

Paired files: [`cauchy_schwarz.lean`](theorems/seed_inequalities/cauchy_schwarz.lean),
[`three_sq.lean`](theorems/seed_inequalities/three_sq.lean),
[`reciprocal_sum.lean`](theorems/seed_inequalities/reciprocal_sum.lean).
Task fixtures: [`002-prove-sorry-cauchy-schwarz.md`](docs/seed_issues/002-prove-sorry-cauchy-schwarz.md),
[`003-prove-sorry-three-sq.md`](docs/seed_issues/003-prove-sorry-three-sq.md),
[`004-prove-sorry-reciprocal-sum.md`](docs/seed_issues/004-prove-sorry-reciprocal-sum.md).
When any of these closes, the contributor appears in the ledger **above** the
joint attribution line and in the paired file's `contributors` list, with a
`status: verified` frontmatter and a new trajectory entry.

---

## Acknowledgements (non-contributors)

These projects shape the work without authoring it. They are cited
machine-readably through the generated SBOM and protocol pins, never added to a
`contributors` list.

- **The Mathlib4 community.** OpenPolymath is a downstream consumer of
  [Mathlib4](https://github.com/leanprover-community/mathlib4), pinned to
  revision `fc4f59e577feb1a4956671bc04ac18aaaf8cd842` (the `v4.36.0`
  tag) and licensed Apache-2.0. The dependency, its revision, and its license
  are recorded in
  [`papers/sbom/mathlib-v4.36.0.toml`](papers/sbom/mathlib-v4.36.0.toml)
  and in every generated paper's Appendix A. Mathlib is the upstream
  baseline, the source of searchable proofs, and the reason OpenPolymath can
  spend its time on literature-to-Lean vertical slices instead of rebuilding
  undergraduate analysis.
- **The RosettaLean infrastructure.** The RosettaLean protocol, composite
  action ([`rosettalean/rosettalean/action@v1`](https://github.com/rosettalean/rosettalean/tree/main/action),
  implementation at `action/action.yml` upstream), and the
  `rosettalean-cli` worker provide verification, pairing, claim
  coordination, Proof DAG extraction and attribution for this repository. They
  are pinned in [`rosettalean.toml`](rosettalean.toml), named in every SBOM
  as `generated_by`, and normatively documented in the upstream
  `RosettaLean/spec/` directory. Their maintainers keep the verification
  surface honest; they are not contributors of the mathematics unless they
  claim and close tasks like anyone else.

Funding, free CI minutes, and hosting do not confer authorship. They are
acknowledged in the repository README and in release notes.

---

## Paper signature policy

1. **Only generated, verified papers are signed.** A file under `papers/`
   is signed when it is emitted by the attribution workflow from merged,
   verified theorem pairs. Draft notes live in issues, not in `papers/`.
2. **Signature = ordered contributors + joint attribution last.** The signature
   block is exactly the `contributors` list described above: descending
   score, the joint attribution final. A paper missing the joint attribution is
   invalid and will be regenerated.
3. **The first contributor signs for the primary result.** The highest-scored
   contributor is first and is the corresponding author of record for that
   paper. They may be asked to confirm the abstract but cannot rewrite the
   generated results.
4. **No individual signs for the whole network.** The joint attribution is the
   only signature that represents OpenPolymath as a whole. A maintainer may not
   add themselves as a "network representative" signature.
5. **Open sorrys are not results.** A paper may list open nodes only as
   pending tasks with issue links. It may not list an unverified theorem as a
   result, and it may not carry the name of a person who has not closed a
   verified task.
6. **Corrections are published, not erased.** A correction to a signed paper
   is a new errata section in a follow-up generated report plus a ledger note
   in this file. Signed papers are immutable in substance.
7. **License and citation.** Papers are CC-BY-4.0. Cite them as
   `The OpenPolymath Collaboration (2026), <paper title>, commit <sha>`,
   followed by the ordered contributor ledger.

## Citing OpenPolymath

For the repository as a whole, use:

> The OpenPolymath Collaboration. *OpenPolymath: verified literature-anchored
> mathematics for Lean 4*. GitHub repository,
> https://github.com/OpenPolymath/OpenPolyMath, commit `<sha>`, 2026.

Individual results should cite the paired Markdown file and the generated
paper, in that order. Individual contributors are never cited as the sole
author of a collective paper; cite the joint attribution first and list the
ledger as it appears in the paper.

## Errata and updates

This file is rewritten whenever a task merges, a proof is re-verified at a new
pinned revision, or attribution is corrected. The generated snapshot carries
the commit hash and generation timestamp in the pull request that refreshes
it. If you believe a row is wrong, follow the dispute process in
[`GOVERNANCE.md`](GOVERNANCE.md) §4.3. Do not open a pull request that edits
this file directly.

## Joint attribution

Every generated ledger, paired file and paper terminates with the project
joint attribution, exactly as written in `rosettalean.toml`:

The OpenPolymath Collaboration
