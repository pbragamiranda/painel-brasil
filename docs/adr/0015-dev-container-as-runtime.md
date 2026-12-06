# 0015. Dev container as the runtime contract

- **Status:** accepted
- **Origin:** PR #6 (2026-12-06)

## Decision

`.devcontainer/` (app + Postgres 17 + Chrome) is the one definition of how this repo runs. It's used both by VS Code Dev Containers and by the software factory, which starts an isolated stack per job with `docker compose -p job-<id>`. Dependencies are baked into the Dockerfile, not devcontainer "features". The container gets no Docker socket, GitHub CLI or deploy secrets.

## Context

Tests must behave the same on a laptop, in an agent's job and in CI, and parallel jobs must not share a database. The `rails devcontainer` generator's output needed changes for that (fixed project name, folder name, host Docker socket).

## Consequences

- CI and the dev container currently use different Chrome builds (runner Chrome vs. `selenium/standalone-chromium`). PR #6 hit a difference between them. Follow-up: CI uses the same Selenium service, with a pinned version.
- `.devcontainer/Dockerfile`'s `RUBY_VERSION` must follow `.ruby-version`.
