#!/usr/bin/env bash
# Start (or restart) the mission control server for a project and open the dashboard.
# Usage: start.sh <project_dir> [--no-open]
# Run it in the background from Claude Code (run_in_background) so it survives the turn;
# after a session restart, just run it again.
set -euo pipefail
PROJ="$(cd "${1:?usage: start.sh <project_dir> [--no-open]}" && pwd)"
ENVF="$PROJ/ops/mc/env"
[ -f "$ENVF" ] || { echo "no $ENVF; run init.sh first" >&2; exit 1; }
set -a; . "$ENVF"; set +a
if lsof -iTCP:"$MC_PORT" -sTCP:LISTEN >/dev/null 2>&1; then
  echo "already running: http://localhost:$MC_PORT/"
else
  [ "${2:-}" = "--no-open" ] || (sleep 1.5; open "http://localhost:$MC_PORT/" 2>/dev/null || xdg-open "http://localhost:$MC_PORT/" >/dev/null 2>&1) &
  exec python3 "$PROJ/ops/mc/server.py"
fi
