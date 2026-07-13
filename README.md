# RepoReview

A small agent-driven architecture review workspace that turns a git repository's changes into
visual, clickable architecture diagrams. Point it at a repo and ask it to review
a pull request, a day of changes, or an in-development PR, and it produces a
self-contained web view showing which components each change touched and why.

It works in three ways:

- **Merged PRs** - a per-PR view of what already shipped.
- **Daily Repo Changes** - everything that merged on a given day.
- **Reviews by you** - a PR that's still in development, reviewed before it merges.

## Start

Clone or download the RepoReview repo and open it in Claude Code (the Claude
Desktop app works best).

Then just ask, in plain language, for the view you want. For example:

```text
Build last week's view of the repo https://github.com/org/repo
```

```text
Review PR https://github.com/org/repo/pull/123
```

```text
Build last day repo changes view
```

You can also run it as a morning routine - kick it off each day to have the
latest repo changes mapped and ready for you to review.

## Tools

Package the generated views into a portable, shareable zip:

```bash
bash tools/build-bundle.sh
```

The zip lands in `dist/` and can be opened directly in a browser, no server
needed.

## Contents

- `CLAUDE.md` - the instructions the agent follows to review changes and generate views.
- `theme.html` - the generic UI theme (wrapper, menu, diagram, dialogs).
- `resources/` - canonical architecture snapshots and dated review notes.
- `repo-day-view/` - generated date-level views (Daily Repo Changes).
- `repo-prs/` - generated PR-level views (Merged PRs).
- `repo-reviews/` - generated views for in-development PRs (Reviews by you).
- `tools/build-bundle.sh` - packages the workspace into a zip under `dist/`.
