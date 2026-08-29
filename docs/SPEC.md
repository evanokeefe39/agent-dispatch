# agent-dispatch — Product Specification

This is the executable specification for the `agent-dispatch` skills
marketplace. It defines who the skills serve, what they must deliver, and how
each deliverable is validated. It is the source of truth that reviews,
issues, and implementation plans hang off.

## 1. Personas (user types)

**P1 — The Solo Operator (primary).** Runs AI coding agents (OMP, Pi) on a
laptop, wants them available on an always-on VPS, controlled from the laptop
and phone. Security-aware: refuses to expose a desktop to the internet.
Cost- and complexity-conscious: wants the simplest thing that works and does
not want to reinvent tooling.

**P2 — The Multi-Harness Power User.** Runs several harnesses (OMP, Pi,
Claude Code, Hermes, OpenClaw) and expects the same workflow to work for
whichever one is chosen, driven by each harness's own docs rather than
hardcoded assumptions.

**P3 — The Mobile-First Operator.** Reaches agents mostly from a phone via
Moshi. Wants push notifications, Easy Pair QR, and minimal desktop involvement.

**P4 — The DevOps-Leaning User.** Wants Infrastructure-as-Code (Terraform),
CI/CD, reproducibility, and clean teardown. Prefers versioned, reviewable
infra over ad hoc scripts.

**P5 — The Budget-Conscious User.** Wants the cheapest always-on option and
explicit cost signals. Considers local mode when it is safe to do so.

**P6 — The New Owner / Inheritor.** Picks up a pre-configured box or repo and
needs to understand what is deployed, why, and how to reproduce or change it
without guessing.

## 2. Epics

- **E1 — Opinionated stack guidance.** Recommend a herdr + moshi + agent-backup
  stack and help the user decide local vs remote mode (remote-first, matching
  the security posture). Never hardcode harness specifics.
- **E2 — Agent discovery & selection.** Discover agents installed on a machine
  and let the user choose which to deploy.
- **E3 — Provisioning.** Stand up the remote host (Hetzner, or the user's
  preferred provider) with the stack — herdr as a managed service, moshi-hook,
  agent runtime, firewall/security — via ad hoc playbook OR Terraform/CI, per
  the user's tooling preference.
- **E4 — Config & data restore.** Restore an agent's config and memories into
  the box from the private agent-backup repos (secure deploy key), so the
  remote agent matches the dev machine.
- **E5 — Remote control & dispatch.** The agent is reachable from a laptop
  (SSH) and a phone (Moshi → Mosh → herdr), and tasks can be dispatched to it
  (herdr-native interactive; headless CLI for programmatic).
- **E6 — Reliability & fallback.** herdr runs as a managed service that
  survives reboot (systemd + linger), tmux is the fallback, and setup is
  idempotent. A mid-task agent's continuity after reboot is handled explicitly.
- **E7 — Marketplace packaging & professional repo.** The skill is portable,
  marketplace-installable, documented, versioned, and the repo follows
  professional conventions (linear history, PRs, templates, docs).

## 3. User stories + acceptance criteria

### E1 — Opinionated stack guidance

**US-E1.1** As P1/P5, I want the skill to recommend an opinionated stack
(herdr + moshi + agent-backup) so I do not have to piece tools together.

**AC:** Given any deploy request, WHEN the skill starts, THEN it names the
stack (herdr, moshi/moshi-hook, agent-backup) and the remote-first posture.

**US-E1.2** As P1, I want to choose remote mode so my desktop is never exposed.

**AC:** GIVEN the infra interview, WHEN I say I will not expose my desktop,
THEN the skill recommends remote mode (agent on a VPS; laptop + phone connect
out) and does not propose exposing the local machine.

**US-E1.3** As P2, I want the skill to not hardcode any harness's requirements.

**AC:** GIVEN any harness (OMP, Pi, Claude Code, Hermes, OpenClaw), WHEN the
skill proceeds, THEN it validates remote-deployability from that harness's
docs rather than assuming a fixed layout.

### E2 — Agent discovery & selection

**US-E2.1** As any persona, I want `/deploy-agent` to discover installed
agents so I can pick which to deploy.

**AC:** GIVEN a machine with known harness homes, WHEN the skill runs
discovery, THEN it reports which agents are installed (by scanning the standard
homes), whether each has a git backup source, and asks which to deploy.

### E3 — Provisioning

**US-E3.1** As P1/P4, I want to provision a remote host with the stack via my
chosen tooling (ad hoc scripts OR Terraform).

