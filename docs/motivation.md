# Motivation

## The problem

AI coding agents are most useful when they run continuously on a server that
is always on — not on a laptop that sleeps, not in a tab that gets closed. You
want agents working (and reachable) while you are away, whether you check in
from a dev laptop at a desk or a mobile device on the couch.

Building that today means reinventing the same pieces every time: provisioning
a VPS, installing one or more harnesses, wiring remote access, controlling
sessions, and sending work to the agents from wherever you are. Each harness
does some of this differently, and the knowledge is scattered across docs and
folklore.

## The idea

Capture that process as **skills** — guidance-first documents that the
invoking agent executes — published as a small marketplace:

1. **`deploy-agent`** walks the invoking agent through discovering which
   harnesses are available, validating from each harness's own docs whether it
   can run remotely, interviewing the user about agents / budget / infra /
   networking / tooling (Terraform vs scripts), then detailing and executing
   the deployment. The north star: agents on a remote host controlled via
   **Herdr** (sessions) and **Moshi** (control from dev laptop / mobile
   device).
2. **`dispatch`** sends a task to a remote agent from a local agent instance —
   into its herdr session or via its CLI over SSH — and reports the result.

## Principles

- **Guidance-first, not harness-specific.** The skills describe a process;
  the invoking agent does the concrete work. No harness gets hardcoded, and
  harnesses are validated against their real docs, not assumptions.
- **Remote-first.** Local mode is de-scoped. The stack is opinionated:
  Hetzner VPS, Herdr, Moshi.
- **No tooling reinvention, no infra ownership.** Terraform provisioning lives
  in its own repo (`hetzner-ohmypi`); the marketplace never mixes secrets or
  state with published skills.
- **Small surface.** Two skills, three manifests, one packaging file. If a
  piece doesn't serve "deploy + dispatch," it's negative space (see
  [negative-space.md](negative-space.md)).
