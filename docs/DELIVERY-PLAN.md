# agent-dispatch — delivery plan & working tracker

This doc tracks the professional-QA delivery loop for the `agent-dispatch`
marketplace. Live status is mirrored in the session todo list.

Status legend: `[ ]` not started · `[~]` in progress · `[x]` done.

## 1. Product spec (docs/SPEC.md)
- [x] Personas / user types — §1 (P1–P6)
- [x] Epics — §2 (E1–E7)
- [x] User stories + acceptance criteria — §3
- [x] Test & validation strategy — §4

## 2. Repo professionalization
- [x] `git init` + linear history / squash-merge — main, 3 commits
- [x] `.github/` — PR template, issue templates, release.yml, ci.yml
- [x] `README.md`, `LICENSE`, `CONTRIBUTING.md`, `CHANGELOG.md`
- [x] `docs/` — SPEC, motivation, negative-space, review-findings

## 3. Review pass (fresh-context subagents)
- [x] Review: spec (personas/epics/stories/AC)
- [x] Review: repo tooling & docs
- [x] Apply post-review changes (fold dispatch, reliability, packaging, tests, CI)

## 4. Issues → implementation
- [x] Create issues backlog — docs/REVIEW-FINDINGS.md
- [x] Implement issues with validation — `uv run pytest` (4 passed)
- [x] Implementation review (fresh-context subagents) → found deploy-key/CI defects
- [x] Fix implementation-review defects (deploy-key transfer, CI deps, spec wording)
- [x] Final QA pass — clean main, tests green, manifests consistent, no secrets tracked

## Decisions (resolved during this loop)
- `dispatch` folded into `deploy-agent` (thin-skills). Single skill.
- Remote-first; local mode de-scoped fallback. Herdr + moshi + agent-backup stack.

## Open questions (from docs/SPEC.md §6, non-blocking for v0.1)
- Provider flexibility (Hetzner only today), moshi push delivery, target OS/distro
  (systemd implied — Ubuntu 24.04), supported shell/Python baseline.
