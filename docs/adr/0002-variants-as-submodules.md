# 0002. Variants as git submodules

- Status: accepted
- Date: 2026-11-27

## Context

The managed project must be visible to agents next to the knowledge, may live
in several branches or repositories, and must not be copied into mop (license
and confidentiality).

## Decision

Each variant is a git submodule at `variants/<name>`, with `branch` set in
`.gitmodules`. `.gitmodules` is the single source of truth for URL and branch;
`knowledge/variants.md` lists the variants and their particularities (see
ADR 0007). `scripts/mop` wraps the
common submodule commands.

Alternatives rejected: git subtree (copies code, mixes histories), worktrees
(local only, cannot point at other repositories), a manifest tool such as
`repo` or `west` (extra dependency for a small need).

## Consequences

- Recorded commits tie knowledge to code versions.
- The same repository can appear several times (one per branch); disk usage
  grows accordingly. Shallow clones (`git submodule update --depth 1`) are an
  option for large projects.
- Submodule ergonomics need care; `scripts/mop` and docs/workflow.md cover the
  usual commands.
