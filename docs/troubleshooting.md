# Troubleshooting

## `gh` is not installed

This is not a blocker.

You can still:

- create repositories in the GitHub website
- use `git remote add origin ...`
- push with normal `git push`

Install later if you want:

```powershell
winget install --id GitHub.cli
gh auth login
```

## `markitdown` is not found

Try one of these:

1. Install MarkItDown so `markitdown` or `markitdown.exe` is available on `PATH`
2. Set a custom path before running the scripts:

```powershell
$env:MARKITDOWN_EXE = "C:\full\path\to\markitdown.exe"
```

## PowerShell output looks garbled

Use the provided wrapper instead of raw shell redirection:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\markitdown-safe.ps1 .\file.pdf
```

If you redirect to a file, prefer the repository scripts instead of direct raw `markitdown` calls.

## OCR does not work

OCR mode is optional. Check:

- `OPENAI_API_KEY`
- `MARKITDOWN_LLM_CLIENT`
- `MARKITDOWN_LLM_MODEL`

If these are missing, local conversion can still work for machine-readable files.

## Azure Content Understanding does not work

Make sure this environment variable exists:

```powershell
$env:AZURE_CONTENT_UNDERSTANDING_ENDPOINT = "https://<resource>.cognitiveservices.azure.com/"
```

If it is missing, Azure CU mode will not run.

## Codex does not see the plugin

Check all of these:

1. the plugin copy exists under `C:\Users\mrm31\plugins\codex-document-routing-skill`
2. `C:\Users\mrm31\.agents\plugins\marketplace.json` contains the plugin entry
3. you ran:

```powershell
codex plugin add codex-document-routing-skill@personal
```

4. you started a new Codex thread after installation
