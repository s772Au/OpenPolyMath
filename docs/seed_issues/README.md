# Seed Issue Fixtures

This directory contains six checked-in renderings of the Day-1 OpenPolymath task
issues, one per issue form template. They are **documentation and demo inputs, not
live issues**: nothing in this directory is tracked by a GitHub issue tracker, no
label is applied, no claim is active, and no automation consumes these files as
tasks. `rosettalean-cli` acts on real GitHub issues only; a fixture becomes a real
task only when a maintainer files it through the corresponding issue form.

The fixtures exist for three reasons. They document exactly how the standard task
envelope renders for each template, they let a maintainer recreate the Day-1 issue
set on a fresh tracker without rewriting the bodies, and they give reviewers a
machine-parseable example of the issue metadata block that `rosettalean-cli` reads.

## Template mapping

| File | Template | Title prefix | Labels applied | Demo issue | Anchor |
|------|----------|--------------|----------------|------------|--------|
| [001-formalize-hardy-littlewood-plya.md](001-formalize-hardy-littlewood-plya.md) | [`01-formalize.yml`](../../.github/ISSUE_TEMPLATE/01-formalize.yml) | `[Formalize] ` | `task:formalize`, `status:open` | #1 | none |
| [002-prove-sorry-cauchy-schwarz.md](002-prove-sorry-cauchy-schwarz.md) | [`02-prove-sorry.yml`](../../.github/ISSUE_TEMPLATE/02-prove-sorry.yml) | `[Prove-Sorry] ` | `task:prove-sorry`, `status:open` | #2 | #1 |
| [003-prove-sorry-three-sq.md](003-prove-sorry-three-sq.md) | [`02-prove-sorry.yml`](../../.github/ISSUE_TEMPLATE/02-prove-sorry.yml) | `[Prove-Sorry] ` | `task:prove-sorry`, `status:open` | #3 | #1 |
| [004-prove-sorry-reciprocal-sum.md](004-prove-sorry-reciprocal-sum.md) | [`02-prove-sorry.yml`](../../.github/ISSUE_TEMPLATE/02-prove-sorry.yml) | `[Prove-Sorry] ` | `task:prove-sorry`, `status:open` | #4 | #1 |
| [005-conjecture-rsi-reciprocal-bridge.md](005-conjecture-rsi-reciprocal-bridge.md) | [`03-conjecture-rsi.yml`](../../.github/ISSUE_TEMPLATE/03-conjecture-rsi.yml) | `[Conjecture-RSI] ` | `task:conjecture-rsi`, `status:open` | #5 | #1 |
| [006-refactor-compress-amgm-helper.md](006-refactor-compress-amgm-helper.md) | [`04-refactor-compress.yml`](../../.github/ISSUE_TEMPLATE/04-refactor-compress.yml) | `[Refactor-Compress] ` | `task:refactor-compress`, `status:open` | #6 | #1 |

The demo issue numbers follow the fixture numbers: fixture 001 would be issue #1,
fixture 002 issue #2, and so on. Issue #1 is the human-anchored formalization seed;
every later fixture names it as its `anchor_issue`, which is what "anchor issue #1"
means in the bodies below. When these bodies are filed on a live tracker, the
tracker assigns the actual numbers; the numbering here is metadata for reproduction,
not a claim about an existing tracker.

## Fixture metadata block

Each fixture begins with a short HTML comment block so that a script can read the
template, title and labels without parsing the rendered body:

```html
<!--
template: 02-prove-sorry
title: [Prove-Sorry] cauchy_schwarz_two (two-dimensional Cauchy-Schwarz)
labels: task:prove-sorry, status:open
fixture: 002
demo_issue: 2
documentation_only: true
-->
```

