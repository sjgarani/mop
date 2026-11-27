#!/usr/bin/env bash
# SPDX-FileCopyrightText: 2026 The mop contributors
# SPDX-License-Identifier: MIT
#
# Smoke test for install.sh and scripts/mop. Builds a throwaway "upstream"
# repository with two branches and a "fork" in a separate repository, installs
# a workspace from this template and exercises the CLI in it.
# Uses no global or system git configuration and no network.

set -euo pipefail

SRC="$(cd "$(dirname "$0")/.." && pwd)"
WORK="$(mktemp -d)"
trap '[[ -n "${KEEP:-}" ]] || rm -rf "$WORK"' EXIT

# Hermetic git: ignore user/system config, fixed identity, allow file:// submodules.
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1
export GIT_AUTHOR_NAME=mop-test GIT_AUTHOR_EMAIL=mop-test@example.invalid
export GIT_COMMITTER_NAME=mop-test GIT_COMMITTER_EMAIL=mop-test@example.invalid
export GIT_CONFIG_COUNT=2
export GIT_CONFIG_KEY_0=protocol.file.allow GIT_CONFIG_VALUE_0=always
export GIT_CONFIG_KEY_1=init.defaultBranch GIT_CONFIG_VALUE_1=main

listed() { grep -qF "| \`$1\` |" knowledge/variants.md; }
pass() { printf 'ok   %s\n' "$*"; }
fail() { printf 'FAIL %s\n' "$*" >&2; exit 1; }

# Upstream product repository: main (default) + release/1.x.
UP="$WORK/upstream"
git init -q "$UP"
echo "v2" > "$UP/app.txt"
git -C "$UP" add app.txt && git -C "$UP" commit -qm "v2"
git -C "$UP" branch release/1.x
git -C "$UP" checkout -q release/1.x
echo "v1" > "$UP/app.txt"
git -C "$UP" commit -qam "v1"
git -C "$UP" checkout -q main

# A fork in a separate repository.
FORK="$WORK/fork"
git clone -q "$UP" "$FORK"
git -C "$FORK" checkout -q -b customer
echo "customer" > "$FORK/app.txt"
git -C "$FORK" commit -qam "customer tweak"

# ---------------------------------------------------------------- install.sh
INSTALL="$SRC/install.sh"

mkdir "$WORK/busy" && touch "$WORK/busy/file"
if "$INSTALL" "$WORK/busy" --url "$UP" --no-install >/dev/null 2>&1; then fail "non-empty target accepted"; fi
if "$INSTALL" "$WORK/x" --no-install >/dev/null 2>&1; then fail "missing --url accepted"; fi
if "$INSTALL" "$WORK/bad" --url "$WORK/nope" --no-install >/dev/null 2>&1; then fail "unreachable url accepted"; fi
[[ ! -e "$WORK/bad" ]] || fail "failed install not cleaned up"
pass "install rejects bad input and cleans up"

MOP="$WORK/Acme App"
"$INSTALL" "$MOP" --url "$UP" --no-install --commit >/dev/null 2>&1 || fail "install"
cd "$MOP"
M=scripts/mop

[[ "$(cat variants/main/app.txt)" == v2 ]] || fail "default variant 'main' on default branch"
[[ "$(git config -f .gitmodules --get submodule.main.branch)" == main ]] || fail "branch recorded"
listed main || fail "variant listed in knowledge/variants.md"
[[ "$($M variant primary)" == main ]] || fail "first variant is primary"
[[ ! -e knowledge/variants/main.md ]] || fail "per-variant knowledge note created"
[[ -z "$(git status --porcelain)" ]] || fail "initial commit incomplete"
grep -q '"name": "acme-app"' package.json || fail "package name slug"
grep -q '"name": "acme-app"' package-lock.json || fail "lockfile name"
grep -q '^# Acme App' README.md || fail "README project name"
grep -q 'Managed project: Acme App.' openspec/config.yaml || fail "openspec context"
grep -q 'template-only' AGENTS.md && fail "template-only block not stripped"
grep -q '{{' README.md THIRD_PARTY_NOTICES.md REUSE.toml package.json && fail "unfilled placeholder"
for f in tests install.sh instance CODE_OF_CONDUCT.md LICENSE docs/adr node_modules; do
  [[ ! -e "$f" ]] || fail "template-only file copied: $f"
done
[[ -L .claude/skills/mop-intake && -f .claude/skills/mop-intake/SKILL.md ]] || fail "skill symlinks"
[[ -f .agents/skills/openspec-propose/SKILL.md ]] || fail "OpenSpec skills"
# Relative links in Markdown must resolve inside the instance.
while IFS= read -r md; do
  dir="$(dirname "$md")"
  while IFS= read -r link; do
    [[ -e "$dir/$link" ]] || fail "broken link in $md: $link"
  done < <(grep -o '](\([^)#:]*\))' "$md" | sed 's/^](//; s/)$//' | grep -v '^$' || true)
done < <(git ls-files '*.md')
pass "install (default variant, filled templates, no template-only files, links ok)"

# Explicit variant name and branch.
"$INSTALL" "$WORK/lts" --url "$UP" --branch release/1.x --variant v1-lts --name "ACME LTS" --no-install >/dev/null 2>&1 ||
  fail "install with --variant"
