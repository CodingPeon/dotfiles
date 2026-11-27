#!/usr/bin/env bash
# Cursor workspaceOpen hook: load this repo's plugin bundles in place.
# Registered in ~/.cursor/hooks.json; Cursor reads pluginPaths from stdout.
set -euo pipefail
ai="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

paths=()
for p in "$ai"/plugins/*/plugin.json; do
  [ -e "$p" ] || continue
  paths+=("\"$(dirname "$p")\"")
done

printf '{"pluginPaths":[%s]}\n' "$(IFS=,; echo "${paths[*]}")"
