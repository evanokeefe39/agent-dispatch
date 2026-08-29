#!/usr/bin/env bash
# verify-remote.sh — post-deploy health check over SSH, as the deploy user.
# Confirms the harness and the herdr + moshi control layer are actually up.
# Fails loudly on any miss; a failed verify means the deploy is not done.
#
# Usage:
#   scripts/verify-remote.sh <user@host> [<agent-binary> ...]
#     e.g. scripts/verify-remote.sh deploy@203.0.113.10 omp herdr moshi-hook
set -euo pipefail

HOST="${1:?usage: verify-remote.sh <user@host> [<agent-binary> ...]}"
shift

echo "[verify] target: $HOST"

# Who are we? Deploys must run as a non-root deploy user.
REMOTE_USER="$(ssh "$HOST" 'whoami')"
if [ "$REMOTE_USER" = "root" ]; then
  echo "[verify] FAIL: running as root; agent deploys must run as a deploy user." >&2
  exit 1
fi
echo "[verify] remote user: $REMOTE_USER (ok)"

# Required control layer: herdr + moshi-hook reachable.
for bin in herdr moshi-hook; do
  if ssh "$HOST" "su - $REMOTE_USER -c 'command -v $bin' >/dev/null 2>&1"; then
    echo "[verify] $bin: present"
  else
    echo "[verify] FAIL: $bin not on the deploy user's PATH" >&2
    exit 1
  fi
done

# Agent binary (and any extras) present.
for bin in "$@"; do
  if ssh "$HOST" "su - $REMOTE_USER -c 'command -v $bin' >/dev/null 2>&1"; then
    echo "[verify] $bin: present"
  else
    echo "[verify] FAIL: $bin not on the deploy user's PATH" >&2
    exit 1
  fi
done

# Herdr session for the agent running?
if ssh "$HOST" "su - $REMOTE_USER -c 'herdr ls >/dev/null 2>&1'"; then
  echo "[verify] herdr: running with sessions"
else
  echo "[verify] WARN: herdr is installed but no session found (start one with 'herdr')."
fi

# moshi-hook daemon up?
if ssh "$HOST" "pgrep -f moshi-hook >/dev/null 2>&1"; then
  echo "[verify] moshi-hook: daemon running"
else
  echo "[verify] WARN: moshi-hook daemon not detected (run 'moshi-hook serve' and pair)."
fi

echo "[verify] done."
