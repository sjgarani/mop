---
name: mop-learn
description: Capture knowledge about the managed project from its code - reverse-engineer OpenSpec specs for a capability, or fill knowledge/ notes (development, architecture, glossary, variant particularities). Use when onboarding a project or a new variant, before touching an area with no specs, or when the user asks to document how something works.
license: MIT
compatibility: Requires git and the OpenSpec CLI (scripts/mop openspec or npx openspec).
metadata:
  author: mop
  version: "1.1"
---

Record how the existing system behaves today, so later fixes start from
knowledge instead of from scratch. Do not change product code in this skill.

There is **one knowledge base for all variants**. Variants differ little:
document the primary variant (`scripts/mop variant primary`), then record only
what other variants do differently.

## Where knowledge goes

| Kind | Destination |
|---|---|
| Observable behavior: requirements and scenarios | `openspec/specs/<capability>/spec.md`, through an OpenSpec change |
| Toolchain, build, test, run, conventions | `knowledge/development.md` |
| Code map, entry points, integrations, weak spots | `knowledge/architecture.md` |
| Domain terms | `knowledge/glossary.md` |
| Decisions and their reasons | `knowledge/decisions/NNNN-title.md` |
| What a variant does differently from the primary | `knowledge/variants.md`, or a `- **<variant>:** ...` line where the difference applies |

Never create a copy of a note or a spec for a variant.

## Steps

1. **Scope.** Agree with the user on one capability or area (for example
   "alarm handling" or "config import"), or on one new variant to onboard.
   Small scopes give reliable results.

2. **Read the primary variant.** Find entry points, then follow the flow. Read
   existing tests: they are the best evidence of intended behavior.

3. **Check the other variants for differences only.** For the files involved:
   - same history: `git -C variants/<primary> diff <primary-commit> <other-commit> -- <paths>`
     after fetching the other variant (`git -C variants/<primary> fetch ../<other> HEAD`),
     or simply diff the two checkouts: `diff -r variants/<primary>/<path> variants/<other>/<path>`;
   - unrelated repositories: compare the equivalent files by reading them.
   Ignore cosmetic differences. Note those that change behavior, build or
   porting.

4. **Write notes.** Update `knowledge/` with what cannot be inferred quickly
   from the code. Cite `variants/<name>/<path>:<line>`. Put variant differences
   inline (`- **v1-lts:** uses GCC 7`) or in the variant's section of
   `knowledge/variants.md`.

5. **Specs through a change.** Specs are added with an OpenSpec change named
   `document-<capability>`, so they are reviewed like any other change:
   - Use `openspec-propose`; the proposal says this documents current
     behavior, with no code change, and which variants were checked.
   - Write requirements as the code behaves today, including odd behavior.
     Flag suspected bugs as open questions instead of "fixing" them in the spec.
   - Write each requirement once. When it applies only to some variants, add
     `Variants: <a>, <b>` after its SHALL sentence; when a variant behaves
     differently, add a scenario starting with a `Variants:` line.
   - The tasks are review tasks (confirm each requirement against code or
     tests), not implementation.
   - After the user approves, archive it with `openspec-archive-change` so the
     specs land in `openspec/specs/`.

6. **Report.** List what was captured, which variants were checked, confidence
   (read in code / confirmed by test / confirmed by running), and gaps worth a
   follow-up.

## Onboarding a new variant

When a variant was just added (`scripts/mop variant add`), skip steps 2 and 5
unless asked: compare it with the primary (step 3) across the documented areas
and record only its particularities in `knowledge/variants.md` (purpose, build
differences, missing or extra features, porting rules), plus `Variants:` marks
in specs through a `document-<variant>-differences` change if behavior differs.

## Guardrails

- Never invent behavior. If unsure, write it as an open question.
- Do not paste large code blocks into knowledge files; reference them.
- Keep one capability per spec; reuse existing capability names
  (`scripts/mop openspec list --specs`).
