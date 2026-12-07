---
name: plan-work
description: Turn a goal or doit ticket into reviewable code or non-code tasks with acceptance criteria and project-linked Obsidian briefs. Use when asked to plan work into tasks or break down a project.
---

# Plan work into doit tasks

Planning is a high-judgment step. Use a reasoning-capable model available in the current harness; if the current model is a cheaper execution model, ask before switching or continuing on it. Do not hardcode a provider/model name or switch silently. Execution is handled by `code-task` or `non-code-task` after review.

## Inputs and decisions

1. Retrieve the goal, existing doit tasks, project note, relevant repo/documentation and prior decisions. Use the available doit MCP tools (names vary by harness); do not infer an API from another harness. For the vault use the Obsidian CLI when available; if it is unavailable, use filesystem reads/writes in the known vault and report that Obsidian rendering/link resolution was not checked.
2. Identify the project's *existing* overview note inside `Projects/<project-folder>/` (the note filename need not match the folder, e.g. `Projects/nerv/nerv-agent.md`) or `Projects/<project-note-name>.md` (legacy flat layout), and corresponding doit project. Do not migrate unrelated projects as a side effect. The note's `repo` frontmatter may identify a code repository. Do not guess a repo, project, branch, target artifact, deployment destination, or acceptance criteria. If no project exists, ask before creating a folder or task; do not use the doit Inbox as a project folder.
3. Show the proposed breakdown and get explicit approval before creating tasks or files. One task = one independently verifiable outcome; avoid splitting by implementation step alone. Classify each as `code` (changes to source, config, IaC, automation) or `non-code` (research, writing, analysis, planning). State dependencies, verification and whether execution needs a design decision.
4. Prefer human decisions at the planning boundary. If a decision remains open, record it in the brief and block execution rather than inventing a choice.

## Approved task creation

For each approved outcome:

1. Create a doit task in the resolved project, with title, concise description, acceptance criteria and dependencies. Use `skip_nlp=true` where supported to avoid implicit rewrites; avoid inventing due dates or priority. Capture its permanent numeric sequence (`DO-<seq>`). Never mark it done at creation.
2. Create exactly one brief at `Projects/<project-folder>/task-<scope>.md` from [brief template](assets/task-brief.md). Choose a concise, descriptive, kebab-case scope unique within the folder; check for existing filenames and never overwrite a brief. Keep the filename stable if the task title changes; the doit number lives only in frontmatter. The project overview stays in its existing location; for a new project folder use `Projects/<project-folder>/<project-folder>.md` by default (one overview note per project). Briefs are artifacts, not an alternate task tracker; no status or checkboxes representing doit state in vault.
3. Use `name:`, `type: notes`, and 1–3 `topics:` from the vault's fixed vocabulary, plus `aliases:` when obvious. Link overview by its actual filename with `[[<project-note-name>]]`, not by folder or Markdown path. Put `doit: DO-<seq>`, `task_type: code|non-code`, goal, scope, acceptance, verification, dependencies, references, and open decisions in the brief. For code work, include explicit repo path/URL and base branch if known; never invent either. Non-code work must name deliverable and destination.
4. Add a clickable task link with label `Brief` and URL `obsidian://open?vault=wiki&file=<URL-encoded vault-relative path without .md>`. Preserve existing links; include full `Projects/<project-folder>/...` path so duplicate basenames cannot collide. Link project overview to brief with `[[task-<scope>]]` only if user wants a project index; avoid mass edits to overview notes.
5. Re-read task and brief to verify IDs, links and acceptance criteria match. If a step fails, report partial state and repair safely; never silently leave a task pointing at a nonexistent brief.

## Handoff

Report created task keys, brief paths, dependencies and unresolved decisions. Recommend `code-task DO-<seq>` or `non-code-task DO-<seq>` according to type. Do not execute tasks as a side effect of planning. Do not commit or push without explicit confirmation.
