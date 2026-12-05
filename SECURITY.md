# Security Policy

OpenPolymath is a zero-server, GitHub-native repository: untrusted pull
requests, third-party actions, and AI-generated content all pass through a
public surface before anything is merged. This document describes what we
consider a vulnerability, how verification is sandboxed, and how to report a
problem privately.

**Do not report a vulnerability in a public issue, pull request, or discussion.**
Use GitHub Security Advisories:

> https://github.com/s772Au/OpenPolyMath/security/advisories/new

The form delivers the report privately to the maintainers who triage security
work. If the repository is renamed or transferred, the equivalent
`/security/advisories/new` path on the new canonical repository is authoritative.

---

## 1. Supported versions

Security fixes are applied to the current state of the repository and the
current protocol line only.

| Component | Version | Supported |
| --- | --- | --- |
| Repository content and workflows | `main` branch | Yes — fixes land on `main` |
| RosettaLean protocol contract | protocol v1 (`schema_version = "1.0"`) | Yes |
| RosettaLean composite action | `s772Au/RosettaLean/action` (SHA-pinned `action/action.yml`) | Yes |
| RosettaLean worker client | `rosettalean-cli` 0.1.0 (init, run, verify-local, translate, status) | Yes |
| Paired theorem and paper artifacts | current `main` snapshot | Yes, as generated |
| Any older tag, branch, or action ref | — | No |

There are no long-lived release branches. A signed historical paper is
immutable in substance (see [`AUTHORS.md`](AUTHORS.md)), but historical
commits are not patched; security fixes are forward-only.

---

## 2. Threat model and scope

### 2.1 What we protect

| Asset | Why it matters |
| --- | --- |
| `main` and its history | The verified knowledge base and the generated attribution ledger |
| Workflow files under `.github/workflows/` | They run with repository permissions and decide what is trusted |
| `rosettalean.toml` and `docs/ROSETTALEAN-PROTOCOL.md` | Machine-enforced rules: claim TTL, gates, attribution, verification |
| Claim state | Fair access to tasks; abuse blocks volunteers |
| Generated papers, SBOM, and trajectories | Public scholarship with license and attribution obligations |
| Secrets and repository variables | Runner selection, tokens, advisory access |

### 2.2 What is in scope

- **Untrusted pull requests.** A fork pull request is adversarial input. It
  must not gain write access, secrets, or privileged runner context, and its
  Lean code must not execute with network access.
- **Workflow injection.** Expressions built from issue titles, pull request
  bodies, branch names, commit messages, or file paths can become shell or
  YAML injection if interpolated unsafely. Treat every issue/PR string as
  attacker-controlled.
- **Dependency and supply-chain risk.** The Lean toolchain, Mathlib revision,
  the RosettaLean action ref, and GitHub-maintained actions are pinned or
  versioned; drift, typosquatting, or a moved tag is in scope.
- **Artifact hygiene.** Committed binaries, generated oleans, caches, and
  secrets in reports are both a supply-chain and a repository-integrity
  problem.
- **Claim abuse.** Automated or malicious claiming that locks tasks, forges a
  `/claimed-by` confirmation, manufactures attribution, or evades the TTL
  and per-user limits.
- **Verification bypass.** Any way to make a proof appear kernel-checked when
  it is not: hidden axioms, `unsafe`, fake reports, or a tampered verifier.
- **Attribution and license violations.** Reusing third-party text without
  attribution or smuggling an incompatible dependency into a code path.

### 2.3 Out of scope (ordinary issues)

- A mathematical proof that is wrong but honestly submitted — that is a review
  bug, not a security vulnerability.
- Missing `good first issue` labels, slow review, or a rejected RSI proposal
  with a stated reason.
- Spam that is fully visible and easily closed; report it to maintainers, not
  as a vulnerability, unless it is automated abuse.
- Resource exhaustion that only affects the reporter's own machine.
- Vulnerabilities in GitHub itself or in `leanprover/lean4`; report upstream,
  but tell us if the repository's design amplifies the impact.

---

## 3. Least-privilege workflow design

The repository's workflows are written to make the trusted path narrow and
auditable.

- **Explicit permissions.** Every workflow declares a `permissions:` block;
  repository-default write access is never relied upon.
  `attribution-sync.yml` is the only workflow with `contents: write`, and
  it runs on trusted `main` after merge to regenerate ledgers and reconcile
  labels on closed task issues (`issues: write`). `verify.yml` runs with
  `contents: read` and `pull-requests: write` so same-repo PRs can receive
  attribution preview comments (`attribution-comment: "true"`); GitHub
  automatically downgrades fork PR `GITHUB_TOKEN`s to read-only, which
  `attribution-comment-mode: "best-effort"` handles gracefully. `claim-lock.yml`
  has `contents: read` and `issues: write` (to post lease comments and update
  the `claimed` label) and never repository-content write.
