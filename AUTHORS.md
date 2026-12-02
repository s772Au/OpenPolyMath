# Authors

> **Generated file — do not edit manually.**
> This file is produced and refreshed by
> [`.github/workflows/attribution-sync.yml`](.github/workflows/attribution-sync.yml)
> from the Proof DAG, merged contribution history, and the weights in
> [`rosettalean.toml`](rosettalean.toml). The current snapshot reflects the
> Day-1 vertical slice. Hand edits are overwritten and will be treated as a
> defect under [`GOVERNANCE.md`](GOVERNANCE.md) §7.

This is the canonical contribution ledger of OpenPolymath. Authorship is
computed, not negotiated: the RosettaLean `attribution-sync` mode sums each
contributor's Proof DAG weight signals, normalizes the result, drops entries
below `min_weight_to_sign = 0.05`, orders the remainder by descending weight,
and appends the collective author as the final entry. The highest-weight
contributor is the first author.

**The collective author is mandatory and always final.** Its exact form is:

```yaml
- name: The OpenPolymath Collaboration
  github: openpolymath
  role: collective
```

The collective signature is how a order-independent, zero-server network signs
its output: no single maintainer holds a signing key, and no paper can be
published under the network's name without the ordered individual ledger
above it. The collective entry carries no weight and cannot be displaced,
reordered, or omitted.

---

## Contribution ledger

The table below is the generated ledger for the Day-1 vertical slice
(`branch = seed_inequalities`, closed node `amgm_two`,
`node:bb504201ea31`). It is reproduced verbatim from the ledger emitted by
`attribution-sync` at `2026-12-02T06:30:00Z`; downstream tooling parses the
table, so its columns and ordering are stable.

| Name | GitHub | Weight | Position | Contribution |
| --- | --- | ---: | --- | --- |
| Day-1 Vertical Slice Contributors | @OpenPolymath | 0.60 | First author | Closed the seed `amgm_two` and delivered the Day-1 vertical slice |
| RosettaLean Verification Maintainers | @RosettaLean | 0.40 | Second author | Verification protocol and Day-1 verification |
| The OpenPolymath Collaboration | @openpolymath | — (collective) | Final author (collective) | Collective signature; designates and credits the network as a whole |

Machine-readable form of the same ledger, as embedded in the closed paired
Markdown and in `papers/2026_seed-inequalities.md`:

```yaml
authors:
  - name: Day-1 Vertical Slice Contributors
    github: OpenPolymath
    weight: 0.6
  - name: RosettaLean Verification Maintainers
    github: RosettaLean
    weight: 0.4
  - name: The OpenPolymath Collaboration
    github: openpolymath
    role: collective
```

### How a contribution becomes a row

- A verified closed node earns `proven_node = 1.0`.
- Closing a tracked `sorry` inside a node earns `closed_sorry = 0.25`.
- An accepted compression earns `compression_gain = 0.5`.
- A cross-branch Proof DAG bridge earns `cross_branch_bridge = 0.75`.
- An independent, recorded review earns `independent_review = 0.25`.
- Weights are per branch and are summed over the tasks a contributor closed;
  the paper ledger presents normalized shares.
- Upstream library authors (Mathlib and the Lean toolchain) are **not**
  authors here. They are cited in the SBOM appendix of every generated paper.

---

## Pending attribution

Open work is deliberately uncredited until it is closed and verified. Each of
these Day-1 seed tasks is currently `status: open` with exactly one tracked
`sorry`; the paired file carries only the collective author at weight 1.0,
and no individual will be added until `attribution-sync` recomputes the DAG
after a verified merge.

| Seed | Proof DAG node | Status | Authors today | Claim state |
| --- | --- | --- | --- | --- |
| `cauchy_schwarz` | `node:26ec064b9a4e` | open, 1 `sorry` | Collective only (weight 1.0) | Unclaimed — awaiting a solver |
| `three_sq` | `node:ab0b60eab175` | open, 1 `sorry` | Collective only (weight 1.0) | Unclaimed — awaiting a solver |
| `reciprocal_sum` | `node:becc8b0d1301` | open, 1 `sorry` | Collective only (weight 1.0) | Unclaimed — awaiting a solver |

Paired files: [`cauchy_schwarz.lean`](theorems/seed_inequalities/cauchy_schwarz.lean),
[`three_sq.lean`](theorems/seed_inequalities/three_sq.lean),
[`reciprocal_sum.lean`](theorems/seed_inequalities/reciprocal_sum.lean).
Task fixtures: [`002-prove-sorry-cauchy-schwarz.md`](docs/seed_issues/002-prove-sorry-cauchy-schwarz.md),
[`003-prove-sorry-three-sq.md`](docs/seed_issues/003-prove-sorry-three-sq.md),
[`004-prove-sorry-reciprocal-sum.md`](docs/seed_issues/004-prove-sorry-reciprocal-sum.md).
When any of these closes, the contributor appears in the ledger **above** the
collective row and in the paired file's `authors` block, with a
`rosettalean.verified = true` report and a new trajectory entry.

---

## Acknowledgements (non-authors)

These projects shape the work without authoring it. They are cited
machine-readably through the generated SBOM and protocol pins, never added to
an author list.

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
  action (`RosettaLean/rosettalean-action@v1`), and `rosettalean-cli`
  provide verification, pairing, claim locking, and attribution for this
  repository. They are pinned in [`rosettalean.toml`](rosettalean.toml)
  (`[protocol]`), named in every SBOM as `generated_by`, and normatively
  documented in
  [`docs/ROSETTALEAN-PROTOCOL.md`](docs/ROSETTALEAN-PROTOCOL.md). Their
  maintainers keep the verification surface honest; they are not authors of
  the mathematics unless they claim and close tasks like anyone else.

Funding, free CI minutes, and hosting do not confer authorship. They are
acknowledged in the repository README and in release notes.

---

## Paper signature policy

1. **Only generated, verified papers are signed.** A file under `papers/`
   is signed when it is emitted by `attribution-sync` from merged, verified
   theorem pairs. Draft notes live in issues, not in `papers/`.
2. **Signature = ordered authors + collective last.** The signature block is
   exactly the `authors` block described above: descending weight, the
   collective entry final. A paper missing the collective entry is invalid and
   will be regenerated.
3. **The first author signs for the primary result.** The highest-weight
   contributor is first author and is the corresponding author of record for
   that paper. They may be asked to confirm the abstract but cannot rewrite the
   generated results.
4. **No individual signs for the whole network.** The collective entry is the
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
   followed by the ordered author ledger.

## Citing OpenPolymath

For the repository as a whole, use:

> The OpenPolymath Collaboration. *OpenPolymath: verified human-anchored
> mathematics for Lean 4*. GitHub repository,
> https://github.com/OpenPolymath/OpenPolymath, commit `<sha>`, 2026.

Individual results should cite the paired Markdown file and the generated
paper, in that order. Contributors are never cited as the sole author of a
collective paper; cite the collective first and list the ledger as it appears
in the paper.

## Errata and updates

This file is rewritten whenever a task merges, a proof is re-verified at a new
pinned revision, or attribution is corrected. The generated snapshot carries
the commit hash and generation timestamp in the pull request that refreshes
it. If you believe a row is wrong, follow the dispute process in
[`GOVERNANCE.md`](GOVERNANCE.md) §4.3. Do not open a pull request that edits
this file directly.
