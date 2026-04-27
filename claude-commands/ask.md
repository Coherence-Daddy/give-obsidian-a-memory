---
description: Semantic search across the local brain (Obsidian + Qdrant)
argument-hint: <query> [project]
---

Run a Bash call with the user's query and optional project filter. Use:

```
/Users/exe/local-brain/venv/bin/python3 /Users/exe/local-brain/src/brain_manager.py search "$1" "$2"
```

Where `$1` is the query and `$2` is the optional project name. Then format the JSON result as a readable list of matches with vault, file path, and a 200-char snippet. If results are empty, say "no matches" and suggest `/sync`.

User input: $ARGUMENTS
