---
name: install
description: Install and troubleshoot the RepoReview workspace for first-time setup. Use when preparing the workspace, creating track-repo when missing, asking for a repository URL when track-repo is empty, cloning the target repo, confirming the target is connected to git, or diagnosing whether pull requests can be discovered for the tracked repository.
---

# Install

## Overview

Use this skill when setting up the RepoReview workspace for the first time or when troubleshooting a broken setup. The generic project expects one tracked git repository at `track-repo/`.

## Install Workflow

1. Start at the RepoReview project root.
2. Confirm the project contains the generic review workspace files:
   - `CLAUDE.md`
   - `README.md`
   - `theme.html`
   - `tools/build-bundle.sh`
   - `resources/`
   - `repo-day-view/`
   - `repo-prs/`
3. Ensure the target repository directory exists:
   ```bash
   mkdir -p track-repo
   ```
4. Check whether `track-repo/` is empty:
   ```bash
   ls -la track-repo
   ```
   If it is empty, ask the user for the repository URL. After the user provides a URL, clone the repository into `track-repo/`:
   ```bash
   git clone <repo-url> track-repo
   ```
   If `track-repo/` is not empty and is not a git repository, stop and ask the user whether to move, replace, or manually inspect its contents. Do not delete user files.
5. Confirm `track-repo/` is a git checkout:
   ```bash
   git -C track-repo status --short --branch
   git -C track-repo log --oneline -20
   git -C track-repo log --oneline --merges -10
   ```
6. Confirm the tracked repository has a remote:
   ```bash
   git -C track-repo remote -v
   ```
7. Detect the default branch when review commands need one:
   ```bash
   git -C track-repo symbolic-ref --short refs/remotes/origin/HEAD
   ```
   If this is unavailable, infer the default from the remote provider or local branches. Replace `master` in review examples with the actual default branch.
8. If the repository cannot be cloned or is not connected to git, stop and report that PR discovery cannot work until `track-repo/` is a valid git repository.

## Troubleshooting

Run these checks in order and report the first concrete failure.

### Check `track-repo`

Verify the expected directory exists:
```bash
test -d track-repo
```

If it does not exist, create it:
```bash
mkdir -p track-repo
```

If `track-repo/` is empty, ask the user for the repository URL and then clone it:
```bash
git clone <repo-url> track-repo
```

If `track-repo/` is not empty but not a git repository, do not modify or delete it automatically. Report the contents are blocking install and ask the user whether to move, replace, or inspect them.

### Check Git Connection

Verify the directory is a git repository:
```bash
git -C track-repo rev-parse --is-inside-work-tree
git -C track-repo status --short --branch
```

Verify it has at least one remote:
```bash
git -C track-repo remote -v
```

If there is no remote, local commit review may still work, but PR discovery from a hosting provider will not work until a remote is configured.

Verify the default branch when commands mention `master`:
```bash
git -C track-repo symbolic-ref --short refs/remotes/origin/HEAD
git -C track-repo branch --show-current
```

### Check PR Discovery

Try local merge history first:
```bash
git -C track-repo log --oneline --merges -20
```

Try remote PR refs when the remote is GitHub-like:
```bash
git -C track-repo ls-remote origin "refs/pull/*/head"
```

If `gh` is available and authenticated, try:
```bash
gh repo view
gh pr list --state all --limit 20
```

If all PR checks fail, report what is still possible:
- Use local commits as commit-backed review items.
- Use merge commits if the repo history includes merged PR messages.
- Ask the user for the repository hosting provider or PR export if the repo is private or PR refs are unavailable.
