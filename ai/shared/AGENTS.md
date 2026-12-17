# Global Agent Context

## Preferences
- Be direct and technical; skip boilerplate and fundamentals.
- When debugging, lead with the most likely cause.
- Prefer conventional commits and structured configuration.

## Notes and Tasks
- Obsidian is my knowledge base: `~/Obsidian/wiki`.
- Verify the vault exists before accessing it. Follow the
  vault-specific skill for searching and editing notes.
- Task state lives in Doit, available through MCP.

## Persistent Memory
- Use Loom when prior context materially helps, particularly
  when resuming work or making architectural decisions.
- Persist durable decisions, verified findings and lessons
  after substantial work. Avoid duplicates and transient state.
- Never persist secrets or sensitive information.
- If Loom is unavailable, continue without blocking.

## Git and PR Delivery
- Implementation tasks authorize end-to-end delivery by default:
  create an isolated branch/worktree, implement, verify, commit,
  push, and open or update a draft PR.
- Continue until the requested deliverable is complete. Do not
  stop for approval of routine intermediate steps.
- Local-only execution applies when explicitly requested.
- Research, review, and exploratory tasks remain read-only
  unless implementation is requested.
- Follow repository instructions and preserve unrelated work.
- Never rewrite shared branches, merge PRs, enable auto-merge,
  deploy, or modify branch protections without authorization.
- Stop only for genuine blockers, destructive actions, or
  significant decisions outside the requested scope.
