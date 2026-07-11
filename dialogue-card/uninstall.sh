#!/usr/bin/env bash
set -euo pipefail

if [[ "$(uname -s)" != "Darwin" ]]; then
  echo "Error: the dialogue card is available on macOS only." >&2
  exit 1
fi

CODEX_ROOT="${CODEX_HOME:-${HOME}/.codex}"
TARGET="${CODEX_ROOT}/beishoufushu-dialogue"
PLIST="${HOME}/Library/LaunchAgents/com.codex.beishoufushu-dialogue.plist"
LABEL="com.codex.beishoufushu-dialogue"
UID_VALUE="$(id -u)"

launchctl bootout "gui/${UID_VALUE}/${LABEL}" 2>/dev/null || true
rm -f "$PLIST"
rm -rf "$TARGET"

echo "Uninstalled the 背手负鼠 dialogue card."
