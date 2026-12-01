---
name: mission-control-dashboard
description: Use when launching a live mission-control dashboard for any multi-agent project, so the user can watch agents work in real time - task board from beads, live activity feed, phase bar, review scores, a gallery of output pages, and an org chart showing every agent's reporting line, purpose and definition of success, highlighted while it works. Triggers on "mission control dashboard", "launch mission control", "I want to watch the agents", "real-time agent view", "show me the agents working", "agent org chart", or starting a Workflow/multi-agent run the user will want to observe.
---

# Mission control dashboard

A local web dashboard (http://localhost:8766 by default) that shows a multi-agent run as it happens. Agents report through
two channels: **beads** (`bd`) for tasks, and an append-only **event log** for the live feed. The dashboard polls both every
2.5 s. Works for any project.

What it shows, top to bottom: title + goal + live clock · phase bar · counters (agents working, tasks in progress, tasks done,
outputs) · tasks grouped by `team:` label · activity feed · output gallery (optional) · review scores · org chart.

`<skill-dir>` below means the base directory of this skill, shown when the skill loads.

## 0. Requirements

Check before setup; if one is missing, tell the user the install command instead of working around it.

- `bd` (beads issue tracker): `bd --version`. Install: `brew install beads` (macOS/Linux with Homebrew) or see
  https://github.com/gastownhall/beads.
- `python3` (3.8+) and `lsof`. Both ship with macOS and most Linux distributions.

## 1. Set up (once per project)

```bash
<skill-dir>/scripts/init.sh <project_dir> \
  --title "My project" --goal "One sentence of what done means" \
  --phases "P0 Research|P1 Plan|P2 Build|P3 Review|P4 Ship" \
  --preview site/dist        # optional: a folder of HTML output to show as live thumbnails
```

This copies the dashboard into `<project>/ops/`, creates `phase.json`, `org.json` (template), `events.jsonl`, `scores.json`,
writes ports to `ops/mc/env` (picks a free port), and runs `bd init --stealth` if the project has no `.beads/`. Re-running
never overwrites the project's phase, org chart, events or scores.

Start it with the Bash tool's `run_in_background: true` so it outlives the turn:

```bash
<skill-dir>/scripts/start.sh <project_dir>
```

It opens the browser. **After any session restart the server is gone; run start.sh again.** Verify with
`curl -s -o /dev/null -w "%{http_code}" localhost:<port>/api/state` (expect 200) before telling the user it is up.

## 2. Write the org chart (`ops/mc/org.json`)

A tree from the user (the owner) down. Every node needs `name`, `role`, `model`, `purpose`, `success` and `match`:

- **purpose**: what the agent is accountable for, one or two sentences.
- **success**: an observable bar ("QA passes with 0 errors on every route", not "does good work").
- **match**: actor-name prefixes. A card lights up gold when any matching actor holds an `in_progress` bead or logged in the
  last 3 minutes, and turns green with a check when its beads close. Name agents so prefixes work: `lead-A`, `designer-A`,
  `engineer-A`, `fixer-A-r2`, `review-seo`. A team card can match all of its members (`["lead-A","designer-A","engineer-A"]`).
- Show reporting lines by nesting; put dotted-line reports in `role` ("dotted line from team leads").
- Replace every `REPLACE` placeholder from the template, and set the root node's `name` to the user's name if they give it.

Write it from the real plan before launching agents, so the user sees the structure from the first minute.

## 3. Wire every agent in

Put this block (fill in actor and team) in every agent prompt, or in a shared brief that every prompt says to read first:

```
Tracking (the user watches live). Run from <project_dir>. Actor "<actor>", team "<team>".
- Start: BEADS_ACTOR=<actor> bd create "<task>" -t task -l team:<team> --json   -> id;  BEADS_ACTOR=<actor> bd update <id> --claim
- Progress: BEADS_ACTOR=<actor> bd update <id> --append-notes "<one line>";  ops/bin/olog <actor> "<one line>" <id> info
- Work for another team: bd create "<title>" -t task -l team:<other>
- Finish: BEADS_ACTOR=<actor> bd close <id> --reason "<what shipped>";  ops/bin/olog <actor> "<summary>" <id> done
- Reviewers: ops/bin/score <item> <axis> <0-10>
Log lines are short, specific and human: the user reads them.
```

Olog kinds: `start`, `info`, `review`, `block` (shown orange), `done` (green), `image`. Move the phase bar with
`ops/bin/setphase "<phase name>"`; have the first agent of each phase run it, or run it yourself between phases.

The orchestrator logs as `orchestrator`, **never** under an agent's actor name: setup lines logged under an agent's name
mark that agent's card done before it has started.

## 4. Gotchas

- **Localhost only.** The user on a phone or another device sees nothing. Send screenshots, or ask before publishing
  anything.
- **Concurrent writes are safe:** beads handles parallel `bd create`; `olog` and `score` take file locks.
- **Disk:** screenshot-heavy runs can fill a small disk overnight. Keep screenshots out of git and prune them each round.
- **Don't edit files agents own while they run.** Route findings to the owning agent through a bead or shared notes.
- Beads stores its data under `.beads/`; `--stealth` keeps it out of commits.
- Stop the server by its PID (`lsof -tiTCP:<port> -sTCP:LISTEN`), not by killing every python process.
