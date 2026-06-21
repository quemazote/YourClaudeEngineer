---
name: start-session
description: "Start a coding session. Use when starting work on a project, beginning a new session, or when user types /start-session."
argument-hint: ""
---

# /start-session

1. Read `LAST_SESSION.md` — understand what was done last session and what's broken
2. Read `CLAUDE.md` — reload project rules index
3. Load only the `.claude/rules/` files relevant to the current task (check PIPELINE.md for what's next)
4. State the first task in one sentence and wait for the user to confirm before starting

## Rules
- Never suggest or ask about MCP configuration — it's already set up globally
- Never ask the user to run commands — you run them
- Never ask for confirmation before reading files
- Do not recommend tools, plugins, or setup steps
