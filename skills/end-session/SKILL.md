---
name: end-session
description: "End a coding session. Use when the user says they're done, wants to wrap up, end the session, or types /end-session."
argument-hint: ""
---

# /end-session

Use `date '+%Y-%m-%d %H:%M'` for all timestamps.

1. Get token usage — run this and capture the output:
   ```
   python3 -c "
   import json, pathlib, subprocess
   cwd = subprocess.check_output(['pwd']).decode().strip()
   slug = '-' + cwd.replace('/', '-').lstrip('-')
   base = pathlib.Path.home() / f'.claude/projects/{slug}'
   if not base.exists():
       base = pathlib.Path.home() / f'.claude/projects/{slug.lstrip(\"-\")}'
   p = max(base.glob('*.jsonl'), key=lambda f: f.stat().st_mtime)
   inp = cc = cr = out = 0
   for line in p.read_text().splitlines():
       try:
           u = json.loads(line).get('message', {}).get('usage', {})
           if u:
               inp += u.get('input_tokens', 0)
               cc  += u.get('cache_creation_input_tokens', 0)
               cr  += u.get('cache_read_input_tokens', 0)
               out += u.get('output_tokens', 0)
       except: pass
   print(f'output={out:,} cache_read={cr:,} total={inp+cc+cr+out:,}')
   "
   ```
2. Read `SESSION_HISTORY.md`, then append a dated entry at the top below the header, formatted as `## YYYY-MM-DD HH:MM`:
   - What was completed
   - What is still broken
   - Current versions
   - Tokens: output / cache_read / total (from step 1)
3. Read `LAST_SESSION.md`, then rewrite it fresh — under 25 lines:
   - What I Did
   - What's Broken
   - What's Next (one sentence)
   - Versions + token counts
4. Read `PIPELINE.md` and `PIPELINE_DONE.md`, then update them:
   - Move completed items from PIPELINE.md into PIPELINE_DONE.md
   - Reorder remaining items if priority changed
   - Renumber sequentially
   - If active item count drops below 5, pull from `BACKLOG.md`
5. Read `BACKLOG.md`, then update it — add any new ideas surfaced this session
6. Commit session files (do not push unless user asks)
