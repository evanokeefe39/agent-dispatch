# Issues — ecosystem review backlog

Triage backlog from the 2026-08-29 four-stream panel review
(`tasks/plans/ecosystem-review.md`, reports in `tasks/reviews/`). Each issue is
owned by one repo; severity and milestone (M0 = server up via laptop,
M1 = laptop → box, M2 = mobile, M3 = wake) are tagged. Nothing here is
code-complete yet — these are findings awaiting triage.

Legend: `[Mx]` milestone · `[sev]` severity · `[repo]` owner.

## agent-dispatch (skill surface)

- `[M1][high][agent-dispatch]` deploy-key.sh same-host multi-repo routing breaks
  (omp-config + omp-data both on github.com route through the FIRST key). Use
  per-key `Host <key>.github.com` aliases or per-repo `GIT_SSH_COMMAND`.
- `[M2][high][agent-dispatch]` dispatch.sh aborts on every default run —
  `SERVER_WORKSPACE` unbound under `set -u`. Default it `:-` and pass only when
  set.
- `[M2][high][agent-dispatch]` dispatch.sh syncs only `HANDOFF.md`, not the
  workspace — server pulls a stale replica. Full `git add -A` + dirty-tree gate.
- `[M1][med][agent-dispatch]` mosh/mosh-server install never covered — mobile
  path silently breaks. Add to provisioning + verify-remote.
- `[M2][med][agent-dispatch]` copy-secrets.sh copies the dev laptop's personal
  private key (over-broad GitHub scope) to the server. Use a dedicated
  server-side key; keep this as a discouraged fallback.
- `[M2][low][agent-dispatch]` `remote()` injects `REPO_URL` unquoted into ssh.
- `[cross][med][agent-dispatch]` ~12 stale "dispatch is folded / single skill"
  claims: SPEC.md (156-158, 204-207), deploy-agent SKILL.md (8-9, 116-117),
  references/dispatch.md (3), all 3 marketplace.json (line 11), README (5, 26,
  63 — incl. phantom `/deploy-agent --dispatch` flag), CHANGELOG (21-23),
  pyproject (8), DELIVERY-PLAN (33). Rewrite to two-skill reality.
- `[cross][low][agent-dispatch]` negative-space.md omits wake (AGENTS.md has
  it). Add one line.
- `[M3][low][agent-dispatch]` dispatch/SKILL.md:80 "wake endpoint" doesn't say
  where it lives (hetzner-ohmypi). Add the pointer.

## hetzner-ohmypi (infra)

- `[M0][high][hetzner-ohmypi]` HCLOUD_TOKEN Actions secret unset — midnight
  delete never ran; cost model inert. Set secret + `AUTO_DELETE`.
- `[M0][high][hetzner-ohmypi]` No shared Terraform state backend — single copy
  of state on one laptop; every nightly API-delete guarantees drift. Add remote
  backend (R2 S3 backend or HCP Terraform).
- `[M2][high][hetzner-ohmypi]` Server IP changes on every recreate — no DNS
  record; phone's saved Moshi host dies daily. Terraform-managed DNS
  (Cloudflare provider already downloaded, unused).
- `[M3][high][hetzner-ohmypi]` start.yml one click from a conflicting second
  server/volume: no shared state, existing volume not in any Actions-visible
  state, secrets unset, guard is only a comment. Backend → import volume → set
  secrets → hard workflow guard.
- `[M1][med][hetzner-ohmypi]` copy-secrets.sh SECRETS map empty by default —
  documented step copies nothing. Populate or fail loudly when empty.
- `[M1][med][hetzner-ohmypi]` curl-piped-to-sh installers (omp/herdr/moshi/nvm)
  — supply-chain + non-deterministic. Pin checksums/versions.
- `[cross][med][hetzner-ohmypi]` Stale R2 references contradict the drop-R2
  refactor (copy-secrets.sh:10, pre-operational-checklist.md:50).
- `[cross][med][hetzner-ohmypi]` variables.tf deploy_agents doc stale after
  two-key rotation (omp_backup vs omp_backup_data).
- `[cross][low][hetzner-ohmypi]` checkpoint/delete race (23:50 vs 00:00);
  checkpoint.timer `Persistent=false`.
- `[cross][low][hetzner-ohmypi]` shutdown.yml hand-rolls Hetzner API — use
  `hcloud` CLI.

## agent-backup (skill + tooling)

- `[M1][high][agent-backup]` Output layout does not match hetzner-ohmypi's
  split-repo restore contract (omp-config root / omp-data memories/). Either
  add split-repo output or change the restore side.
- `[M3][high][agent-backup]` Binary never installed on box — no
  `[project.scripts]` entry point + no bootstrap install step → checkpoint
  sync is a guaranteed skip.
- `[M3][high][agent-backup]` Even installed, on-box sync cannot push
  (read-only deploy keys, no remote) — backups never leave the volume.
- `[M1][med][agent-backup]` omp-config/omp-data duplicate hand-rolled code
  (extract_usage.py, r2_upload.py) agent-backup already replaces.
- `[cross][med][agent-backup]` marketplace.json version stale (0.1.0) vs
  pyproject/README (0.2.0). Single-source it.
- `[cross][med][agent-backup]` cmd_sync swallows per-category errors then still
  commits a partial backup. Exit non-zero + skip commit on partial failure.

## omp-config + omp-data (config/data)

- `[M1][high][omp-config]` marketplaces.json pins absolute Windows catalogPath
  — invalid on the box. Normalize or drop before commit.
- `[M1][high][omp-config]` AGENTS.md `@~/.claude/CLAUDE.md` include dangles on
  the box (file not in any repo). Track it or make optional.
- `[M1][med][omp-config]` config.yml hardcodes `searxng.endpoint:
  http://localhost:8888` — degrades on box unless searxng is provisioned.
- `[M1][med][omp-config]` Provider API keys have no restore story — confirm
  copy-secrets.sh populates OMP keys on the box.
- `[M1][med][omp-config]` install.sh/sync.sh duplicate the ITEMS list — derive
  from `git ls-files` to avoid drift.
- `[M1][med][omp-data]` restore-agents.sh restores memories but not the usage
  ledger / R2 transcripts. Extend restore.
- `[cross][med][omp-data]` extract_usage.py rescans full corpus every run —
  incremental or DuckDB `read_json_auto`.
- `[cross][med][omp-data]` usage.parquet committed every sync → unbounded git
  churn. Store as JSONL/CSV or move parquet to R2.
