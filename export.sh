#!/usr/bin/env bash
# export.sh — regenerate a CLEAN, importable export of the Hermes `dev` profile.
#
# Produces ./dev.tar.gz next to this script. EXCLUDES credentials (.env, auth.json),
# private data (sessions/, memories/, .hermes_history), caches, logs, runtime state,
# and machine-specific binaries — so the artifact is safe to commit and port.
#
# Re-run whenever the dev profile changes:  bash ~/Desktop/hermes-configs/export.sh
# Import on another machine:  hermes profile import dev.tar.gz --name dev   (see IMPORT.md)
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
OUT="$HERE/dev.tar.gz"

tar czf "$OUT" -C "$HOME/.hermes/profiles" \
  --exclude='dev/.env' --exclude='dev/auth.json' --exclude='dev/auth.lock' \
  --exclude='dev/.hermes_history' \
  --exclude='dev/*.db' --exclude='dev/state.db-shm' --exclude='dev/state.db-wal' \
  --exclude='dev/sessions' --exclude='dev/memories' --exclude='dev/logs' \
  --exclude='dev/workspace' --exclude='dev/plans' --exclude='dev/home' \
  --exclude='dev/pairing' --exclude='dev/sandboxes' --exclude='dev/bin' \
  --exclude='dev/desktop' \
  --exclude='dev/cache' --exclude='dev/audio_cache' --exclude='dev/image_cache' \
  --exclude='dev/context_length_cache.yaml' --exclude='dev/provider_models_cache.json' \
  --exclude='dev/models_dev_cache.json' --exclude='dev/ollama_cloud_models_cache.json' \
  --exclude='dev/.skills_prompt_snapshot.json' \
  --exclude='dev/gateway.lock' --exclude='dev/gateway.pid' --exclude='dev/channel_directory.json' \
  --exclude='*.bak.*' --exclude='__pycache__' --exclude='*.pyc' --exclude='.DS_Store' \
  dev

echo "Wrote $OUT ($(tar tzf "$OUT" | wc -l | tr -d ' ') entries)"
echo "Sanity (should be empty):"
tar tzf "$OUT" | grep -iE '\.env$|auth\.json|\.hermes_history|sessions/|memories/|state\.db|_cache|\.bak|/bin/' \
  && echo "  !! unexpected sensitive/cruft entries above" || echo "  clean ✓"
