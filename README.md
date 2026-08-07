# RepoReview

A small agent-driven architecture review workspace that turns a git repository's changes into
visual, clickable architecture diagrams. Point it at a repo and ask it to review
a merged pull request or an in-development PR, and it produces a
self-contained web view showing which components each change touched and why.

It works in two ways:

- **Merged PRs** - a per-PR view of what already shipped.
- **Reviews by you** - a PR that's still in development, reviewed before it merges.

## What it looks like

The current base architecture view shows the latest full map of system
components:

![Current base architecture view](docs/images/screenshot-1-base-architecture.png)

A merged-PR view keeps the whole architecture visible for context and highlights
what the PR touched - **yellow** for modified components, **green** for new ones:

![PR view diagram with highlighted components](docs/images/screenshot-2-pr-diagram.png)

Open any highlighted component to read a one-sentence summary of what the PR did
to it, plus each changed file with a one-line reason:

![PR view with a component detail popup](docs/images/screenshot-3-pr-details.png)

## Start

Clone or download the RepoReview repo and open it in Claude Code (the Claude
Desktop app works best).

Then just ask, in plain language, for the view you want. For example:

```text
Review PR https://github.com/org/repo/pull/123
```

```text
Show the architecture impact of merged PRs in https://github.com/org/repo
```

## Contents

- `CLAUDE.md` - the instructions the agent follows to review changes and generate views.
- `theme.html` - the generic UI theme (wrapper, menu, diagram, dialogs).
- `resources/` - canonical architecture snapshots and dated review notes.
- `repo-base/` - generated current base architecture view.
- `repo-prs/` - generated PR-level views (Merged PRs).
- `repo-reviews/` - generated views for in-development PRs (Reviews by you).
