#!/usr/bin/env python3
"""Validate the packaged Codex v2 pet."""

from __future__ import annotations

import json
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
PET_DIR = ROOT / "pet"
MANIFEST = PET_DIR / "pet.json"
SPRITESHEET = PET_DIR / "spritesheet.webp"
CELL_WIDTH = 192
CELL_HEIGHT = 208
EXPECTED_SIZE = (1536, 2288)


def fail(message: str) -> None:
    raise SystemExit(f"validation failed: {message}")


def main() -> None:
    data = json.loads(MANIFEST.read_text(encoding="utf-8"))
    expected_manifest = {
        "id": "beishoufushu",
        "displayName": "背手负鼠",
        "spriteVersionNumber": 2,
        "spritesheetPath": "spritesheet.webp",
    }
    for key, expected in expected_manifest.items():
        if data.get(key) != expected:
            fail(f"pet.json {key!r} is {data.get(key)!r}, expected {expected!r}")

    with Image.open(SPRITESHEET) as opened:
        image = opened.convert("RGBA")
    if image.size != EXPECTED_SIZE:
        fail(f"spritesheet size is {image.size}, expected {EXPECTED_SIZE}")

    # Row 0 includes six idle frames plus the v2 neutral fallback in column 6.
    used_counts = [7, 8, 8, 4, 5, 8, 6, 6, 6, 8, 8]
    for row, used_count in enumerate(used_counts):
        for column in range(8):
            cell = image.crop(
                (
                    column * CELL_WIDTH,
                    row * CELL_HEIGHT,
                    (column + 1) * CELL_WIDTH,
                    (row + 1) * CELL_HEIGHT,
                )
            )
            visible = cell.getchannel("A").getbbox() is not None
            expected_visible = column < used_count
            if visible != expected_visible:
                fail(
                    f"row {row} column {column} visible={visible}, "
                    f"expected {expected_visible}"
                )

    alpha = image.getchannel("A")
    if alpha.getextrema() != (0, 255):
        fail(f"alpha extrema are {alpha.getextrema()}, expected transparent and opaque pixels")

    print("ok: Codex v2 pet package is valid (1536x2288, 8x11, transparent)")


if __name__ == "__main__":
    main()
