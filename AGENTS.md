# AGENTS.md — agent-dispatch working rules

Repo-local operating notes for `agent-dispatch`. This complements (does not
replace) the factory instructions in `~/.omp/agent/AGENTS.md`. If they
conflict, the factory file governs process; this file governs repo facts.

## What this repo is

A **skills marketplace** for deploying and dispatching remote AI coding agents
(Herdr + Moshi + agent-backup). It ships **guidance skills** (markdown + a few
shell helpers), not tooling: the invoking agent does the concrete work. It is
not a Python package despite the `pyproject.toml` (empty wheel, `py-modules =
[]`). Treat skill content as the product; tests/CI only guard packaging
integrity.

## Source of truth

- `docs/SPEC.md` — personas, epics, user stories, acceptance criteria, negative
  space, open questions. Before adding a feature, place it in an epic and give
  it testable ACs; if it is out of scope, `docs/negative-space.md` should say
  so explicitly (and typically the ask is redirected to another repo).
- `docs/DELIVERY-PLAN.md` — the working tracker; status mirrors the session todo.
- `docs/REVIEW-FINDINGS.md` — issue backlog; each finding links to its fix and
  validation.
- `docs/motivation.md`, `docs/negative-space.md` — why this exists and what it
  is not.

## Layout

- `skills/deploy-agent/` — the deploy playbook (dispatch guidance folded into
  it). Shipped as its own plugin.
  - `SKILL.md` — the playbook; frontmatter must parse and keep `version` in
    sync.
  - `references/*.md` — deep-dive playbooks (reliability, dispatch, discovery,
    deployment modes, infra interview, research methodology, herdr/moshi
    wiring, per-agent caches).
  - `scripts/*.sh` — only mechanical/security helpers (`deploy-key.sh`,
    `verify-remote.sh`).
- `skills/dispatch/` — the standalone session-handoff skill. **SHIPPED as its
  own plugin** in all three manifests (`source: ./skills/dispatch`). This is
  deliberate: deploy and dispatch are two separate skills — `deploy-agent`
  gets an agent onto the remote host, `dispatch` moves work between local and
  remote environments (handoff via `HANDOFF.md` + git). **Decision (2026-08):
  dispatch stays standalone — do NOT fold or remove it.**
- `marketplace.json` + `.claude-plugin/` + `.cursor-plugin/` — three copies,
  MUST stay byte-consistent on plugin list + version.
- `tasks/` — working artifacts and plans, **gitignored**, never published.
- `docs/` — published spec and review artifacts.

## The invariant (guarded by tests)

The three `marketplace.json` copies parse, carry identical plugin lists, and
their `version` equals `pyproject.toml`'s `project.version`. Every `SKILL.md`
frontmatter carries `name/license/version/description` and `version: 0.1.0`,
and every `` `references/…` `` / `` `scripts/…` `` path it names exists.

**DECISION (2026-08): dispatch stays standalone** — option (b) below is the
intended state. The invariant tests are aligned to it: the manifest test
expects both plugins, and `skills/dispatch/scripts/` is added (`dispatch.sh`,
`copy-secrets.sh`) so the reference-link test passes. The docs
(`docs/SPEC.md`, `docs/DELIVERY-PLAN.md`, `docs/REVIEW-FINDINGS.md`) still
claim dispatch is folded — they are stale and should be updated to say the
marketplace ships two skills (deploy + dispatch). Do not re-fold dispatch.

**Version bump = touch all of:** `pyproject.toml`, all three manifests, and
every `SKILL.md` frontmatter, in one change.

## Commands

```bash
uv run pytest          # repo smoke tests (manifest equality, frontmatter, links)
bash -n skills/deploy-agent/scripts/*.sh   # shell syntax (no shellcheck here)
```

Run `uv run pytest` after any change to manifests, pyproject, a `SKILL.md`
frontmatter, or a referenced path. Never ship a change that breaks the
invariant.

## Conventions

- Linear git history, conventional commits, squash-merge.
- Never commit secrets: `.gitignore` covers `tasks/`, `.secrets/`, `.env*`,
  tfstate, `*.pem`.
- Guidance-first: never hardcode a harness's requirements; research its docs at
  deploy time and cache the validated result in `references/<agent>.md`.
- Dispatch is **guidance**, not new tooling: it tells the invoking agent how to
  use each harness's own transport (herdr/Moshi/SSH), and never wraps or
  vendors a harness. There is no A2A/MCP server built here. (Wake / cold-start
  is out of scope — the standard deploy assumes the server runs 24/7; see
  `references/services-sizing.md`.)
- The server is a non-root deploy user; herdr runs as a systemd user unit with
  linger; secrets are injected over SSH, never transported through config
  repos.

## Negative space (do not build here)

No harness implementation, no desktop exposure, no Terraform ownership
(lives in `~/repos/hetzner-ohmypi`), no A2A/MCP server, no DNS/TLS/multi-
tenancy/billing. Redirect those asks to their owning repo or mark out of
scope — see `docs/negative-space.md`.
