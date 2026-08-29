# Remote compatibility — which agents fit the herdr + moshi stack

The stack is **harness-agnostic**: herdr owns terminals and moshi pushes events
regardless of which agent runs inside. Any agent that satisfies the three
constraints below will work. This doc scores the known candidates so the
invoking agent can skip the research loop for the ones we've already
characterized — but the list is a **snapshot**, not a contract. Re-verify
against herdr's own agent/integration docs before each deploy
(`https://herdr.dev/docs/agents/` and `https://herdr.dev/docs/integrations/`).

## The criterion — what "99% likely to work" means

An agent fits this stack when it satisfies **all three**:

1. **Headless CLI** — runs as a terminal process with no GUI / desktop-app /
   local-only sidecar requirement.
2. **Herdr-session deployable** — installs and runs inside a herdr (tmux-like)
   pane on the remote host, drivable over SSH/Mosh. A daemon/service model
   works only if it also has an interactive terminal face you can attach to.
3. **Event path to the mobile device** — emits state/notification output that
   reaches Moshi via a **herdr integration** (state → herdr → mobile device)
   or a **moshi-hook**.

Desktop-app-only or SaaS-only agents fail regardless of how mainstream they
are.

## Scores (as of 2026-08)

| Agent | Headless CLI | Herdr session | Mobile event path | Verdict |
|---|---|---|---|---|
| **omp** (Oh My Pi) | ✓ `omp --print`, `--mode=rpc` | ✓ | ✓ **lifecycle authority** + native session restore (`omp --resume`) | **99%** |
| **pi** | ✓ | ✓ | ✓ **lifecycle authority** | **99%** |
| **claude** (Claude Code) | ✓ | ✓ | ✓ session identity + moshi-hook hook | **99%** |
| **codex** | ✓ | ✓ | ✓ session identity + moshi-hook hook | **99%** |
| **hermes** | ✓ | ✓ | ✓ session identity (screen-manifest state — session only, not lifecycle) | **high — verify** |
| **openclaw** | ⚠ partial (`tui`/`chat`, `agent exec`; native model is Gateway daemon + channels) | ⚠ | ✗ **no herdr integration, no moshi-hook hook** | **not 99%** |

## Notes

- **hermes** runs and reaches the mobile device, but herdr reports its state
  via screen-manifest as *session identity only* — no lifecycle hooks for
  idle/working/blocked. Confirm that level of state fidelity is acceptable at
  deploy time.
- **openclaw** is mobile-friendly on its own terms (you message a Gateway
  channel), but that is a *different* mechanism than the herdr/moshi control
  layer. Under herdr it runs as a plain terminal process with no detection, no
  state rollup, and no session restore. Not a fit for this stack's mobile UX.
- Agents not listed here are not necessarily incompatible — they may simply be
  uncharacterized. Treat an unlisted agent per `research-methodology.md`:
  verify the three constraints from its own docs, and treat the list as a
  cache, not an exhaustive registry.

## Field-tested

Only **Oh My Pi** has been exercised against this stack in production. The 99%
verdicts for `pi`, `claude`, and `codex` are grounded in herdr's official
integration support and the agents' headless CLIs, but are **not yet
field-verified**. Treat every agent except omp as "expected to work, confirm
on first deploy."
