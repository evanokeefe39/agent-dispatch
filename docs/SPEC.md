# agent-dispatch — Product Specification

Executable specification for the `agent-dispatch` skills marketplace. Defines
who the skills serve, what they must deliver, and how each is validated. Source
of truth for reviews, issues, and implementation plans.

## 1. Personas

**P1 — Solo Operator (primary).** Runs AI coding agents (OMP, Pi) on a dev
laptop, wants them on an always-on VPS controlled from the dev laptop and
mobile device. Security-aware: refuses to expose a desktop. Cost- and
complexity-conscious; does not want to reinvent tooling.

**P2 — Multi-Harness Power User.** Runs several harnesses (OMP, Pi, Claude
Code, Hermes, OpenClaw) and expects the same workflow for whichever is chosen,
driven by each harness's own docs.

**P3 — Mobile-First Operator.** Reaches agents mostly from a mobile device via
Moshi. Needs push notifications and Easy Pair QR, minimal desktop involvement.

**P4 — DevOps-Leaning User.** Wants Infrastructure-as-Code (Terraform), CI/CD,
reproducibility, clean teardown.

**P5 — Budget-Conscious User.** Wants the cheapest always-on option and explicit
cost signals; considers local mode only when safe.

**P6 — New Owner / Inheritor.** Picks up a pre-configured server or repo and
needs to understand, reproduce, or change it without guessing.

## 2. Epics

- **E1 — Opinionated stack guidance.** Recommend herdr + moshi + agent-backup;
  help the user decide local vs remote mode (remote-first). Never hardcode
  harness specifics.
- **E2 — Agent discovery & selection.** Discover installed agents; let the user
  choose which to deploy; handle no-source and none-found cases.
- **E3 — Provisioning.** Stand up the remote host with the stack (herdr as a
  managed service, moshi-hook, agent runtime, non-root deploy user, firewall)
  via ad hoc playbook OR Terraform, per the user's preference. Approval-gated.
- **E4 — Config & data restore.** Restore agent config + memories into the
  server from the private agent-backup repos (secure deploy key).
  Approval-gated; idempotent.
- **E5 — Remote control & dispatch.** Agent reachable from the dev laptop
  (SSH) and the mobile device (Moshi → Mosh → herdr); tasks dispatched via
  herdr-native (interactive) or headless CLI (programmatic), without consuming
  the local session.
- **E6 — Reliability & fallback.** herdr runs as a managed service (systemd +
  linger) surviving reboot; tmux fallback; process-continuity handled
  explicitly; setup idempotent.
- **E7 — Marketplace packaging & professional repo.** Portable, installable,
  documented, versioned; professional conventions.

## 3. User stories + acceptance criteria

### E1 — Opinionated stack guidance

**US-E1.1** As P1/P5, I want an opinionated stack (herdr + moshi + agent-backup)
so I do not piece tools together.
**AC:** GIVEN any deploy request, WHEN the skill starts, THEN it names the stack
(herdr, moshi/moshi-hook, agent-backup) with a one-line rationale for each
(cost/security/remote-control), and elicits the local-vs-remote decision rather
than assuming it.

**US-E1.2** As P1, I want remote mode so my desktop is never exposed.
**AC:** GIVEN the infra interview, WHEN I say I will not expose a desktop, THEN
the skill recommends remote mode and the interview does not default to local
mode. WHEN local mode is offered, THEN it is framed as a de-scoped fallback
with the exposure caveat.

**US-E1.3** As P2, I want the skill to not hardcode harness specifics.
**AC:** GIVEN any harness, WHEN the skill proceeds, THEN it validates
remote-deployability from that harness's docs rather than assuming a layout.

### E2 — Agent discovery & selection

**US-E2.1** As any persona, I want `/deploy-agent` to discover installed agents.
**AC:** GIVEN a machine with known harness homes (the standard set: OMP
`~/.omp`, Pi `~/.pi`, Claude Code `~/.claude`, Codex `~/.codex`, Hermes
`~/.hermes`, OpenClaw `~/.openclaw`), WHEN the skill scans, THEN it reports each
installed agent and asks which to deploy.

**US-E2.2** As P1, I want honest discovery of agents I cannot deploy.
**AC:** GIVEN an agent with no git backup source, or zero agents found, or a
non-standard home, WHEN discovery runs, THEN it reports the situation plainly
(e.g. "no git source — deploy from local copy or back up first") and proposes
a path instead of silently proceeding or failing.

### E3 — Provisioning

**US-E3.1** As P1/P4, I want to provision the remote host via my chosen tooling
(ad hoc scripts OR Terraform).
**AC:** GIVEN my tooling preference, WHEN the skill provisions, THEN it follows
that preference, and: (a) a mutating step run without approval stops at a
written plan and changes nothing (dry-run); (b) re-running a completed step
yields a clean/empty diff (idempotent); (c) it reports the target address,
access method, and a cost note for paid infra. Terraform mode MUST point at the
`hetzner-ohmypi` repo path when chosen.

**US-E3.2** As P1, I want herdr to run as a managed service that survives reboot.
**AC:** GIVEN a provisioned host, WHEN I verify, THEN herdr runs under systemd
with `enable-linger` for the deploy user and a reboot drill confirms sessions
reappear.

