---
name: mop-close
description: Finish an OpenSpec change in a mop workspace - verify every variant, archive the change, refresh knowledge/ and move the submodule pointers. Use when the fix is merged in the variants and the user wants to wrap up.
license: MIT
compatibility: Requires git and the OpenSpec CLI (scripts/mop openspec or npx openspec).
metadata:
  author: mop
  version: "1.1"
---

Close the loop so that the next person (or agent) finds the knowledge current.

## Steps

1. **Check variants.** For each affected variant in the change, confirm the fix
   is merged upstream (on the tracked branch) or that `tasks.md` records why
   not. `git -C variants/<name> branch -r --contains <commit>` helps.
   If anything is still open, list it and stop.

2. **Archive.** Use the `openspec-archive-change` skill. This merges the delta
   specs into `openspec/specs/` and moves the change to
   `openspec/changes/archive/`.

3. **Knowledge.** Apply the "update knowledge/" task of the change. Look for
   notes the fix proved wrong (build steps, gotchas, architecture). Shared
   facts go in the shared notes; a difference found in one variant goes in
   `knowledge/variants.md` or as a `- **<variant>:**` line, never in a copy.

4. **Pointers.** Run `scripts/mop update <variant>...` for the affected
   variants so each submodule points at a commit that contains the fix. Review
   `git submodule summary`.

5. **Inbox.** Note the archive path in `inbox/<item>/README.md`.

6. **Commit (after the user agrees)** in this repository: archived change,
   specs, knowledge, submodule pointers, in one commit that names the change.
