#!/usr/bin/env bash
set -euo pipefail

REPO_SLUG="claw16/codex-pet-beishoufushu"
REF="${BEISHOUFUSHU_REF:-main}"
BASE_URL="${BEISHOUFUSHU_BASE_URL:-https://raw.githubusercontent.com/${REPO_SLUG}/${REF}}"
BASE_URL="${BASE_URL%/}"
CODEX_ROOT="${CODEX_HOME:-${HOME}/.codex}"
PETS_ROOT="${CODEX_ROOT}/pets"
TARGET="${PETS_ROOT}/beishoufushu"
STAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP="${PETS_ROOT}/beishoufushu.backup-${STAMP}"
TMP_DIR="$(mktemp -d "${TMPDIR:-/tmp}/beishoufushu.XXXXXX")"
BACKED_UP=0

cleanup() {
  rm -rf "$TMP_DIR"
}
trap cleanup EXIT

download() {
  local url="$1"
  local output="$2"
  if command -v curl >/dev/null 2>&1; then
    curl -fsSL --retry 3 --connect-timeout 15 "$url" -o "$output"
  elif command -v wget >/dev/null 2>&1; then
    wget -q --tries=3 --timeout=15 -O "$output" "$url"
  else
    echo "Error: curl or wget is required." >&2
    exit 1
  fi
}

sha256_file() {
  if command -v sha256sum >/dev/null 2>&1; then
    sha256sum "$1" | awk '{print $1}'
  elif command -v shasum >/dev/null 2>&1; then
    shasum -a 256 "$1" | awk '{print $1}'
  else
    echo "Error: sha256sum or shasum is required." >&2
    exit 1
  fi
}

mkdir -p "$TMP_DIR/pet"
download "$BASE_URL/pet/pet.json" "$TMP_DIR/pet/pet.json"
download "$BASE_URL/pet/spritesheet.webp" "$TMP_DIR/pet/spritesheet.webp"
download "$BASE_URL/checksums.txt" "$TMP_DIR/checksums.txt"

expected_json="$(awk '$2 == "pet/pet.json" {print $1}' "$TMP_DIR/checksums.txt")"
expected_sheet="$(awk '$2 == "pet/spritesheet.webp" {print $1}' "$TMP_DIR/checksums.txt")"
actual_json="$(sha256_file "$TMP_DIR/pet/pet.json")"
actual_sheet="$(sha256_file "$TMP_DIR/pet/spritesheet.webp")"

if [[ -z "$expected_json" || -z "$expected_sheet" || "$actual_json" != "$expected_json" || "$actual_sheet" != "$expected_sheet" ]]; then
  echo "Error: checksum verification failed; nothing was installed." >&2
  exit 1
fi

if ! grep -Eq '"spriteVersionNumber"[[:space:]]*:[[:space:]]*2([[:space:]]*[,}]|$)' "$TMP_DIR/pet/pet.json"; then
  echo "Error: downloaded manifest is not a Codex v2 pet." >&2
  exit 1
fi

mkdir -p "$PETS_ROOT"
if [[ -e "$TARGET" ]]; then
  if [[ -e "$BACKUP" ]]; then
    BACKUP="${BACKUP}-$$"
  fi
  mv "$TARGET" "$BACKUP"
  BACKED_UP=1
  echo "Backed up existing pet to: $BACKUP"
fi

if ! mkdir -p "$TARGET" || ! cp "$TMP_DIR/pet/pet.json" "$TMP_DIR/pet/spritesheet.webp" "$TARGET/"; then
  rm -rf "$TARGET"
  if [[ "$BACKED_UP" -eq 1 ]]; then
    mv "$BACKUP" "$TARGET"
  fi
  echo "Error: installation failed; the previous pet was restored." >&2
  exit 1
fi

chmod 0644 "$TARGET/pet.json" "$TARGET/spritesheet.webp" 2>/dev/null || true

echo
echo "Installed 背手负鼠 to: $TARGET"
echo "Fully quit Codex (Cmd+Q on macOS) and reopen it to load the update."