**AC:** GIVEN my tooling preference, WHEN the skill provisions, THEN it
follows that preference (not its own), installs herdr, moshi-hook, the agent
runtime, and the firewall/security posture, and reports the target's address
and access method.

**US-E3.2** As P1, I want herdr to run as a managed service so the box stays
reachable after reboot.

**AC:** GIVEN a provisioned host, WHEN I verify, THEN herdr runs under systemd
with `enable-linger` for the deploy user and survives a reboot.

### E4 — Config & data restore

**US-E4.1** As P1/P2, I want my agent's config and memories restored into the
box so the remote agent matches my dev machine.

**AC:** GIVEN a chosen agent with an agent-backup source, WHEN the skill
restores, THEN config and memories land in the right home as the non-root
deploy user, using a secure deploy key, with no secrets in committed files.

### E5 — Remote control & dispatch

**US-E5.1** As P1/P3, I want to reach the agent from my laptop and phone.

**AC:** GIVEN a deployed agent, WHEN I connect, THEN it is reachable via SSH
(laptop) and via Moshi → Mosh → herdr (phone), with moshi-hook pushing events.

**US-E5.2** As P1, I want to dispatch a task to the remote agent without
consuming my local session.

**AC:** GIVEN a local agent session, WHEN I dispatch, THEN the local session
remains the orchestrator, the task runs on the remote in the correct working
directory (workspace prepared), and the result returns to the local session.

### E6 — Reliability & fallback

**US-E6.1** As P1, I want a tmux fallback so the box still works if herdr
fails.

**AC:** GIVEN herdr is unavailable, WHEN I connect, THEN the same sessions are
reachable via tmux (herdr-first, tmux as the safety net).

**US-E6.2** As P1, I want to know that a mid-task agent does not silently die
on reboot.

**AC:** GIVEN the box reboots, WHEN herdr restarts, THEN the playbook states
that herdr restores session layout, not running processes, and gives the
resume path (e.g. `omp -r` / supervisor).

### E7 — Marketplace packaging & professional repo

**US-E7.1** As P6, I want the skill installable and the repo self-documenting.

**AC:** GIVEN the repo, WHEN I install via the marketplace, THEN the manifests
are valid and version-consistent, and README/docs explain motivation, the
stack, and negative space.

## 4. Test & validation strategy

These skills are guidance-first (Markdown + shell), so validation targets what
is deterministic and what an invoking agent can check:

### Deterministic (automated, must pass in CI)
- **Shell scripts** (`skills/*/scripts/*.sh`): pass `shellcheck` and `bash -n`.
- **Terraform** (`hetzner-ohmypi/`): pass `terraform fmt -check` and
  `terraform validate`.
- **Manifests**: all three `marketplace.json` copies parse as JSON and carry
  identical plugin lists + a version matching `pyproject.toml` (CI equality
  check).
- **SKILL.md frontmatter**: parses (name/license/version/description present).
- **Reference integrity**: every path referenced by a SKILL.md `## References`
  table exists in the repo (link check).

### Behavioral (checked by the invoking agent following the playbook)
- **Dry-run / plan mode**: provisioning and restore offer a plan/impact step
  with no side effects before execution.
- **Approval gate**: anything that overwrites or deletes on a target requires
  explicit approval; fresh-host additive deploys are the safe exception.
- **Idempotency**: re-running a completed step yields a no-op or a clean diff.
- **Acceptance criteria above** are the checklist the invoking agent runs
  against after each step (e.g. verify-remote.sh for reachability).

### Definition of done (repo-wide)
- All deterministic checks pass in CI.
- Every story's acceptance criteria are enumerable and checkable.
- No secrets in committed files; `.gitignore` covers `tasks/`, `.secrets/`,
  tfstate, and local env files.
- Linear git history (squash-merge), conventional commits, PR + issue +
  release templates present.

## 5. Negative space

- The skills do **not** implement or vendor any agent harness (OMP, Pi, etc.);
  they guide the invoking agent to research and use each harness's own tooling.
- The skills do **not** expose a local desktop to the internet; local mode is a
  de-scoped fallback.
- The marketplace does **not** own the Terraform infra; `hetzner-ohmypi/` is a
  separate repo that the playbook may reference for remote-mode provisioning.
- Out of scope: DNS/TLS, multi-tenant servers, monitoring beyond the verify
  checks, and any agent-to-agent protocol server (A2A/MCP servers are optional,
  not required).

## 6. Open questions
- Whether `dispatch` remains a standalone skill or is folded into
  `deploy-agent` (per the thin-skills direction). Pending review decision.
- Whether the marketplace repo stays public (anonymous clone) vs private.
