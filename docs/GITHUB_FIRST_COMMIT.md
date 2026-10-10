# First commit and GitHub Desktop

The repository root is now `D:\Games\Titanfall2`. There is no inner source folder.
Preparation creates no commit, remote, push or pull request.

## Review first

Read the root README, `.gitignore` and dependency lock. Only the five custom mods,
listed dependency overrides, docs/tools/tests/manifests/notices, normal launch flags
and optional launch helpers belong in Git. Game assets/binaries, other profiles,
the junction alias, saves/preferences, logs, caches, backups and tests outputs do not.
Choose a project license before an open-source release.

## GitHub Desktop

1. Sign in to your own account. In File → Options → Git, set your own author name
   and an email associated with that account; use its GitHub noreply email for privacy.
   Set the default branch to `main`. Leave commit co-authors empty.
2. For a fully graphical setup, choose File → New repository:
   **Name: Titanfall2**, **Local path: D:\Games**. The resulting local directory
   must be your existing `D:\Games\Titanfall2`, not a new inner folder.
   Leave Initialize README unchecked, Git ignore None and License None; the files
   are already prepared. The published GitHub name can be changed later.
3. Clicking Create repository creates an initial commit. Do this only when ready
   after reviewing the prepared source listing. Check History, author and included
   files. If source changes remain under Changes, review and commit them to main.
4. Click Publish repository, use your personal account and name the remote
   `titanfall2-solo-fd` (or your choice). Keep it private initially if desired.
5. Publish, then Repository → View on GitHub and review the files/author.

If you want GitHub Desktop to show every file before creating the first commit,
initialize an empty repository once in PowerShell instead:

```powershell
Set-Location 'D:\Games\Titanfall2'
git init -b main
git config --local user.name 'YOUR NAME'
git config --local user.email 'YOUR VERIFIED OR GITHUB NOREPLY EMAIL'
```

Then File → Add local repository → choose the game folder. Review Changes, enter
`Initial solo Frontier Defense source`, and click Commit to main when ready.
Initializing Git is not a commit. Do not add game/runtime files using force-add.

Official guides: [Desktop creation](https://docs.github.com/en/desktop/overview/creating-your-first-repository-using-github-desktop),
[author configuration](https://docs.github.com/en/desktop/configuring-and-customizing-github-desktop/configuring-git-for-github-desktop?platform=windows)
and [publishing](https://docs.github.com/en/desktop/adding-and-cloning-repositories/adding-an-existing-project-to-github-using-github-desktop).
