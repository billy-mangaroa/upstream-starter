#!/usr/bin/env bash
# Upstream Starter — install Claude Code skills into ~/.claude/skills/
#
# Usage:
#   curl -fsSL https://raw.githubusercontent.com/billy-mangaroa/upstream-starter/master/install.sh | bash
#
# Or, if you cloned the repo and are running locally:
#   ./install.sh

set -euo pipefail

REPO="https://github.com/billy-mangaroa/upstream-starter.git"
SKILLS_DIR="${HOME}/.claude/skills"
SOURCE_DIR=""
CLEANUP_DIR=""

# Detect: are we running from a clone or via curl pipe?
if [ -d "$(dirname "${BASH_SOURCE[0]:-}" 2>/dev/null)/skills" ]; then
  # Local invocation — use the script's own directory
  SOURCE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
else
  # curl-pipe invocation — clone to a tempdir
  CLEANUP_DIR="$(mktemp -d)"
  echo "→ Cloning $REPO"
  git clone --depth 1 --quiet "$REPO" "$CLEANUP_DIR"
  SOURCE_DIR="$CLEANUP_DIR"
fi

if [ ! -d "$SOURCE_DIR/skills" ]; then
  echo "✗ No skills/ directory found. Aborting." >&2
  exit 1
fi

mkdir -p "$SKILLS_DIR"

installed=0
for skill in "$SOURCE_DIR/skills/"*/; do
  [ -d "$skill" ] || continue
  name="$(basename "$skill")"
  target="$SKILLS_DIR/$name"

  if [ -d "$target" ]; then
    echo "  ↻  $name (overwriting)"
    rm -rf "$target"
  else
    echo "  +  $name"
  fi
  cp -R "$skill" "$target"
  installed=$((installed + 1))
done

# Cleanup tempdir if we made one
if [ -n "$CLEANUP_DIR" ]; then
  rm -rf "$CLEANUP_DIR"
fi

echo ""
echo "✓ Installed $installed skill(s) into $SKILLS_DIR"
echo ""
echo "Next:"
echo "  1. Restart Claude Code (the CLI re-scans skills on startup)"
echo "  2. Try:  /morning-briefing"
echo "          /voice-to-tasks <path-to-audio>"
echo "          /replace-kill-audit"
echo ""
echo "Newsletter + build log: https://theupstream.ai"
echo "Stay human."
