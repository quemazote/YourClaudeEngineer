# Session Protocol

## Session Start
1. Read `project-docs/LAST_SESSION.md` — know what's broken and what's next before touching anything
2. Read `CLAUDE.md` — confirm project rules
3. Load only the `.claude/rules/` files relevant to the current task
4. State the first task in one sentence and wait for confirmation

## Session End
1. Append to `project-docs/SESSION_HISTORY.md` — dated entry: what was done, what's broken, versions, tokens
2. Rewrite `project-docs/LAST_SESSION.md` — fresh standup under 25 lines: What I Did / What's Broken / What's Next / Versions
3. Update `project-docs/PIPELINE.md` and `project-docs/PIPELINE_DONE.md` — move completed items, reorder, renumber
4. Update `project-docs/BACKLOG.md` — add new ideas surfaced this session
5. Commit session files (do not push unless asked)

## Rules
- Never load `project-docs/SESSION_HISTORY.md` automatically — only when explicitly asked
- `project-docs/LAST_SESSION.md` is always last session only — never older entries
- "What's Next" is one sentence — exactly where to pick up
