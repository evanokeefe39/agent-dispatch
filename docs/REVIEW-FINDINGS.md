# Review findings — issue backlog

Consolidated from the fresh-context review subagents (spec, skills, repo). Each
finding is an issue with an owner epic and severity. Fixed items are checked
off as the post-review changes land.

## Spec review (docs/SPEC.md) — verdict: needs revision
- [x] H1 — No AC for the approval gate / dry-run behavioral claims (E3/E4 say nothing about plan mode or approval gating). Add US-E3.1/US-E4.1 ACs.
- [x] H2 — US-E5.2 dispatch AC untestable ("local session remains the orchestrator"). Needs observable assertions (command visible remotely, cwd assertion, output returned verbatim).
- [x] H3 — Security posture has almost no ACs (firewall state, no-root SSH, secrets handling, deploy key mode 600/not committed).
- [x] M1 — Personas P3–P6 don't drive stories (push notif/Easy Pair, cost signals, terraform parity, inherit). Add stories or trim personas.
- [x] M2 — US-E6.2 continuity AC is doc-only; make enumerable (resume section + reboot drill).
- [x] M3 — Idempotency declared in §4 but no story requires it.
- [x] M4 — E2 discovery lacks negative cases (no git source, zero agents, non-standard homes).
- [x] M5 — Dispatch standalone-vs-folded open question infects E5; resolve or mark conditional.
- [x] M6 — US-E7.1 terse; restate the three-manifests + pyproject equality enumerably.
- [x] L1–L6 — low items: E1.1 substance, defined harness homes, SSH-provisioning AC, negative-space neighbors, open-questions (provider flexibility, moshi delivery, OS/distro, shell baseline).

## Skills review (deploy-agent + dispatch) — verdict: retry
- [x] F1 (high, E6) — Reliability/fallback uncovered: no systemd, enable-linger, reboot survival, tmux fallback, resume path (omp -r/supervisor).
- [x] F2 (high, E5/E4) — verify-remote.sh bug: `su - $USER -c` from non-root SSH user prompts for password; and it claims to check config placement/ownership/hashes but doesn't.
- [x] F3 (med, E3) — Terraform preference is a dead end: no pointer to hetzner-ohmypi or any Terraform path.
- [x] F4 (med, E3) — Firewall/security posture has no actionable steps.
- [x] F7 (med, E3/E5) — No step creates the non-root deploy user; verify-remote fails on root with no remediation.
- [x] F5 (low, E1.1) — SKILL.md never names agent-backup (violates the stack-naming AC).
- [x] F6 (low, E1.2) — infra-interview leads with local mode (security-hostile default).
- [x] F8 (low, E5) — dispatch references a nonexistent `discover` entry point.
- [x] F9 (low, E4) — deploy-key.sh hardcodes `Host github.com` (breaks non-GitHub remotes), duplicates Host blocks on re-run.

## Repo review (scaffolding) — verdict: retry
- [x] P1 (high) — pyproject phantom package: `include = ["agent_dispatch*"]` matches nothing (empty wheel); `testpaths=["tests"]` + claims that tests/ is tracked/excluded are false (no tests dir); `uv run pytest` fails.
- [x] C2 (med) — SPEC §4 says deterministic checks "must pass in CI" but no `.github/workflows/` exists; the manifest-equality gate is unenforceable.
- [x] C3 (med) — `dispatch` is shipped in all manifests + README while its standalone-vs-folded status is an open question.
- [x] C4 (low) — .gitignore has literal `.env` only; add `.env*` with `!.env.example`.
- [x] C5 (low) — LICENSE copyright line has a blank holder name.
- [x] C6 (low) — release.yml categorizes by PR labels but CONTRIBUTING never instructs labeling.

## Resolution plan
1. Revise docs/SPEC.md to close H1–H3, M1–M6, L1–L6.
2. Fix skills: add E6 reliability coverage, fix verify-remote.sh (F2), wire terraform + firewall + deploy-user (F3/F4/F7), name agent-backup (F5), local-mode default (F6), dispatch discover ref (F8), deploy-key.sh (F9).
3. Fix repo: pyproject (P1), add CI workflow (C2), resolve dispatch shipping (C3), .env* (C4), LICENSE holder (C5), label instruction (C6).
