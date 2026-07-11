# Codex Pet 背手负鼠 — Sharing Design

## Goal

Publish the validated Codex v2 pet as a new public GitHub repository with a brand-new, single-commit history. Friends can install it with one command on macOS, Linux, or Windows.

## Identity and package contract

The custom pet id is `beishoufushu` and its display name is `背手负鼠`. The repository carries the exact installed `pet.json` and `spritesheet.webp`. The manifest declares `spriteVersionNumber: 2`; the transparent atlas is 1536×2288 on an 8×11 grid of 192×208 cells.

## Installation design

`install.sh` and `install.ps1` download the package and checksum list, verify both files before touching the local Codex directory, back up an existing `beishoufushu` folder, then install under `${CODEX_HOME:-$HOME/.codex}/pets/beishoufushu`. Failure after backup restores the previous package.

## Validation and distribution

A Pillow-based validator checks manifest fields, dimensions, alpha, populated cells, and unused transparent cells. GitHub Actions tests the package and installers on Linux and Windows. The public repository uses a single initial commit on `main` and publishes a `v1.0.0` release under the MIT License.
