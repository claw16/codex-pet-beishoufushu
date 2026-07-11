#!/usr/bin/env bash
set -euo pipefail

REPO_SLUG="claw16/codex-pet-beishoufushu"
REF="${BEISHOUFUSHU_REF:-main}"
BASE_URL="${BEISHOUFUSHU_BASE_URL:-https://raw.githubusercontent.com/${REPO_SLUG}/${REF}}"
BASE_URL="${BASE_URL%/}"
CODEX_ROOT="${CODEX_HOME:-${HOME}/.codex}"
TARGET="${CODEX_ROOT}/beishoufushu-dialogue"
PLIST="${HOME}/Library/LaunchAgents/com.codex.beishoufushu-dialogue.plist"
LABEL="com.codex.beishoufushu-dialogue"
UID_VALUE="$(id -u)"
TMP_DIR="$(mktemp -d "${TMPDIR:-/tmp}/beishoufushu-dialogue.XXXXXX")"

cleanup() { rm -rf "$TMP_DIR"; }
trap cleanup EXIT

download() {
  local url="$1" output="$2"
  if command -v curl >/dev/null 2>&1; then
    curl -fsSL --retry 3 --connect-timeout 15 "$url" -o "$output"
  elif command -v wget >/dev/null 2>&1; then
    wget -q --tries=3 --timeout=15 -O "$output" "$url"
  else
    echo "Error: curl or wget is required." >&2
    exit 1
  fi
}

if [[ "$(uname -s)" != "Darwin" ]]; then
  echo "Error: the dialogue card is available on macOS only." >&2
  exit 1
fi
if ! command -v swiftc >/dev/null 2>&1; then
  echo "Error: swiftc is required. Install Xcode Command Line Tools with: xcode-select --install" >&2
  exit 1
fi

download "$BASE_URL/dialogue-card/PetDialogue.swift" "$TMP_DIR/PetDialogue.swift"
download "$BASE_URL/dialogue-card/dialogue-quotes.json" "$TMP_DIR/dialogue-quotes.json"
swiftc "$TMP_DIR/PetDialogue.swift" -o "$TMP_DIR/beishoufushu-dialogue" -framework AppKit

mkdir -p "$TARGET" "$(dirname "$PLIST")"
install -m 0755 "$TMP_DIR/beishoufushu-dialogue" "$TARGET/beishoufushu-dialogue"
if [[ ! -f "$TARGET/dialogue-quotes.json" || "${BEISHOUFUSHU_RESET_QUOTES:-0}" == "1" ]]; then
  install -m 0644 "$TMP_DIR/dialogue-quotes.json" "$TARGET/dialogue-quotes.json"
fi

plutil -create xml1 "$PLIST"
plutil -insert Label -string "$LABEL" "$PLIST"
plutil -insert ProgramArguments -json '[]' "$PLIST"
plutil -insert ProgramArguments.0 -string "$TARGET/beishoufushu-dialogue" "$PLIST"
plutil -insert ProgramArguments.1 -string "--quotes" "$PLIST"
plutil -insert ProgramArguments.2 -string "$TARGET/dialogue-quotes.json" "$PLIST"
plutil -insert RunAtLoad -bool YES "$PLIST"
plutil -insert ProcessType -string Interactive "$PLIST"
plutil -lint "$PLIST" >/dev/null

launchctl bootout "gui/${UID_VALUE}/${LABEL}" 2>/dev/null || true
launchctl bootstrap "gui/${UID_VALUE}" "$PLIST"
launchctl kickstart -k "gui/${UID_VALUE}/${LABEL}"

echo "Installed the 背手负鼠 dialogue card."
echo "Edit quotes in: $TARGET/dialogue-quotes.json"
