---
name: code-task
description: Execute one doit code task using its Markdown brief in the task description and linked project notes, verify changes and deliver a draft PR by default. Use when asked to implement a DO-key that changes source, config, IaC or automation.
---

# Execute a code task

The doit task owns both state and the Markdown brief (scope and acceptance criteria) in its description. Linked Obsidian notes provide project context, not a separate task brief. Do not use the legacy `work-task` workflow or assume a `code-spec` template exists. Tools and agent names differ between Pi, Claude Code and Codex; use available native equivalents rather than hardcoded tool names.

The user's role is to review the draft PR, not babysit routine implementation and delivery.

## Resolve and gate

1. Fetch the task by DO-key and read its full Markdown description. Require **Type: Code** (or an unambiguous equivalent) and establish the goal, scope, acceptance criteria, verification, dependencies and blockers from the brief plus linked project notes, repository instructions and relevant prior decisions. Follow its linked project overview and relevant notes; resolve URL-encoded `file=` paths exactly using Obsidian CLI if available, otherwise filesystem access under the known vault. Confirm the verified repo and base branch if supplied; never guess missing repo or scope from the title. Proceed when existing evidence resolves omissions or a detail is immaterial. Ask only when a material ambiguity or contradiction remains and cannot be resolved within the approved scope; planning belongs to `plan-work`.
2. Read repository instructions and status. Check required environment variables before commands that call non-MCP external APIs. Never overwrite unrelated work. Architectural/API/schema/security changes and migrations that are within the approved task scope are authorized; ask only when a material decision is outside that scope or destructive action is required.
3. Confirm task is actionable; set doit to `doing` only when starting execution. Do not change task state in the vault.

## Select delivery mode and prepare the workspace

- Invoking `code-task` for a DO-key authorizes bounded end-to-end implementation and draft PR delivery for that task by default. Use local-only execution only when explicitly requested. Follow the global delivery policy and do not request additional approval for routine branch/worktree creation, commit, push, draft PR creation or maintenance. Do not infer authorization for delegation, published-branch history rewrites, destructive actions or out-of-scope work.
- Resolve the intended remote and base from the approved brief, repository instructions or verified remote default branch; stop if ambiguous or contradictory. Fetch the remote and inspect refs/status/worktrees before edits.
- In PR delivery mode, use a dedicated task branch and separate worktree (e.g. `do-123/short-slug`) based on the fetched remote base. Reuse an existing matching task worktree/PR only after checking its repository, base, branch, ownership, status and remote HEAD. Do not overwrite or duplicate existing work. For an existing task branch, check divergence and rebase clean, exclusively owned work only if authorized; otherwise report the blocker. Never disturb the user's current checkout.
- For local-only mode, respect the user's chosen workspace and protect unrelated changes. Do not silently switch branches.

## Implement and verify

- For *bounded execution*, select a lower-cost model with sufficient coding, tool-use and context capability from the current harness's available models, only when model selection/delegation is supported and the user authorized it. Pass a self-contained brief and verification commands. Do not silently change the interactive model or dispatch an agent merely because this skill loaded. If no safe lower-cost route exists, use current model and note it. Return design, unresolved material ambiguity and repeated verification failures to a reasoning-capable model; ask the user only when a decision cannot be resolved within approved scope.
- Work in the designated repo and prepared workspace. Implement the smallest change satisfying the brief. Keep diffs scoped to the task.
- Run the description's verification checks and targeted tests. Compare each acceptance criterion to actual evidence. When verification fails, diagnose the cause, make an in-scope fix and retry. Escalate only when the failure persists after reasonable in-scope diagnosis, exposes a genuine blocker, or requires work beyond the approved scope; do not claim completion by intent.
- Before publishing, inspect the complete diff, check for unrelated changes/secrets, and refresh the base ref. If the task branch is stale, reconcile it within the authorized policy and rerun relevant verification; never claim stale checks passed for a new HEAD.
- Local-only: stage and report without committing/pushing. Default PR delivery: commit scoped changes using conventional commits, push the task branch, and create or reuse its draft PR with the DO-key, goal, scope, validation evidence and caveats. If a genuine blocker or failing verification remains, still deliver useful in-scope work as a draft PR when it is safe to review; clearly state the failure and do not present it as review-ready. Stop without publishing only when no safe, reviewable change can be delivered.
- After publishing, invoke the [pr-maintenance](../pr-maintenance/SKILL.md) workflow for the same PR within the existing authorization. If checks or review are still pending, return a pending status and PR link; do not wait indefinitely or claim readiness. Never merge, deploy, or enable auto-merge in this workflow.

## Report and write back

Report changed files, verification commands with results, pass/fail per acceptance criterion, assumptions and blockers. For PR delivery include the PR URL, current HEAD, CI/review status, addressed and outstanding findings, and any actions requiring the user. Update completed subtasks only for verified work; store a concise result in doit when supported. Leave parent task `doing` while review, merge, or release remains; mark done only when the user's definition of done is met and they ask for it. Do not create a vault log or new spec as a side effect.