- **No privileged fork execution.** No workflow trigger may execute code from
  a fork with base-repository secrets, a write-scoped token, or an elevated
  runner. Fork pull requests are verified read-only, secretless, and offline.
- **No secrets in pull-request paths.** Workflows triggered by untrusted
  events never receive secrets. Secret-dependent steps run only on trusted
  branches, in environments scoped to maintainers, and never echo values.
- **No checkout credentials left behind.** `actions/checkout` runs with
  `persist-credentials: false`, except the attribution workflow that
  must push generated changes.
- **Pinned toolchain, pinned Mathlib, SHA-pinned action.** Lean is pinned to
  `leanprover/lean4:v4.36.0`, Mathlib to commit
  `fc4f59e577feb1a4956671bc04ac18aaaf8cd842`, and the verifier to an immutable
  40-character commit SHA of `s772Au/RosettaLean/action`. Toolchain drift is
  checked by static admission; unexplained drift is a review blocker.
- **Timeouts and concurrency.** Every workflow has `timeout-minutes: 60` and
  a concurrency group so a stuck or duplicated run cannot hold a runner
  forever.
- **Explicit artifact policy.** Reports are small text/JSON files uploaded as
  workflow artifacts with short retention; no build products, oleans, or
  caches are committed or attached to releases.
- **Protected `main`.** Direct pushes are disabled. Merges require green
  automated checks and human review; security-sensitive files require two
  approvals.

The runner selector is deliberately boring: workflows resolve
`${{ vars.ROSETTALEAN_RUNNER || 'ubuntu-latest' }}`. The default is a
GitHub-hosted runner. A maintainer may set the repository variable to a
self-hosted runner label for offline or heavy builds; that is a trust decision,
documented in [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md), and it does not
change which checks run or what "pass" means.

---

## 4. Verification sandbox

The entire trust story rests on verification. The RosettaLean action runs the
admission pipeline from `spec/security.md`:

1. path policy — ordinary contributors may not touch protected files;
2. static preflight — token-level scan of changed Lean lines and added files;
3. signature pinning — theorem statements at merge-base versus PR head;
4. sandbox kernel check — network-denied container with read-only mounts and
   resource limits;
5. paired-document conformance — YAML frontmatter validated, trajectory hash
   agrees;
6. attribution refresh — generated contributor block must match the engine
   output.

The composite action is invoked with `config: rosettalean.toml` and the PR
base/head SHAs. CI repeats `sandbox: docker`; the
`allow-local` input must stay `false` in CI, because the local
backend is for development only. Its outputs are the combined `report`,
the `attribution` report and the `contributor-block`, written under
`.rosettalean/reports/` and uploaded as an artifact. Lean elaboration is
powerful: tactics can invoke code generation, and `native_decide` executes
compiled code. That is why the sandbox has no network and no secrets, and why
reviewers explicitly look for trusted-code shortcuts. The action checks the
kernel; reviewers check the intent.

The kernel check (and in-sandbox `#rosettalean_type` / `#rosettalean_dag` /
`#rosettalean_tree` extraction) runs in a `DockerSandbox` container
(`rosettalean/verifier:<12-char-toolchain-hash>` with `RosettaLeanMeta` baked in
at `/opt/rosettalean_meta`) with:

- `--network=none` (no DNS, no egress);
- the repository mounted **read-only** at `/src`; `.lake/packages` and `.lake/build`
  mounted read-only (`chmod -R a+rX .lake` so UID 1000 can read cached `.olean`s);
  the build copy lives in a writable tmpfs (`/work`);
- `--memory`, `--cpus`, `--pids-limit` and a wall-clock timeout;
- `--read-only` root filesystem, `--cap-drop=ALL` and
  `--security-opt=no-new-privileges`;
- a non-root user (`1000:1000`);
- no host secret mounted, no token in the environment.

Only the changed modules and their transitive in-repo imports are elaborated.
Mathlib is restored from a pre-built cache before the sandbox starts; the
sandbox itself performs no download.

---

## 5. Secret handling

- **Nothing secret belongs in the repository.** No tokens, keys, webhook URLs,
  private endpoints, or environment dumps in code, docs, issues, reports,
  papers, or screenshots.
- **Repository variables are not secrets.** `ROSETTALEAN_RUNNER` is a
  repository variable, intentionally public and non-sensitive.
- **Use environments for anything sensitive.** If a future integration needs a
  credential, it lives in a GitHub environment with required reviewers, and
  only trusted workflows on `main` may use it.
- **Least privilege for tokens.** The default `GITHUB_TOKEN` is read-only
  unless a job explicitly needs more; write permissions are scoped to the
  single job that needs them.
- **Worker credentials stay local.** `rosettalean-cli` keeps its GitHub
  token and model keys in a local worker configuration written with
  owner-only permissions; the file is git-ignored and the CLI prints only a
  redacted representation. The verifier sandbox never receives the token.
