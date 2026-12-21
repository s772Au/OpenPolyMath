# Verification record

## Release verification · 2026-12-21

All four verified pairs and all six declarations are available through
`import OpenPolymath`. The proof bodies and statements are unchanged.
The workflows pin [RosettaLean 08baadf1](https://github.com/s772Au/RosettaLean/commit/08baadf18332dd8165afcc5db08ce143f84233db)
and use its v1.1 contract. The manifest identifies the repository owner
`s772Au` as maintainer. The Action refreshes the optional attribution table
from the same contributor data as the frontmatter. The AM–GM table now
reports OpenPolymath Bootstrap at 100.0. All four trajectory hashes agree
with their paired documents and the index.

A clean build with the pinned Mathlib cache completed all 18,263 Lake jobs.
A scratch file importing only `OpenPolymath` resolved all six declarations.
Each `#print axioms` result contained exactly `propext`, `Classical.choice`
and `Quot.sound`. None depended on `sorryAx`.

With an empty project build cache and the package dependencies mounted
read-only, the network-disabled Docker verifier compiled both changed modules.
The type audit passed and all three declarations in the edited pair passed
the axiom audit. The proof DAG preview passed the RSI checks.

The following historical runs preserve their original tool versions, hashes
and working-tree context. The reproduction commands at the end apply to this revision.

## Historical check (2026-12-20) — four verified / 0 `open_sorry`

**Status:** PASS for proofs, kernel admission and metadata totals on the current
working tree at HEAD `badccaa` (the 13 original pending tracked files plus the
`OpenPolymath.lean` module-comment correction are uncommitted). All four seed pairs
are closed, kernel-checked and zero-`sorry`; Issues `#2`, `#4` and `#6` are merged.
RosettaLean manifest, pair conformance, static preflight and the network-denied
DockerSandbox kernel check all pass on the current sources. This section supersedes
the snapshot numbers in §4 and the earlier 2026-12-14 draft of this section.

**Environment.** WSL2 Ubuntu 24.04.5 LTS, Linux aarch64, 12 vCPU, 15 GiB RAM; Lean
`4.36.0` (commit `611c117bfaf7b7ae1cfcf246ce6fba31e8f509e9`), Lake
`5.0.0-src+611c117`, Mathlib `fc4f59e577feb1a4956671bc04ac18aaaf8cd842`. Checks ran
in an isolated WSL copy of the working tree with a local copy of the pinned Mathlib
`.lake` cache; no network fetch was needed. The Docker check used the workflow-pinned
RosettaLean snapshot `306f94b1f67351c7cbcaf09e442f9d50012c24a1` (verifier `0.1.0`);
the static checks were also repeated with sibling HEAD `b343de84c8adb2e348612a2cfb6578fb2da92ab3`.

| Pair | `theorems/seed_inequalities/<name>.lean` | `lake env lean` | `#print axioms` (all public declarations) |
| --- | --- | --- | --- |
| `amgm_two` | `a3b812f3ed6e60cea24fa5e6f13c70a9c8772c5cab133d9c721c7a6813c48172` | exit 0, no diagnostics | `[propext, Classical.choice, Quot.sound]` |
| `cauchy_schwarz` | `bb0f9bd3da5549017d7dc7da74661e9a975deb7811f5d559d5074acb060a15da` | exit 0, no diagnostics | `[propext, Classical.choice, Quot.sound]` |
| `three_sq` | `557fc8dce83e9bdf1996d89be37d5009121df4d74e2b7793667c9176f2f90338` | exit 0, no diagnostics | `[propext, Classical.choice, Quot.sound]` |
| `reciprocal_sum` | `2cc6751e8cb61cd3e6793bf571ccf99ce506db50d9545f8a9decb30b1e0c48ff` | exit 0, no diagnostics | `[propext, Classical.choice, Quot.sound]` |

```text
$ for f in amgm_two cauchy_schwarz three_sq reciprocal_sum; do
    lake env lean theorems/seed_inequalities/$f.lean > lean-$f.log 2>&1
    echo "$f EXIT=$? bytes=$(wc -c < lean-$f.log)"
  done
amgm_two EXIT=0 bytes=0
cauchy_schwarz EXIT=0 bytes=0
three_sq EXIT=0 bytes=0
reciprocal_sum EXIT=0 bytes=0

$ lake build
Build completed successfully (18263 jobs).
BUILD_EXIT=0
```

**CI-equivalent sandbox check.** The same verifier the action uses was run against the
four sources with `--backend docker` (`--network=none`, read-only container, Mathlib
pinned cache mounted read-only):

```text
$ python3 -m rosettalean_verifier.cli verify --backend docker \
    --root . --config rosettalean.toml --json <the four .lean files>
{"ok": true, "exit_code": 0, "backend": "docker", "network_enforced": true,
 "duration_s": 51.252, "diagnostics": [], "sorry_warnings": [],
 "axiom_audit": [], "failed_checks": [], "timed_out": false}
```

`rosettalean-verify manifest` returns `"ok": true`; `pairs` returns
`{"ok": true, "pairs_checked": 4, "violations": []}`; `preflight` reports
`"ok": true`, the four scanned source paths in `files_scanned`,
`lines_scanned: 132` and `violations: []`.

The `lake build` ran 18,263 jobs and finished successfully; all four per-file
`lake env lean` runs exited 0 with zero-byte logs.

The only build-level diagnostic is the informational module-system advisory
(`imports Mathlib from package mathlib, which is designed for use with the module
system; consider adding module to the start of this file`); it does not affect the
kernel check or admission. The zero-byte per-file logs mean no `declaration uses
'sorry'` warning was emitted.

**Axiom audit.** A scratch module importing all four pairs and running `#print axioms`
on all six public declarations — `sq_add_sq_sub_two_mul`,
`two_mul_mul_le_sq_add_sq`, `sq_add_sq_ge_two_mul_mul`, `cauchy_schwarz_two`,
`three_sq_inequality` and `reciprocal_sum_three` — reports exactly
`[propext, Classical.choice, Quot.sound]` for each. `sorryAx` does not appear, so no
public declaration depends on a placeholder proof.

**Historical attribution discrepancy.** On 2026-12-20 the AM–GM body still showed the
initial 60/40 attribution. The release check above supersedes that table.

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

The RSI gates are scoped to the two RSI labels, so ordinary `[Prove-Sorry]` tasks
(including the three Day-1 children, since closed) are not blocked by the
compression/bridge gates.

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

All four pairs validate against `frontmatter.schema.json`. The 2026-12-03 Day-1
v1.2 baseline was one verified and three `open_sorry`; contributor blocks use
RosettaLean's deterministic **0–100** scale. After Issue `#2` (`cauchy_schwarz_two`,
PR `#3`, `69202e8`), Issue `#4` (`three_sq_inequality`, PR `#5`, `7ca55d5`) and
Issue `#6` (`reciprocal_sum_three`, PR `#7`, `b32b841`), the 2026-12-20 working
tree on HEAD `badccaa` is **4 verified / 0 `open_sorry`**
(`pairs_checked: 4, violations: []`):

