# Verification record — RosettaLean Contract v1.2 remediation

**Recorded:** 2026-12-03T15:30:00Z (2026-12-03 23:30 Asia/Shanghai)
**Recorded by:** OpenPolymath final v1.2 pass (root agent).
**Status:** PASS for manifest, pair conformance, workflow wiring, anchor-scoped generated files and Lean cross-file visibility.

This record is evidence for the v1.2 delivery tests: (1) manifest and pair
conformance against the current RosettaLean schema, (2) workflow/action
interface alignment and syntax, (3) no binary artifacts or engine code in Git,
and (4) reproducible Lean compilation with cross-file theorem visibility.

## Environment

| Component | Value |
| --- | --- |
| OS | WSL2 Ubuntu 24.04, Linux aarch64, 12 vCPU |
| Lean | `leanprover/lean4:v4.36.0` |
| Lake | 5.0.0-src+611c117 |
| Mathlib | `fc4f59e577feb1a4956671bc04ac18aaaf8cd842` (v4.36.0 tag) |
| RosettaLean checkout | sibling `RosettaLean` checkout (`s772Au/RosettaLean`, editable install of verifier 0.1.0) |
| RosettaLean action | `s772Au/RosettaLean/action@<sha>`, modes `verify` / `claim` / `claim-gc` / `attribution-sync`; pinned to immutable 40-character SHA |

## 1. Manifest conformance (v1.2)

```text
$ rosettalean-verify manifest --config rosettalean.toml --json
"ok": true
manifest-exit=0
```

The manifest now carries the v1.2 safety and protocol fields:

| Section | Value |
| --- | --- |
| `schema_version` | `"1.0"` (v1.2 reviewed increment of the same schema) |
| `[project]` | `name = "openpolymath"`; `joint_attribution = "The OpenPolymath Collaboration"` |
| `[lean]` | Lean `v4.36.0`; Mathlib `fc4f59e577feb1a4956671bc04ac18aaaf8cd842` |
| `[paths]` | `theorems_root = "theorems"`; `registration_files = ["theorems.lean", "OpenPolymath.lean"]` |
| `[collaboration]` | protected files include `.lake/**`, `*.olean`, `*.ilean` and recursive `**/*.olean`, `**/*.ilean` (precompiled-cache poisoning rejected) |
| `[claims]` | `ttl_hours = 2`; `max_active_claims_per_user = 3`; `trusted_claim_bots = ["github-actions[bot]"]` |
| `[rsi]` | `applies_to_labels = ["task:conjecture-rsi", "task:refactor-compress"]`; `compression_metric = "ast_statement_ratio"`; `min_compression_gain = 0.15`; cross-branch bridge and anchor distance gates |
| `[attribution]` | weights `0.25 / 0.30 / 0.20 / 0.25`, sum 1.0; `include_joint_attribution = true` |
| `[verifier]` | `compile_timeout_seconds = 900`; `memory_limit = "8g"` (full `import Mathlib` needs 8g; 4g thrashes page cache, 8g completes in ~51s on the 16GB GitHub runner) |

The RSI gates are now scoped to the two RSI labels, so the three Day-1
`open_sorry` prove-sorry tasks are not blocked by the compression/bridge gates.

## 2. Pair conformance and score scale

```text
$ rosettalean-verify pairs --root . --config rosettalean.toml --json
{
  "ok": true,
  "pairs_checked": 4,
  "violations": []
}
pairs-exit=0
```

All four pairs validate against `frontmatter.schema.json`. As of the 2026-12-03
Day-1 v1.2 baseline (1 verified / 3 `open_sorry`), contributor blocks used
RosettaLean's deterministic **0–100** scale; after Issue `#2` (`cauchy_schwarz_two`)
closed in PR `#3` (`69202e8`) and synced in `703751a`, the repository stands at
**2 verified / 2 `open_sorry`** (`pairs_checked: 4, violations: []`):

| Pair | Status (post-Issue `#2`) | Contributor scores |
| --- | --- | --- |
| `openpolymath.seed_inequalities.amgm_two` | `verified` | `60.0 + 40.0 = 100.0` |
| `openpolymath.seed_inequalities.cauchy_schwarz` | `verified` (closed in Issue `#2` / PR `#3`) | `60.0 + 40.0 = 100.0` |
| `openpolymath.seed_inequalities.three_sq` | `open_sorry` | provisional `100.0` claim pool |
| `openpolymath.seed_inequalities.reciprocal_sum` | `open_sorry` | provisional `100.0` claim pool |

