---
name: code-task
description: Execute one approved doit code task using its Markdown brief in the task description and linked project notes, verify changes and report results. Use when asked to implement a DO-key that changes source, config, IaC or automation.
---

# Execute a code task

The doit task owns both state and the Markdown brief (scope and acceptance criteria) in its description. Linked Obsidian notes provide project context, not a separate task brief. Do not use the legacy `work-task` workflow or assume a `code-spec` template exists. Tools and agent names differ between Pi, Claude Code and Codex; use available native equivalents rather than hardcoded tool names.

## Resolve and gate

1. Fetch the task by DO-key and read its full Markdown description. Require **Type: Code** (or an unambiguous equivalent) and explicit goal, scope, acceptance criteria, verification, dependencies and blocking decisions. Follow its linked project overview and relevant notes; resolve URL-encoded `file=` paths exactly using Obsidian CLI if available, otherwise filesystem access under the known vault. Confirm the verified repo and base branch if supplied; never guess missing repo or scope from the title. If the description, links or required details are absent or contradictory, stop and ask; planning belongs to `plan-work`.
2. Read repository instructions and status. Check required environment variables before commands that call non-MCP external APIs. Never overwrite unrelated work. Ask before architectural/API/schema/security changes, migrations, destructive actions, or changes outside agreed scope.
3. Confirm task is actionable; set doit to `doing` only when starting execution. Do not change task state in the vault.

## Implement and verify

- For *bounded execution*, select a lower-cost model with sufficient coding, tool-use and context capability from the current harness's available models, only when model selection/delegation is supported and the user authorized it. Pass a self-contained brief and verification commands. Do not silently change the interactive model or dispatch an agent merely because this skill loaded. If no safe lower-cost route exists, use current model and note it. Return design, ambiguous decisions and repeated verification failures to a reasoning-capable model; ask the user where a choice is required.
- Work in the designated repo; use a separate worktree only when requested or needed to protect existing work. Implement the smallest change satisfying the brief. Do not assume a PR is required.
- Run the description's verification checks and targeted tests. Compare each acceptance criterion to actual evidence. Failed checks or new requirements trigger escalation; do not claim completion by intent.
- Never run `git commit` or `git push` without explicit confirmation. Never merge, deploy, or auto-merge without explicit authorization. Do not assume a workflow grants standing authorization.

## Report and write back

Report changed files, verification commands with results, pass/fail per acceptance criterion, assumptions and blockers. Update completed subtasks only for verified work; store a concise result in doit when supported. Leave parent task `doing` while review, merge, or release remains; mark done only when the user's definition of done is met and they ask for it. Do not create a vault log or new spec as a side effect.
