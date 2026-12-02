# Seed Issue Fixtures

This directory contains six checked-in renderings of the Day-1 OpenPolymath task issues, one per issue template. They are **documentation and demo inputs, not live issues**: nothing in this directory is tracked by a GitHub issue tracker, no label is applied, no claim is active, and no automation consumes these files as tasks. RosettaLean acts on real GitHub issues only; a fixture becomes a real task only when a maintainer files it through the corresponding issue form.

The fixtures exist for three reasons. They document exactly how the openpolymath-task/v1 fields render for each template, they let a maintainer recreate the Day-1 issue set on a fresh tracker without rewriting the bodies, and they give reviewers a machine-parseable example of the metadata block that the fixture convention uses.

## Template mapping

| File | Template | Title prefix | Label | Demo issue | Anchor |
|------|----------|--------------|-------|------------|--------|
| [001-formalize-hardy-littlewood-plya.md](001-formalize-hardy-littlewood-plya.md) | [`01-formalize.yml`](../../.github/ISSUE_TEMPLATE/01-formalize.yml) | `[Formalize]` | `task:formalize` | #1 | none |
| [002-prove-sorry-cauchy-schwarz.md](002-prove-sorry-cauchy-schwarz.md) | [`02-prove-sorry.yml`](../../.github/ISSUE_TEMPLATE/02-prove-sorry.yml) | `[Prove-Sorry]` | `task:prove-sorry` | #2 | #1 |
| [003-prove-sorry-three-sq.md](003-prove-sorry-three-sq.md) | [`02-prove-sorry.yml`](../../.github/ISSUE_TEMPLATE/02-prove-sorry.yml) | `[Prove-Sorry]` | `task:prove-sorry` | #3 | #1 |
| [004-prove-sorry-reciprocal-sum.md](004-prove-sorry-reciprocal-sum.md) | [`02-prove-sorry.yml`](../../.github/ISSUE_TEMPLATE/02-prove-sorry.yml) | `[Prove-Sorry]` | `task:prove-sorry` | #4 | #1 |
| [005-conjecture-rsi-reciprocal-bridge.md](005-conjecture-rsi-reciprocal-bridge.md) | [`03-conjecture-rsi.yml`](../../.github/ISSUE_TEMPLATE/03-conjecture-rsi.yml) | `[Conjecture-RSI]` | `task:conjecture-rsi` | #5 | #1 |
| [006-refactor-compress-amgm-helper.md](006-refactor-compress-amgm-helper.md) | [`04-refactor-compress.yml`](../../.github/ISSUE_TEMPLATE/04-refactor-compress.yml) | `[Refactor-Compress]` | `task:refactor-compress` | #6 | #1 |

The demo issue numbers follow the fixture numbers: fixture 001 would be issue #1, fixture 002 issue #2, and so on. Issue #1 is the human-anchored formalization seed; every later fixture names it as its `anchor_issue`, which is what "anchor issue #1" means in the bodies below. When these bodies are filed on a live tracker, the tracker assigns the actual numbers; the numbering here is metadata for reproduction, not a claim about an existing tracker.

## Fixture metadata block

Each fixture begins with a short HTML comment block so that a script can read the template, title and labels without parsing the rendered body:

```html
<!--
template: 02-prove-sorry
title: [Prove-Sorry] cauchy_schwarz_two (two-dimensional Cauchy-Schwarz)
labels: task:prove-sorry
fixture: 002
demo_issue: 2
documentation_only: true
-->
```

The keys are fixed: `template` (the issue-form stem without extension), `title` (the full issue title including the required selector prefix), `labels` (the comma-separated labels the form applies), `fixture` (this directory's numbering), `demo_issue` (the demo tracker number used by cross-references), and `documentation_only` (always `true`, so a script can refuse to import it as a live task). The rendered body follows the block and uses `### ` headings whose labels match the field headings in the issue form.

## How to recreate a live issue

1. Open the matching issue form (for example `.github/ISSUE_TEMPLATE/02-prove-sorry.yml`) in the repository web UI, or run `gh issue create --template 02-prove-sorry.yml`.
2. Copy the `template`, `title` and `labels` values from the fixture block into the form.
3. Paste the rendered body (everything after the comment block) into the body field, or fill the fields directly; the `### ` headings preserve the field values.
4. Tick every required checkbox; the `[Conjecture-RSI]` and `[Refactor-Compress]` forms require all anti-mediocrity gate acknowledgements.
5. Do not edit the checked-in fixture when the live issue evolves; the fixture records the Day-1 rendering, while the live issue is the tracked artifact.

## Validation

The fixtures are documentation, not generated output, and no workflow currently enforces their content. A maintainer changing one should run a lightweight check: exactly one leading metadata block, `documentation_only: true`, a declared `template` that matches the heading set for that template, and no placeholder text. The expected heading sets are:

- `[Formalize]`: Human source; Mathematical branch; Paired Lean path; Target theorem identifier; Target theorem statement; Mathlib dependencies; Existing-Mathlib search evidence; sorry decomposition plan; Novelty rationale; Contribution terms.
- `[Prove-Sorry]`: Lean file path; Target theorem name; Goal state; Context slice; Human-anchor issue; Expected effort; Claim terms; Contributor license acknowledgement.
- `[Conjecture-RSI]`: Proposed theorem statement; Compression gain estimate; Compression evidence; Bridge source branch; Bridge target branch; Bridge evidence; Anchor Issue; Novelty argument; Proof sketch; Anti-mediocrity gates.
- `[Refactor-Compress]`: Target Lean files; Repeated proof pattern; Proposed abstraction; Expected line reduction; Compression gain estimate; Proof DAG nodes touched; Downstream recheck plan; Compression gate.

The three `[Prove-Sorry]` fixtures correspond one-to-one with the three open Lean modules ([cauchy_schwarz.lean](../../theorems/seed_inequalities/cauchy_schwarz.lean), [three_sq.lean](../../theorems/seed_inequalities/three_sq.lean), [reciprocal_sum.lean](../../theorems/seed_inequalities/reciprocal_sum.lean)); the `[Conjecture-RSI]` fixture corresponds to the reciprocal-sum node, which it proposes as a bridge; and the `[Refactor-Compress]` fixture proposes lifting the completing-the-square helper out of [amgm_two.lean](../../theorems/seed_inequalities/amgm_two.lean). The anti-mediocrity numbers quoted in the RSI fixtures are checked against `rosettalean.toml` `[rsi]`: `min_compression_gain = 0.15`, `require_cross_branch_bridge = true` and `max_human_anchor_distance = 2`.

## License

Fixtures are documentation licensed under [CC BY 4.0](../../LICENSE-DOCS). They describe Apache-2.0 Lean sources ([LICENSE-CODE](../../LICENSE-CODE)) and are attributed to The OpenPolymath Collaboration.
