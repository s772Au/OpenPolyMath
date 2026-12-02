# Day-1 Verification Record

**Recorded:** 2026-12-02T06:30:00Z (2026-12-02 14:30 Asia/Shanghai); final source hashes recomputed after the two-library layout and public-entrypoint edits at 2026-12-02T06:52:00Z.
**Recorded by:** OpenPolymath bootstrap (root agent), on the Day-1 vertical slice.
**Status:** PASS for the closed seed; the three open seeds compile with exactly one
tracked `sorry` each, as intended for claimable tasks.

This record is evidence for the delivery criterion "the seed `.lean` files must pass
a real `lake env lean` check." Verification was run in the RosettaLean-compatible
offline environment described below, on a byte-identical copy of this repository.
Build products (`.lake/`, `*.olean`, `*.ilean`) were kept outside Git; only text
source and the text `lake-manifest.json` metadata are tracked.

## Environment

| Component | Value |
|---|---|
| OS / runner | WSL2 Ubuntu 24.04, Linux aarch64, 12 vCPU, 15 GiB RAM |
| Lean toolchain | `leanprover/lean4:v4.36.0` (Lean 4.36.0, commit `611c117bfaf7b7ae1cfcf246ce6fba31e8f509e9`) |
| Lake | 5.0.0-src+611c117 (Lean version 4.36.0) |
| Mathlib4 | `fc4f59e577feb1a4956671bc04ac18aaaf8cd842` (Mathlib `v4.36.0` release tag) |
| Network during compilation | disabled by policy (`offline = true`, `network = none` for PR verification) |

## Commands and results

```text
$ lake update
info: openpolymath: no previous manifest, creating one from scratch
info: mathlib: fetching revision 'fc4f59e577feb1a4956671bc04ac18aaaf8cd842'
info: plausible: fetching revision '054b228ce0ac61d767c6e71ba73a24728f191b72'
info: LeanSearchClient: fetching revision '4fb58e749ef3fc0395fe274f6cab70c2ea85f1c9'
info: importGraph: fetching revision '8370c640afcd1cc3fb1cb9bf1560cc66eafee5e0'
info: proofwidgets: fetching revision '2f0f3520daeac2d9310ff25b7a877a0e5cdaa203'
info: aesop: fetching revision '66ff77cf0c4c898799e4b94d14db55f7a02d0c5a'
info: Qq: fetching revision 'ff055a2fcc835935e0ae607339b455a5f5896b4b'
info: batteries: fetching revision 'b4b25a3886a16daacaf6615c2eea7170a6e8f458'
info: Cli: fetching revision '50810f72af7618bee62fe9800dc26e806c188703'

$ lake exe cache get
Decompressed 9117 already-cached file(s)
Completed successfully in 23135 ms

$ lake env lean theorems/seed_inequalities/amgm_two.lean
# exit 0, no diagnostics: closed seed, zero sorry

$ lake env lean theorems/seed_inequalities/cauchy_schwarz.lean
theorems/seed_inequalities/cauchy_schwarz.lean:22:8: warning: declaration uses `sorry`
# exit 0: open seed, exactly one tracked sorry

$ lake env lean theorems/seed_inequalities/three_sq.lean
theorems/seed_inequalities/three_sq.lean:20:8: warning: declaration uses `sorry`

$ lake env lean theorems/seed_inequalities/reciprocal_sum.lean
theorems/seed_inequalities/reciprocal_sum.lean:21:8: warning: declaration uses `sorry`

$ lake build
Build completed successfully (18263 jobs).
# warnings only for the three intentional open sorry skeletons
```

## Source hashes (repository copy used for verification)

| File | SHA-256 |
|---|---|
| `lean-toolchain` | `582a63f8f9c5128067b688778c1051cf1464c3ca9d57b9325025c051c29b774a` |
| `lakefile.toml` | `54220587c9bdc142b78b6a30cfdaeff22fb601b4d6044302fd3e0b65da055755` |
| `lake-manifest.json` | `23fd3a7104dc3bfe1176b4a7467334483db1ffff512f09afdfd3c724936de363` |
| `rosettalean.toml` | `3f29c4e50cbbee93b8ee06f5e487f0cc170b0dea4813c0ef8f6f625a3e7c2b7a` |
| `OpenPolymath.lean` | `1484fccb32d753a3dc3f64c348c488c8f7af51b8ae14e77d60daa28a3e4bbeae` |
| `theorems.lean` | `90ceb3d7e0d868092f77575401226beea688f594b4007b07fc03d3cadf6dba4e` |
| `theorems/seed_inequalities/amgm_two.lean` | `5e4a26aee7122ee3e46dcfebf2761be60e5c5d7283f48568a3d871681e180c74` |
| `theorems/seed_inequalities/cauchy_schwarz.lean` | `dadb21d411d649c43db6a32a0d7f3f1bf2fd52ffd1da5e1fd6e660d8c87ed97f` |
| `theorems/seed_inequalities/three_sq.lean` | `51f760901e2014f25cdd396e1530ed048f98bfdcaec7ede4b61c888ba68c4499` |
| `theorems/seed_inequalities/reciprocal_sum.lean` | `3f01c140aa9c6d4ccf47ec7babd9e5b93864b48049d82adfb1d3d81a3a83530c` |

## Reproduce

```bash
git clone https://github.com/OpenPolymath/OpenPolymath && cd OpenPolymath
lake exe cache get
lake env lean theorems/seed_inequalities/amgm_two.lean
lake build
```

RosettaLean's CI action (`mode: verify`, `offline: true`, `sandbox: true`) reruns
this check for every pull request. The report ID recorded in the seed frontmatter
(`local-verify-seed-amgm-two`) refers to this local bootstrap verification;
subsequent merges are recorded by `attribution-sync.yml`.

## Repository-level validation (same bootstrap)

| Check | Command | Result |
|---|---|---|
| Workflow YAML syntax and semantics | `actionlint -shellcheck= .github/workflows/*.yml` (v1.7.12, Linux arm64) | 0 findings |
| YAML parse (workflows + Issue Forms) | PyYAML 6.0.3 `safe_load` on all 8 YAML files | all pass |
| Issue Forms structure | 255-point structural contract check (titles, labels, required field ids, per-option `required: true`) | all pass |
| TOML parse | Python 3.12 `tomllib` on `rosettalean.toml`, `lakefile.toml`, `papers/sbom/mathlib-v4.36.0.toml`, `trajectories/index.toml` | all pass |
| Pairing and frontmatter | `pair-sync`-equivalent local check of `.lean` ↔ `.md`, 12 required fields, author ordering, collective-last | all pass |
| Text-only / no binary artifacts | `git ls-files` scan after staging | 0 `.olean`/`.ilean`/`.lake`/build paths |

These checks supplement, and do not replace, the RosettaLean action in CI. The
local run of the four verification modes is a bootstrap convenience only;
the authoritative workflow evidence is produced by
`RosettaLean/rosettalean-action@v1`.
