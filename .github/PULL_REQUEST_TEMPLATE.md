# OpenPolymath pull request

## Summary

Describe the change in two or three sentences. Name the issue form template and
the theorem pair, the issue metadata block or the protocol file that this pull
request changes.

## Linked claim

- Linked task issue: this description uses `Closes #NNNN` or `Part of #NNNN` to
  reference the issue.
- Claim record: the issue comment timeline contains the `/claim <worker-id>`
  announcement and the `/claimed-by @<login> until <ISO-8601 UTC>` lease, or the
  deterministic first-come lease when no referee bot is installed.
- Lease window: the pull request was opened inside `[claims].ttl_hours = 2` and
  `/done <PR-number> <worker-id>` is posted once it is open.
- Issue metadata: the linked issue carries exactly one valid
  `<!-- rosettalean:meta ... -->` block; the `theorem_id` and `lean_file` below
  are the same values as in that block.

## Checklist

- [ ] The pull request links the task issue, the `/claim` lease was confirmed before work started, and the pull request was opened within `[claims].ttl_hours = 2`.
- [ ] The linked issue body carries exactly one `<!-- rosettalean:meta ... -->` block whose `theorem_id`, `lean_file`, `statement` and `source_ref` match this change; the block validates against `spec/schemas/issue-meta.schema.json`.
- [ ] Every changed `theorems/*/*.lean` file has a same-stem `theorems/*/*.md` pair whose frontmatter uses the current field names: required `id`, `lean_file`, `status`, `source_ref`, `dependencies`, `contributors`, `joint_attribution` and `trajectory_hash`; optional `schema_version: 1`, `title`, `domain` and `formal_statement`.
- [ ] The paired frontmatter `status` is exactly `verified` or `open_sorry`; a `verified` pair contains zero `sorry` and zero `admit`, and an `open_sorry` pair declares its single tracked `sorry` and is not presented as verified.
- [ ] The verification ran through `s772Au/RosettaLean/action` (SHA-pinned in `.github/workflows/verify.yml`) in CI, and the local check `rosettalean-cli verify-local --repo . --files <changed Lean files> --verifier-backend local --allow-local-sandbox` (or `--verifier-backend docker` when Docker + verifier image are available) was run with its output pasted below.
- [ ] If the issue was claimed through the volunteer client, the claim used `rosettalean-cli run --issue <issue-number> --verifier-backend local` (or the equivalent `/claim` comments) and did not bypass the confirmed lease.
- [ ] The change introduces no admission violation from the upstream `spec/security.md`: no new `axiom`, no `native_decide`, no compile-time execution and no proof placeholders inside a `verified` pair.
- [ ] The change is text only: no binary artifacts, no compiled Lean output, no engine code and no vendored protocol tools; ordinary contributor pull requests do not modify the protected protocol files.
- [ ] The `contributors` list is ordered by descending score, `joint_attribution` equals `[project].joint_attribution` from `rosettalean.toml`, and The OpenPolymath Collaboration entry is last; `AUTHORS.md`, `papers/sbom` and generated papers were not hand-edited.
- [ ] The dual license is retained: Apache-2.0 for code (`LICENSE-CODE`) and CC-BY-4.0 for documentation (`LICENSE-DOCS`).
- [ ] The AI-contribution disclosure below is accurate: tools, models and prompts used are named, the human review is described, and no undisclosed generated proof content is included.
- [ ] No secrets, tokens, private data or untrusted URLs are included.

## Local verification output

Paste the exact commands and their exit summaries here. The canonical local
form is:

```text
rosettalean-cli verify-local --repo . --files <changed Lean files> --verifier-backend local --allow-local-sandbox
```

CI runs the full network-denied `DockerSandbox` admission pipeline through `s772Au/RosettaLean/action` (SHA-pinned in `.github/workflows/verify.yml`).

## AI-contribution disclosure

Name the tools and models used, the scope of generated content, the prompts or
workflow followed, and the human review performed. Disclose every AI-assisted
proof step that was accepted without independent re-derivation.

## Notes for reviewers

Call out risky proof steps, new `sorry` decomposition plans and any Proof DAG
node additions.
