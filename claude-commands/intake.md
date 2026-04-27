---
description: Structured project intake — populates README.md and .brain.yml
argument-hint: <project> [vault=projects]
---

Run a structured intake conversation for the named project. If the project folder doesn't exist, scaffold it first:

```
/Users/exe/local-brain/venv/bin/python3 /Users/exe/local-brain/src/brain_manager.py scaffold projects "$1"
```

(Use `personal` instead of `projects` if the user passes vault=personal.)

Ask the user, one at a time and skippable:
1. Project name + one-line goal
2. Stack (languages, frameworks, services)
3. Deploy target (where it runs in prod)
4. Third-party services (Stripe, Supabase, etc.)
5. Who else touches it
6. Current pain points / focus

Write the answers into the project's `README.md` (overview section) and `.brain.yml` (frontmatter). DO NOT save to Claude's global memory — these stay project-scoped.

When done, run `/sync projects "$1"` to index the new content.

Project: $ARGUMENTS
