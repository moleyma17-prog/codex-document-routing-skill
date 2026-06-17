# Install Guide

## 1. Check your environment

Open PowerShell in the repository folder and run:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\check-environment.ps1
```

If `git`, `python`, and the repository files are all present, you can continue. Missing `gh` is fine.

## 2. Decide whether you are only developing or also installing into Codex

There are two separate ideas:

- `development repository`: your editable project folder, such as `C:\Users\mrm31\Desktop\codex-document-routing-skill`
- `installed local plugin`: the copy that Codex discovers from your local plugins folder

## 3. Create the local plugin folder

If you want Codex to use this plugin locally, copy the repository to your plugins folder:

```powershell
New-Item -ItemType Directory -Path C:\Users\mrm31\plugins -Force | Out-Null
Copy-Item -LiteralPath C:\Users\mrm31\Desktop\codex-document-routing-skill -Destination C:\Users\mrm31\plugins\codex-document-routing-skill -Recurse -Force
```

## 4. Add the plugin to your personal marketplace file

Open this file:

`C:\Users\mrm31\.agents\plugins\marketplace.json`

Add a new entry inside the `plugins` array:

```json
{
  "name": "codex-document-routing-skill",
  "source": {
    "source": "local",
    "path": "./plugins/codex-document-routing-skill"
  },
  "policy": {
    "installation": "AVAILABLE",
    "authentication": "ON_INSTALL"
  },
  "category": "Productivity"
}
```

If you already have other plugins there, keep them and only add this new object.

## 5. Install the plugin in Codex

In a terminal, run:

```powershell
codex plugin add codex-document-routing-skill@personal
```

If Codex asks you to authenticate or confirm installation, follow the prompt.

## 6. Start a new Codex thread

After installation, start a new thread before testing the plugin. This is the safest way to make sure Codex picks up the new skill.
