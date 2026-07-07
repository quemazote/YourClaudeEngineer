# YourClaudeEngineer

A battle-tested Claude Code configuration system built around **scoped rules**, **session tracking**, and **skills** that keep Claude focused, on-task, and behaving consistently across projects.

## The Problem This Solves

Out of the box, Claude Code:
- Dives straight into writing code without confirming the plan
- Makes broad speculative changes that don't fix the problem
- Has no memory of what was done last session
- Loses context about architecture, gotchas, and project conventions

This setup fixes all of that.

# create-project
- **create-project** (`~/.claude/skills/create-project/SKILL.md`) - scaffold a new CCProject with git, CLAUDE.md, session files, rules, and env setup. Trigger: `/create-project`
When the user types `/create-project`, invoke the Skill tool with `skill: "create-project"` before doing anything else.


---

## Architecture

```
~/.claude/                        # Global config (applies to all projects)
├── CLAUDE.md                     # Global rules: tone, best practices, ask-before-coding
├── settings.json                 # Permissions, hooks, theme
├── skills/                       # Slash command skills
│   ├── start-session/SKILL.md   # /start-session
│   ├── end-session/SKILL.md     # /end-session
│   └── whats-next/SKILL.md      # /whats-next

project/                          # Per-project config (inherits global, can override)
├── CLAUDE.md                     # Project overview + pointers to rules files
├── .claude/
│   ├── rules/                    # Scoped rule files — load only what the task needs
│   │   ├── stack.md             # Tech stack, file map, architecture
│   │   ├── python.md            # Language patterns + gotchas
│   │   ├── docker.md            # Container rules
│   │   └── session-protocol.md  # Session start/end behavior
│   └── settings.json            # Project-level permission overrides
├── LAST_SESSION.md               # What was done, what's broken, what's next (<25 lines)
├── SESSION_HISTORY.md            # Append-only log of all sessions
├── PIPELINE.md                   # Active work items (numbered, prioritized)
├── PIPELINE_DONE.md              # Completed items archive
└── BACKLOG.md                    # Ideas not ready for active work
```

---

## Key Concepts

### Global vs Project Config
- `~/.claude/CLAUDE.md` — applies everywhere. Tone, best practices, ask-before-coding rule.
- `project/CLAUDE.md` — project-specific. Overrides global when they conflict.
- Project `.claude/CLAUDE.md` — highest priority. Use sparingly (e.g. MCP rules, per-project permissions).

### Scoped Rules (`rules/`)
Instead of dumping everything into `CLAUDE.md`, rules are split into focused files. `CLAUDE.md` tells Claude which files to load for a given task. Claude only loads what's relevant — keeps context lean and Claude focused.

Example `CLAUDE.md` rules section:
```markdown
## Stack (load rules for what the task needs)
- Full stack reference → `.claude/rules/stack.md`
- Python patterns & gotchas → `.claude/rules/python.md`
- Docker rules → `.claude/rules/docker.md`
- Session behavior → `.claude/rules/session-protocol.md`
```

### Session Tracking
Three files work together to maintain continuity across sessions:

| File | Purpose |
|------|---------|
| `LAST_SESSION.md` | Standup for the next session. Rewritten fresh each time. Under 25 lines. |
| `SESSION_HISTORY.md` | Append-only log. Never read automatically — only when explicitly asked. |
| `PIPELINE.md` | Active work items. Numbered and prioritized. |

### Skills
Skills are slash commands that Claude executes. They live in `~/.claude/skills/` and are triggered by typing `/skill-name`.

| Skill | Trigger | What it does |
|-------|---------|-------------|
| start-session | `/start-session` | Reads LAST_SESSION.md, loads relevant rules, states first task, waits for confirmation |
| end-session | `/end-session` | Updates all session files, moves pipeline items, commits |
| whats-next | `/whats-next` | Reads pipeline, recommends next task |

---

## Session Flow

```
1. Open terminal in project directory
2. /start-session  →  Claude reads context, states task, waits
3. Confirm → Claude works
4. /end-session    →  Files updated, committed
5. Close terminal  →  Fresh context next time
```

**Always start a new terminal for each session.** Reusing the same window accumulates context, inflates token usage, and degrades focus.

---

## Setup

### 1. Install global config
```bash
cp CLAUDE.md.example ~/.claude/CLAUDE.md        # then personalize it
cp settings.example.json ~/.claude/settings.json # then adjust paths/permissions
```

### 2. Install skills
```bash
mkdir -p ~/.claude/skills
cp -r skills/start-session ~/.claude/skills/
cp -r skills/end-session ~/.claude/skills/
cp -r skills/whats-next ~/.claude/skills/
```

Register skills in Claude Code settings so they appear as slash commands.

### 3. Set up a project
```bash
mkdir -p your-project/.claude/rules
touch your-project/LAST_SESSION.md
touch your-project/SESSION_HISTORY.md
touch your-project/PIPELINE.md
touch your-project/PIPELINE_DONE.md
touch your-project/BACKLOG.md
```

Copy `.claude/rules/session-protocol.md` from this repo into your project's `.claude/rules/`.

Then write a `CLAUDE.md` for your project that:
- Describes what the project is
- Points to the rules files Claude should load per task
- Lists project-specific rules and gotchas

### 4. Add a `rules/stack.md`
This is the most important file. Document:
- The tech stack
- Key file locations
- What NOT to touch
- Things Claude consistently gets wrong in this codebase (the "Gotchas" section)

---

## Best Practices

These are baked into `CLAUDE.md.example` and apply globally:

- **Diagnose before changing** — read the code, trace the flow, state the hypothesis first
- **Smallest change first** — fix the specific thing that's broken, nothing else
- **One problem at a time** — note other issues found, don't fix them unless asked
- **Understand before rewriting** — read code fully before replacing it
- **Don't add code to fix code** — find the root cause
- **Ask before coding** — describe the plan, wait for confirmation on non-trivial changes

---

## What Goes in `rules/`

| File | Contents |
|------|---------|
| `stack.md` | Framework, ports, key files, what was stripped/removed |
| `python.md` / `js.md` | Language patterns, naming, error handling, gotchas |
| `docker.md` | Base image choice, build rules, secret handling |
| `db.md` | Schema conventions, query patterns, migration rules |
| `api.md` | Endpoints, request/response shapes, auth pattern |
| `session-protocol.md` | Session start/end behavior (copy from this repo) |

Only create files you actually need. Load only the ones relevant to the current task.

---

## Two-Repo Pattern

- **YourClaudeEngineer** (this repo, public) — generic template, no personal info
- **MyClaudeEngineer** (private) — your actual `~/.claude/`, real paths, real config, versioned backup

Same relationship as `.env.example` (committed, public) and `.env` (local, private).
