# Mission Control Dashboard

**Gifted by Miki Hardisty ([@mhardist](https://github.com/mhardist))** 🎁

Watch a team of Claude agents work in real time. When you ask Claude Code to run a big job with several agents (a website
build, a research sweep, a refactor across many files), it is normally a black box until the end. This skill gives you a
live dashboard in your browser: who is working, on what, what just finished, what is stuck, and how the work is scoring.

## See it in action

These screenshots are from a real run, not a mockup. Claude was asked to build "Aloha Tech Night", a small 3-page
website for a made-up Honolulu AI meetup, with a swarm of 8 agents: a designer, two engineers and a writer working in
parallel, then two reviewers, then two fixers. Every agent reported to mission control as it worked. Start to finish took
under 5 minutes.

**1. Build: four agents working at once.** Every team card in the org chart glows gold with that agent's latest update,
the activity feed fills with progress lines, and the first pages appear in the gallery as they're written.

![Build phase: 4 agents working, 0 of 4 tasks done, org chart cards glowing gold](screenshots/1-build.jpg)

**2. Review: findings land live.** Two reviewers score every page on accessibility and clarity. The score table fills in
as they go, and each problem they find becomes a new task under the team that owns it. Here the clarity reviewer has
caught the pages disagreeing on how often the meetup happens.

![Review phase: scores filling in, new fix tasks filed under each team](screenshots/2-review.jpg)

**3. Fix round: the loop closes.** The orchestrator settles the facts, and two fixers claim the tasks the reviewers filed.
8 of 10 tasks are done, and the feed shows each fix as it lands.

![Fix round: two fixers working, 8 of 10 tasks done, all scores posted](screenshots/3-fix-round.jpg)

**4. Done: ready for your approval.** Ship phase, 10 of 10 tasks closed, every card in the org chart marked ✓, and the
orchestrator's last line confirms the fixes were checked in the files.

![Ship phase: 10 of 10 tasks done and every org chart card marked complete](screenshots/4-done.jpg)

## What you see

From top to bottom:

| Panel | What it tells you |
|---|---|
| **Header** | Project title, the one-sentence goal, and a live clock (green dot = connected). |
| **Phase bar** | Where the project is: e.g. Plan → Build → Review → Ship. The current phase is highlighted. |
| **Counters** | Agents working now, tasks in progress, tasks done out of total, and output pages. |
| **Teams & live work** | Every task, grouped by team, with who owns it and its latest note. Gold dot = in progress, green = done, orange = blocked. |
| **Activity** | A running feed of one-line updates from every agent, newest first. Blocked items show in orange. |
| **Output as it lands** | Optional: live thumbnails of the HTML pages your agents are building. |
| **Review scores** | A table of scores reviewers give each item on each axis (clarity, accessibility, whatever you choose). |
| **Team & reporting structure** | An org chart of every agent: role, model, who it reports to, its purpose and its definition of success. A card glows gold while that agent is working and gets a ✓ when its tasks close. |

It refreshes every 2.5 seconds. Everything runs on your own computer, and your project data never leaves it. The only
outside request is the page loading its fonts from Google Fonts.

## How it works (the short version)

Agents report through two channels, and the dashboard reads both:

1. **Tasks** live in [beads](https://github.com/gastownhall/beads) (`bd`), a small command-line issue tracker that stores
   its data in a `.beads/` folder inside your project. Agents create a task, claim it, add notes, and close it.
2. **The activity feed** is a plain log file (`ops/events.jsonl`). Agents add a line with a tiny helper script, `olog`.

A small Python web server (`ops/mc/server.py`) serves the dashboard at `http://localhost:8766` and reads those two
sources. The skill teaches Claude to set all of this up, write the org chart, and paste the reporting instructions into
every agent it launches.

## Requirements

- **Claude Code** (the CLI, desktop app or IDE extension).
- **macOS or Linux.** On Windows, use WSL.
- **Python 3.8+** and **lsof**. Both come with macOS and most Linux systems. Check with `python3 --version`.
- **beads (`bd`).** Install it once:
  ```bash
  brew install beads
  bd --version
  ```
  No Homebrew? See the install options at https://github.com/gastownhall/beads.

## Install

Pick **one** of these.

### Option A: install every Honolulu AI skill (recommended)

In Claude Code, type:

```
/plugin marketplace add honolulu-ai/skills
/plugin install honolulu-ai-skills@honolulu-ai
```

Then restart Claude Code. You get this skill plus every other gift in the repo, and
`/plugin marketplace update honolulu-ai` pulls in new gifts later.

### Option B: install only this skill, for all your projects

In a terminal:

```bash
git clone --depth 1 https://github.com/honolulu-ai/skills.git /tmp/honolulu-ai-skills
mkdir -p ~/.claude/skills
cp -R /tmp/honolulu-ai-skills/skills/mission-control-dashboard ~/.claude/skills/
rm -rf /tmp/honolulu-ai-skills
```

Restart Claude Code.

### Option C: install only this skill, for one project

Copy it into the project instead, so it travels with the repo for your teammates:

```bash
git clone --depth 1 https://github.com/honolulu-ai/skills.git /tmp/honolulu-ai-skills
mkdir -p <your-project>/.claude/skills
cp -R /tmp/honolulu-ai-skills/skills/mission-control-dashboard <your-project>/.claude/skills/
rm -rf /tmp/honolulu-ai-skills
```

### Check that it installed

Start Claude Code and ask: **"What skills do you have for watching agents?"** It should name
`mission-control-dashboard`. Or type `/` and look for it in the list (with Option A it appears as
`/honolulu-ai-skills:mission-control-dashboard`).

## How to use it

You don't run anything yourself. You talk to Claude, and the skill tells Claude what to do.

### 1. Ask for it when you start a multi-agent job

Open Claude Code in your project folder and say something like:

> Launch mission control for this project, then run the build with a design team, a build team and two reviewers.
> Title "Community site", goal "Ship the events page". Phases: Plan, Build, Review, Ship.

Any of these phrases also trigger it: *"mission control dashboard"*, *"I want to watch the agents"*, *"show me the agents
working"*, *"agent org chart"*. You can also call it directly with `/mission-control-dashboard`.

### 2. What Claude does

1. **Checks requirements.** If `bd` is missing, it tells you the install command.
2. **Sets up the project.** Runs `init.sh`, which creates an `ops/` folder in your project with the dashboard, the helper
   scripts and starter files, picks a free port, and sets up beads in "stealth" mode (kept out of your git commits).
3. **Writes the org chart** (`ops/mc/org.json`) from the real plan: you at the top, then the orchestrator, team leads and
   workers, each with a purpose and a measurable definition of success.
4. **Starts the dashboard** in the background and opens your browser.
5. **Wires in every agent.** Each agent's instructions get a short "tracking" block so it creates and closes tasks in
   beads and posts one-line updates to the feed. Agent names like `designer-A` or `review-seo` are how the org chart knows
   which card to light up.
6. **Moves the phase bar** as the project moves from one phase to the next.

### 3. Watch

Keep the browser tab open. You'll see cards light up as agents start, the feed fill with updates, blocked items turn
orange, and the org chart fill with ✓ marks as teams finish.

### 4. Afterwards

- The dashboard server stops when your Claude Code session ends. To look again later, ask Claude to
  "restart mission control", or run `scripts/start.sh <project-folder>` from this skill's folder yourself.
- Everything the dashboard showed stays in your project: tasks in `.beads/` (`bd list --all` to see them), the feed in
  `ops/events.jsonl`, scores in `ops/scores.json`.
- Running setup again is safe; it never overwrites your phases, org chart, feed or scores.
- Don't want the `ops/` folder in git? Add `ops/` to your `.gitignore`.

## Files in this skill

| File | What it is |
|---|---|
| `SKILL.md` | The instructions Claude reads. |
| `scripts/init.sh` | One-time setup in a project. Options: `--title`, `--goal`, `--phases "A\|B\|C"`, `--preview <folder>`, `--port <n>`. |
| `scripts/start.sh` | Starts the dashboard (add `--no-open` to skip opening the browser). |
| `assets/mc/server.py`, `assets/mc/index.html` | The dashboard server and page, copied into `<project>/ops/mc/`. |
| `assets/bin/olog` | Agents post a feed line: `ops/bin/olog <actor> "<message>" [task-id] [info\|start\|done\|block\|review]` |
| `assets/bin/score` | Reviewers post a score: `ops/bin/score <item> <axis> <0-10>` |
| `assets/bin/setphase` | Move the phase bar: `ops/bin/setphase "P2 Review"` |
| `assets/org.template.json` | Starter org chart that Claude fills in. |

## Troubleshooting

| Problem | Fix |
|---|---|
| Browser says "can't connect" | The server isn't running (it stops when the session ends). Ask Claude to restart mission control. |
| Clock says "reconnecting…" | Same as above: the server stopped while the page was open. |
| `bd: command not found` | Install beads (see Requirements), then try again. |
| Org chart cards never light up | Agent names don't match the `match` prefixes in `ops/mc/org.json`. E.g. an agent named `dev-1` won't light a card matching `engineer-`. |
| A finished agent's card is still gold | Normal: a card counts as "working" for 3 minutes after that agent's last update, then turns ✓. |
| A card shows ✓ before the agent started | Something logged under that agent's name early. Setup steps should be logged as `orchestrator`. |
| Port already in use | Setup picks a free port automatically; to choose one, rerun init with `--port 8800`. |
| I want to see it on my phone | It only runs on your computer (localhost). Ask Claude for a screenshot instead. |

## License

MIT, like the rest of this repo. Use it, change it, share it.
