---
description: Scan an existing local project folder and create a brain entry for it
argument-hint: <path-to-folder> [project-name] [vault]
---

The user has a real project on disk (not in Obsidian) and wants the brain to know about it. Your job is to **read the folder, infer what it is, and draft a brain entry** for review — without copying the raw code into the vault.

## Inputs
- `$1` = absolute path to the project folder on disk
- `$2` (optional) = project name. If omitted, default to the basename of the folder.
- `$3` (optional) = target vault: `projects` or `personal`. **Default: `projects`.** This determines where the brain entry is written.

## Vault → path mapping
- `projects` → `/Users/exe/Documents/Obsidian Vault/Projects Brain/Projects/<name>/`
- `personal` → `/Users/exe/Documents/Obsidian Vault/Personal Vault/Personal Vault/Projects/<name>/`

If `$3` is provided, **always** use the matching path. Never fall back to the projects vault when the user explicitly chose personal.

## Steps

### 1. Inspect the folder
Use Bash + Read to gather:
- `ls -la "$1"` — top-level layout
- The README (any of `README.md`, `README.rst`, `Readme.md`, etc.) if present
- Stack signals: `package.json`, `requirements.txt`, `pyproject.toml`, `Cargo.toml`, `go.mod`, `Gemfile`, `pom.xml`, `composer.json`, `Dockerfile`, `docker-compose.yml`, `.env.example`
- Top-level folder names (`src/`, `app/`, `services/`, `infrastructure/`, etc.) for inferring architecture
- If git: `git -C "$1" log --oneline -10` and `git -C "$1" remote get-url origin` for context

Do NOT recursively read every file — this is a 30-second skim, not a full audit.

### 2. Draft the brain entry
Build these in memory first, then show the user before writing:

**`README.md`** (with frontmatter):
```yaml
---
project: "<name>"
type: readme
tags: [<inferred>]
source_path: "<absolute path to original folder>"
---
```
Body: 1-paragraph "what is this project" summary, stack list, deploy target if obvious, any notable third-party services detected, link back to `source_path` so the user can jump to the real code.

**`infrastructure.md`** with frontmatter `type: diagram`. Body is a ```mermaid block — your best inferred service graph (entry point -> services -> data stores).

**Mermaid syntax rules — strict, these break Obsidian rendering:**
- ASCII arrows only: `-->` and `-->|label|`. Never use Unicode `→` `←` `⇒`.
- Inside node brackets `[...]`, use ONLY plain ASCII letters, digits, spaces, hyphens, periods, commas. **No slashes `/`, no `<br/>` tags, no Unicode arrows, no parentheses, no colons.**
- A leading slash like `[/foo/]` creates a parallelogram shape and will eat the closing bracket of any label that ends with `/]`. If a label needs to mention a path, write `api foo bar` not `[/api/foo/bar]`.
- For database cylinders use `[(Name here)]`. For everything else use `[Name here]`.
- Keep edge labels short and free of slashes/special chars too: `-->|daily 6am UTC|` is fine; `-->|/api/x|` is not.
- Node IDs: alphanumeric only.

If you genuinely can't tell, draft `graph TD; Code[Source code on disk] --> Build[Build system] --> Run[Runtime]` and note that the diagram is a placeholder.

**`.brain.yml`**:
```yaml
project_name: "<name>"
source_path: "<abs path>"
stack: [<inferred>]
deploy_target: ""
third_party: [<inferred>]
owners: []
pain_points: []
```

### 3. Show, then confirm
Print all three drafts in the chat. Ask:
> "Write this into `<vault>/Projects/<name>/`? (yes / edit / cancel)"

(where `<vault>` resolves to the path from the mapping above based on `$3`).

If user says **edit**, take their corrections inline and re-show.
If **yes**, write all three files into the target vault's `Projects/<name>/` subfolder (create the folder). **Always under the `Projects/` subfolder of the chosen vault** — never write to the vault root, and never silently switch vaults.
If **cancel**, stop.

### 4. Index
After writing, run (substitute `$3` for the vault — if omitted, default to `projects`):
```
/Users/exe/local-brain/venv/bin/python3 /Users/exe/local-brain/src/brain_manager.py index <vault> "<name>"
/Users/exe/local-brain/venv/bin/python3 /Users/exe/local-brain/src/brain_manager.py dashboard
```

Then tell the user **explicitly** how many chunks were embedded (parse the indexer output) and confirm the files are searchable via `/ask`.

### 5. Tell the user what's next
- The brain entry is in `<chosen-vault>/Projects/<name>/` — open in Obsidian to refine.
- Real code stays at `<source_path>`. Use `/ask "<question>"` to retrieve from the brain entry; Claude can follow `source_path` to read raw files when needed.
- If they want pain points / focus questions filled in, suggest `/intake "<name>"` to layer that on top.

## Important
- Never copy source code into the vault. Summaries only. The vault is the *index*, the disk is the *source*.
- Quote the source path everywhere — projects with spaces/special chars are the norm.
- If the folder doesn't exist or isn't a project, tell the user clearly and stop.

User input: $ARGUMENTS
