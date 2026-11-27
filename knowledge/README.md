# knowledge/

Notes about the managed project that are **not behavior**. Behavior (what the
system does, requirements and scenarios) lives in `openspec/specs/`, and the
history of each fix lives in `openspec/changes/archive/`.

One knowledge base serves **all variants**. Write facts once; record a
variant's differences only where they exist.

| Path | Holds |
|---|---|
| `development.md` | Toolchain, build, test, run, conventions. |
| `architecture.md` | Map of the code base: modules, entry points, data flow, external systems. |
| `variants.md` | List of variants and **only** their particularities relative to the primary variant. `scripts/mop variant add` adds rows. |
| `glossary.md` | Domain terms, acronyms, names of hardware, customers, protocols. |
| `decisions/` | Decisions about the managed project worth keeping (ADR format, `NNNN-title.md`). |

## Writing rules

- Write what an agent or a new maintainer **cannot infer by reading the code**.
  Do not copy code or restate what a quick search finds.
- Describe the primary variant; mark deviations of other variants inline
  (`- **v1-lts:** ...`) or in `variants.md`. Never copy a whole note per variant.
- Cite code as `variants/<name>/<path>:<line>` and, when it matters, the commit.
- Keep facts current: when a fix proves a note wrong, fix the note in the same
  change.
- Prefer short files with clear headings; agents load them on demand.
