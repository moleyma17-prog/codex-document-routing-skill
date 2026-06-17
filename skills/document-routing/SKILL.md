---
name: document-routing
description: Use when working with PDF, DOCX, PPTX, or XLSX files and you need to decide whether Codex native handling is sufficient or whether a fallback such as MarkItDown, OCR, or Azure Content Understanding is warranted. Use this whenever document extraction quality, structure preservation, or fallback routing is part of the task.
---

# Document Routing

## Overview

Prefer Codex native/default handling first. Use fallback tooling only when there is a clear reason.

The point of this skill is not to force every document through one converter. The point is to route document work safely:

- native/default first when it is good enough
- MarkItDown when Markdown conversion or structure retention matters
- OCR when the document is scanned or image-heavy
- Azure Content Understanding when higher-fidelity structure is needed and the environment supports it

## When To Use

Use this skill for:

- PDF, DOCX, PPTX, and XLSX tasks
- extraction quality decisions
- Markdown conversion requests
- table, heading, formula, or layout preservation
- deciding whether to keep `raw` output only or also provide a `cleaned` helper output

Do not use this skill when:

- Codex native handling already gives the needed result
- the task is unrelated to document inputs

## Routing Rules

### Native/default first

Start with Codex native/default handling unless one of the fallback triggers below is already obvious.

### Use MarkItDown when any of these are true

- the user explicitly asks for MarkItDown
- converting to Markdown is the goal
- document structure matters
- native extraction is weak, garbled, empty, or incomplete

### Use OCR when any of these are true

- the document is scanned
- the document is image-heavy
- native/default handling and local text extraction are insufficient

### Use Azure Content Understanding when any of these are true

- higher-fidelity structure is needed
- multimodal extraction is needed
- the environment is configured and the user would benefit from richer extraction

## Truthfulness Rules

- Treat `raw` output as the source of truth.
- Treat `cleaned` output as a readability aid.
- If cleanup or normalization is applied, say so explicitly.
- Do not silently replace `raw` with `cleaned`.

## MarkItDown Commands

### Local conversion

```powershell
powershell -ExecutionPolicy Bypass -File "<repo-root>\scripts\invoke-markitdown.ps1" `
  -Mode local `
  -InputPath "<path-to-file>"
```

### OCR conversion

```powershell
powershell -ExecutionPolicy Bypass -File "<repo-root>\scripts\invoke-markitdown.ps1" `
  -Mode ocr `
  -InputPath "<path-to-file>" `
  -LlmClient "openai" `
  -LlmModel "gpt-4o"
```

### Azure Content Understanding

```powershell
$env:AZURE_CONTENT_UNDERSTANDING_ENDPOINT = "https://<resource>.cognitiveservices.azure.com/"
powershell -ExecutionPolicy Bypass -File "<repo-root>\scripts\invoke-markitdown.ps1" `
  -Mode azure-cu `
  -InputPath "<path-to-file>"
```

## Output Guidance

When a fallback is used, tell the user:

1. why the fallback was triggered
2. whether the result is `raw` or `cleaned`
3. whether the result should be treated as heuristic or authoritative

## Common Mistakes

- Forcing MarkItDown when native handling is already sufficient
- Presenting normalized text as though it were identical to the source document
- Forgetting to mention when OCR or Azure dependencies are missing
- Treating formula glyph cleanup as guaranteed semantic truth
