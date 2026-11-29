#!/usr/bin/env bash
set -euo pipefail

CLI_NAME="codebase-memory-cli"
FALLBACK_COMMAND="${HOME:-}/.local/bin/$CLI_NAME"

resolve_command() {
  local candidate="${CODEBASE_MEMORY_CLI_COMMAND:-}"
  if [[ -z "$candidate" ]]; then
    candidate="$(command -v "$CLI_NAME" 2>/dev/null || true)"
  fi
  if [[ -z "$candidate" ]]; then
    candidate="$FALLBACK_COMMAND"
  fi
  if [[ "$candidate" != */* ]]; then
    candidate="$(command -v "$candidate" 2>/dev/null || true)"
  fi
  [[ -n "$candidate" && -f "$candidate" && -x "$candidate" ]] || return 1
  printf '%s\n' "$candidate"
}

probe() {
  local command_path="$1"
  if command -v timeout >/dev/null 2>&1; then
    timeout 5 "$command_path" --version
  else
    "$command_path" --version
  fi
}

if command_path="$(resolve_command 2>/dev/null)" && version="$(probe "$command_path" 2>/dev/null)"; then
  echo "codebase-memory-cli available: $version"
  exit 0
fi

cat >&2 <<'EOF'
codebase-memory-cli is not installed, not executable, or its --version probe failed.
Install instructions: https://github.com/ngallodev/codebase-memory-cli
EOF
exit 1
