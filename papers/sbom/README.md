# Software Bill of Materials (SBOM)

This directory contains the generated, machine-readable SBOM that every OpenPolymath paper cites in its Appendix A. The SBOM records exactly which Lean toolchain, which Mathlib revision and which transitive packages produced the verification results that the paper reports.

## Generated, never hand-edited

- The SBOM is written by the repository attribution workflow from `rosettalean.toml` `[lean]` (toolchain and Mathlib revision) together with the resolved `lake-manifest.json` of the pinned project. The Proof DAG and attribution stage is provided by the RosettaLean composite action `rosettalean/rosettalean/action@v1`; the rendering and commit step is repository wiring.
- It is never edited by hand. Pull requests touching `papers/sbom/*.toml` are rejected rather than merged; a hand edit also fails the drift check performed by static admission.
- To change the SBOM, change its inputs (`rosettalean.toml` `[lean]` or the Lake manifest) and re-run the attribution workflow. The SBOM is a pure function of those inputs.
- One file is generated per (toolchain, Mathlib) pairing: `mathlib-v4.36.0.toml` for Lean `leanprover/lean4:v4.36.0` and Mathlib `v4.36.0`.

## Contents

Top-level metadata:

| Field | Meaning |
|-------|---------|
| `schema` | SBOM schema identifier; always `openpolymath-sbom/v1`. |
| `sbom_id` | Stable identifier in the form `mathlib-v<mathlib-tag>`. |
| `generated_by` | Always `rosettalean/rosettalean/action@v1`. |
| `generated_at` | ISO-8601 UTC timestamp of the generation run. |
| `license` | License of the generated metadata document, `CC-BY-4.0`. |

The `[baseline]` table records the pairing itself: `lean_toolchain`, `lean_version`, `mathlib_url`, `mathlib_tag`, `mathlib_rev` and `mathlib_license`. The toolchain string is exactly the one pinned in `lean-toolchain`, and `mathlib_rev` is exactly the revision recorded in `rosettalean.toml`.

The `[[dependencies]]` array contains one entry per direct dependency. Each entry carries `name`, `kind`, `version` (or `rev` for a git dependency), `license`, `source`, `role` and `direct`. The Day-1 slice resolves two direct entries: `lean4 4.36.0` as the toolchain/prover and `mathlib4 v4.36.0` as the mathematics library, both Apache-2.0.

The `[transitive]` table declares the transitive-resolution policy and the resolved count; entries are enumerated from `lake-manifest.json` and are never hand-maintained. The Day-1 slice resolves **8 transitive packages**, all Apache-2.0:

1. `plausible` (`plausible`)
2. `LeanSearchClient` (`LeanSearchClient`)
3. `importGraph` (`import-graph`)
4. `proofwidgets` (`ProofWidgets4`)
5. `aesop` (`aesop`)
6. `Qq` (`quote4`)
7. `batteries` (`batteries`)
8. `Cli` (`lean4-cli`)

The `[citation]` table records the citation policy: Mathlib is cited as a software dependency only, and Mathlib authors are not contributors of OpenPolymath papers, theorem artifacts or knowledge artifacts.

## Citation policy

Per `rosettalean.toml` `[attribution]`, Mathlib is cited in the SBOM as a software dependency only (`mathlib_in_sbom_only`). Mathlib authors are **not** contributors of OpenPolymath papers, theorem artifacts or knowledge artifacts; they appear here because the verification results depend on their software, and the Apache-2.0 notice of the dependency is preserved.

## Validation

The SBOM must be valid TOML. CI parses it with a standard TOML 1.0 loader, and the repository-level check that must stay green is:

~~~bash
rosettalean-verify manifest --config rosettalean.toml
rosettalean-verify pairs --root . --config rosettalean.toml
~~~

A parse failure fails the generation run. Consumers of the SBOM (the paper generator and the attribution report) read the schema identifier, `[baseline].mathlib_rev` and the dependency names; additional machine-readable fields may only be added by changing the generator, never by editing the file.

## License

This README is documentation licensed under [CC BY 4.0](../../LICENSE-DOCS). The generated SBOM TOMLs in this directory are documentation-adjacent output licensed **CC-BY-4.0** as metadata; they record third-party software licenses (Apache-2.0 for Lean 4, Mathlib and the transitive packages) without changing the repository's dual-license model. A `papers/sbom/*.toml` file is not Apache-2.0 code, and it is not a configuration file: it is generated documentation and is licensed CC-BY-4.0.
