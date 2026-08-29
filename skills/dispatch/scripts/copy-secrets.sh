#!/usr/bin/env bash
# copy-secrets.sh — give the remote (Hetzner) server an SSH key that can
# access the repo on GitHub, so dispatch can clone AND push from the server.
#
# Dispatch is git-remote-mediated (see dispatch.sh): the server commits+pulls
# against the shared remote and, for --pull, pushes from the server. It
# therefore needs an SSH key GitHub accepts for that repo. This script copies
# an existing dev-laptop key to the server (0600) and configures ssh to use it
# for the repo host, OR you can add a separate server-generated key to GitHub
# yourself — either way satisfies the prerequisite.
#
# Usage:
#   scripts/copy-secrets.sh <user@host> [local-key-path] [repo-host]
#     e.g. scripts/copy-secrets.sh deploy@203.0.113.10
#     e.g. scripts/copy-secrets.sh deploy@203.0.113.10 ~/.ssh/id_ed25519 github.com
#
#   local-key-path defaults to ~/.ssh/id_ed25519.
#   repo-host defaults to github.com. The ssh config append is guarded on the
#   Host block, so re-runs are idempotent.
#
# The key is copied verbatim (0600 on the server) and never lands in this repo
# or a committed file. Re-run after rotating the dev-laptop key.
set -euo pipefail

HOST="${1:?usage: copy-secrets.sh <user@host> [local-key-path] [repo-host]}"
LOCAL_KEY="${2:-$HOME/.ssh/id_ed25519}"
REPO_HOST="${3:-github.com}"

[ -f "$LOCAL_KEY" ] || {
  echo "[copy-secrets] error: no key at $LOCAL_KEY" >&2
  echo "[copy-secrets] point me at an existing key or add a server-generated key to GitHub" >&2
  exit 1
}
[ -f "$LOCAL_KEY.pub" ] || {
  echo "[copy-secrets] error: no public key at $LOCAL_KEY.pub" >&2
  exit 1
}

KEY_NAME="$(basename "$LOCAL_KEY")"

echo "[copy-secrets] installing $LOCAL_KEY on $HOST"
ssh "$HOST" "mkdir -p ~/.ssh && chmod 700 ~/.ssh && cat > ~/.ssh/$KEY_NAME && chmod 600 ~/.ssh/$KEY_NAME" < "$LOCAL_KEY"
ssh "$HOST" "cat > ~/.ssh/$KEY_NAME.pub" < "$LOCAL_KEY.pub"
ssh "$HOST" "touch ~/.ssh/config; \\
  grep -qE '^Host $REPO_HOST\$' ~/.ssh/config || cat >> ~/.ssh/config <<EOF
Host $REPO_HOST
  HostName $REPO_HOST
  User git
  IdentityFile ~/.ssh/$KEY_NAME
  IdentitiesOnly yes
EOF
chmod 600 ~/.ssh/config"

echo "[copy-secrets] verifying GitHub auth from the server"
ssh "$HOST" "ssh -o StrictHostKeyChecking=accept-new -o BatchMode=yes -T git@$REPO_HOST 2>&1 | grep -q 'successfully authenticated' && echo ok || { echo 'auth failed' >&2; exit 1; }" \
  || echo "[copy-secrets] warning: could not confirm GitHub auth — check the key is registered" >&2

echo "[copy-secrets] done. Server can now clone/push via $REPO_HOST for dispatch."
