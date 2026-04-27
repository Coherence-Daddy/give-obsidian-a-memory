---
description: Rebuild the cross-project HTML dashboard and open it
argument-hint: [vault]
---

Rebuild the cross-project dashboard. The dashboard renders projects across BOTH vaults; the `dashboard.html` file is written into the projects vault (since that's the canonical home), but the contents reflect everything indexed.

```
/Users/exe/local-brain/venv/bin/python3 /Users/exe/local-brain/src/brain_manager.py dashboard
```

If `$1` is `personal`, open the dashboard from the personal vault root:
```
open "/Users/exe/Documents/Obsidian Vault/Personal Vault/Personal Vault/dashboard.html"
```

Otherwise (default `projects` or no arg):
```
open "/Users/exe/Documents/Obsidian Vault/Projects Brain/dashboard.html"
```

Report the path written.