**US-E3.3** As P1, I want a non-root deploy user and a locked-down firewall.
**AC:** GIVEN a provisioned host, WHEN I verify, THEN (a) the agent runs as a
non-root deploy user created by provisioning; (b) the firewall shows only the
required ports (SSH 22/tcp, Mosh UDP range) with `PermitRootLogin no` and
password auth disabled.

### E4 — Config & data restore

**US-E4.1** As P1/P2, I want config + memories restored into the server.
**AC:** GIVEN a chosen agent with an agent-backup source, WHEN the skill
restores, THEN config and memories land in the right home as the deploy user
via a secure deploy key; (a) a restore that would overwrite existing config
requires explicit approval before writing; (b) re-running an applied restore
yields no data loss and a clean diff; (c) no secrets (auth.json, API keys) are
transported — they are provisioned on the server.

### E5 — Remote control & dispatch

**US-E5.1** As P1/P3, I want to reach the agent from the dev laptop and mobile
device.
**AC:** GIVEN a deployed agent, WHEN I connect, THEN it is reachable via SSH
(dev laptop) and via Moshi → Mosh → herdr (mobile device), with moshi-hook
pushing events and Easy Pair QR available.

**US-E5.2** As P1, I want to dispatch without consuming my local session.
**AC (observable):** GIVEN a local agent session, WHEN I dispatch a task to the
remote, THEN (a) the dispatched command is observable in the remote session or
process list; (b) the remote runs in the prepared working directory (cwd
assertion matches the prepared workspace); (c) the returned output is displayed
verbatim in the local session; (d) the local session remains interactive
afterward. Dispatch follows the herdr-native path (`herdr --remote` +
`agent prompt`) for interactive tasks and the headless CLI (`omp --print` /
`--mode=rpc`) for programmatic tasks.

### E6 — Reliability & fallback

**US-E6.1** As P1, I want a tmux fallback.
**AC:** GIVEN herdr is unavailable, WHEN I connect, THEN the same sessions are
reachable via tmux, and the playbook states the fallback.

**US-E6.2** As P1, I want to know a mid-task agent does not silently die on
reboot.
**AC (enumerable):** GIVEN the server reboots, WHEN herdr restarts, THEN the
playbook contains a resume section naming the resume path (e.g. `omp -r` /
supervisor), and a reboot drill confirms sessions reappear and a resumed agent
can continue a mid-task job.

### E7 — Marketplace packaging & professional repo

**US-E7.1** As P6, I want the repo self-documenting and the skill installable.
**AC:** GIVEN the repo, WHEN I install via the marketplace, THEN all three
`marketplace.json` copies parse, carry identical plugin lists, and their
`version` equals `pyproject.toml`'s; README explains what/why/install/usage/
layout and links `docs/`; the single skill is `deploy-agent` (dispatch folded
in).

## 4. Test & validation strategy

### Deterministic (automated, must pass in CI — `.github/workflows/ci.yml`)
- **Shell scripts** (`skills/*/scripts/*.sh`): `shellcheck` + `bash -n`.
- **Manifests**: the three `marketplace.json` copies parse and carry identical
  plugin lists + a version matching `pyproject.toml` (CI equality check).
- **Terraform** (`terraform fmt -check` + `terraform validate`) applies to the
  separate `hetzner-ohmypi/` repo (see §5) and is checked in that repo's own CI,
  not this marketplace's.
- **SKILL.md frontmatter**: parses (name/license/version/description).
- **Reference integrity**: every path in each SKILL.md `## References` table
  exists (link check).
- **Packaging**: wheel builds and excludes `tests/` (no phantom package).
- `pytest` passes (`tests/` exists with a smoke test).

### Behavioral (checked by the invoking agent following the playbook)
- **Dry-run / plan mode**: mutating steps produce a written plan with no side
  effects before execution.
- **Approval gate**: overwrite/delete requires explicit approval; fresh-host
  additive deploys are the safe exception.
- **Idempotency**: re-running a completed step yields a clean/empty diff.
- **Acceptance criteria** are the checklist the invoking agent runs after each
  step (e.g. `verify-remote.sh` for reachability).

### Definition of done
- All deterministic checks pass in CI.
- Every AC is enumerable/checkable.
- No secrets in committed files; `.gitignore` covers `tasks/`, `.secrets/`,
  `.env*`, tfstate.
- Linear git history (squash-merge), conventional commits, PR + issue + release
  templates present.

## 5. Negative space
- The skills do **not** implement or vendor any agent harness; they guide the
  invoking agent to use each harness's own tooling.
- The skills do **not** expose a local desktop; local mode is a de-scoped
  fallback.
- The marketplace does **not** own the Terraform infra; `hetzner-ohmypi/` is a
  separate repo the playbook references for remote-mode provisioning.
- Out of scope: DNS/TLS, multi-tenant servers, monitoring beyond verify checks,
  an A2A/MCP server (optional, not required), provider lock-in guarantees,
  secret-management services, and cost enforcement/budgeting beyond a cost
  note.

## 6. Decisions & open questions
- **Decision:** `dispatch` is folded into `deploy-agent` (thin-skills
  direction). The marketplace ships one skill; dispatch guidance lives in
  `deploy-agent` references.
- **Decision:** remote-first; local mode de-scoped fallback.
- Open: provider flexibility (Hetzner only today), moshi push delivery
  mechanism, target OS/distro (systemd implied — Ubuntu 24.04 assumed), and the
  supported shell/Python baseline. These do not block v0.1.
