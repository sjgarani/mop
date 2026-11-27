#!/usr/bin/env bash
# SPDX-FileCopyrightText: 2026 The mop contributors
# SPDX-License-Identifier: MIT
#
# Create a mop workspace (an "instance") for an existing project.
#
#   git clone https://github.com/sjgarani/mop.git
#   mop/install.sh ~/work/acme-app --url https://example.com/acme/app.git
#
# Run with --help for all options.

set -euo pipefail

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
NAME_RE='^[a-z0-9][a-z0-9._-]*$'
DEFAULT_VARIANT="main"

# Files and folders copied as-is from the template into every instance.
SHARED=(
  .agents
  .claude/skills
  .claude/settings.json
  .devcontainer
  .github/dependabot.yml
  .editorconfig
  .gitattributes
  .gitignore
  .nvmrc
  AGENTS.md
  CLAUDE.md
  LICENSES/MIT.txt
  docs/workflow.md
  inbox/.gitignore
  inbox/README.md
  inbox/_template.md
  knowledge
  openspec
  package-lock.json
  scripts/mop
  variants/README.md
)

die() { printf 'install: %s\n' "$*" >&2; exit 1; }
info() { printf '%s\n' "$*"; }

usage() {
  cat <<'EOF'
Usage: install.sh <target-dir> --url <repository-url> [options]

Creates a mop workspace in <target-dir> (new or empty folder) for the project
at <repository-url>, which becomes the first variant (a git submodule).

Options:
  --url <url>         Repository of the managed project (required).
  --branch <branch>   Branch the variant tracks (default: the remote's default branch).
  --variant <name>    Variant name (default: main). Rename later with
                      scripts/mop variant rename <old> <new>.
  --name <name>       Project name shown in docs (default: target folder name).
  --no-install        Skip npm ci (install the pinned OpenSpec later).
  --commit            Create the initial commit in the new repository.
  -h, --help          Show this help.

Examples:
  install.sh ../acme-app --url https://github.com/acme/app.git
  install.sh ~/work/acme --url git@example.org:acme/app.git --branch release/1.x \
             --variant v1-lts --name "ACME App"
EOF
}

TARGET="" URL="" BRANCH="" VARIANT="" PROJECT_NAME="" NPM_INSTALL=1 COMMIT=0
while [[ $# -gt 0 ]]; do
  case "$1" in
    --url) URL="${2:-}"; shift 2 || die "--url needs a value" ;;
    --branch) BRANCH="${2:-}"; shift 2 || die "--branch needs a value" ;;
    --variant) VARIANT="${2:-}"; shift 2 || die "--variant needs a value" ;;
    --name) PROJECT_NAME="${2:-}"; shift 2 || die "--name needs a value" ;;
    --no-install) NPM_INSTALL=0; shift ;;
    --commit) COMMIT=1; shift ;;
    -h|--help) usage; exit 0 ;;
    -*) die "unknown option '$1' (see --help)" ;;
    *) [[ -z "$TARGET" ]] || die "only one target directory allowed"; TARGET="$1"; shift ;;
  esac
done

[[ -n "$TARGET" ]] || { usage >&2; exit 2; }
[[ -n "$URL" ]] || die "--url is required"
VARIANT="${VARIANT:-$DEFAULT_VARIANT}"
[[ "$VARIANT" =~ $NAME_RE ]] || die "invalid variant name '$VARIANT' (lowercase letters, digits, '.', '_' or '-')"
command -v git >/dev/null || die "git is required"

for f in "${SHARED[@]}" instance; do
  [[ -e "$SRC/$f" || -L "$SRC/$f" ]] || die "template file missing: $f (run install.sh from a mop checkout)"
done

# Target: must be new or empty. Clean up on failure only what we created.
CREATED_DIR=0
if [[ -e "$TARGET" ]]; then
  [[ -d "$TARGET" ]] || die "$TARGET exists and is not a directory"
  [[ -z "$(ls -A "$TARGET")" ]] || die "$TARGET is not empty"
else
  mkdir -p "$TARGET"
  CREATED_DIR=1
fi
TARGET="$(cd "$TARGET" && pwd)"

cleanup() {
  local rc=$?
  if [[ $rc -ne 0 ]]; then
    if [[ $CREATED_DIR -eq 1 ]]; then
      rm -rf -- "$TARGET"
    else
      find "$TARGET" -mindepth 1 -maxdepth 1 -exec rm -rf -- {} +
    fi
    printf 'install: failed; %s was cleaned up\n' "$TARGET" >&2
  fi
}
trap cleanup EXIT
case "$TARGET/" in "$SRC/"*) die "target must be outside the template checkout" ;; esac

PROJECT_NAME="${PROJECT_NAME:-$(basename "$TARGET")}"
PROJECT_SLUG="$(printf '%s' "$PROJECT_NAME" | tr '[:upper:]' '[:lower:]' | sed -E 's/[^a-z0-9._-]+/-/g; s/^[-._]+//; s/-+$//')"
PROJECT_SLUG="${PROJECT_SLUG:-workspace}"
MOP_VERSION="$(sed -n 's/^  "version": "\(.*\)",$/\1/p' "$SRC/package.json" | head -n1)"
OPENSPEC_VERSION="$(sed -n 's/.*"@fission-ai\/openspec": "\(.*\)".*/\1/p' "$SRC/package.json" | head -n1)"
MOP_COMMIT="$(git -C "$SRC" rev-parse --short HEAD 2>/dev/null || echo unknown)"
[[ -n "$MOP_VERSION" && -n "$OPENSPEC_VERSION" ]] || die "cannot read versions from $SRC/package.json"

info "Creating mop workspace for '$PROJECT_NAME' in $TARGET"

