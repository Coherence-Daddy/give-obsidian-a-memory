---
description: Re-index Obsidian vault(s) into Qdrant
argument-hint: [vault] [project]
---

Re-index the local brain. If no arguments, run for both vaults:

```
/Users/exe/local-brain/venv/bin/python3 /Users/exe/local-brain/src/brain_manager.py index-all
```

If the user passes a vault key (`projects` or `personal`) and optional project name:

```
/Users/exe/local-brain/venv/bin/python3 /Users/exe/local-brain/src/brain_manager.py index <vault> [project]
```

After indexing, also rebuild the HTML dashboard:

```
/Users/exe/local-brain/venv/bin/python3 /Users/exe/local-brain/src/brain_manager.py dashboard
```

Report the file count indexed and the dashboard path.

User input: $ARGUMENTS
