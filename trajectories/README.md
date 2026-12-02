# Trajectories

This directory holds the machine-readable record of verified proof trajectories. A trajectory is the append-only JSONL evidence of how a statement was produced: retrieval, alignment, prompt, completion, preflight, compile, repair, verdict, document and write events, each validated against `spec/schemas/trajectory.schema.json`. `index.toml` is the lightweight policy index that lists the verified trajectories. Both are deliberately not a log store.

## Inclusion policy

- **Verified closed proofs only.** A pair may enter `trajectories/index.toml` only when its frontmatter says `status: verified`, its kernel check recorded zero `sorry`, and its trajectory file is present and hash-matching. Trajectories are appended by the repository attribution workflow; they are never created by hand.
- **Pending items are issues, not trajectories.** Open pairs with tracked `sorry` clauses are backlog tasks: they live in their paired Markdown files, in GitHub issues filed from the `[Prove-Sorry]` form, and in the paper's pending table. The three open children of the Day-1 slice are therefore **not** in the index.
- **No large logs.** The index stores identifiers, repository-relative paths, hashes, timestamps, scores and a single-line summary. It must never contain tactic traces, `.olean` / `.ilean` artifacts, build logs, verification dumps or copied report bodies. The verifiable evidence for an entry is the Lean source plus the trajectory hash.
- **Regenerated wholesale.** `index.toml` is generated, overwritten atomically on each attribution run and never hand-edited. A hand edit is detected as drift by static admission.

## Trajectory files

A trajectory file lives at `trajectories/<domain>/<name>.jsonl`. Its first line is a header record:

~~~json
{"kind":"trajectory_header","schema_version":"1.0","id":"openpolymath.seed_inequalities.amgm_two","created_at":"2026-12-02T06:30:00Z","task":{"type":"nl2lean","lean_file":"theorems/seed_inequalities/amgm_two.lean","provider":"openpolymath-bootstrap"}}
~~~

Every later line is an event record with `kind`, `seq`, `ts`, `event` and `data`. Trajectories are addressed by **sha256 over the raw file bytes**; the paired frontmatter `trajectory_hash` records that digest, and a `verified` pair whose hash does not match the committed bytes fails the pair check.

## Index entry fields

| Field | Meaning |
|-------|---------|
| `id` | Stable pair id matching the paired Markdown frontmatter, e.g. `openpolymath.seed_inequalities.amgm_two`. |
| `lean_file` | Repository-relative path of the verified Lean source. |
| `status` | `verified` for every admitted entry. |
| `source_ref` | The literature citation copied from the paired frontmatter. |
| `trajectory_file` | Repository-relative path of the JSONL record. |
| `trajectory_hash` | `sha256:<64 hex>` digest of the trajectory file bytes. |
| `joint_attribution` | The project joint attribution; always final. |
| `verified_at` | ISO-8601 UTC verification timestamp copied from the pair. |
| `dependencies` | `{name, layer}` list copied from the pair, with `layer` in `infrastructure` or `project`. |
| `contributors` | Score-descending individuals from the paired frontmatter; the joint attribution is not repeated inside a trajectory entry. |
| `summary` | One-sentence description of the proof, short enough to keep the index small. |

## Current contents

`index.toml` currently contains exactly one trajectory, `openpolymath.seed_inequalities.amgm_two`, for the verified two-variable AM–GM seed. It is paired with [theorems/seed_inequalities/amgm_two.md](../theorems/seed_inequalities/amgm_two.md) and [amgm_two.lean](../theorems/seed_inequalities/amgm_two.lean), and it is the trajectory cited in Appendix B of [papers/2026_seed-inequalities.md](../papers/2026_seed-inequalities.md).

## Validation

`index.toml` must be valid TOML with `schema_version = "1.0"`; CI parses it with a standard TOML 1.0 loader. The repository-level check that must stay green is:

~~~bash
rosettalean-verify manifest --config rosettalean.toml
rosettalean-verify pairs --root . --config rosettalean.toml
~~~

## License

This README and the generated index are documentation licensed under [CC BY 4.0](../LICENSE-DOCS). The index is CC-BY-4.0 metadata describing Apache-2.0 Lean sources.
