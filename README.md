# agent-dispatch

A skills marketplace for running AI coding agents on a remote host: **deploy**
them to a VPS controlled via Herdr and Moshi, and **dispatch** tasks to them
from a local agent instance (folded into `deploy-agent`) — so your agents live
on an always-on server, reachable from the dev laptop or the dev's mobile
device, without reinventing deployment tooling or hardcoding a harness.

The skills are **guidance-first**: they nudge the invoking agent through a
process (discover → validate from docs → interview the user → plan/approve →
execute → verify) rather than hardcoding harness specifics. Quality tracks how
well the invoking agent researches and implements each step.

## Stack

Opinionated and remote-first:

- **Herdr** — sessions/agents on the remote server
- **Moshi** — control plane from dev laptop / mobile device
- [**agent-backup**](https://github.com/evanokeefe39/agent-backup) — reference repo & conventions

## Skills

| Skill | What it does |
|---|---|
| `deploy-agent` | Guided deployment of one or more agents (OMP, Pi, Hermes, OpenClaw, Claude Code, ...) to a remote host, plus dispatching tasks to the deployed agent (dispatch is folded in). Discovers/resolves agents, validates remote-deployability from each harness's docs, interviews you about agents, budget, infra, networking, and tooling (Terraform vs scripts), then details and executes the steps. North-star: agent controlled via Herdr + Moshi. |

## Remote compatibility

The herdr + moshi stack is harness-agnostic: herdr owns terminals and moshi
pushes events regardless of which agent runs inside. An agent fits when it runs
as a **headless CLI**, deploys into a **herdr session** over SSH/Mosh, and has
an **event path to the mobile device** (a herdr integration or moshi-hook).
Scored against that criterion:

- **99% fit:** OMP, Pi, Claude Code, Codex
- **High — verify:** Hermes (session-only herdr state)
- **Not a fit for this stack's mobile UX:** OpenClaw (Gateway daemon +
  channels; no herdr/moshi integration)

**Caveat: only Oh My Pi is field-tested against this stack in production.** The
99% verdicts for Pi, Claude Code, and Codex are grounded in herdr's official
integration support and each agent's headless CLI, but are not yet verified in
the wild — treat them as "expected to work, confirm on first deploy." Full
details and the criterion in
[`skills/deploy-agent/references/remote-compatibility.md`](skills/deploy-agent/references/remote-compatibility.md).

## Install

```
# OMP / Claude Code
/plugin marketplace add evanokeefe39/agent-dispatch
/plugin install deploy-agent@agent-dispatch
```

Cursor: point the plugin loader at `.cursor-plugin/marketplace.json`.

## Usage

```
/deploy-agent            # discover agents on this machine, then guide setup
/deploy-agent omp        # target one agent (or several)
/deploy-agent --dispatch "task…"  # send a task to the deployed agent
```

## Layout

```
agent-dispatch/
  skills/
    deploy-agent/        # SKILL.md + references/ + scripts/ (deploy-key, verify-remote)
  marketplace.json       # + .claude-plugin/ and .cursor-plugin/ copies
  pyproject.toml         # packaging; tests/ excluded from the wheel
  docs/                  # SPEC, motivation, negative space, delivery plan
```

Terraform provisioning for the Hetzner VPS lives in its own repo,
[`~/repos/hetzner-ohmypi`](../hetzner-ohmypi) — separate from the marketplace so
secrets/state never mix with the published skills.

`tasks/` (factory/task artifacts) and secrets are gitignored and never
published.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md): trunk-based on `main`, squash-merged
PRs, conventional commits.

## Docs

- [docs/SPEC.md](docs/SPEC.md) — product spec (personas, epics, stories)
- [docs/motivation.md](docs/motivation.md) — why this exists
- [docs/negative-space.md](docs/negative-space.md) — what this is intentionally **not**
- [docs/DELIVERY-PLAN.md](docs/DELIVERY-PLAN.md) — working tracker

## License

[MIT](LICENSE).
