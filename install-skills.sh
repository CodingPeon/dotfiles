#!/usr/bin/env bash
# Link this repo's skills and plugin bundles into the agent harness stores.
# Claude's workflow plugin is installed from the marketplace instead - see README.
# Refuse to be sourced: set -e below would then apply to the caller's shell.
(return 0 2>/dev/null) && { echo "Run it, don't source it:  ./install-skills.sh" >&2; return 1; }

set -euo pipefail
repo="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

link() { # link <source-dir> <store>
  mkdir -p "$2"
  local l="$2/$(basename "$1")"
  if [ -e "$l" ] && [ ! -L "$l" ]; then
    echo "skip   $l (real directory, not ours)"; return
  fi
  ln -sfn "$1" "$l"; echo "link   $l"
}

# Goose reads whole bundles from ~/.agents/plugins
for p in "$repo"/ai/plugins/*/plugin.json; do
  [ -e "$p" ] || continue
  link "$(dirname "$p")" "$HOME/.agents/plugins"
done

# Standalone skills: the neutral store (Cursor) and Claude's own
for s in "$repo"/ai/skills/*/SKILL.md; do
  [ -e "$s" ] || continue
  link "$(dirname "$s")" "$HOME/.agents/skills"
  link "$(dirname "$s")" "$HOME/.claude/skills"
done

# Drop links that still point into this repo but no longer resolve
for store in "$HOME/.agents/plugins" "$HOME/.agents/skills" "$HOME/.claude/skills"; do
  for l in "$store"/*; do
    [ -L "$l" ] && [[ "$(readlink "$l")" == "$repo"/* ]] || continue
    [ -e "$l" ] || { rm "$l"; echo "prune  $l"; }
  done
done
