# Contributing to mop

Thanks for helping. This file is about changing **mop itself** (scripts, docs,
skills, CI). To use mop on your own project, see the [README](README.md).

## Ground rules

- Be kind: this project follows the [Code of Conduct](CODE_OF_CONDUCT.md).
- Open an issue before large changes so we can agree on the approach.
- Keep mop generic. No project-, company- or machine-specific content (paths,
  hostnames, internal tools, personal configs).

## Development setup

You need git, bash, Node.js >= 22.20 and, for linting, shellcheck. Or open the
repository in the provided dev container (`.devcontainer/`), which has all of
them.

```sh
npm ci
npm test          # smoke test of install.sh and scripts/mop in throwaway repos
npm run lint      # shellcheck
npm run validate  # openspec validate --all --strict
```

CI also runs [`reuse lint`](https://reuse.software/) for licensing metadata.

## Making a change

1. Branch from `main`.
2. Make the change; update docs and `tests/smoke.sh` when behavior changes.
   Files that instances need must be listed in `SHARED` in `install.sh`;
   instance-only files go in `instance/`.
3. New files are covered by the MIT annotation in `REUSE.toml`. Third-party
   files need their own annotation and an entry in `THIRD_PARTY_NOTICES.md`
   (see [docs/licensing.md](docs/licensing.md)).
4. Commit messages in English, imperative mood ("Add inbox list command").
5. Sign off every commit (`git commit -s`) to certify the
   [Developer Certificate of Origin](https://developercertificate.org/).
6. Open a pull request and fill in the template.

## OpenSpec upgrades

1. Bump `@fission-ai/openspec` in `package.json` and run `npm install`.
2. Regenerate skills: `OPENSPEC_TELEMETRY=0 npx openspec update`.
3. Review the diff of `.agents/skills/openspec*`, update the version in
   `THIRD_PARTY_NOTICES.md`, and run all checks.

## AI-assisted contributions

Welcome. You are responsible for what you submit: review it, test it, and make
sure it contains no code or text you are not allowed to contribute.

## License

By contributing you agree that your contribution is licensed under the
[MIT License](LICENSE).