| Pair | Status (2026-12-20) | Frontmatter contributor scores |
| --- | --- | --- |
| `openpolymath.seed_inequalities.amgm_two` | `verified` | OpenPolymath Bootstrap `100.0 = 100.0` |
| `openpolymath.seed_inequalities.cauchy_schwarz` | `verified` (Issue `#2` / PR `#3`) | s772Au `60.0` + OpenPolymath Bootstrap `40.0` = `100.0` |
| `openpolymath.seed_inequalities.three_sq` | `verified` (Issue `#4` / PR `#5`) | s772Au `55.56` + OpenPolymath Bootstrap `44.44` = `100.0` |
| `openpolymath.seed_inequalities.reciprocal_sum` | `verified` (Issue `#6` / PR `#7`) | s772Au `59.88` + OpenPolymath Bootstrap `40.12` = `100.0` |

The cumulative ledger sums those pair-level scores to `400.0`: OpenPolymath
Bootstrap `224.56` across four verified pairs and s772Au `175.44` across three.

`AUTHORS.md` has `<!-- rosettalean:authors:start -->` / `<!-- rosettalean:authors:end -->`
anchors around the generated table, so the attribution workflow replaces only
the table and preserves the policy prose. `trajectories/index.toml` uses
`# rosettalean:index:start` / `# rosettalean:index:end` and indexes all four
verified pairs (`amgm_two`, `cauchy_schwarz`, `three_sq` and `reciprocal_sum`).
The slice report
[`papers/2026_seed-inequalities.md`](../papers/2026_seed-inequalities.md) is
`status: verified` at **four verified / 0 `open_sorry`**.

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
`sorry`, and after Issues `#4` and `#6` all four pairs compile with zero diagnostics
on the 2026-12-20 working tree (see the Current state section).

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
| Working-tree acceptance (2026-12-20) | paired frontmatters, zero-`sorry` scan, trajectory sha256 vs index/frontmatter, Lean/Mathlib pin lockstep, action SHA pin and ledger sum (400.0 = 4 × 100.0) all pass on HEAD `badccaa` plus pending edits; six-declaration axiom audit passes; legacy `amgm_two.md` attribution-table drift is recorded above |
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

