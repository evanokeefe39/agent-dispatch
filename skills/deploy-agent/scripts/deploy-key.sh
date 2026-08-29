#!/usr/bin/env bash
# deploy-key.sh — set up secure, read-only access from a target host to private
# git config repos (the agent-backup pattern: omp-config/omp-data, etc.).
#
# Generates a fresh ed25519 keypair LOCALLY, pushes the PRIVATE key to the
# target's ~/.ssh (0600) over SSH, and prints the PUBLIC key for one-time
# registration as a read-only deploy key on each repo (GitHub UI). No key
# material ever lands in this skill's repo or a committed file.
#
# Usage:
#   scripts/deploy-key.sh <user@host> <key-name>
#     e.g. scripts/deploy-key.sh deploy@203.0.113.10 omp_backup
#
# Then, on GitHub, add the printed public key as a read-only deploy key to
# every private repo the host must clone (Settings > Deploy keys > read-only).
set -euo pipefail

HOST="${1:?usage: deploy-key.sh <user@host> <key-name>}"
KEY_NAME="${2:?usage: deploy-key.sh <user@host> <key-name>}"

KEY_DIR="$HOME/.agent-deploy/keys"
PRIV="$KEY_DIR/$KEY_NAME.ed25519"
PUB="$PRIV.pub"

mkdir -p "$KEY_DIR"
chmod 700 "$KEY_DIR"

# Generate only if absent (idempotent). Re-run to print the key again.
if [ ! -f "$PRIV" ]; then
  echo "[deploy-key] generating ed25519 keypair"
  ssh-keygen -t ed25519 -f "$PRIV" -N "" -C "agent-deploy:$KEY_NAME" -q
fi

# Push the private key to the target, 0600, plus a scoped ssh config entry.
echo "[deploy-key] installing private key on $HOST"
ssh "$HOST" "install -d -m 700 ~/.ssh && install -m 600 /dev/null ~/.ssh/$KEY_NAME.ed25519 && cat > ~/.ssh/$KEY_NAME.ed25519" < "$PRIV"
ssh "$HOST" "test -f ~/.ssh/config || touch ~/.ssh/config; grep -q '$KEY_NAME.ed25519' ~/.ssh/config || cat >> ~/.ssh/config <<'EOF'
Host github.com
  HostName github.com
  User git
  IdentityFile ~/.ssh/$KEY_NAME.ed25519
  IdentitiesOnly yes
EOF
chmod 600 ~/.ssh/config"

echo "[deploy-key] done. Register this PUBLIC key as a read-only deploy key"
echo "           on every private config repo the host must access:"
cat "$PUB"
