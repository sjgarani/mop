---
name: mop-port
description: Port a fix from one variant of the managed project to the other affected variants (backport, forward-port, fork sync). Use after a fix is implemented in one variant, or when the user asks to backport or cherry-pick a change.
license: MIT
compatibility: Requires git.
metadata:
  author: mop
  version: "1.1"
---

Carry one OpenSpec change across variants under `variants/`.

**Input**: the change name (`openspec/changes/<name>/`) and the source variant.
If not given, infer from `scripts/mop status` and the change tasks, and confirm.

## Steps

1. **Plan.** Read the change (`proposal.md`, `design.md`, `tasks.md`) and the
   target's section in `knowledge/variants.md` (differences, porting rules). Confirm
   the list of target variants with the user if it differs from the proposal.

2. **Per target variant**, inside `variants/<target>/`:
   - Make sure the variant is checked out and clean (`git status`).
   - Create branch `mop/<change-name>` from the tracked branch.
   - If both variants share history, try
     `git cherry-pick -x <commit>...` (fetch the source commits first if they
     live in another repository: `git fetch ../<source> mop/<change-name>`).
   - If not, or on conflict, port by hand: reapply the intent, not the diff.
     Re-read the target code; names and structure may differ.
   - Port or adapt the regression test too.
   - Build and test as in `knowledge/development.md`, with the target's
     particularities from `knowledge/variants.md`.
   - Commit following that repository's conventions. Do not push without
     explicit approval.

3. **Record.** Tick the variant's tasks in `openspec/changes/<name>/tasks.md`.
   If a variant does not need the fix, or cannot take it, add a line saying
   why. If you learned something particular about the target (a difference
   or a porting rule), add it to its section in `knowledge/variants.md`.

4. **Report** per variant: ported cleanly / ported by hand / skipped (reason),
   test result, and branch name.

## Guardrails

- Never force-push and never rewrite the tracked branch.
- If a port changes behavior differently in the target variant, stop and
  update the change's delta specs with `openspec-update-change` first.
