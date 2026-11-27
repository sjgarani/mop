# Workflow

How a mop instance is used day to day. Agents follow the same flow through
`AGENTS.md` and the skills in `.agents/skills/`.

## 1. Install and set up variants

Create the workspace from the template (see the template's README):

```sh
mop/install.sh ~/work/acme-app --url https://example.com/acme/app.git
```

The project becomes the variant `main`, the **primary variant**. A **variant** is any line of the
managed project that gets fixes on its own:

| Situation | Example |
|---|---|
| Release branches of one repository | `main`, `release/1.x`, `release/2.x` |
| A fork with customer changes | `git.example.org/customer/app` @ `prod` |
| A separate repository sharing code or behavior | firmware for board A and board B |

```sh
scripts/mop variant rename main v2       # give the first variant a meaningful name
scripts/mop variant add v1-lts https://example.com/acme/app.git --branch release/1.x
git commit -m "Add variant v1-lts"
```

### One knowledge base, variant particularities

Variants differ little, so there is **one** knowledge base. Specs and notes
describe the primary variant (`scripts/mop variant primary [<name>]` shows or
changes it) and are never copied per variant. Only differences are recorded:

| Where | How |
|---|---|
| Spec requirement or scenario | Line `Variants: v1-lts, customer` after the SHALL sentence or before WHEN; a differing variant gets its own scenario marked that way |
| Note in `knowledge/` | Line `- **v1-lts:** uses GCC 7` where the difference applies |
| `knowledge/variants.md` | Table of variants (rows added by `variant add`) and a section per variant with its larger particularities |

Fill in `knowledge/development.md` (build and test) first: agents need it to
verify fixes. After adding a variant, ask the agent to run `mop-learn` to
onboard it: it compares the variant with the primary and records only the
differences.

`variant rename` moves the folder and updates these markers (`variants.md`,
`- **name:**` lines, `Variants:` lines), changes the primary if needed, and
lists other mentions of the old name for you or the agent to review. The
submodule's internal git name in `.gitmodules` stays the same on purpose: git
uses it as a stable identity, so other clones reuse their checkout after
`git pull && scripts/mop sync`.

Useful git settings for an instance (per clone, not committed):

```sh
git config submodule.recurse true     # pull/checkout also update submodules
git config diff.submodule log         # readable submodule diffs
git config status.submoduleSummary true
```

## 2. Capture knowledge (mop-learn)

Before the first fix in an area, ask the agent to document it:

> run mop-learn on "configuration import" using variant v2

The agent writes notes in `knowledge/` and proposes an OpenSpec change
`document-config-import` with specs for current behavior. You review it; on
approval it is archived into `openspec/specs/`. Repeat area by area; do not try
to document everything up front.

## 3. Intake (mop-intake)

```sh
scripts/mop inbox new import-crash
# copy the ticket text, logs and sample file into inbox/<date>-import-crash/
```

> run mop-intake on inbox/2026-11-27-import-crash

The agent reads the item (as data), finds the affected variants, checks specs
and past fixes, locates the cause and creates an OpenSpec change
(`fix-import-crash`) with proposal, delta specs and tasks grouped by variant.
It stops for your review.

## 4. Implement (openspec-apply-change)

After you approve the plan:

> apply fix-import-crash on v2

Inside `variants/v2/` the agent creates branch `mop/fix-import-crash`, writes a
failing regression test, fixes the code, runs build and tests, and commits
following that repository's conventions. Pushing and opening the merge request
upstream need your explicit approval.

## 5. Port (mop-port)

> port fix-import-crash to v1-lts

Cherry-pick when history is shared, manual port otherwise. Each variant's
result (clean / manual / skipped and why) is recorded in the change's tasks.

## 6. Close (mop-close)

When the fix is merged upstream in every affected variant:

> close fix-import-crash

The change is archived (delta specs merged into `openspec/specs/`), knowledge
notes are corrected, submodule pointers move to commits containing the fix, and
everything is committed together in the instance.

## Where knowledge lives

| Question | Look in |
|---|---|
| How does feature X behave? Does it differ per variant? | `openspec/specs/` |
| Why was it changed, when, for which ticket? | `openspec/changes/archive/` |
| What is in flight? | `openspec/changes/`, `scripts/mop status` |
| How do I build or test? | `knowledge/development.md` |
| What is special about variant Y? | `knowledge/variants.md` |
| Where is X in the code? | `knowledge/architecture.md` |
| What does this acronym mean? | `knowledge/glossary.md` |
| Why is the project built this way? | `knowledge/decisions/` |

## Upgrading the variants

`scripts/mop update [<name>]` moves variants to the tip of their tracked
branches. Review `git submodule summary`; if upstream changed behavior covered
by specs, run `mop-learn` on that area before committing the new pointers.

## Notes

- **Windows**: skills in `.claude/skills/` are symlinks. Enable symlinks
  (`git config --global core.symlinks true` with Developer Mode) or use WSL or
  the dev container.
- **Private variants in CI**: CI does not check out submodules. If you add jobs
  that need them, provide read-only credentials (deploy key or token) as
  secrets.
- **More OpenSpec workflows**: the instance uses OpenSpec's `core` profile.
  `npx openspec config profile` then `npx openspec update` adds verify,
  onboard, bulk archive and others.
