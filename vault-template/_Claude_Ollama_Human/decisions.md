# Decisions Log

Cross-project decisions that affect the whole brain. Per-project ADRs go inside each project folder.

## 2026-04-26 — Flatten `Projects Brain/Projects Brain/`
Removed the accidental double-nest. Inner `.obsidian` deleted; vault config lives at parent `Obsidian Vault/.obsidian`.

## 2026-04-26 — Inline mermaid in Dashboards
Vanilla Obsidian doesn't render `.mmd` via wikilink embeds. Convention: keep `infrastructure` as source-of-truth (indexed by the brain), and mirror it in a ```mermaid fenced block inside `Dashboard.md` for rendering.

## 2026-04-26 — Slash command names shortened
`/brain-ask` → `/ask`, `/brain-update` → `/sync`, `/brain-status` → `/status`. Plus `/diagram`, `/intake`, `/dashboard`.
