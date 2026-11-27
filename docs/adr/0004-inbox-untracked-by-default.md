# 0004. Inbox untracked by default

- Status: accepted
- Date: 2026-11-27

## Context

Input artifacts (tickets, logs, dumps) often contain personal data, secrets or
third-party copyrighted material. The template repository is public, and
instances may be pushed by mistake to the wrong place.

## Decision

`inbox/.gitignore` ignores everything but its README, template and the ignore
file. Instances that want to keep artifacts edit that file. Distilled knowledge
goes to `openspec/` and `knowledge/`, which are tracked.

## Consequences

- Safe default; raw artifacts are lost when a clone is deleted unless the
  instance opts in or stores them elsewhere (ticket system, Git LFS).
- Agents must cite artifacts by file name and copy only what is needed, without
  secrets.
