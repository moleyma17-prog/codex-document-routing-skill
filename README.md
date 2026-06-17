# Codex Document Routing Skill

Native-first document routing for Codex, with MarkItDown available as an auxiliary fallback when extraction quality or structure preservation requires it.

## What This Repository Does

This repository packages a Codex plugin and skill that helps decide how to handle document inputs such as:

- PDF
- DOCX
- PPTX
- XLSX

Its policy is simple:

- prefer Codex native/default handling first
- use MarkItDown only when the user explicitly wants it, when Markdown conversion is the goal, or when structure and extraction quality require a fallback
- keep `raw` output separate from any `cleaned` helper output

## Who This Is For

This repository is designed for:

- Codex users who want safer document-routing behavior
- users who want a reusable local plugin
- beginners who need plain-language setup and GitHub publishing instructions

## Repository Layout

```text
.codex-plugin/   Plugin manifest
skills/          Main skill instructions
scripts/         Fallback helpers, tests, and environment checks
docs/            Install, troubleshooting, and publishing guides
examples/        Sample prompts
```

## Quick Start

1. Run the environment check:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\check-environment.ps1
```

2. Read the install guide:

`docs/install.md`

3. If you want to publish the project, read:

`docs/publish-to-github.md`

## Important Behavior

- Native/default handling stays the first choice.
- MarkItDown is a fallback tool, not the default route.
- Formula or glyph normalization is heuristic cleanup, not guaranteed semantic truth.
