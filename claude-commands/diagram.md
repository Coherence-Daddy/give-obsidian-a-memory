---
description: Show or propose edits to a project's mermaid diagrams
argument-hint: <project>
---

Read the project's `infrastructure.mmd` via:

```
/Users/exe/local-brain/venv/bin/python3 /Users/exe/local-brain/src/brain_manager.py diagram "$ARGUMENTS"
```

Show the current diagram in a ```mermaid fenced block. Then ask the user whether they want to add/edit any nodes or edges. If they propose changes, write the updated diagram back to the same `.mmd` file and remind them to run `/sync` to re-index.

Project: $ARGUMENTS
