#!/usr/bin/env bash
# Set up mission control in a project folder. Safe to re-run: never overwrites phase/org/events/scores.
#
# Usage: init.sh <project_dir> [--title T] [--goal G] [--phases "P0 Research|P1 Build|P2 Review"]
#                              [--preview REL_DIR] [--port N]
#
# Creates <project>/ops/{mc,bin}, phase.json, org.json (from template), events.jsonl, scores.json,
# writes ops/mc/env (ports + preview dir), and initialises beads (stealth) if the project has none.
set -euo pipefail
SKILL="$(cd "$(dirname "$0")/.." && pwd)"
PROJ="${1:?usage: init.sh <project_dir> [--title T] [--goal G] [--phases a|b|c] [--preview DIR] [--port N]}"; shift
TITLE="$(basename "$PROJ")"; GOAL=""; PHASES=""; PREVIEW=""; PORT=""
while [ $# -gt 0 ]; do
  case "$1" in
    --title) TITLE="$2"; shift 2;;
    --goal) GOAL="$2"; shift 2;;
    --phases) PHASES="$2"; shift 2;;
    --preview) PREVIEW="$2"; shift 2;;
    --port) PORT="$2"; shift 2;;
    *) echo "unknown option $1" >&2; exit 2;;
  esac
done
PROJ="$(cd "$PROJ" && pwd)"
mkdir -p "$PROJ/ops/mc" "$PROJ/ops/bin"
cp "$SKILL/assets/mc/index.html" "$SKILL/assets/mc/server.py" "$PROJ/ops/mc/"
cp "$SKILL/assets/bin/olog" "$SKILL/assets/bin/score" "$SKILL/assets/bin/setphase" "$PROJ/ops/bin/"
chmod +x "$PROJ/ops/bin/"*

# pick a free dashboard port (and the next one for previews) unless one was given
free_port() { local p=$1; while lsof -iTCP:"$p" -sTCP:LISTEN >/dev/null 2>&1; do p=$((p+2)); done; echo "$p"; }
[ -z "$PORT" ] && PORT="$(free_port 8766)"
PPORT=$((PORT+1))
printf 'MC_PORT=%s\nMC_PREVIEW_PORT=%s\nMC_PREVIEW_DIR=%s\n' "$PORT" "$PPORT" "$PREVIEW" > "$PROJ/ops/mc/env"

python3 - "$PROJ/ops" "$TITLE" "$GOAL" "$PHASES" "$SKILL/assets/org.template.json" <<'PY'
import json, os, shutil, sys
ops, title, goal, phases, tmpl = sys.argv[1:6]
pj = os.path.join(ops, "phase.json")
if not os.path.exists(pj):
    ph = [p.strip() for p in phases.split("|") if p.strip()] or ["P0 Plan", "P1 Build", "P2 Review", "P3 Ship"]
    json.dump({"title": title, "goal": goal, "phases": ph, "phase": ph[0]}, open(pj, "w"), indent=1)
og = os.path.join(ops, "mc", "org.json")
if not os.path.exists(og):
    shutil.copy(tmpl, og)
for name, default in (("events.jsonl", ""), ("scores.json", "{}")):
    p = os.path.join(ops, name)
    if not os.path.exists(p):
        open(p, "w").write(default)
PY

if [ ! -d "$PROJ/.beads" ]; then
  (cd "$PROJ" && BD_NON_INTERACTIVE=1 bd init --prefix "$(basename "$PROJ" | tr -cd 'a-z0-9' | cut -c1-8)" --stealth >/dev/null)
  echo "beads initialised in $PROJ (stealth: excluded from git)"
fi
echo "mission control ready in $PROJ/ops"
echo "  edit org chart: $PROJ/ops/mc/org.json"
echo "  start:          $SKILL/scripts/start.sh $PROJ"
echo "  dashboard:      http://localhost:$PORT/"
