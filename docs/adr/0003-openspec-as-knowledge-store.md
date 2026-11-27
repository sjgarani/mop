# 0003. OpenSpec as the knowledge store

- Status: accepted
- Date: 2026-11-27

## Context

Agents working on old code need durable, reviewable knowledge: how the system
behaves, why it changed, what is in progress. Chat history and ad-hoc notes
decay.

## Decision

- **Behavior** lives in `openspec/specs/` (requirements with scenarios), and
  every change, including documenting existing behavior, goes through an
  OpenSpec change that a human reviews.
- **History** is the OpenSpec archive (`openspec/changes/archive/`).
- **Non-behavior knowledge** (build steps, architecture, glossary, decisions)
  lives in plain Markdown under `knowledge/`, because OpenSpec specs are meant
  for behavior only.
- mop-specific expectations (variants, inbox reference, regression tests,
  porting) are injected through `openspec/config.yaml` (`context`, `rules`,
  `operations`) rather than a custom schema, so OpenSpec upgrades stay simple.
- OpenSpec is pinned in `package.json`; generated skills are committed.

## Consequences

- Plain Markdown in git: diffable, greppable, readable without tools.
- Knowledge quality depends on review; skills ask the agent to mark inferred
  vs. confirmed facts.
- OpenSpec upgrades require `openspec update` and a review of regenerated
  skills.
