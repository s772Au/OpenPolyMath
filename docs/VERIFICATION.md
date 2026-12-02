# Verification record — RosettaLean v1.0 remediation

**Recorded:** 2026-12-02T13:30:00Z (2026-12-02 21:30 Asia/Shanghai)
**Recorded by:** OpenPolyMath remediation pass (root agent).
**Status:** PASS for manifest, pair conformance, and Lean cross-file visibility.

This record is evidence for the three delivery tests: (1) manifest/pair conformance,
(2) no binary artifacts or engine code in Git, and (3) real Lean 4.36 compilation
with cross-file theorem visibility after removing the `module` keyword.

## Environment

| Component | Value |
| --- | --- |
| OS | WSL2 Ubuntu 24.04, Linux aarch64, 12 vCPU |
| Lean | `leanprover/lean4:v4.36.0` |
| Lake | 5.0.0-src+611c117 |
| Mathlib | `fc4f59e577feb1a4956671bc04ac18aaaf8cd842` (v4.36.0 tag) |
| RosettaLean checkout | `C:/Users/13656/Desktop/RosettaLean` (editable install of verifier 0.1.0) |
| RosettaLean action | `rosettalean/rosettalean/action@v1` Contract v1.0 (`mode: verify`, `sandbox: docker`, `allow-local: "false"`; modes `claim`, `claim-gc`, `attribution-sync` also present) |

## 1. Manifest conformance

```text
$ rosettalean-verify manifest --config rosettalean.toml --json
"ok": true
EXIT=0
```

The rewritten manifest matches `RosettaLean/spec/schemas/rosettalean.schema.json`:
`schema_version = "1.0"`, `[project]` name `openpolymath` + joint attribution,
`[lean]` toolchain/Mathlib revision matching `lake-manifest.json`,
`[paths]` `theorems_root` + `registration_files`, `[collaboration]`,
`[claims]` (`ttl_hours = 2`, `max_active_claims_per_user = 3`), `[rsi]`
(`min_compression_gain = 0.15`, `require_cross_branch_bridge = true`,
`max_human_anchor_distance = 2`, `trivial_identity_policy = "reject"`)
and the attribution weights summing to 1.0.

## 2. Pair conformance (frontmatter remediation)

```text
$ rosettalean-verify pairs --root . --config rosettalean.toml --json
{
  "ok": true,
  "pairs_checked": 4,
  "violations": []
}
EXIT=0
```

All four `theorems/seed_inequalities/*.md` pairs now use the standard
`frontmatter.schema.json` keys: `schema_version: 1`, `id` (branch-qualified
`openpolymath.<domain>.<name>`), `lean_file`, `status` (`verified` /
`open_sorry`), `source_ref`, `dependencies`, `contributors` (score-descending),
`joint_attribution`, and `trajectory_hash`. The verified root's trajectory hash
matches the committed `trajectories/seed_inequalities/amgm_two.jsonl`; the three
open pairs carry `trajectory_hash: ""` as required for `open_sorry`.
The retired keys (`schema`, `theorem_id`, `lean_path`, `branch`,
`human_anchors`, `proof_dag`, `trajectories`, `authors`, `rosettalean`)
are gone from theorem frontmatter.

## 3. Lean verification (P1-05 fix)

All six `.lean` files lost the Lean 4.36 `module` keyword and now use classic
Mathlib-compatible visibility. Verification was performed on a byte-identical
copy inside the WSL project to keep `.lake` content out of Git.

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

The three `sorry` warnings are the intentional claimable tasks; the closed
`amgm_two` pair has zero. The `import Mathlib` informational note about the
module system is expected after the audit-mandated removal of `module`; it is
not an error and does not affect names.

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
`lake build`: `VisibilityCheck.lean` compiled with exit 0.

## 4. Static checks

| Check | Command | Result |
| --- | --- | --- |
| Workflow YAML + actionlint | `actionlint -shellcheck= .github/workflows/*.yml` (v1.7.12) | exit 0, no findings |
| GitHub YAML parse | PyYAML 6.0.3 over 8 workflow/template files | all pass |
| Issue Forms and issue-meta blocks | 836-check structural validator + `rosettalean_worker.runner.parse_issue_metadata` | 0 errors; all 6 fixtures parse |
| TOML parse | Python `tomllib` on manifest, Lake file, SBOM and trajectory index | all pass |
| SBOM license and resolution | `papers/sbom/mathlib-v4.36.0.toml` | `license = "CC-BY-4.0"`, `resolved_entries = 8`, 8 transitive rows |
| Text-only hygiene | `git ls-files` after staging | 0 `.olean`, `.ilean`, `.lake` or build paths |

## 5. Source hashes

| File | SHA-256 |
| --- | --- |
| `lean-toolchain` | `582a63f8f9c5128067b688778c1051cf1464c3ca9d57b9325025c051c29b774a` |
| `lakefile.toml` | `54220587c9bdc142b78b6a30cfdaeff22fb601b4d6044302fd3e0b65da055755` |
| `lake-manifest.json` | `23fd3a7104dc3bfe1176b4a7467334483db1ffff512f09afdfd3c724936de363` |
| `rosettalean.toml` | `73e18e34de41cd19be53e8bdd5db0bf1f83a5a946027669345eded12f1fce55c` |
| `OpenPolymath.lean` | `0e717384311f9e13629cf1335f61a562a8cbb860577f81b26159f8e2f0ead906` |
| `theorems.lean` | `538356235212d305f23ffaed9a6e282794ec1bd547caa6c32f0abafd5e830707` |
| `theorems/seed_inequalities/amgm_two.lean` | `a3b812f3ed6e60cea24fa5e6f13c70a9c8772c5cab133d9c721c7a6813c48172` |
| `theorems/seed_inequalities/cauchy_schwarz.lean` | `de87f465bca2f3806052a538ecdf4689e24bf9631870c4893e8ad4fc4d68fbec` |
| `theorems/seed_inequalities/three_sq.lean` | `95d88d02eba257275646aca54aad48ec3c5355ae372f583386767a4f091b3328` |
| `theorems/seed_inequalities/reciprocal_sum.lean` | `06c702de97c4309548ba7d7641da0b3c41bb1c45c37b3c248e4a32ff0d3cb30b` |
| `trajectories/seed_inequalities/amgm_two.jsonl` | `bca0991ced6c7fc8e2cc5121bc53c874f9844f9033c06147dc7e0bbb9f939f85` |

## 6. Reproduce

```bash
git clone https://github.com/OpenPolymath/OpenPolyMath && cd OpenPolyMath
lake exe cache get
rosettalean-verify manifest --config rosettalean.toml
rosettalean-verify pairs --root . --config rosettalean.toml
lake env lean theorems/seed_inequalities/amgm_two.lean
lake build
```

CI reproduces the manifest and pair checks through the RosettaLean action
(`rosettalean/rosettalean/action@v1`, Docker sandbox, local sandbox disabled).
The record above is the bootstrap evidence; subsequent merges are recorded by
the PR/attribution workflow artifacts.
