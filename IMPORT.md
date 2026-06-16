# Hermes `dev` profile — portable export

`dev.tar.gz` is a **clean** export of the Hermes `dev` engineering profile: software dev,
sysadmin, PCB/hardware, DevOps, and ML/model engineering — with a daily research/SOTA
brief + failing-CI cron pipeline and a **Claude Code MCP bridge** (delegates complex
problems to Claude Code at ultracode effort). It contains **no credentials, sessions,
history, or caches**. Regenerate it any time with `bash export.sh`.

## Prerequisites (install separately — NOT in the archive)
- **Hermes Agent** (the engine + `hermes` CLI).
- **Claude Code CLI** (`claude`) — powers the MCP bridge and the research synthesis. Run `claude /login`.
- **GitHub CLI** (`gh`) authenticated (`gh auth login`) — for the failing-CI digest.
- Do **not** put an `ANTHROPIC_API_KEY` in your shell env — it overrides Claude Code's own login and breaks it.

## Import
```bash
hermes profile import /path/to/dev.tar.gz --name dev
```
Creates `~/.hermes/profiles/dev` and a `dev` launcher (`dev` == `hermes -p dev`).

## Post-import setup
```bash
# 1. Authenticate providers (`hermes login` was removed — use `hermes auth`):
hermes -p dev auth add openai-codex --type oauth   # base model gpt-5.5 (ChatGPT OAuth, no API key)
hermes -p dev auth add nous --type oauth           # free fallback (stepfun/step-3.7-flash:free)
#    Recreate ~/.hermes/profiles/dev/.env only for API-key secrets (messaging, web search, etc.).

# 2. Sync cron scripts into the profile + external deps:
bash ~/.hermes/profiles/dev/skills/devops/daily-intel/scripts/setup.sh
claude /login                       # Claude Code (MCP bridge + research synthesis)
gh auth login                       # GitHub CLI (CI digest)

# 3. Cron jobs are carried in the archive (cron/jobs.json) and restored on import —
#    verify with step 4. Recreate only if `cron list` shows them missing:
hermes -p dev cron create '0 9 * * *'  --no-agent --script ci-digest.sh     --name failing-ci-digest --deliver local
hermes -p dev cron create '30 7 * * *' --no-agent --script research-brief.sh --name daily-research    --deliver local

# 4. Start the dev gateway (fires cron) and verify:
hermes -p dev gateway install
hermes -p dev cron list
hermes -p dev mcp list              # should list: claude_code
```

## What's inside / what to recreate
- **Inside:** `SOUL.md` (incl. the Claude-Code delegation directive), `config.yaml` (model gpt-5.5 + `mcp_servers`), `mcp.json`, `profile.md`, `README.md`, the full `skills/` tree (incl. `devops/daily-intel` with the cron scripts + `claude_code_mcp.py`), and `cron/jobs.json`.
- **Recreate (excluded):** `.env`, `auth.json` (credentials); `sessions/`, `memories/`, `.hermes_history` (private); caches, logs, `state.db` (regenerated); `bin/` (machine binaries); and the Hermes engine + `claude`/`gh` CLIs.

## Notes
- The MCP server runs Claude Code at **ultracode** (`CLAUDE_CODE_EFFORT_LEVEL=xhigh` + `CLAUDE_CODE_WORKFLOWS=1`, default model opus) — set inside `claude_code_mcp.py`, no extra setup.
- Everything is profile-scoped: always use `hermes -p dev …` (or the `dev` command), not plain `hermes` (which targets the default profile).
