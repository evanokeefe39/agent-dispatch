<!--
Conventions: trunk-based on `main` (short-lived branches only), linear
history via squash-merge — every PR lands as ONE conventional commit,
e.g. `feat(dispatch): resolve remote agent over ssh`.
-->

## What

<!-- One or two sentences: what this PR changes and why. -->

## How tested

<!-- How you verified the change: command run, scenario exercised, output observed. -->

## Checklist

- [ ] Conventional-commit title (`type(scope): summary`, <= 50 chars)
- [ ] Small, single-purpose diff (will be squash-merged, so no stacked WIP)
- [ ] Skill payloads (`skills/*/SKILL.md`, `references/`, `scripts/`) only changed if this PR is specifically about them
- [ ] No secrets or task artifacts committed (check `tasks/`, `.secrets/`, `.env`, `*.pem`, tfstate)
- [ ] Docs updated (README / CONTRIBUTING / CHANGELOG under Unreleased) when behavior changes
- [ ] Self-review done; no TODOs or debug leftovers
