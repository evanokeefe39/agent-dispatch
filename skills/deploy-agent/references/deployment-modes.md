# Deployment modes — getting config and data onto the host

Once the target and the harness are validated, transport the agent's
transportable config/data to the box. Two modes; they can be mixed per
config-vs-memory bucket.

## git mode — pull from a private backup repo

The config lives in a private git repo (the `agent-backup` pattern: a
`<name>-config` repo with config, a `<name>-data` repo with memories). The box
clones/pulls it and applies it.

- **Mechanics**: shallow clone on the box, then either run the repo's
  `install.sh` if it ships one, or copy files into the target home; pin the
  commit so plan == apply.
- **Pros**: cheap diffs, self-updating on the box, no laptop needed after
  first boot, natural for config that several targets share.
- **Cons**: needs a per-repo read-only deploy key on the box; config must be
  pushed first (deploy lags the dev machine until `agent-backup sync` runs).
- **Access**: `scripts/deploy-key.sh` sets up a read-only ed25519 deploy key
  per repo (private key pushed 0600 over SSH; public key registered read-only
  in GitHub). No key material in committed files.

## local-copy mode — stream from the local machine

The config is copied from this machine over SSH.

- **Mechanics**: `tar -C <src> -czf - . | ssh <host> 'mkdir -p <dst> && tar -C <dst> -xzf -'` (bsdtar ships with Windows 10+/macOS/Linux; no rsync dependency). Prefer rsync if present on both ends.
- **Pros**: no git infra, no keys in repos, deploys uncommitted WIP, simplest
  for a one-off.
- **Cons**: needs this machine online; larger payloads; no history/pinning
  beyond a snapshot.

## Which to use

- **git** for stable, committed config/memory you may deploy to several
  targets — the OMP `omp-config` / `omp-data` case.
- **local-copy** for machine-local config, WIP, or agents with no backup repo.
- Mix per bucket: e.g. config from git, memory from local.

## Resync rule

git-mode source of truth is the repo. To bring the box up to date: run
`agent-backup sync` on the dev machine (pushes to the repos), then re-plan and
re-apply — the new commit flows through the same pipeline.

## Safety on every apply

- Snapshot the target home (tar over SSH, stored locally) **before** any
  overwrite, so a bad apply can be rolled back.
- Verify after apply (ownership, hashes, binaries, herdr/moshi reachable).
- Fresh-host additive deploys (nothing to clobber) are the safe auto-apply
  case; overwriting existing files requires explicit user approval.
- Never delete remote files unless the user explicitly asks (and approves).
