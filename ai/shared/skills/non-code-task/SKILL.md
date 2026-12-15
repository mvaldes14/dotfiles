---
name: non-code-task
description: Execute one approved doit non-code task from its Markdown task description and linked project notes, such as research, documentation, analysis or planning, and verify the deliverable. Use when asked to work a DO-key with no code/config change.
---

# Execute a non-code task

Doit owns task status and its Markdown description owns scope and acceptance criteria; linked project notes supply context. The requested deliverable may be in the vault or elsewhere. Do not use the legacy `work-task` workflow. Use available native tools in Pi, Claude Code or Codex.

## Resolve and gate

1. Fetch the task by DO-key and read its full Markdown description. Require **Type: Non-code** (or an unambiguous equivalent), goal, deliverable destination, scope, acceptance criteria, verification, dependencies and blocking decisions. Follow the linked project overview and notes using exact URL-encoded vault-relative `file=` paths; use Obsidian CLI if available or filesystem fallback when unavailable. If the description, project context or destination is missing, stop and ask; do not guess from the title.
2. Read project overview, relevant linked notes and source material. Check required environment variables before commands calling non-MCP external APIs. Confirm goal, artifact format/location, acceptance criteria and verification method. Ask before policy, architecture, or security decisions, irreversible edits or publication.
3. Set task to `doing` when execution starts. Do not duplicate its status as vault checkboxes/frontmatter.

## Produce and verify

- For bounded execution, select a lower-cost model with sufficient context and tool capability from the current harness's available models, only if delegation/model selection is supported and explicitly authorized. Pass the complete task description and relevant references; do not silently switch models or dispatch agents merely because the skill loaded. If no safe route exists, use current model and note it. Return ambiguous interpretation, conflicting sources and design choices to a reasoning-capable model; ask the user where needed.
- Write requested artifact at specified location. For Obsidian notes use vault conventions: `name:`, fixed-vocabulary `topics:`, appropriate `type:` and `aliases:`, wikilinks by filename, and no unrelated notes. Use Obsidian CLI when available; with filesystem fallback, report rendering/link checks were not possible.
- Check deliverable against each acceptance criterion. Cite or link sources for factual claims where appropriate. Do not publish, submit, commit or push without explicit user authorization.

## Report and write back

Report artifact path/link, sources used, pass/fail per criterion and remaining uncertainties. Update only verified subtasks and store a short result in doit when supported. Leave parent `doing` pending user review; mark done only per user's explicit definition of done. Do not automatically append fix logs.
