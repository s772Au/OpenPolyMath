# OpenPolymath pull request

## Summary

Describe the change in two or three sentences. State the task template and the
theorem pair or protocol file that the pull request changes.

## Linked claim

- Linked task issue: the pull request description uses `Closes #NNNN` or
  `Part of #NNNN` to link the issue.
- Claim confirmation: paste the RosettaLean claim marker timestamp and expiry.

## Checklist

- [ ] The pull request links the task issue and the claim was confirmed before work started; the pull request was opened within the 2-hour claim TTL.
- [ ] Every changed `theorems/*/*.lean` file has a same-stem `.md` pair with `schema: openpolymath/v1` frontmatter and all required fields.
- [ ] Sorry policy holds: every `status: closed` file contains zero `sorry` and zero `admit`; every `status: open` file carries exactly the declared sorry count.
- [ ] No binary artifacts, no compiled Lean output, no engine code and no vendored protocol tools are included; the change is text only.
- [ ] Licenses are retained: Apache-2.0 for code (`LICENSE-CODE`) and CC-BY-4.0 for documentation (`LICENSE-DOCS`), with the dual-license acknowledgement in the task issue.
- [ ] The RosettaLean contract is retained: `rosettalean.toml` and the mode, input and output names in `docs/ROSETTALEAN-PROTOCOL.md` are unchanged, or this pull request is a `protocol:change` pull request that updates every coupled file.
- [ ] Local RosettaLean verification was run and the output is pasted below: `rosettalean-cli verify --config rosettalean.toml --base-ref origin/main --head-ref HEAD --offline --sandbox --network none` and `rosettalean-cli pair-sync --config rosettalean.toml`.
- [ ] Authors are ordered by descending weight with The OpenPolymath Collaboration last, and no generated artifact (`AUTHORS.md`, `papers/sbom`) was hand-edited.
- [ ] AI-contribution disclosure is accurate: tools, models and prompts used are named, the human review is described, and no undisclosed generated proof content is included.
- [ ] No secrets, tokens, private data or untrusted URLs are included.

## Local verification output

Paste the exact commands and their exit summaries here.

## AI-contribution disclosure

Name the tools and models used, the scope of generated content, the prompts or
workflow followed, and the human review performed. Disclose every AI-assisted
proof step that was accepted without independent re-derivation.

## Notes for reviewers

Call out risky proof steps, new `sorry` decomposition plans and any Proof DAG
node additions.
