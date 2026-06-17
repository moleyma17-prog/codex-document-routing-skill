# Publish To GitHub

## Before you start

You already have `git` installed. You do **not** need `gh` for the basic workflow.

This guide uses the browser-first method because it is easier for beginners.

## 1. Open the repository folder

Your project folder is:

`C:\Users\mrm31\Desktop\codex-document-routing-skill`

## 2. Create a new empty GitHub repository in the browser

1. Sign in to GitHub.
2. Click `New repository`.
3. Repository name: `codex-document-routing-skill`
4. Choose Public or Private.
5. Do **not** add a README, `.gitignore`, or license there, because your local repository already has them.
6. Click `Create repository`.

After GitHub creates the repository, copy the HTTPS URL. It looks like:

```text
https://github.com/<your-name>/codex-document-routing-skill.git
```

## 3. Connect your local repository to GitHub

Open PowerShell and run:

```powershell
git -C "C:\Users\mrm31\Desktop\codex-document-routing-skill" branch -M main
git -C "C:\Users\mrm31\Desktop\codex-document-routing-skill" remote add origin https://github.com/<your-name>/codex-document-routing-skill.git
git -C "C:\Users\mrm31\Desktop\codex-document-routing-skill" push -u origin main
```

If `remote add origin` says the remote already exists, run:

```powershell
git -C "C:\Users\mrm31\Desktop\codex-document-routing-skill" remote set-url origin https://github.com/<your-name>/codex-document-routing-skill.git
git -C "C:\Users\mrm31\Desktop\codex-document-routing-skill" push -u origin main
```

## 4. Push later changes

Whenever you make new changes:

```powershell
git -C "C:\Users\mrm31\Desktop\codex-document-routing-skill" add .
git -C "C:\Users\mrm31\Desktop\codex-document-routing-skill" commit -m "Describe your change"
git -C "C:\Users\mrm31\Desktop\codex-document-routing-skill" push
```

## 5. Optional: install GitHub CLI later

If you want easier GitHub commands in the future:

```powershell
winget install --id GitHub.cli
gh auth login
```

This is optional. The browser-first method above is enough.