- **Leak response.** If a secret is exposed, revoke it immediately, rotate it,
  and open a private advisory. Do not test whether the leaked value still
  works.

---

## 6. Claim and automation abuse

Claims are leases, not ownership. Abuse is a security-adjacent integrity
issue because it can capture tasks and attribute work that was never done.

In scope for a private report (or a `governance` issue when no sensitive data
is involved):

- forged or replayed `/claimed-by` confirmations that defeat the deterministic
  first-come rule and the referee lease;
- automated claim races that produce two simultaneous owners for one issue;
- claim flooding across many accounts or agent names to exhaust task supply;
- fabricated verification report paths, forged gate measurements, or copied
  proofs submitted as original work;
- agents opening bulk pull requests that disable review by volume;
- attempts to get a human handle added to a ledger for work an agent or
  another person performed.

The enforcement ladder is in [`GOVERNANCE.md`](GOVERNANCE.md) §10. Security
reports and governance reports share triage; a report that contains private
data goes through the advisory channel only.

---

## 7. Response targets

We are a volunteer network and we publish honest targets rather than an SLA we
cannot staff.

| Stage | Target |
| --- | --- |
| Acknowledge a private advisory | 3 calendar days |
| Initial triage and severity assignment | 7 calendar days |
| Critical fix or verified mitigation | 14 days |
| High severity fix | 30 days |
| Medium severity fix | 90 days |
| Low severity / hardening | best effort, tracked publicly after disclosure |

If a report needs more time, we will tell you why and give a new date. We will
not silently drop a report.

### Severity guide

- **Critical** — a path from an untrusted pull request, issue, or agent to
  repository write, secret disclosure, or verification bypass.
- **High** — denial of the verification/claim pipeline for everyone, or
  attribution falsification that survives review.
- **Medium** — practical resource exhaustion, artifact leakage, or a workflow
  defect exploitable only by an authenticated maintainer.
- **Low** — hardening, defense in depth, documentation gaps with a plausible
  path to more.

---

## 8. Coordinated disclosure

- We prefer private coordination and will agree on a disclosure date with the
  reporter, normally within **90 days** of triage or when a fix is merged,
  whichever comes first.
- We will credit reporters by name or handle in the advisory and in the fix
  pull request, unless they ask to remain anonymous.
- We may publish a public advisory with the technical details after the fix is
  deployed. Public detail before the fix is the reporter's decision, not ours
  to force.
- If a vulnerability is already public and actively exploited, we will move
  faster and disclose sooner; the 90-day window is an upper bound, not a
  promise to stay silent.

---

## 9. Safe harbor

We will not pursue legal action, threaten legal action, or report a researcher
to a platform for security research that:

- is performed in good faith against this repository's own public surfaces or
  a copy of it;
- avoids privacy violations, data destruction, and service degradation for
  other users;
- does not exfiltrate data beyond the minimum needed to demonstrate impact;
- is reported privately through GitHub Security Advisories with reasonable
  time to fix before publication.

Do not test against third parties, do not attack GitHub's infrastructure, and
do not use a volunteer's personal account as a target. If you are unsure
whether an action is within safe harbor, ask first through the advisory
channel.

---

## 10. Hardening checklist for contributors

Security-sensitive pull requests (workflows, issue templates, protocol
configuration, `SECURITY.md`) are reviewed against this checklist:

- [ ] No new workflow trigger that runs fork code with write permissions or
  secrets.
- [ ] Explicit least-privilege `permissions:` block and `timeout-minutes`.
- [ ] No user-controlled string interpolated into `run:`, `script:`, or
  ref/sha inputs without intermediate environment variables and validation.
- [ ] `actions/checkout` uses `persist-credentials: false` unless the job
  provably needs to push.
- [ ] Network-denied verification preserved; no build step requires network.
- [ ] The action invocation keeps `sandbox: docker`, `allow-local: "false"`,
  `contents: read` on PR verification (with `pull-requests: write` scoped
  read-only by GitHub on fork PRs), and SHA-pinned `s772Au/RosettaLean/action`.
- [ ] No secrets, tokens, or private URLs introduced anywhere.
- [ ] No binary artifacts, lockfile blobs, or generated caches committed.
- [ ] Pinned toolchain and Mathlib revision unchanged, or the change is an RFC
  with a migration note.
- [ ] Two approvals, including one maintainer who did not author the change.

---

## 11. Contact summary

| Purpose | Channel |
| --- | --- |
| Vulnerability, secret exposure, verification bypass | Private GitHub Security Advisory at `/security/advisories/new` |
| Conduct violation involving safety or private data | Private GitHub Security Advisory, marked for maintainers |
| Claim abuse, attribution dispute, spam | Public issue with `governance` label (no private data) |
| Protocol questions and CI failures | Public issue with the relevant task label |

Thank you for helping keep a small, open, machine-assisted mathematics network
trustworthy.