[[ "$(cat "$WORK/lts/variants/v1-lts/app.txt")" == v1 ]] || fail "--variant/--branch"
pass "install --variant --branch --name"

# ------------------------------------------------------------- scripts/mop
grep -q "variant add" <<<"$($M help)" || fail "help"
pass "help"

$M variant add v1-lts "$UP" --branch release/1.x >/dev/null 2>&1
$M variant add customer "$FORK" --branch customer >/dev/null 2>&1
[[ "$(cat variants/v1-lts/app.txt)" == v1 ]] || fail "v1-lts checkout"
[[ "$(cat variants/customer/app.txt)" == customer ]] || fail "customer checkout"
listed v1-lts || fail "v1-lts listed"
listed customer || fail "customer listed"
[[ "$($M variant primary)" == main ]] || fail "primary unchanged by add"
pass "variant add (branches and separate repository, shared knowledge)"

if $M variant add main "$UP" 2>/dev/null; then fail "duplicate variant accepted"; fi
if $M variant add 'Bad Name' "$UP" 2>/dev/null; then fail "invalid name accepted"; fi
pass "variant add rejects duplicates and invalid names"

list="$($M variant list)"
for n in main v1-lts customer; do grep -q "^$n " <<<"$list" || fail "list $n"; done
grep -q 'release/1.x' <<<"$list" || fail "list branch"
grep -q '^main  *primary ' <<<"$list" || fail "list primary"
pass "variant list"

if $M variant primary nope 2>/dev/null; then fail "unknown primary accepted"; fi
$M variant primary v1-lts >/dev/null && [[ "$($M variant primary)" == v1-lts ]] || fail "set primary"
$M variant primary main >/dev/null
pass "variant primary"

# Knowledge and specs that mention variants with the mop markers.
printf -- '- **main:** builds with make\n' >> knowledge/development.md
mkdir -p openspec/specs/boot
cat > openspec/specs/boot/spec.md <<'SPEC'
# boot Specification

## Purpose
Device start-up sequence, from power-on to the ready state, and its error handling.

## Requirements

### Requirement: Watchdog
The system SHALL start the watchdog during boot.
Variants: v1-lts, main

#### Scenario: Watchdog armed
- **WHEN** the device boots
- **THEN** the watchdog is armed
SPEC
git add -A knowledge openspec

git commit -qm "add variants"

# Rename the default variant.
$M variant rename main v2 >/dev/null
[[ "$(cat variants/v2/app.txt)" == v2 && ! -e variants/main ]] || fail "rename folder"
listed v2 || fail "rename variants.md row"
if listed main; then fail "old row left in variants.md"; fi
grep -qx -- '- \*\*v2:\*\* builds with make' knowledge/development.md || fail "rename knowledge marker"
grep -qx 'Variants: v1-lts, v2' openspec/specs/boot/spec.md || fail "rename spec marker"
[[ "$($M variant primary)" == v2 ]] || fail "rename keeps primary"
grep -q "^v2 " <<<"$($M variant list)" || fail "rename list"
if $M variant rename v2 customer 2>/dev/null; then fail "rename onto existing variant accepted"; fi
if $M variant rename nope x 2>/dev/null; then fail "rename unknown variant accepted"; fi
git commit -qm "rename main to v2"
# The old name is free again.
$M variant add main "$FORK" --branch customer >/dev/null 2>&1 || fail "re-add renamed name"
[[ "$(cat variants/main/app.txt)" == customer ]] || fail "re-added variant content"
git commit -qm "re-add main"
pass "variant rename"

# Fresh clone: sync must check out the recorded commits.
git clone -q "$MOP" "$WORK/clone"
(
  cd "$WORK/clone"
  $M sync >/dev/null 2>&1
  [[ "$(cat variants/v1-lts/app.txt)" == v1 ]] || fail "sync v1-lts"
  [[ "$(cat variants/v2/app.txt)" == v2 ]] || fail "sync renamed variant"
  [[ "$(cat variants/main/app.txt)" == customer ]] || fail "sync re-added variant"
  if $M sync nope 2>/dev/null; then fail "sync unknown variant accepted"; fi
)
pass "sync"

# Upstream moves; update follows the tracked branch.
git -C "$UP" checkout -q release/1.x
echo "v1.1" > "$UP/app.txt"
git -C "$UP" commit -qam "v1.1"
git -C "$UP" checkout -q main
$M update v1-lts >/dev/null 2>&1
[[ "$(cat variants/v1-lts/app.txt)" == v1.1 ]] || fail "update v1-lts"
git diff --quiet -- variants/v1-lts && fail "pointer not changed after update"
[[ "$(cat variants/v2/app.txt)" == v2 ]] || fail "update touched other variant"
pass "update"

grep -q "v1-lts .*pointer changed" <<<"$($M status)" || fail "status pointer changed"
pass "status"

$M inbox new crash-on-boot >/dev/null
d="$(find inbox -mindepth 1 -maxdepth 1 -type d -name '*-crash-on-boot')"
[[ -f "$d/README.md" ]] || fail "inbox new"
grep -q crash-on-boot <<<"$($M inbox list)" || fail "inbox list"
touch "$d/dump.bin"
[[ -z "$(git status --porcelain -- inbox)" ]] || fail "inbox content not ignored"
pass "inbox (new, list, ignored by git)"

echo "All smoke tests passed."
