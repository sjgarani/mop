# 0006. Installer creates instances

- Status: accepted
- Date: 2026-11-27

## Context

An instance (workspace for one managed project) needs the mop structure, but
not the material that only serves the template: its tests, ADRs, code of
conduct, MIT `LICENSE` as the project license, CI for REUSE and shellcheck.
GitHub's "Use this template" copies everything and cannot add the managed
project.

## Decision

`install.sh <target> --url <repo> [--branch] [--variant] [--name]` creates an
instance:

- copies an explicit allow-list of shared files (`SHARED` in `install.sh`);
- adds the files in `instance/`, filling `*.in` placeholders (project name,
  first variant, versions);
- strips `<!-- mop:template-only -->` blocks from `AGENTS.md`;
- initializes git, adds the first variant (default name `main`, default branch
  read from the remote) and installs the pinned OpenSpec;
- records the template version in `.mop/template` for future upgrades.

The target must be new or empty; on failure, the installer removes what it
created. Variants can be renamed later with `scripts/mop variant rename`.

## Consequences

- Instances are small and contain only what they use, with correct license
  notices for the MIT material they carry.
- New shared files must be added to the allow-list; the smoke test checks the
  generated instance (template-only files absent, links resolve).
- Upgrading an existing instance to a newer template is not automated yet;
  `.mop/template` records the starting point.
