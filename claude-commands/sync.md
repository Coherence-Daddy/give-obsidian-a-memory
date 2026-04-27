---
description: Re-index Obsidian vault(s) into Qdrant
argument-hint: [vault] [project]
---

Re-index the local brain.

**If the user passes no arguments, ASK which vault to sync first.** Don't silently run both — that wastes time and surprises users who only changed one vault. Ask:

> "Sync which vault — `projects`, `personal`, or `both`?"

Then run accordingly:

- For `both`:
  ```
  /Users/exe/local-brain/venv/bin/python3 /Users/exe/local-brain/src/brain_manager.py index-all
  ```
- For `projects` or `personal` (with optional project name as `$2`):
  ```
  /Users/exe/local-brain/venv/bin/python3 /Users/exe/local-brain/src/brain_manager.py index <vault> [project]
  ```

If the user already passed `$1 = projects|personal|both`, skip the question and use it directly. If `$2` is provided alongside a single vault, scope the index to that project.

After indexing, always rebuild the dashboard:

```
/Users/exe/local-brain/venv/bin/python3 /Users/exe/local-brain/src/brain_manager.py dashboard
```

Report the file count indexed and the dashboard path.

User input: $ARGUMENTS
