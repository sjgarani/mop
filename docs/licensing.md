# Licensing

Not legal advice. This page explains how licensing is organized in mop and what
to watch for when you use it with a real project.

## mop itself

- mop is MIT-licensed ([LICENSE](../LICENSE)).
- Every file has machine-readable licensing data via
  [`REUSE.toml`](../REUSE.toml), following the
  [REUSE Specification](https://reuse.software/). CI runs `reuse lint`.
- Third-party material and its notices: [THIRD_PARTY_NOTICES.md](../THIRD_PARTY_NOTICES.md).

| Material | License | Why it is here |
|---|---|---|
| mop scripts, docs, skills, templates | MIT | Authored in this repository |
| OpenSpec-generated skills and scaffolding | MIT, (c) 2025 FISSION AI INC | Output of `openspec init`, committed so agents work right after clone |
| `CODE_OF_CONDUCT.md` | CC BY-SA 4.0 | Contributor Covenant 3.0, adapted; share-alike applies to this file only |
| npm packages, GitHub Actions, container image | Their own | Fetched at install/run time, not redistributed |

### OpenSpec

OpenSpec is MIT-licensed. mop complies by:

1. Pinning it as a dev dependency (`package.json`, `package-lock.json`); the
   package is downloaded from npm, not vendored.
2. Keeping the files that `openspec init` generated with their original
   copyright and license (`REUSE.toml` annotations and
   `THIRD_PARTY_NOTICES.md`, which carries the full MIT notice).
3. Not editing generated skills; upgrades regenerate them with
   `openspec update`.
4. Using the name "OpenSpec" only to refer to the tool, with no implied
   endorsement.

OpenSpec collects anonymous usage statistics by default. mop turns it off for
its own calls (`scripts/mop openspec`, `.claude/settings.json`, dev container,
CI) with `OPENSPEC_TELEMETRY=0`. To turn it off for any other use, export
`OPENSPEC_TELEMETRY=0` or `DO_NOT_TRACK=1`.

### Adding or upgrading third-party material

- Prefer dependencies fetched by a package manager over copied files.
- Before adding one, check its license is compatible with MIT distribution.
  Permissive (MIT, BSD, ISC, Apache-2.0, BlueOak) is fine. Copyleft files
  committed here need care and maintainer review.
- If you copy or generate files from a third party, annotate them in
  `REUSE.toml`, add the license text with `reuse download <SPDX-ID>`, and list
  them in `THIRD_PARTY_NOTICES.md`.

## Public template, private instances

This repository is a **template**: it ships with no managed project. Real use
creates an *instance* with `install.sh`, which copies the files an instance
needs and adds the first variant.

An instance does not get mop's `LICENSE` file as its own license. It gets
`THIRD_PARTY_NOTICES.md` with the MIT notices of mop and OpenSpec,
`LICENSES/MIT.txt`, and a `REUSE.toml` listing the files that came from them,
which satisfies the MIT notice requirement. Everything the owner adds is
licensed as the owner decides.

An instance usually contains:

- submodule URLs and commit ids of the managed project;
- specs and notes **derived from** the managed project's code;
- possibly inbox artifacts (customer data, logs).

All three may be confidential even when the code is not. **Make the instance
private unless the managed project is open source and you are allowed to
publish all of it.**

## Managed projects (variants)

- A submodule is a pointer, so adding a project as a variant does not copy or
  relicense its code. The managed project keeps its own license.
- Specs and knowledge written about a proprietary project are usually
  confidential information of its owner. Keep them in the private instance.
- Patches made in `variants/<name>/` are contributions to that project and
  follow its license and contribution rules (CLA, DCO, commit sign-off).
- If the managed project is open source, your knowledge files in a public
  instance are your own work, but do not paste large chunks of its code into
  them; reference it instead.

## Inbox artifacts

Files dropped in `inbox/` can be under third-party copyright (datasheets,
standards, customer documents) or contain personal data. They are git-ignored
by default. Before tracking them in a private instance, confirm you are allowed
to store them, and remove personal data you do not need.

## AI-generated content

Agents write much of the content in an instance (specs, notes, patches). The
person who commits it is responsible for it: review it, make sure it does not
reproduce third-party code or text it should not, and follow the managed
project's policy on AI-assisted contributions.
