# AI Agent Config

Shared configuration and reusable instructions for local AI coding agents.

## Layout

```text
ai/
├── bootstrap.sh              # Creates/updates symlinks into each agent home
├── README.md
├── shared/                   # Harness-agnostic content
│   ├── AGENTS.md             # Global preferences/context
│   └── skills/               # Agent Skills standard packages
│       └── <skill>/
│           └── SKILL.md
├── claude/                   # Claude Code-specific overlay
│   ├── CLAUDE.md             # Imports shared AGENTS.md + Claude Code rules
│   ├── agents/               # Claude Code subagents/personas
│   ├── settings.json         # Linked to ~/.claude/settings.json
│   └── *status_line.sh
└── pi/
    ├── agents/               # Pi subagent/persona definitions
    ├── mcp.json              # Pi built-in MCP server config
    ├── models.json           # Pi model/provider config
    └── settings.json         # Pi UI and package settings
```

## Bootstrap

Run from anywhere:

```sh
~/git/dotfiles/ai/bootstrap.sh
```

The script is idempotent. It links only agent config that should be source-controlled and avoids auth/session/state files.

## Symlink map

| Source | Destination | Notes |
|---|---|---|
| `shared/AGENTS.md` | `~/.agents/AGENTS.md` | Shared global context for Pi-compatible/global agent path |
| `shared/AGENTS.md` | `~/.claude/AGENTS.md` | Imported by `~/.claude/CLAUDE.md` |
| `shared/AGENTS.md` | `~/.codex/AGENTS.md` | Codex global context |
| `shared/AGENTS.md` | `~/.pi/agent/AGENTS.md` | Pi agent context location |
| `shared/skills/<name>` | `~/.agents/skills/<name>` | Pi discovers `~/.agents/skills`; per-skill links allow third-party skills to coexist |
| `shared/skills/<name>` | `~/.claude/skills/<name>` | Claude Code skills |
| `shared/skills/<name>` | `~/.codex/skills/<name>` | Codex skills |
| `claude/CLAUDE.md` | `~/.claude/CLAUDE.md` | Claude Code-specific instructions |
| `claude/settings.json` | `~/.claude/settings.json` | Claude Code settings |
| `claude/agents/<name>.md` | `~/.claude/agents/<name>.md` | Claude Code subagents |
| `pi/mcp.json` | `~/.pi/agent/mcp.json` | Pi built-in MCP server config |
| `pi/models.json` | `~/.pi/agent/models.json` | Pi model/provider config |
| `pi/settings.json` | `~/.pi/agent/settings.json` | Pi UI and package settings |
| `pi/agents/<name>.md` | `~/.pi/agent/agents/<name>.md` | Pi custom subagents |

## What is intentionally not linked

- Auth, session, state, cache, history, and database files.
- Third-party installer-managed skills. The bootstrap script links shared skills per-skill so those can coexist.

## Code task and PR workflow

- `plan-work` creates the approved Doit brief, including scope, verification, dependencies and desired delivery.
- `code-task DO-123` is local-only by default. Explicitly request "implement DO-123 and open a draft PR" for task-scoped PR delivery in an isolated up-to-date worktree.
- `pr-maintenance` handles CI failures, review feedback (including PR-Agent) and stale/conflicting branches for an existing PR. Example: "Maintain PR #123 and push scoped fixes; you may rebase its agent-owned branch with force-with-lease." Without write authorization it reports only.
- The user remains responsible for approving merges and deployments. Delegation and published-branch rewrites require explicit authorization. No webhook, scheduler or Rex watcher is installed by these skills; they can be invoked manually or by a future authorized runner with the appropriate task scope.

## Guidelines

- Put reusable, harness-agnostic instructions in `shared/AGENTS.md`.
- Put task workflows in `shared/skills/<name>/SKILL.md` using the Agent Skills standard.
- Put harness-specific behavior in the matching harness directory (`claude/`, `pi/`, future `codex/`).
- Keep one canonical source per file; deployed locations should be symlinks.
