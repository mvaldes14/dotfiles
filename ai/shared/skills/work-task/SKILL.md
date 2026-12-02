---
name: work-task
description: Pick up a code-related doit task, load its Obsidian spec if it has one, dispatch a subagent to implement it in an isolated worktree, and open a PR for review. Use when the user says "work task <id or search>", "pick up that ticket", or points at a doit task to be implemented.
allowed-tools: mcp__doit__get_task, mcp__doit__list_tasks, mcp__doit__update_task, mcp__doit__update_subtask, mcp__doit__store_task_ai_result, Read, Write, Edit, Bash, Grep, Glob, WebFetch, Agent
---

Implement a doit task end-to-end: doit ticket → Obsidian spec → subagent → PR.

`$ARGUMENTS` is a doit task ID or a search string. If empty, ask which task.

The user's role in this loop is **reviewing the PR**, not babysitting the implementation. Get to a reviewable PR or a clear explanation of why you couldn't.

## Phase 1 — Resolve the task

- Task ID (UUID) → `mcp__doit__get_task`
- Anything else → `mcp__doit__list_tasks(search=...)`. One match, proceed. Several, list them and ask. None, say so and stop.

Keep the `id`, `title`, `description`, `subtasks[]` (with their IDs), `tags`, `links[]`.

## Phase 2 — Find and load the spec (optional)

A spec is an Obsidian note. Many tasks have one; simple ones don't, and that is fine. Look in this order:

1. `links[]` on the task — an `obsidian://` URL or vault path
2. `description` — a `[[wikilink]]` or a `spec:` line
3. Failing both, search the vault for a note matching the task title

Use the `obsidian` CLI, not `rg`. `file=` resolves by name exactly like a wikilink, so a `[[spec-foo]]` in the description maps straight to `file="spec-foo"`:

```
obsidian read file="<spec-name>"              # load the spec
obsidian links file="<spec-name>"             # outgoing links, for the one-hop follow
obsidian search:context query="<title>" limit=5   # fallback discovery
obsidian search:context query="<component>" path=Work   # prior fixes live in Work/YYYY-MM-log.md
```

**The Obsidian app must be running.** If a command fails, check `pgrep -x Obsidian` and report which problem it is rather than silently falling back to `rg`.

If you found a spec, read it, then `obsidian read` each note from its `links` that looks relevant — one hop only, don't spider the vault. Fetch any `References` URLs with WebFetch. Search the monthly fix logs (`Work/*-log.md`) for prior entries on the same component; past fixes are frequently the reason a task exists.

### If there is no spec

Don't stop by default, and don't invent one either. Judge whether the task description alone is a sufficient brief:

**Proceed without a spec** when the task is self-contained — the description (plus subtasks) names what to change and how you'd know it worked. Bump a dependency, fix a typo'd env var, add a missing label to a manifest, tighten one error message. The task description becomes the brief; derive acceptance criteria from the subtasks, or from the description if there are none, and say in your report that you did so.

**Stop and ask** when implementing would mean guessing at something the user cares about: the task is a one-line title with no detail, it implies a design or API decision, it spans several components, or you can't tell what "done" looks like. Say specifically what you're missing — a vague "needs a spec" is not useful. Offer to scaffold one from `Templates/code-spec.md`.

A guessed spec produces a PR that wastes review time; a five-line ticket you implemented literally does not.

### Repo, base, branch

With a spec, pull `repo`, `base`, and `branch` from its frontmatter. Without one, look at the task's `links[]` and `description` for a repo path or URL, then at its project and tags. If you still can't resolve `repo`, ask — never guess. `base` defaults to the repo's real default branch (resolved in Phase 3).

Note that the session's working directory is the Obsidian vault, not the repo.

## Phase 3 — Preflight

Before dispatching, verify in the repo:

- the path exists and is a git repo
- `gh auth status` succeeds
- resolve the real default branch: `gh repo view --json defaultBranchRef -q .defaultBranchRef.name`
- the working tree state — you will branch from `base`, not from whatever is checked out

Set the task to `doing` via `mcp__doit__update_task`.

## Phase 4 — Dispatch

Route by content:

| Task | Agent |
|---|---|
| Go | `gomez` |
| Kubernetes, Flux, Helm, Traefik | `kate` |
| Needs a design decision first | `mike`, then an implementer |
| Everything else | `general-purpose` |

Pass `isolation: "worktree"` so the agent works on an isolated copy and never touches the user's checkout.

**The prompt must be self-contained.** Subagents start cold: they cannot read doit, they have no vault context, and `gomez`/`kate` have no MCP tools at all. Inline the full text of:

- the spec note, or — with no spec — the task title and full description verbatim
- relevant excerpts from linked notes and fetched references
- the subtask list as the implementation checklist
- the acceptance criteria: verbatim from the spec, or the ones you derived in Phase 2
- the verification commands; with no spec, the repo's own test/lint/build commands
- the repo path, `base` branch, and branch name `task/<first-8-of-task-id>-<slug>`

Instruct the agent to: branch from `base`, implement, run the verification commands, commit with conventional-commit messages, and report back the worktree path, branch name, files changed, verification output, and a per-line pass/fail against the acceptance criteria. Tell it to commit but **not** to push.

## Phase 5 — Push and open the PR

Do this from the orchestrator, not the agent, so there is one enforcement point.

Guardrails, no exceptions:

- **Never push to the default branch.** Re-check the branch name against the value resolved in Phase 3.
- **Never merge**, and never enable auto-merge.
- If any acceptance criterion failed, open the PR as a **draft** and say which ones failed in the PR body and in chat.

The user has standing authorization for commit-and-push-to-a-branch and PR creation *within this skill* — that is the point of the workflow, and it overrides the global "confirm before commit/push" rule for this path only. Everything else about that rule still applies.

PR body: goal from the spec (or the task description), acceptance criteria as a checklist with actual pass/fail, verification output, a link back to the spec note if there is one, and the doit task ID.

## Phase 6 — Write back

- `mcp__doit__store_task_ai_result` — PR URL, summary of the change, anything the reviewer should look at first
- `mcp__doit__update_subtask(completed=true)` for each subtask the agent actually finished — not the ones it skipped
- Leave the task at `doing`. It becomes `done` when the PR merges, which is the user's call, not yours.
- Append an entry to `~/Obsidian/wiki/Work/<YYYY-MM>-log.md` (format in AGENTS.md Knowledge Base) only if the work clears the knowledge-base bar in CLAUDE.md (non-obvious bug, >30min debugging, likely to recur). Routine feature work does not. If you log, confirm with "📝 Logged to history in obsidian".

## Report

In chat, short: PR URL, what changed, acceptance criteria pass/fail, and anything you had to assume. Lead with anything that needs the user's judgment. If you worked without a spec, say so and state the acceptance criteria you derived, so the user can push back before reviewing the diff.
