# mop — Manage Old Project

A workspace template for maintaining an **existing** software project with AI
coding agents: small changes and bug fixes, done with a reviewed plan, across
every branch, fork or repository that carries the product, while the knowledge
about the project accumulates in [OpenSpec](https://github.com/Fission-AI/OpenSpec)
instead of being lost in chat history.

```text
mop instance (git repo)
├── variants/          managed project, one git submodule per variant
│   ├── main/          → github.com/acme/app        @ main
│   ├── v1-lts/        → github.com/acme/app        @ release/1.x
│   └── customer/      → git.example.org/cust/app   @ prod
├── inbox/             raw input: tickets, logs, dumps, screenshots (git-ignored)
├── openspec/          behavior specs + changes (proposal → specs → design → tasks)
├── knowledge/         shared notes (development, architecture, glossary, decisions)
│                      + variants.md: only what each variant does differently
├── .agents/skills/    OpenSpec skills + mop skills (intake, learn, port, close)
├── AGENTS.md          rules for any AI agent (CLAUDE.md imports it)
└── scripts/mop        helper CLI
```

This repository is the **template**: `install.sh` creates such a workspace
(an *instance*) anywhere you choose, for the project you choose.

## Why

Old projects are hard for agents (and people) because the knowledge is
implicit: why the code is the way it is, which branch ships to whom, how to
build the 2014 release line. mop gives that knowledge a home and a process:

- **Variants as submodules.** Each line of the product (branch, fork, separate
  repo) is a submodule under `variants/`. The recorded commits say which code
  the knowledge was checked against.
- **One knowledge base for all variants.** Variants differ little, so specs
  and notes are written once, for the primary variant, and only the
  particularities of the others are recorded (`Variants:` marks in specs,
  `knowledge/variants.md`).
- **OpenSpec as the knowledge store.** `openspec/specs/` describes how the
  system behaves; each fix is an OpenSpec change that is reviewed before code
  is written and merged into the specs when done. The archive is the history
  of decisions.
- **An inbox for artifacts.** Drop bug reports and logs in `inbox/`; agents
  triage them into changes and treat them as untrusted data.
- **Agent-neutral.** `AGENTS.md` plus skills in the open `SKILL.md` format work
  with Claude Code, Codex and other agents that read them. Nothing depends on
  a particular machine.

## Quick start

Requirements: git, bash, Node.js ≥ 22.20 — or the dev container
(`.devcontainer/`) / GitHub Codespaces.

### 1. Install a workspace for your project

Clone this template and run the installer with the target folder and the
repository of the project you will maintain:

```sh
git clone https://github.com/sjgarani/mop.git
mop/install.sh ~/work/acme-app --url https://github.com/acme/app.git
```

This creates `~/work/acme-app` as a new git repository with the mop structure,
adds the project as the first variant at `variants/main` (tracking the remote's
default branch) as the primary variant, lists it in `knowledge/variants.md`,
and installs the pinned
OpenSpec with `npm ci`. The template checkout is not modified and can be
reused for other projects.

| Option | Default | Meaning |
|---|---|---|
| `--url <url>` | required | Repository of the managed project |
| `--branch <b>` | remote default branch | Branch the first variant tracks |
| `--variant <name>` | `main` | Name of the first variant |
| `--name <name>` | target folder name | Project name used in README, `package.json`, OpenSpec context |
| `--no-install` | | Skip `npm ci` |
| `--commit` | | Create the initial commit (otherwise files are staged) |

```sh
# LTS line under its own name, initial commit included
mop/install.sh ~/work/acme-lts --url git@example.org:acme/app.git \
  --branch release/1.x --variant v1-lts --name "ACME App" --commit
```

The workspace gets only what it needs to run: template-only material (tests,
ADRs, this README, mop's CI) stays here, and `instance/` provides its own
README, CI, `package.json` and license notices.

**Push the workspace to a private repository** unless the managed project is
public — see [Licensing](#licensing).

### 2. Set up and grow

```sh
cd ~/work/acme-app
$EDITOR knowledge/development.md                   # build and test, shared by all variants
scripts/mop variant rename main v2                 # rename any time
scripts/mop variant add v1-lts https://github.com/acme/app.git --branch release/1.x
scripts/mop doctor
```

### 3. Teach the agent, then fix bugs

Ask your agent to run **mop-learn** on the most important area and review the
specs it proposes. Then:

```sh
scripts/mop inbox new crash-on-boot     # put the report and logs there
```

and ask: *"run mop-intake on inbox/2026-11-27-crash-on-boot"*.

## Workflow

| Step | Skill | Result |
|---|---|---|
| Triage an inbox item | `mop-intake` | OpenSpec change with proposal, delta specs, tasks per variant |
| Think it through (optional) | `openspec-explore` | Options, before committing to a plan |
| Review | you | Approve or amend the change |
| Implement | `openspec-apply-change` | Fix + regression test on branch `mop/<change>` in a variant |
| Port | `mop-port` | Same fix in the other affected variants |
| Close | `mop-close` | Change archived, specs and knowledge updated, submodule pointers moved |
| Document an area | `mop-learn` | Specs and notes for existing behavior |

Details: [docs/workflow.md](docs/workflow.md). Design decisions:
[docs/adr/](docs/adr/).

## CLI

```text
scripts/mop variant add <name> <url> [--branch <b>]   add a variant (submodule)
scripts/mop variant rename <old> <new>                rename a variant
scripts/mop variant primary [<name>]                  show/set the reference variant
scripts/mop variant list                              URL, branch, commit per variant
scripts/mop sync [<name>...]                          check out recorded commits
scripts/mop update [<name>...]                        move to tip of tracked branch
scripts/mop inbox new <slug> | list                   manage inbox items
scripts/mop status                                    variants + open OpenSpec changes
scripts/mop doctor                                    check tools and setup
scripts/mop openspec <args>                           run the pinned OpenSpec
```

## Licensing

- mop is [MIT](LICENSE). All files carry [REUSE](https://reuse.software/)
  metadata (`REUSE.toml`), checked in CI.
- OpenSpec (MIT, © FISSION AI INC) is a pinned dev dependency; the skills and
  scaffolding generated by `openspec init` keep its notice. See
  [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
- `CODE_OF_CONDUCT.md` is the Contributor Covenant 3.0 (CC BY-SA 4.0).
- Managed projects are referenced, not copied, and keep their own licenses.
  Specs, notes and artifacts about a proprietary project are confidential:
  **keep such instances private.**

Full explanation: [docs/licensing.md](docs/licensing.md). OpenSpec telemetry is
disabled for all calls mop makes.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md), [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md)
and [SECURITY.md](SECURITY.md).

mop is an independent project, not affiliated with Fission AI or OpenSpec.
