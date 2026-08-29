---
name: dispatch
license: MIT
version: 0.1.0
description: >
  Send a task to a remote coding agent from a local agent instance. Given a
  task description (and optionally a target host / agent), dispatch prepares
  the remote workspace (repo present + correct working directory + revision),
  hands the task to the remote agent — over SSH into its herdr session, or via
  the remote agent's own CLI — captures the result, and reports back to the
  local session. Guidance-first: it resolves how to reach the named agent (or
  discovers it via the deploy-agent skill) and lets the invoking agent run the
  concrete dispatch. Use when asked to dispatch, hand off, delegate, or run a
  task on a remote/other agent. The target may be a remote host or the local
  machine itself.
---

# dispatch

A thin playbook for sending work from a **local** agent instance to a
**remote** agent (the kind deployed by `deploy-agent`, or a local agent wired
to herdr + moshi). It is guidance-first, like its sibling: it figures out how
to reach the target agent and drives the invoking agent through the dispatch —
the exact mechanics depend on the harness, so the skill nudges and the agent
implements.

Dispatch is a **handoff to a prepared replica**, not a command execution. The
target agent has no memory of your local session, so before a task makes sense
remotely the workspace must exist there (repo cloned + current), the dispatch
must run in the correct working directory, and the task must be self-contained
(concrete paths and constraints, not "fix the bug").

## When to use

- "Send this task to the agent on my VPS."
- "Dispatch X to the remote agent."
- Any request to hand a job to an agent running on another machine.

## Dispatching from inside a local omp shell

The common case: you're in a local agent session (e.g. an omp shell on your
laptop) and want a task run on the remote box. The local session is the
**dispatcher** — it never leaves your machine, and the remote never reaches
back into it. The dispatch is the local agent using SSH as a tool:

1. You type `/dispatch "task…"` in the local session.
2. The local agent resolves the remote target (e.g. the Hetzner box), prepares
   the workspace (repo present + correct cwd + revision), and runs the remote
   agent's headless CLI over SSH as the deploy user, e.g.
   `ssh deploy@hetzner 'cd ~/workspace/Y && omp -p "task…"'` (or `--mode=rpc`).
3. The remote runs a **fresh, one-shot** agent process in its own workspace.
   It is a separate run with its own session/config; it cannot touch your
   local session or machine.
4. The result streams back over SSH into your local session, which reports it
   and continues.

Two flavors, chosen by task length:
- **One-shot**: the local session blocks on the remote run and folds the
  result back in. Right for a bounded task.
- **Delegated**: the local session starts the task inside the remote herdr
  session and reports where it runs ("on Hetzner, watch from your phone via
  Mosh → herdr"), then the local session can continue other work.

Security note: the local machine is never exposed. Both the laptop (SSH/Mosh)
and the phone (Moshi → Mosh) connect *out* to the remote box; nothing is
inbound to the local machine.

## Prerequisite

A target agent that is reachable — typically running inside **herdr** on a box
you can SSH to (see `deploy-agent`), or on this machine wired to herdr + moshi.
If the target isn't known, run `deploy-agent` first (or `discover`) to
establish what exists and how to reach it.

## How to dispatch

1. **Establish the target.** If the user named a host/agent, resolve it. If
   not, ask (or, if a single target agent is known from a prior
   `deploy-agent`/`discover`, use that). Determine the SSH target (or
   `localhost`) and the agent binary/command.
2. **Prepare the workspace (the step that makes dispatch real).** The target
   must be a replica of the local workspace:
   - **Repo present + current**: check the repo exists on the target; if not,
     clone it; if stale, pull it (or push from local). Never dispatch into a
     repo that isn't there — that is a silent no-op. If you can't sync it, stop
     and tell the user the workspace isn't there yet.
   - **Correct working directory**: run in the repo's directory on the target
     (`cd ~/workspace/<repo> && …`), never from `$HOME`.
   - **Revision**: decide whether the target should work on the local HEAD, a
     pinned revision, or a branch; sync to it.
3. **Figure out the invocation.** The invoking agent determines how to run the
   task on the target agent. Check `references/protocols.md` first. If herdr
   runs on both ends, the cleanest path is **herdr-native**: `herdr --remote
   ssh://user@host` (thin local client → remote herdr server over SSH) then
   `herdr agent prompt <target>` / `herdr pane send-text <pane> "task…"` —
   the task runs inside the remote session and stays visible to Moshi. The
   alternative is SSH + the agent's headless CLI (OMP offers `-p/--print` and
   `--mode=rpc`; verify the harness's own `--help`). Typical options:
   - **Into the herdr session**: attach to the target agent's herdr pane and
     issue the task there (keeps it visible on the phone via Mosh).
   - **Headless one-shot**: run the agent CLI non-interactively and capture
     stdout, e.g. `ssh host "agent cli --print 'task…'"`.
   Use the harness's docs if unsure. State which approach.
4. **Send a self-contained task.** The target has no session memory, so the
   task must name concrete paths, constraints, and acceptance criteria — and
   carry a small context bundle (the local diff, key file paths) when that
   helps. Run the dispatch as the non-root user the agent runs as. Quote the
   task as opaque payload (never let your local shell interpret it).
5. **Collect the result.** Capture output / exit status / any artifact. If the
   task is long-running inside herdr, report where it's running and how to
   follow it (attach / Mosh), rather than blocking forever.
6. **Report — and keep the local session as orchestrator.** Summarize what was
   sent, where it ran, and the outcome. The local session handed off a task and
   got a result back; it does not "become" the target session. Fold the result
   into the ongoing work and continue.

## Constraints / anti-patterns

- **Never dispatch without the workspace on the target.** Verify (or establish)
  the repo + correct cwd first; dispatching into a missing repo is a silent
  no-op.
- **Don't assume the target agent's CLI.** Verify the invocation (docs/help)
  rather than guessing a command that will silently do the wrong thing.
- **Run as the non-root user the agent runs as**, same as `deploy-agent`.
- **Quote the task as opaque payload** — never let it be interpreted as shell
  by your local shell.
- **Keep the task self-contained.** The target can't read your session; give it
  paths and constraints, not vague references to the conversation.
- **Match the interaction model**: don't try to capture a long interactive
  session as if it were a one-shot; hand it off to herdr and point the user at
  it.
- **Local session is the orchestrator.** Don't abandon it when you dispatch —
  it receives the result and continues.

## References

- How to invoke the target agent (SSH+CLI vs MCP vs A2A): `references/protocols.md`.
- Reach/wiring of the agent: see `deploy-agent` → `references/`
  (`herdr-moshi-wiring.md`, `deployment-modes.md`).
- Which agents exist and how to reach them: `deploy-agent` → `references/discovery.md`.
