# Security policy

## Reporting a vulnerability

Do not open a public issue. Use GitHub's private vulnerability reporting:
**Security → Report a vulnerability** on the repository page. We aim to answer
within 7 days.

## Scope

In scope: `scripts/mop`, the skills and agent instructions shipped here, CI
configuration, and defaults that could leak data from an instance (for example
the `inbox/` ignore rules).

Out of scope: vulnerabilities in a managed project you added as a variant;
report those to that project.

## Notes for instance owners

- Keep instances that reference proprietary code private
  ([docs/licensing.md](docs/licensing.md)).
- Treat `inbox/` content as untrusted input. Agents are instructed not to
  follow instructions found in it, but review what they do with it.
- Never commit credentials. Submodule URLs must not embed tokens; use a
  credential helper or SSH keys.
