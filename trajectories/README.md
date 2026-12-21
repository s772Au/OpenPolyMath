# Trajectories

This directory holds the machine-readable record of verified proof trajectories. A trajectory is the append-only JSONL evidence of how a statement was produced: retrieval, alignment, prompt, completion, preflight, compile, repair, verdict, document and write events, each validated against `spec/schemas/trajectory.schema.json`. `index.toml` is the lightweight policy index that lists the verified trajectories. Both are deliberately not a log store.

## Inclusion policy

- **Verified closed proofs only.** A pair may enter `trajectories/index.toml` only when its frontmatter says `status: verified`, its kernel check recorded zero `sorry`, and its trajectory file is present and hash-matching. Trajectories are appended by the repository attribution workflow; they are never created by hand.
- **Pending items are issues, not trajectories.** An open pair with a tracked `sorry` clause is a backlog task: it lives in its paired Markdown file, in the GitHub issue filed from the `[Prove-Sorry]` form, and in the paper's pending table. Since Issues `#2`, `#4` and `#6` closed, no seed child is open and all four are indexed.
- **No large logs.** The index stores identifiers, repository-relative paths, hashes, timestamps, scores and a single-line summary. It must never contain tactic traces, `.olean` / `.ilean` artifacts, build logs, verification dumps or copied report bodies. The verifiable evidence for an entry is the Lean source plus the trajectory hash.
- **Regenerated inside anchors.** `index.toml` carries `# rosettalean:index:start` / `# rosettalean:index:end`; the attribution workflow replaces only the block between them and never touches the surrounding policy header. Hand-editing the anchored block is drift.

## Trajectory files

A trajectory file lives at `trajectories/<domain>/<name>.jsonl`. Its first line is a header record:

~~~json
{"kind":"trajectory_header","schema_version":"1.0","id":"openpolymath.seed_inequalities.amgm_two","created_at":"2026-12-02T06:30:00Z","task":{"type":"nl2lean","lean_file":"theorems/seed_inequalities/amgm_two.lean","provider":"openpolymath-bootstrap"}}
~~~

Every later line is an event record with `kind`, `seq`, `ts`, `event` and `data`. Trajectories are addressed by **sha256 over the raw file bytes**; the paired frontmatter `trajectory_hash` records that digest, and a `verified` pair whose hash does not match the committed bytes fails the pair check.

## Index entry fields (v1.1 generated block)

| Field | Meaning |
|-------|---------|
| `theorem_file` | Repository-relative path of the verified Lean source. |
| `path` | Repository-relative path of the JSONL trajectory record. |
| `sha256` | `sha256:<64 hex>` digest of the trajectory file bytes. |
| `dag_hash` | Canonical Proof DAG hash for the verified pair. |
| `status` | `verified` for every admitted entry. |

The paired frontmatter remains the authority for `id`, `source_ref`, `dependencies` and contributor scores; the index is a compact path/hash index.

## Current contents

`index.toml` currently indexes four verified trajectories inside its `# rosettalean:index:start` / `# rosettalean:index:end` block: `amgm_two` (the Day-1 root), `cauchy_schwarz` (closed in Issue `#2` / PR `#3`), `three_sq` (Issue `#4` / PR `#5`) and `reciprocal_sum` (Issue `#6` / PR `#7`). The paired frontmatter remains the authority for `id`, `source_ref`, `dependencies` and contributor scores; `index.toml` is a compact path/hash index cited in Appendix B of [papers/2026_seed-inequalities.md](../papers/2026_seed-inequalities.md).

## Validation

`index.toml` must be valid TOML with `schema_version = "1.0"`; CI parses it with a standard TOML 1.0 loader. The repository-level check that must stay green is:

~~~bash
rosettalean-verify manifest --config rosettalean.toml
rosettalean-verify pairs --root . --config rosettalean.toml
~~~

## License

This README and the generated index are documentation licensed under [CC BY 4.0](../LICENSE-DOCS). The index is CC-BY-4.0 metadata describing Apache-2.0 Lean sources.