`AUTHORS.md` has `<!-- rosettalean:authors:start -->` / `<!-- rosettalean:authors:end -->`
anchors around the generated table, so the attribution workflow replaces only
the table and preserves the policy prose. `trajectories/index.toml` uses
`# rosettalean:index:start` / `# rosettalean:index:end` and indexes both
verified pairs (`amgm_two` and `cauchy_schwarz`). The slice report
[`papers/2026_seed-inequalities.md`](../papers/2026_seed-inequalities.md) is
`status: draft` at **2 verified / 2 `open_sorry`**.

## 3. Workflow and action interface

| Check | Command/result |
| --- | --- |
| Workflow syntax + actionlint | `actionlint -shellcheck= .github/workflows/*.yml` → exit 0 |
| All GitHub YAML | PyYAML parse → pass (workflows + issue forms) |
| Action inputs | every workflow `with:` key exists in the current `action/action.yml`; no unknown inputs |
| Verify | `pull_request` + `push: branches: [main]` cache warm; `mode: verify`, `sandbox: docker`, `allow-local: "false"`; `contents: read`, `pull-requests: write` (same-repo PR preview comments; GitHub scopes fork `GITHUB_TOKEN`s read-only, handled by `attribution-comment-mode: "best-effort"`); `verify-attribution: "false"`; safe `printf` step summary; standard outputs consumed |
| Claim lock | `issue_comment` handles `/claim`, `/renew`, `/release`; `schedule: */30 * * * *` runs `claim-gc`; repository-global `concurrency.group = "claim-lock-global"` with `cancel-in-progress: false`; `issues: write` |
| Attribution sync | only `push` to `main`; `contents: write`, `issues: write` (reconcile labels on closed task issues), `pull-requests: read`; `mode: attribution-sync` with `sandbox: "docker"`, `allow-local: "false"`, `mathlib-cache: "true"`, `setup-toolchain: "true"`, `build-image: "true"`, `extractor-backend: "lean"`; stages `'theorems/**/*.md'`, `AUTHORS.md`, `papers/sbom/` and `trajectories/index.toml`; loop marker `[skip attribution]` |

Only the trusted main-branch attribution job requests `contents: write`; PR
verification retains `persist-credentials: false`. All four workflow action call
sites reference `s772Au/RosettaLean/action@<sha>` pinned to an immutable
40-character commit SHA.

## 4. Lean verification (unchanged source, re-confirmed)

All six `.lean` files remain free of the Lean 4.36 `module` keyword and use
classic Mathlib-compatible visibility. Verification is performed on a
byte-identical WSL copy so `.lake` content stays out of Git.

**Historical note (2026-12-03 Day-1 baseline):** The hashes and `cauchy_schwarz.lean`
`sorry` warning below reflect the initial 2026-12-03 v1.2 baseline prior to
Issue `#2` (`69202e8`). Since PR `#3`, `cauchy_schwarz.lean` compiles with zero
`sorry` and `pairs_checked: 4` passes with 2 verified / 2 `open_sorry`.

```text
$ lake env lean theorems/seed_inequalities/amgm_two.lean
# exit 0, no diagnostics (zero sorry)

$ lake env lean theorems/seed_inequalities/cauchy_schwarz.lean
theorems/seed_inequalities/cauchy_schwarz.lean:20:8: warning: declaration uses 'sorry'

$ lake env lean theorems/seed_inequalities/three_sq.lean
theorems/seed_inequalities/three_sq.lean:18:8: warning: declaration uses 'sorry'

$ lake env lean theorems/seed_inequalities/reciprocal_sum.lean
theorems/seed_inequalities/reciprocal_sum.lean:19:8: warning: declaration uses 'sorry'

$ lake build
Build completed successfully (18263 jobs).
```

Cross-file visibility was proven with a scratch module (removed after the check):

