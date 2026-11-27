# 0005. Agent-neutral configuration

- Status: accepted
- Date: 2026-11-27

## Context

Teams use different coding agents, and the template must not depend on any
developer's machine setup.

## Decision

- `AGENTS.md` is the canonical instruction file; `CLAUDE.md` imports it.
- Skills use the open `SKILL.md` format in `.agents/skills/`;
  `.claude/skills/` holds symlinks (the same layout `openspec init` produces).
- Tools are pinned in the repository (`package.json`, `.nvmrc`, dev
  container); nothing relies on globally installed tools or user config.
- Shared agent permissions in `.claude/settings.json` ask before pushing and
  deny reading `.env` files; personal settings stay in ignored local files.

## Consequences

- Agents that read `AGENTS.md` and `.agents/skills/` work out of the box;
  others can be added with `openspec init --tools <id>` plus a pointer to
  `AGENTS.md`.
- Symlinks need care on Windows (see docs/workflow.md).
