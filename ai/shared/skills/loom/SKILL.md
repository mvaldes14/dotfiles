---
name: loom
description: Retrieve prior project decisions, infrastructure details,
  troubleshooting findings, and user preferences from Loom.
  Use when resuming previous work, investigating recurring
  issues, or when environment-specific knowledge could avoid
  repeated discovery. Also use to persist durable decisions
  and verified findings. Skip for routine edits, self-contained
  tasks, and information already available in context.
---

# Loom — Lightweight Memory

## Objective

Reduce repeated discovery, context consumption, and unnecessary tool calls.

## Retrieval

- Use Loom only when prior knowledge would materially help the current task.
- Skip retrieval for self-contained tasks, simple edits, and general questions.
- Use the available `mcp__gateway__loom_context_pack` tool with a task-specific query and a modest token budget; use `mcp__gateway__loom_search` for a focused single-fact question.
- Increase the budget only when necessary.
- Do not include conversations, runs, or knowledge documents by default.
- Retrieve once per task unless a specific information gap remains.
- Scope retrieval to the relevant namespace.
- Never retrieve information already available in the current context.
- If retrieval returns no relevant results, proceed locally.

## Persistence

Save only durable information that prevents future work:

- Architecture decisions.
- Environment-specific constraints.
- Non-obvious troubleshooting discoveries.
- Verified solutions.
- Explicit user preferences.

Use the available `mcp__gateway__loom_memory_set` tool with concise values and stable keys. Search existing memories first; update changed facts under their existing keys with `mcp__gateway__loom_memory_update` rather than creating duplicates.

Do not save intermediate reasoning, routine edits, temporary state, or information easily discovered from source code.

## Restrictions

- No mandatory run tracking.
- No automatic namespace validation.
- No automatic session briefs.
- No working-memory checkpoints unless explicitly required.
- No routine end-of-task tool calls.
- No repeated retrieval without a concrete information gap.

## Principle

The cost of retrieving and maintaining memory must be lower than the cost of rediscovering the information.
