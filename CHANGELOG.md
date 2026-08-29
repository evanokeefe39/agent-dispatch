# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added

- Initial marketplace scaffolding: skills `deploy-agent` and `dispatch`,
  plugin manifests (`marketplace.json` plus `.claude-plugin/` and
  `.cursor-plugin/` copies), packaging via `pyproject.toml`.
- Repository scaffolding: README, CONTRIBUTING, changelog, LICENSE (MIT),
  GitHub PR/issue/release templates, and docs (SPEC, motivation, negative
  space, delivery plan).

### Changed

- `dispatch` skill folded into `deploy-agent` (`references/dispatch.md`);
  the standalone `skills/dispatch/` skill and its manifest/README entries
  are removed.
- Infra interview leads with remote mode; local mode is a de-scoped
  fallback (F6).

### Fixed

- `verify-remote.sh`: checks run directly in the SSH session (no nested
  `su`); optional `--home <path>` verifies config placement via hashes +
  ownership (F2).
- `deploy-key.sh`: repo host configurable (default `github.com`); ssh
  config append guarded on the Host block, so re-runs are idempotent (F9).
  Guidance corrected: a deploy key is scoped to a SINGLE repo (GitHub
  forbids reusing one key across repos), so run it once per private repo
  with a distinct key-name — matching text updated in `SKILL.md`,
  `deploy-key.sh`, and `deployment-modes.md`.
- Added `references/reliability.md`: herdr as a systemd user unit +
  `loginctl enable-linger`, tmux fallback, and the process-resume path
  (F1); provisioning posture (deploy user, firewall, SSH hardening) noted
  in `deployment-modes.md` and `reliability.md` (F3/F4/F7).
- `SKILL.md` names agent-backup as the restore mechanism (F5).
- Packaging: removed the phantom `agent_dispatch*` package include; added
  `tests/test_repo.py` (manifest equality/version, SKILL.md frontmatter +
  reference links) and a CI workflow (P1, C2); `.gitignore` now uses
  `.env*` with `!.env.example` (C4); LICENSE holder set (C5); CONTRIBUTING
  instructs labeling PRs (C6).
