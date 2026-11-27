# 0007. Shared knowledge, variant particularities

- Status: accepted
- Date: 2026-11-27

## Context

Variants of a product (release branches, forks, sibling repositories) share
most of their code and behavior. One knowledge note per variant would repeat
the same content, drift apart, and make agents read the same facts several
times.

## Decision

- One knowledge base for all variants: `openspec/specs/` and `knowledge/`.
- A **primary variant** is the reference that specs and notes describe. It is
  stored in `.mop/config` (`mop.primary`), set to the first variant by
  `install.sh`/`variant add`, and changed with `scripts/mop variant primary`.
- Differences are recorded only where they exist:
  - specs: a `Variants: <a>, <b>` line on a requirement (after the SHALL
    sentence) or scenario (before WHEN), which `openspec validate --strict`
    accepts and keeps in the requirement text;
  - notes: `- **<variant>:** ...` lines;
  - `knowledge/variants.md`: the variant table and larger particularities.
- `scripts/mop variant rename` rewrites these markers.

## Consequences

- No duplicated notes; a fix to shared knowledge benefits every variant.
- Agents must check other variants for differences when learning an area
  (`mop-learn` step 3) and when fixing a bug in shared code.
- The markers are conventions, not enforced by OpenSpec; reviews catch misuse.
