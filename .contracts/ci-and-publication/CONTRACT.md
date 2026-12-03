---
name: ci-and-publication
description: Keep public PR checks on GitHub-hosted runners and reserve trusted qualification and publication for explicit operator decisions.
governs:
  - ".github/workflows/**"
---

# CI and publication

## Pull requests run the required test on GitHub-hosted Ubuntu and trusted CI runs use Namespace.

Observed.

The [CI workflow](../../.github/workflows/ci.yml) checks the debug-mode Nim suites and training tools on every pull request, including forks, and after a push to main. Inspect the required GitHub Actions `test` with `gh pr checks <PR>`. Review proposed workflow changes before approving a fork run. GitHub workflow approvals and Namespace runner configuration govern access to trusted runners.

Main uses a protected PR check without a merge queue. The required `test` covers the debug suites and training tools. The Nim toolchain and compiler caches are used by this CI job only. Publication runs a fresh build on the trusted dispatch from the selected revision using the Dockerfile's pinned Nim and nimby versions and `nimby.lock`. The release workflow does not consume PR caches or promote qualification artifacts. Keep real releases on the certification path.

## Full qualification, publication and league submission each require a manual dispatch.

Observed.

| Decision | Workflow and evidence |
| --- | --- |
| Qualify a trusted revision | Run `gh workflow run ci.yml --ref <trusted-branch>`. Namespace adds release-mode tests, a Docker episode and a headless Chromium check of its replay and the static viewer. Inspect the episode, viewer and browser artifacts from that attempt. |
| Publish a Coworld | [Coworld release](../../.github/workflows/coworld-release.yml) builds and certifies the release on Namespace. Read the `release-result` artifact to confirm the canonical hosted result. |
| Submit a player | [Coworld submit](../../.github/workflows/coworld-submit.yml) submits the selected policy to a league on Namespace. Read the `submit-result` artifact for the outcome. |
