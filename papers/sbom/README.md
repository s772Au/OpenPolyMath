# Software Bill of Materials (SBOM)

This directory contains the generated, machine-readable SBOM that every OpenPolymath paper cites in its Appendix A. The SBOM records exactly which Lean toolchain and which Mathlib revision produced the verification results that the paper reports.

## Generated, never hand-edited

- The SBOM is written by `RosettaLean/rosettalean-action@v1` in mode `attribution-sync`, in the same run that regenerates the papers.
- It is never edited by hand. Pull requests touching `papers/sbom/*.toml` are rejected rather than merged; a hand edit also fails the drift check performed by mode `static-precheck`.
- The source of truth is `rosettalean.toml` `[lean]` (toolchain and Mathlib revision) together with the resolved `lake-manifest.json` of the pinned project. To change the SBOM, change those inputs and re-run attribution-sync.
- One file is generated per (toolchain, Mathlib) pairing: `mathlib-v4.36.0.toml` for Lean `leanprover/lean4:v4.36.0` and Mathlib `v4.36.0`.

## Fields

Top-level metadata:

| Field | Meaning |
|-------|---------|
| `schema` | SBOM schema identifier; always `openpolymath-sbom/v1`. |
| `sbom_id` | Stable identifier in the form `mathlib-v<mathlib-tag>`. |
| `branch` | Theorem branch whose verification results the SBOM pins, e.g. `seed_inequalities`. |
| `generated_by` | Always `RosettaLean/rosettalean-action@v1`. |
| `generated_at` | ISO-8601 UTC timestamp of the generation run. |
| `license` | License of the generated metadata document, `CC-BY-4.0`. |

The `[baseline]` table records the pairing itself: `lean_toolchain`, `lean_version`, `mathlib_url`, `mathlib_tag`, `mathlib_rev` and `mathlib_license`. The toolchain string is exactly the one pinned in `lean-toolchain`, and `mathlib_rev` is exactly the revision recorded in every theorem's `rosettalean.mathlib_rev` frontmatter field.

The `[[dependencies]]` array contains one entry per direct dependency. Each entry carries `name`, `kind`, `version` (or `rev` for a git dependency), `license`, `source`, `role` and `direct`. The Day-1 slice resolves two direct entries: `lean4 4.36.0` as the toolchain/prover and `mathlib4 v4.36.0` as the mathematics library, both Apache-2.0.

The `[transitive]` table declares the transitive-resolution policy rather than a hand-maintained package list: entries are enumerated from `lake-manifest.json` by attribution-sync, the manifest is the only source, and the table is never hand-edited. The Day-1 slice resolves no transitive Lake package beyond the two direct entries; the note in the table records this and attribution-sync repopulates the table on the first cache-enabled scan.

## Citation policy

Mathlib is cited in the SBOM as a software dependency only. Per `rosettalean.toml` `[attribution]` `sbom_citation_policy = "mathlib_in_sbom_only"`, Mathlib authors are **not** authors of OpenPolymath papers, theorem artifacts or knowledge artifacts; they appear here because the verification results depend on their software, and the Apache-2.0 notice of the dependency is preserved.

## Validation

The SBOM must be valid TOML. CI parses it with a standard TOML 1.0 loader:

```bash
python3 -c "import tomllib; tomllib.load(open('papers/sbom/mathlib-v4.36.0.toml','rb'))"
```

A parse failure fails the generation run. Consumers of the SBOM (the paper generator and the attribution-sync report) read `schema`, `[baseline].mathlib_rev` and the dependency names; additional machine-readable fields may only be added by changing the generator, never by editing the file.

## License

This README is documentation licensed under [CC BY 4.0](../../LICENSE-DOCS). The SBOM data records third-party licenses (Apache-2.0 for Lean 4 and Mathlib 4) and is itself distributed as CC-BY-4.0 metadata.
