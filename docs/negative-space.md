# Negative space — what this repo is NOT

Deliberate non-goals, so reviews and feature requests land somewhere useful
instead of here. This repo exists to publish **guidance skills** for deploying
and dispatching remote coding agents. It does **not** exist to be the tooling
itself.

## Not included

- **No harness implementation.** This repo does not contain, fork, or wrap a
  coding agent (OMP, Pi, Hermes, OpenClaw, Claude Code, …). Skills *invoke*
  harnesses; they never implement one.
- **No desktop exposure.** Nothing here opens a desktop GUI or remote-desktop
  path to the VPS. Control is CLI/session-level via Herdr and Moshi.
- **The marketplace does not own the Terraform infra.** Provisioning lives in
  [`~/repos/hetzner-ohmypi`](../hetzner-ohmypi). No `.tf` files, no tfstate,
  no provider configs belong in this repo — that separation keeps secrets and
  state out of published skills.
- **No A2A / MCP server required.** Skills work through plain session/SSH
  dispatch; running an A2A or MCP server is not a dependency and not built here.
- **Out of scope entirely:** DNS management, TLS termination, multi-tenancy,
  hosting other people's agents, billing/auth for a hosted service. This is a
  personal-infrastructure marketplace, not a platform.

## How to treat requests in these areas

Redirect them to the appropriate repo (harness, hetzner-ohmypi, Herdr/Moshi)
or mark them out of scope. See
[CONTRIBUTING.md](../CONTRIBUTING.md#whats-in-scope-vs-not) and the issue
templates, which point here first.