**Archived working tree (2026-12-20, HEAD `badccaa`; pending documentation/metadata edits):**

| File | SHA-256 |
| --- | --- |
| `OpenPolymath.lean` | `7d1ae0bdb3d1f08a3e84ed8eb6ce7b16c14a5dda620667209c58ac2978e3b129` |
| `theorems.lean` | `538356235212d305f23ffaed9a6e282794ec1bd547caa6c32f0abafd5e830707` |
| `theorems/seed_inequalities/amgm_two.lean` | `a3b812f3ed6e60cea24fa5e6f13c70a9c8772c5cab133d9c721c7a6813c48172` |
| `theorems/seed_inequalities/cauchy_schwarz.lean` | `bb0f9bd3da5549017d7dc7da74661e9a975deb7811f5d559d5074acb060a15da` |
| `theorems/seed_inequalities/three_sq.lean` | `557fc8dce83e9bdf1996d89be37d5009121df4d74e2b7793667c9176f2f90338` |
| `theorems/seed_inequalities/reciprocal_sum.lean` | `2cc6751e8cb61cd3e6793bf571ccf99ce506db50d9545f8a9decb30b1e0c48ff` |
| `trajectories/seed_inequalities/amgm_two.jsonl` | `bca0991ced6c7fc8e2cc5121bc53c874f9844f9033c06147dc7e0bbb9f939f85` |
| `trajectories/seed_inequalities/cauchy_schwarz.jsonl` | `b0be89911dbc31785b33a476b6aa69a02746b658fe53a69a4502f8d0cbe90109` |
| `trajectories/seed_inequalities/three_sq.jsonl` | `1db9ffcca0d226e239ef5b40c2f2646f05562c58bc209407ddcb6a392b2fc4f8` |
| `trajectories/seed_inequalities/reciprocal_sum.jsonl` | `0a7ba3a70b325a96dd9fbdef0817d51e49e7a19d41979852061a7ddea41ccf77` |

## Release source hashes

| File | SHA-256 |
| --- | --- |
| `OpenPolymath.lean` | `135804fc48741e6ce2ce644b5a4a572cf63e4ce0451aec2b58703dec2eead307` |
| `theorems.lean` | `538356235212d305f23ffaed9a6e282794ec1bd547caa6c32f0abafd5e830707` |
| `theorems/seed_inequalities/amgm_two.lean` | `fa7ca3b9399777e7a7a6d7e1f03c175e8ec9566f21080df1a3096b7d492d7fc9` |
| `theorems/seed_inequalities/cauchy_schwarz.lean` | `bb0f9bd3da5549017d7dc7da74661e9a975deb7811f5d559d5074acb060a15da` |
| `theorems/seed_inequalities/reciprocal_sum.lean` | `2cc6751e8cb61cd3e6793bf571ccf99ce506db50d9545f8a9decb30b1e0c48ff` |
| `theorems/seed_inequalities/three_sq.lean` | `557fc8dce83e9bdf1996d89be37d5009121df4d74e2b7793667c9176f2f90338` |
| `rosettalean.toml` | `692bf0fdbbcc28e6508a5789e89a7ecd00c355ca564389a038336565a3bc9bc0` |

## 7. Reproduce

```bash
git clone https://github.com/s772Au/OpenPolyMath && cd OpenPolyMath
lake exe cache get
rosettalean-verify manifest --config rosettalean.toml
rosettalean-verify pairs --root . --config rosettalean.toml
for f in amgm_two cauchy_schwarz three_sq reciprocal_sum; do
    lake env lean theorems/seed_inequalities/$f.lean
done
lake build
```
Each `lake env lean` prints nothing and exits 0, i.e. no `sorry` warning. To audit
axioms, add a scratch module that imports all four pairs and runs `#print axioms`
on all six public declarations (`sq_add_sq_sub_two_mul`, `two_mul_mul_le_sq_add_sq`,
`sq_add_sq_ge_two_mul_mul`, `cauchy_schwarz_two`, `three_sq_inequality` and
`reciprocal_sum_three`); expected output is exactly
`[propext, Classical.choice, Quot.sound]` with no `sorryAx`.

CI reproduces verification and attribution through `s772Au/RosettaLean/action@<sha>`
pinned to an immutable 40-character commit SHA in `.github/workflows/`.
