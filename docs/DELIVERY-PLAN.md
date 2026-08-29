# agent-dispatch — delivery plan & working tracker

This doc tracks the professional-QA delivery loop for the `agent-dispatch`
marketplace. It is a living tracker; live status is mirrored in the session
todo list.

Status legend: `[ ]` not started · `[~]` in progress · `[x]` done.

## 1. Product spec (docs/SPEC.md)
- [ ] Personas / user types
- [ ] Epics
- [ ] User stories (one per epic) + acceptance criteria
- [ ] Test & validation strategy

## 2. Repo professionalization
- [x] `git init` + linear history / squash-merge conventions
- [x] `.github/` — PR template, release template, issue templates
- [x] `README.md`, `LICENSE`, `CONTRIBUTING.md`, `CHANGELOG.md`
- [~] `docs/` — motivation, negative space done; architecture doc pending review pass

## 3. Review pass (fresh-context subagents)
- [ ] Review: spec (personas/epics/stories/AC)
- [ ] Review: repo tooling & docs
- [ ] Apply post-review changes

## 4. Issues → implementation
- [ ] Create issues (fixes/features) + implementation plans w/ tests
- [ ] Implement issues with validation
- [ ] Implementation review (fresh-context subagents)
- [ ] Final QA pass

---

## Decisions / open questions
- Marketplace repo at `agent-dispatch/` (skills: `deploy-agent`; `dispatch`
  likely folded into `deploy-agent` per the thin-skills direction). Not yet
  confirmed by review.
- Remote-only architecture (Hetzner VPS); local mode de-scoped. Herdr + moshi
  + agent-backup opinionated stack.
