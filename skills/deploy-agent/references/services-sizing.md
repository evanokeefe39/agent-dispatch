# Services & server sizing — choosing where the agent runs

The stack (herdr + moshi + agent-backup) runs on any always-on host. This
reference helps the user pick **where** and **how big**. Default assumption:
the server runs **24/7** so it is reachable from the mobile device whenever
needed — no wake-on-demand machinery required for the common case. Wake /
cold-start proxies are a power-user concern for people who stop servers to
save money; they are not part of the standard deploy.

## Services (where it runs)

The playbook is provider-agnostic; the "server" is any SSH-reachable, always-on
Linux host. Common options:

| Service | Fit | Notes |
|---|---|---|
| **Hetzner Cloud** (CX/CPX) | default; cheapest reliable | per-hour billing; `~/repos/hetzner-ohmypi` Terraform path |
| **AWS EC2** / **GCP** / **Azure** | already-in-use providers | same playbook; just point SSH at it |
| **Spare VPS** / **old box** | repurpose existing hardware | no new cost; verify it stays on |
| **Local machine** (local mode) | de-scoped fallback | must stay on + be reachable; security-hostile — see infra interview |

Match the provider to what the user already uses or prefers — never impose one.
The playbook is the same regardless; only the provisioning path differs.

## Sizing (how big)

Sizing is workload-driven, and the harness is the dominant cost factor (a
coding agent spawns shells, runs builds, holds context in memory). Rough
guide:

| Workload | Suggested size | Rationale |
|---|---|---|
| 1 agent, light use | 2 vCPU / 4 GB RAM | small builds, single agent, low concurrency |
| 1–2 agents, normal dev | 4 vCPU / 8 GB RAM | comfortable for builds, tests, parallel agents |
| 2–4 agents / heavy builds | 8 vCPU / 16 GB RAM | multiple agents + CI-like workloads |
| Storage | 40–80 GB NVMe | repos, agent memory, logs |

These are **starting points, not a contract**. Drive the real number from the
workload: how many agents run at once, how heavy their builds/tools are, and
the agent's own memory usage (check its docs — see
`research-methodology.md`). If the user already runs the agent locally,
observe its footprint there first and size up or down from that.

## Guidance flow

1. Ask what the agent(s) must do (from the infra interview).
2. Offer services + a starting size from the tables above, framed as a
   starting point.
3. Let the user pick the provider and budget; never impose.
4. Provision (per the user's tooling preference) and wire herdr + moshi — the
   playbook's core loop and `herdr-moshi-wiring.md`.