# 1. Shared files (tar keeps the skill symlinks). Inside a git checkout only
#    tracked or not-ignored files are copied, so local junk stays behind.
if git -C "$SRC" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  (cd "$SRC" && git ls-files -z --cached --others --exclude-standard -- "${SHARED[@]}" |
     while IFS= read -r -d '' f; do [[ -e "$f" || -L "$f" ]] && printf '%s\0' "$f"; done |
     tar --null -T - -cf -) | tar -xf - -C "$TARGET"
else
  (cd "$SRC" && tar --exclude=node_modules -cf - "${SHARED[@]}") | tar -xf - -C "$TARGET"
fi

# 2. Instance-only files; *.in files get their placeholders filled in.
fill() {
  PROJECT_NAME="$PROJECT_NAME" PROJECT_SLUG="$PROJECT_SLUG" VARIANT="$VARIANT" URL="$URL" \
  BRANCH="$BRANCH_SHOWN" MOP_VERSION="$MOP_VERSION" OPENSPEC_VERSION="$OPENSPEC_VERSION" \
    awk '{
      n = split("PROJECT_NAME PROJECT_SLUG VARIANT URL BRANCH MOP_VERSION OPENSPEC_VERSION", keys, " ")
      for (i = 1; i <= n; i++) {
        token = "{{" keys[i] "}}"
        while ((p = index($0, token)) > 0)
          $0 = substr($0, 1, p - 1) ENVIRON[keys[i]] substr($0, p + length(token))
      }
      print
    }' "$1"
}

if [[ -z "$BRANCH" ]]; then
  BRANCH="$(git ls-remote --symref -- "$URL" HEAD 2>/dev/null |
            awk '$1 == "ref:" { sub("^refs/heads/", "", $2); print $2; exit }')"
  [[ -n "$BRANCH" ]] || die "cannot reach $URL or read its default branch; check the URL and access, or pass --branch"
fi
BRANCH_SHOWN="$BRANCH"

(cd "$SRC/instance" && find . -type f ! -path ./README.md) | while read -r f; do
  f="${f#./}"
  mkdir -p "$TARGET/$(dirname "$f")"
  if [[ "$f" == *.in ]]; then
    fill "$SRC/instance/$f" > "$TARGET/${f%.in}"
  else
    cp "$SRC/instance/$f" "$TARGET/$f"
  fi
done

# 3. Strip template-only blocks from agent instructions.
awk '/<!-- mop:template-only -->/ { skip = 1; next }
     /<!-- \/mop:template-only -->/ { skip = 0; next }
     !skip' "$TARGET/AGENTS.md" > "$TARGET/AGENTS.md.tmp"
mv "$TARGET/AGENTS.md.tmp" "$TARGET/AGENTS.md"

# 4. Project name in the OpenSpec context; lockfile name follows package.json.
PROJECT_NAME="$PROJECT_NAME" awk '
  { print }
  /^context: \|$/ && !done { print "  Managed project: " ENVIRON["PROJECT_NAME"] "."; done = 1 }
' "$TARGET/openspec/config.yaml" > "$TARGET/openspec/config.yaml.tmp"
mv "$TARGET/openspec/config.yaml.tmp" "$TARGET/openspec/config.yaml"
SLUG="$PROJECT_SLUG" awk '
  !done && /^  "name": "mop",$/ { sub(/"mop"/, "\"" ENVIRON["SLUG"] "\""); }
  /^  "packages": \{$/ { inpk = 1 }
  inpk && /^      "name": "mop",$/ && !done { sub(/"mop"/, "\"" ENVIRON["SLUG"] "\""); done = 1 }
  { print }
' "$TARGET/package-lock.json" > "$TARGET/package-lock.json.tmp"
mv "$TARGET/package-lock.json.tmp" "$TARGET/package-lock.json"

mkdir -p "$TARGET/.mop"
cat > "$TARGET/.mop/template" <<EOF
# Template this workspace was created from. Used for future upgrades.
version=$MOP_VERSION
commit=$MOP_COMMIT
created=$(date +%Y-%m-%d)
EOF

# 5. Git repository and first variant.
git -C "$TARGET" init -q
git -C "$TARGET" symbolic-ref HEAD refs/heads/main
(cd "$TARGET" && scripts/mop variant add "$VARIANT" "$URL" --branch "$BRANCH")

# 6. Pinned OpenSpec.
if [[ $NPM_INSTALL -eq 1 ]]; then
  if command -v npm >/dev/null; then
    (cd "$TARGET" && OPENSPEC_TELEMETRY=0 npm ci --no-fund --no-audit) ||
      info "warn npm ci failed; run it later in $TARGET"
  else
    info "warn npm not found; install Node.js >= 22.20 and run npm ci in $TARGET"
  fi
fi

git -C "$TARGET" add -A
if [[ $COMMIT -eq 1 ]]; then
  git -C "$TARGET" commit -q -m "Initialize mop workspace for $PROJECT_NAME" \
    -m "Created from mop $MOP_VERSION ($MOP_COMMIT). First variant: $VARIANT ($BRANCH)." ||
    info "warn commit failed (git user.name/user.email set?); files are staged"
fi

trap - EXIT
cat <<EOF

Done. Workspace: $TARGET
  Primary variant '$VARIANT' -> $URL ($BRANCH) at variants/$VARIANT

Next steps:
  cd $TARGET
  \$EDITOR knowledge/development.md          # build and test, shared by all variants
  scripts/mop doctor
EOF
[[ $COMMIT -eq 1 ]] || info "  git commit -m \"Initialize mop workspace\"   # files are staged"
cat <<EOF
  git remote add origin <private-repository-url> && git push -u origin main

Rename the variant any time: scripts/mop variant rename $VARIANT <new-name>
EOF