```lean
import theorems.seed_inequalities.amgm_two

example (x y : ℝ) : 2 * x * y ≤ x ^ 2 + y ^ 2 :=
  OpenPolymath.SeedInequalities.two_mul_mul_le_sq_add_sq x y

#check OpenPolymath.SeedInequalities.two_mul_mul_le_sq_add_sq
#check OpenPolymath.SeedInequalities.sq_add_sq_sub_two_mul
#check OpenPolymath.SeedInequalities.sq_add_sq_ge_two_mul_mul
```

Result: all three declarations resolve across the module boundary after a clean
`lake build`; the scratch module compiled with exit 0.

## 5. Static and content checks

| Check | Result |
| --- | --- |
| TOML parse | `rosettalean.toml`, `lakefile.toml`, `papers/sbom/*.toml`, `trajectories/index.toml` all valid |
| JSON parse | `lake-manifest.json` valid |
| Issue Forms | four templates carry `status:open`, `theorem_id`, `lean_file`, `target_theorem` and `rosettalean_meta`; 6 fixtures carry schema-valid metadata blocks |
| Metric language | no retired proof-line/WHNF metric token remains; RSI docs/templates use `ast_statement_ratio` with `statement_size / (statement_size + proof_size + 1)` |
| Retired references | no old action name, old CLI subcommands, retired claim-TTL field name, `pull-request-target` trigger or action local-sandbox alias input |
| Engine/binary hygiene | 0 `.py`, `.js`, `.sh`, `.rs`, `.go` files; 0 `.olean`, `.ilean`, `.lake` or build artifacts tracked |
| SBOM | `papers/sbom/mathlib-v4.36.0.toml` remains CC-BY-4.0 with 8 resolved transitive entries; v1.2 attribution also emits per-pair infrastructure SBOMs |

## 6. Source hashes

**Historical note (2026-12-03 Day-1 baseline):** Source hashes below record the
2026-12-03 Day-1 snapshot prior to Issue `#2` (`69202e8`) and the live E2E
workflow alignment.

| File | SHA-256 |
| --- | --- |
| `lean-toolchain` | `582a63f8f9c5128067b688778c1051cf1464c3ca9d57b9325025c051c29b774a` |
| `lakefile.toml` | `54220587c9bdc142b78b6a30cfdaeff22fb601b4d6044302fd3e0b65da055755` |
| `lake-manifest.json` | `23fd3a7104dc3bfe1176b4a7467334483db1ffff512f09afdfd3c724936de363` |
| `rosettalean.toml` | `ed24bab66ac14d9fc2a9a414258dcb65e63b8efa29e8a76c1dda136cd2a98df9` |
| `OpenPolymath.lean` | `0e717384311f9e13629cf1335f61a562a8cbb860577f81b26159f8e2f0ead906` |
| `theorems.lean` | `538356235212d305f23ffaed9a6e282794ec1bd547caa6c32f0abafd5e830707` |
| `theorems/seed_inequalities/amgm_two.lean` | `a3b812f3ed6e60cea24fa5e6f13c70a9c8772c5cab133d9c721c7a6813c48172` |
| `theorems/seed_inequalities/cauchy_schwarz.lean` | `de87f465bca2f3806052a538ecdf4689e24bf9631870c4893e8ad4fc4d68fbec` |
| `theorems/seed_inequalities/three_sq.lean` | `95d88d02eba257275646aca54aad48ec3c5355ae372f583386767a4f091b3328` |
| `theorems/seed_inequalities/reciprocal_sum.lean` | `06c702de97c4309548ba7d7641da0b3c41bb1c45c37b3c248e4a32ff0d3cb30b` |
| `trajectories/seed_inequalities/amgm_two.jsonl` | `bca0991ced6c7fc8e2cc5121bc53c874f9844f9033c06147dc7e0bbb9f939f85` |

## 7. Reproduce

```bash
git clone https://github.com/s772Au/OpenPolyMath && cd OpenPolyMath
lake exe cache get
rosettalean-verify manifest --config rosettalean.toml
rosettalean-verify pairs --root . --config rosettalean.toml
lake env lean theorems/seed_inequalities/amgm_two.lean
lake env lean theorems/seed_inequalities/cauchy_schwarz.lean
lake build
```

CI reproduces verification and attribution through `s772Au/RosettaLean/action@<sha>`
pinned to an immutable 40-character commit SHA in `.github/workflows/`.
