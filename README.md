# agent-dispatch

A skills marketplace for running AI coding agents on a remote host: **deploy**
them to a VPS controlled via Herdr and Moshi, and **dispatch** tasks to them
from a local agent instance — so your agents live on an always-on box, reachable
from your laptop or phone, without reinventing deployment tooling or hardcoding
a harness.

The skills are **guidance-first**: they nudge the invoking agent through a
process (discover → validate from docs → interview the user → plan/approve →
execute → verify) rather than hardcoding harness specifics. Quality tracks how
well the invoking agent researches and implements each step.

## Stack

Opinionated and remote-first:

- **Herdr** — sessions/agents on the remote box
- **Moshi** — control plane from laptop/phone
- [**agent-backup**](https://github.com/evanokeefe39/agent-backup) — reference repo & conventions

## Skills

| Skill | What it does |
|---|---|
| `deploy-agent` | Guided deployment of one or more agents (OMP, Pi, Hermes, OpenClaw, Claude Code, ...) to a remote host. Discovers/resolves agents, validates remote-deployability from each harness's docs, interviews you about agents, budget, infra, networking, and tooling (Terraform vs scripts), then details and executes the steps. North-star: agent controlled via Herdr + Moshi. |
| `dispatch` | Send a task to a remote agent from a local agent instance — into its herdr session or via its CLI over SSH — and report the result. |

## Install

```
# OMP / Claude Code
/plugin marketplace add evanokeefe39/agent-dispatch
/plugin install deploy-agent@agent-dispatch
/plugin install dispatch@agent-dispatch
```

Cursor: point the plugin loader at `.cursor-plugin/marketplace.json`.

## Usage

```
/deploy-agent            # discover agents on this machine, then guide setup
/deploy-agent omp        # target one agent (or several)
/dispatch "task…"        # send a task to the remote agent
```

## Layout

```
agent-dispatch/
  skills/
    deploy-agent/        # SKILL.md + references/ + scripts/ (deploy-key, verify-remote)
    dispatch/            # SKILL.md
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