The keys are fixed: `template` (the issue-form stem without extension), `title`
(the full issue title including the required selector prefix), `labels` (the
comma-separated labels the form applies, including `status:open`), `fixture` (this
directory's numbering), `demo_issue` (the demo tracker number used by cross-references),
and `documentation_only` (always `true`, so a script can refuse to import it as a live
task). The rendered body follows the block and uses `### ` headings whose labels match
the field headings in the issue form.

## Issue metadata block

Every task issue body must contain exactly one `<!-- rosettalean:meta ... -->` block
as the value of the form field labelled **RosettaLean metadata block**. The block is
YAML validated against the upstream
[`issue-meta.schema.json`](https://github.com/s772Au/RosettaLean/blob/main/spec/schemas/issue-meta.schema.json):
`theorem_id`, `lean_file`, `statement` and `source_ref` are required, while
`lean_name`, `title`, `domain`, `dependencies`, `priority` and `claim_timeout_hours`
are optional. `rosettalean-cli` lists candidate issues by the `status:open` label and
ignores any issue whose body has no block, more than one block or a block that fails
schema validation. A real fixture block, from this directory, looks like this:

```yaml
<!-- rosettalean:meta
theorem_id: openpolymath.seed_inequalities.cauchy_schwarz
lean_file: theorems/seed_inequalities/cauchy_schwarz.lean
statement: "∀ a b c d : ℝ, (a * c + b * d) ^ 2 ≤ (a ^ 2 + b ^ 2) * (c ^ 2 + d ^ 2)"
source_ref: "Hardy, Littlewood & Pólya, Inequalities, 2nd edition, 1952, Chapter II (Cauchy-Schwarz; two-variable quadratic form)"
lean_name: OpenPolymath.SeedInequalities.cauchy_schwarz_two
domain: seed_inequalities
-->
```

The block is the machine-readable envelope, so it must carry real values taken from
the paired Markdown frontmatter and the public human source. The fixtures below use
real `theorem_id`, `lean_file` and `target_theorem` values; do not file an issue with
copy-pasted placeholder identifiers.

## Heading sets

Every `### ` heading in a fixture body must be one of the field labels declared by
the matching issue form, in the same order. The expected heading sets are:

- `[Formalize]`: Human source; Mathematical branch; Theorem id; Paired Lean file;
  Target theorem name; RosettaLean metadata block; Target theorem statement; Mathlib
  dependencies; Existing-Mathlib search evidence; sorry decomposition plan; Novelty
  rationale; Contribution terms; Automation consent.
- `[Prove-Sorry]`: Theorem id; Paired Lean file; Target theorem name; RosettaLean
  metadata block; Goal state; Context slice; Human-anchor issue; Expected effort;
  Claim terms; Contributor license acknowledgement.
- `[Conjecture-RSI]`: Theorem id; Paired Lean file; Target theorem name; RosettaLean
  metadata block; Proposed theorem statement; Compression gain estimate; Compression
  evidence; Bridge source branch; Bridge target branch; Bridge evidence; Anchor Issue;
  Novelty argument; Proof sketch; Anti-mediocrity gates; Contributor license
  acknowledgement.
- `[Refactor-Compress]`: Theorem id; Paired Lean file; Target theorem name;
  RosettaLean metadata block; Target Lean files; Repeated proof pattern; Proposed
  abstraction; Expected line reduction; Compression gain estimate; Proof DAG nodes
  touched; Downstream recheck plan; Compression gate; Contributor license
  acknowledgement.

## How to recreate a live issue

1. Open the matching issue form (for example
   `.github/ISSUE_TEMPLATE/02-prove-sorry.yml`) in the repository web UI.
2. Copy the `template`, `title` and `labels` values from the fixture comment block
   into the form; the form applies both the `task:` label and `status:open`.
3. Fill the fields with the real `theorem_id`, `lean_file` and `target_theorem`, and
   paste the fixture body metadata block into the dedicated **RosettaLean metadata
   block** field. The body must end up with exactly one such block.
4. Tick every required checkbox; the `[Conjecture-RSI]` and `[Refactor-Compress]` forms
   require all anti-mediocrity gate acknowledgements.
5. File the issue. `rosettalean-cli status --limit 5` should list the new candidate,
   and a worker claims it by commenting `/claim <worker-id>` (or by running
   `rosettalean-cli run --issue <number> --verifier-backend local`, which performs the
   same claim sequence).
6. Do not edit the checked-in fixture when the live issue evolves; the fixture records
   the Day-1 rendering, while the live issue is the tracked artifact.

## Claim and CLI quick reference

The current volunteer client and claim protocol are the only supported workflow;
retired commands must not be reintroduced into these fixtures or into the issue forms.

- Candidate scan and claim: `rosettalean-cli status --limit 5`, then
  `/claim <worker-id>`. A conforming referee answers `/claimed-by @<login> until
  <ISO-8601 UTC>`; without a bot, the earliest `/claim` after the last `/release`
  owns the issue for `[claims].ttl_hours = 2` hours. A worker renews with
  `/renew <worker-id> <ISO-8601 UTC>`, releases with `/release <worker-id>` and
  announces the pull request with `/done <PR-number> <worker-id>`. At most
  `[claims].max_active_claims_per_user = 3` claims are active per contributor.
- Claim-and-prove run: `rosettalean-cli run --issue <number> --verifier-backend local`.
- Local admission check:
  `rosettalean-cli verify-local --repo . --files theorems/<branch>/<name>.lean
  --verifier-backend local --allow-local-sandbox`.
- CI admission: the composite action `s772Au/RosettaLean/action` (SHA-pinned in `.github/workflows/`).
- Paired frontmatter uses the current field names: required `id`, `lean_file`,
  `status`, `source_ref`, `dependencies`, `contributors`, `joint_attribution` and
  `trajectory_hash`; optional `schema_version: 1`, `title`, `domain` and
  `formal_statement`. The frontmatter `status: verified` marks a closed zero-`sorry`
  pair, while `status: open_sorry` marks a tracked open task.

## The Day-1 content map

The three `[Prove-Sorry]` fixtures correspond one-to-one with the three Day-1 child
Lean modules: [cauchy_schwarz.lean](../../theorems/seed_inequalities/cauchy_schwarz.lean)
closed via Issue `#2` / PR `#3` (`69202e8`), [three_sq.lean](../../theorems/seed_inequalities/three_sq.lean)
closed via Issue `#4` / PR `#5` (`7ca55d5`), and
[reciprocal_sum.lean](../../theorems/seed_inequalities/reciprocal_sum.lean) closed via
Issue `#6` / PR `#7` (`b32b841`), all with zero `sorry`; the
`[Conjecture-RSI]` fixture corresponds to the reciprocal-sum node, which it proposes
as a bridge; and the `[Refactor-Compress]` fixture proposes lifting the
completing-the-square helper out of
[amgm_two.lean](../../theorems/seed_inequalities/amgm_two.lean). The anti-mediocrity
numbers quoted in the RSI fixture are checked against `rosettalean.toml` `[rsi]`:
`min_compression_gain = 0.15`, `require_cross_branch_bridge = true` and
`max_human_anchor_distance = 2`.

## Validation

The fixtures are documentation, not generated output, and no workflow currently
enforces their content. A maintainer changing one should run a lightweight check:
exactly one leading fixture comment block with a fixed key set and
`documentation_only: true`; a declared `template` that matches the heading set for
that template; exactly one schema-valid `<!-- rosettalean:meta ... -->` block per
fixture; every `### ` heading equal to a field label from the matching form; no
unfilled placeholders or example identifiers; and no retired command names. The
`rosettalean-cli` parser is the reference implementation for the metadata block, so
a fixture block should also be run through PyYAML plus the upstream
[`issue-meta.schema.json`](https://github.com/s772Au/RosettaLean/blob/main/spec/schemas/issue-meta.schema.json).

## License

Fixtures are documentation licensed under [CC BY 4.0](../../LICENSE-DOCS). They
describe Apache-2.0 Lean sources ([LICENSE-CODE](../../LICENSE-CODE)) and are
attributed to The OpenPolymath Collaboration.
