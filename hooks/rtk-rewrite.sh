#!/usr/bin/env bash
set -euo pipefail

# Cursor beforeShellExecution hook that rewrites commands through RTK.
# Delegates all rewrite logic to `rtk rewrite` (single source of truth).

command="$1"

if ! command -v rtk &>/dev/null; then
  echo "$command"
  exit 0
fi

rewritten=$(rtk rewrite "$command" 2>/dev/null) || rewritten="$command"

if [ -z "$rewritten" ]; then
  rewritten="$command"
fi

echo "$rewritten"
