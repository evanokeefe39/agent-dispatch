# Contributing

Thanks for contributing to `agent-dispatch`. This repo follows a small,
boring, professional git workflow.

## Workflow

- **Trunk-based.** `main` is the single branch of record. Work happens on
  short-lived feature branches (`feat/…`, `fix/…`, `docs/…`) cut from `main`
  and merged back quickly.
- **Never commit directly to `main`** (the single initial seed commit is the
  one exception).
- **Linear history via squash-merge.** Every PR lands as exactly one commit.
  No merge commits, no stacked WIP branches depending on each other.
- **Conventional commits.** Commit titles follow
  `type(scope): summary` — e.g. `feat(dispatch): resolve remote agent over ssh`,
  `fix(deploy-agent): verify remote agent is reachable`,
  `docs: add motivation`. Allowed types: `feat`, `fix`, `docs`, `chore`,
  `refactor`, `test`, `build`. Summary ≤ 50 chars, imperative, no period.
- **Label your PRs.** `.github/release.yml` categorizes release notes by PR
  label — add one of: `enhancement`/`feature`, `bug`, `docs`,
  `chore`/`refactor`. An unlabeled PR falls into "Other changes".

## What's in scope vs not

- Skill payloads (`skills/*/SKILL.md`, their `references/` and `scripts/`) are
  reviewable code — changes go through PRs like anything else.
- Do **not** commit: `tasks/` (factory/task artifacts), anything in
  `.secrets/`, `.env`, `*.pem`, or Terraform state files. `.gitignore` guards
  these; PRs are checked anyway.
- Out-of-scope feature ideas (harness implementations, desktop exposure,
  DNS/TLS, multi-tenant, A2A/MCP servers) live in
  [docs/negative-space.md](docs/negative-space.md) — check there before
  opening a feature request.

## Tests

The skills are markdown + shell guidance, so there is no source language to
lint. When a change has observable behavior (scripts, manifests, packaging),
add a small test or a reproducible verification step in the PR's "How tested"
section, and keep `pytest` green (`uv run pytest`).

## PR checklist (enforced by the template)

1. Conventional-commit title.
2. Single-purpose, small diff — it will be squash-merged.
3. Secrets-scan: no `tasks/`, `.secrets/`, `.env`, keys, tfstate.
4. Docs updated when behavior changes; note it in `CHANGELOG.md` under
   **Unreleased** (keep-a-changelog format).
5. Self-review before requesting review.
