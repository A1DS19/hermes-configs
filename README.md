# hermes-configs

Portable, version-controlled exports of my [Hermes Agent](https://hermes-agent.nousresearch.com) profiles, so they can be carried to and imported on other machines.

## Contents

| File | What it is |
|------|------------|
| `dev.tar.gz` | A **clean** export of the Hermes `dev` profile (no credentials, sessions, history, or caches). |
| `export.sh` | Regenerates `dev.tar.gz` from the live profile. Run it after changing the profile. |
| `IMPORT.md` | Step-by-step guide to import the profile on a new machine. |

## The `dev` profile

An engineering agent (model **gpt-5.5 / openai-codex**) oriented around software development, system administration, PCB/hardware design, DevOps, and ML/model engineering. Notable wiring:

- **Claude Code bridge (MCP):** the tool `mcp_claude_code_claude_code` delegates complex problems to Claude Code at **ultracode** effort (xhigh + dynamic workflow orchestration). The base model stays gpt-5.5; hard problems hand off to Claude Code. See `SOUL.md` inside the archive.
- **Daily intel cron pipeline** (`skills/devops/daily-intel/`):
  - `daily-research` (07:30) — collects AI / frameworks / markets signals and has Claude Code synthesize a state-of-the-art brief.
  - `failing-ci-digest` (09:00) — scans all your GitHub repos for failed Actions runs in the last 24h.
  - Both are `--no-agent` script jobs; output is plain Markdown under `workspace/research/` and `workspace/ci-digests/`. **No database** (no Ghost/Postgres) — just files.

Everything is profile-scoped: drive it with **`hermes -p dev …`** (or the `dev` launcher), not plain `hermes`.

## Re-export (this machine)

```bash
bash export.sh        # rewrites dev.tar.gz; self-checks that no secrets/private data leaked
git add -A && git commit -m "Update dev profile export"
```

## Import (new machine)

```bash
hermes profile import dev.tar.gz --name dev
```
Then follow **[IMPORT.md](IMPORT.md)** for post-import setup (authenticate the base model with `hermes -p dev auth add openai-codex --type oauth`, recreate `.env` for any API-key secrets, sync cron scripts, start the dev gateway, `claude /login`, `gh auth login`).

## What's excluded by design

Credentials (`.env`, `auth.json`), private data (`sessions/`, `memories/`, `.hermes_history`), caches, logs, runtime state (`*.db`), and machine binaries (`bin/`) are **not** in the archive — they're recreated on import. This keeps the export safe to commit and portable across machines. The Hermes engine itself and the `claude` / `gh` CLIs are installed separately (see IMPORT.md).
