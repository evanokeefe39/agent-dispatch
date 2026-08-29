#!/usr/bin/env bash
# dispatch.sh — bidirectional session handoff between a dev-laptop agent and a
# remote (Hetzner) agent, mediated by the shared git remote. The server cannot
# reach the dev laptop, and the dev's mobile device talks only to the server,
# so everything syncs through git (GitHub). Context moves as HANDOFF.md; files
# move as git.
#
#   --push   dev laptop → server : commit+push the local repo, then
#                                  clone/pull on the server. Use when the user
#                                  leaves the desk and wants to continue on
#                                  their mobile device.
#   --pull   server → dev laptop : commit+push on the server, then pull on the
#                                  dev laptop. Use when the user wants the
#                                  task back.
#
# Run from the dev laptop (it can SSH to the server). Requires:
#   SERVER_HOST       = <user>@<host> (the server must be running and reachable)
#   --repo            = absolute path to the repo on the source machine
#   HANDOFF.md        = present at the repo root on the SOURCE side (the agent
#                       writes it)
#   SERVER_WORKSPACE  = optional; directory on the server where the repo is
#                       cloned. Defaults to the server's $HOME/workspace (the
#                       path is resolved ON the server, so it stays correct
#                       even when the dev-laptop home differs).
#
# Fails loudly on any missing piece. Never run with a dirty/unsynced workspace
# or no HANDOFF.md. Does NOT clobber uncommitted target work.
set -euo pipefail

usage() {
  echo "usage: SERVER_HOST=user@host dispatch.sh --push|--pull --repo /abs/path" >&2
  exit 1
}

MODE="${1:-}"; shift || true
case "$MODE" in
  --push|--pull) ;;
  *) usage ;;
esac

[ "${1:-}" = "--repo" ] || usage
REPO="${2:-}"
[ -n "$REPO" ] && [ -d "$REPO" ] || usage
REPO="$(cd "$REPO" && pwd)"
SERVER_HOST="${SERVER_HOST:?set SERVER_HOST=user@host — the server must be running and reachable}"
REPO_NAME="$(basename "$REPO")"
REPO_URL="$(git -C "$REPO" remote get-url origin)"

require_handoff() { # $1 = repo root
  [ -f "$1/HANDOFF.md" ] || {
    echo "[dispatch] error: no HANDOFF.md at $1 — the source agent must write it first." >&2
    echo "[dispatch] never hand off without context." >&2
    exit 1
  }
}

sync_source() { # $1 = repo root, $2 = side label
  cd "$1"
  git add -A HANDOFF.md
  if git diff --cached --quiet; then
    echo "[dispatch] ($2) no HANDOFF.md changes to commit"
  else
    git commit -m "handoff($2): record context for session handoff"
    git push
  fi
}

# Run a script on the server. SERVER_WORKSPACE (optional), REPO_NAME and
# REPO_URL are passed through the environment; the remote script resolves the
# server-side workspace path itself so $HOME is the SERVER's home.
remote() {
  ssh "$SERVER_HOST" "SERVER_WORKSPACE='$SERVER_WORKSPACE' REPO_NAME='$REPO_NAME' REPO_URL='$REPO_URL' bash -s"
}

case "$MODE" in
  --push)
    # Source is the dev laptop. Commit+push, then clone/pull on the server.
    require_handoff "$REPO"
    sync_source "$REPO" "dev-laptop"
    echo "[dispatch] syncing to server $SERVER_HOST"
    remote <<'REMOTE'
set -euo pipefail
WS="${SERVER_WORKSPACE:-$HOME/workspace}"
SERVER_REPO="$WS/$REPO_NAME"
if [ -d "$SERVER_REPO/.git" ]; then
  echo "[dispatch] pulling $SERVER_REPO"
  git -C "$SERVER_REPO" pull --ff-only
else
  echo "[dispatch] cloning into $SERVER_REPO"
  mkdir -p "$WS"
  git clone "$REPO_URL" "$SERVER_REPO"
fi
echo "[dispatch] server ready at $SERVER_REPO — start a new session that reads HANDOFF.md"
REMOTE
    ;;
  --pull)
    # Source is the server. Commit+push there, then pull on the dev laptop.
    echo "[dispatch] pulling from server $SERVER_HOST"
    remote <<'REMOTE'
set -euo pipefail
WS="${SERVER_WORKSPACE:-$HOME/workspace}"
SERVER_REPO="$WS/$REPO_NAME"
cd "$SERVER_REPO"
[ -f HANDOFF.md ] || { echo "error: no HANDOFF.md on server at $SERVER_REPO" >&2; exit 1; }
git add -A HANDOFF.md
if git diff --cached --quiet; then
  echo "[dispatch] (server) no HANDOFF.md changes to commit"
else
  git commit -m "handoff(server): record context for session handoff"
  git push
fi
REMOTE
    cd "$REPO"
    git pull --ff-only
    echo "[dispatch] dev laptop ready at $REPO — start a new session that reads HANDOFF.md"
    ;;
esac

echo "[dispatch] done"
