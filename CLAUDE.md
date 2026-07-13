# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working in
this review workspace.

## Purpose

This workspace reviews one tracked git repository, maintains a reusable
architecture template, and generates static architecture-impact views for dates
and pull requests.

1. **Change review** - inspect new commits or PRs, summarize what changed and why.
2. **Architecture template** - maintain date-versioned canonical architecture
   files in `resources/` named `architecture-<YYYY-MM-DD>.html`.
3. **UI theme** - keep `theme.html` as the generic wrapper and diagram template.
4. **Per-day artifacts** - store detailed review output under `resources/<date>/`.
5. **Generated views** - render date and PR impact pages from the latest
   applicable canonical architecture file.

The viewer exposes three view modes; see "Review Modes" below for what each one
means and where its generated pages land.

---

## Install And Troubleshooting

First-time setup, `track-repo/` placement, git connection checks, default-branch
detection, and PR discovery troubleshooting live in the `install` skill at
[`.claude/skills/install/SKILL.md`](.claude/skills/install/SKILL.md). Use that
skill before review generation when the workspace is new or repository
discovery fails.

---

## Review Modes

The viewer has three view modes, selected by the switch in the left menu. Each
mode is a bucket of generated architecture-impact pages, all built on the current
base snapshot (see "Architecture Source Of Truth"):

1. **Mode 1 - Merged PRs** (`data-view="pr"`) - PRs already merged into the
   tracked repository. Generated into `repo-prs/`, listed under "Merged PRs" in
   `index.html`. The canonical record of what shipped.
2. **Mode 2 - Daily Repo Changes** (`data-view="day"`) - per-day aggregation of
   merged changes. Generated into `repo-day-view/`, listed under "Daily Repo
   Changes" in `by-date.html`.
3. **Mode 3 - Reviews by you** (`data-view="mine"`) - a PR the user asked to
   review that is **still in development and not yet merged** (not part of the
   repository history). Generated into `repo-reviews/`, listed under "Reviews by
   you" in `reviews.html`.

**Shared diagram contract (all modes).** Every generated page follows the
`theme.html` contract: the full architecture stays visible for context; affected
existing components use the yellow block and new components the green block; each
highlighted SVG group exposes accessible text
(`affected component` / `new component`); the diagram has pan and zoom controls,
and zoom scales the SVG itself so every block, edge, label, click target,
and keyboard target stays reactive as the graph grows or shrinks; pages are
self-contained HTML with inline CSS/JS. PRs touching only CI, docs, tooling, or
other non-architecture areas go in an "Other changes" section.

### Mode 1: Merged PRs

Merged PRs generated into `repo-prs/pr-<number>.html`:

```
repo-prs/
├── pr-123.html
├── pr-124.html
└── ...
```

Discover and inspect a merged PR (the install skill must have verified
`./track-repo/` first):

```bash
# Commit log for a PR branch or commit range
git -C ./track-repo log <base>..<head> --oneline

# Stat + files for a merge commit
git -C ./track-repo show <sha> --stat
git -C ./track-repo show <sha> -p --name-only

# Prefer the three-dot PR diff when mapping components
git -C ./track-repo diff <merge>^1...<merge>^2 --stat
git -C ./track-repo diff <merge>^1...<merge>^2 --name-only
```

Rules:
- Base snapshot per "Architecture Source Of Truth"; apply only that PR's overlays.
- Every highlighted block is clickable and opens a dialog with the component
  role, the linked PR header (`#<number> - <title>`, linking to the PR), one
  sentence describing the change for that component, and only that component's
  changed files.
- The component and file sentences, and the file-to-component assignment, follow
  [`pr_generation_rule.md`](rules/pr_generation_rule.md).
- A structural PR (service added/removed, data-flow or topology change) creates a
  new canonical snapshot for its merge date - see "Architecture Source Of Truth".

### Mode 2: Daily Repo Changes

Per-day overlays generated into `repo-day-view/<date>/architecture.html`, plus a
`base/` copy of the current base:

```
repo-day-view/
├── base/architecture.html          # generated from the latest snapshot
├── 2026-05-30/architecture.html    # overlay for that review date
├── 2026-05-31/architecture.html
└── ...
```

Find merged commits since the last check:

```bash
# Merge commits since a date
git -C ./track-repo log --oneline --merges --since="yesterday" --format="%h %s"

# All commits, including squash merges, since a date
git -C ./track-repo log --oneline --since="2026-05-29" --format="%h %ad %s" --date=short

# Files changed in a date range
git -C ./track-repo log --name-only --since="yesterday" --format=""

# Merge dates
git -C ./track-repo log --merges --first-parent <default-branch> --format="%ad" --date=short
```

Rules:
- One folder per review date: `repo-day-view/<YYYY-MM-DD>/architecture.html`.
- Base snapshot per "Architecture Source Of Truth"; apply only date overlays.
- When several PRs touch the same block on that date, add a count badge.
- Only create a date folder for a date that actually has reviewed changes.

### Mode 3: Reviews by you

A PR the user asked to review that is still in development and not yet merged
(not part of the repository history). Run the exact same per-PR process as Mode 1,
but the output lands in the "Reviews by you" bucket:

```
repo-reviews/
├── pr-620.html
├── pr-621.html
└── ...
```

- Run the same per-PR analysis and generation as Mode 1, following
  [`pr_generation_rule.md`](rules/pr_generation_rule.md); only the bucket differs.
- Discover the change from an explicit PR reference (PR number/URL, branch, or
  a provided diff), not from merge history. Use the open-PR diff, e.g.
  `git -C ./track-repo diff origin/<base>...<head>` or `gh pr diff <number>`.
- Select the base snapshot per "Architecture Source Of Truth" and apply only
  overlays on top of it.
- Do **not** create or modify canonical `resources/architecture-<date>.html`
  snapshots. The change is not merged, so it must never rewrite the canonical
  architecture - even a structural PR stays an overlay only until it merges.
- Write the generated page to `repo-reviews/pr-<number>.html` and list it under
  "Reviews by you" (`data-kind="mine"`) in the viewer.
- Keep raw review inputs under `resources/reviews/pr-<number>/` rather than in a
  dated merge folder.
- **Graduation:** when the PR later merges, re-run it as Mode 1 - generate/refresh
  `repo-prs/pr-<number>.html`, move the entry to the "Merged PRs" list, create the
  canonical snapshot then if it is structural, and drop the "Reviews by you" entry.

---

## `resources/` - Review Artifacts And Canonical Architecture

The `resources/` folder holds both the reusable architecture template and the
detailed output of each review.

```
resources/
├── architecture-2026-05-30.html  # canonical architecture snapshot for that date
├── architecture-2026-06-25.html  # newer snapshot after structural changes
├── 2026-05-30/
│   ├── summary.md          # plain-English summary of what changed and why
│   ├── commits.txt         # raw git log output for traceability
│   └── ...                 # optional diffs, notes, screenshots, etc.
└── 2026-05-29/
    └── ...
```

Rules:
- Architecture source files are date-versioned as
  `resources/architecture-<YYYY-MM-DD>.html`. See "Architecture Source Of
  Truth" below for which snapshot is the current base and how
  `repo-day-view/` and `repo-prs/` must use it.
- If a reviewed PR or merge adds a new component/service, removes one, or
  changes topology/data flow, create a new architecture snapshot for that review
  date and use it as the base for subsequent artifact and view generation.
- If a reviewed PR does not contain a structural architecture change, do not
  create a new architecture snapshot; generate overlays from the latest previous
  snapshot.
- Only create `resources/<date>/` folders for dates that actually have reviewed
  changes.
- Keep raw review inputs under the dated `resources/<date>/` folder (or
  `resources/reviews/pr-<number>/` for a Mode 3 review) and keep generated HTML
  under `repo-day-view/`, `repo-prs/`, or `repo-reviews/`.
- Find merge dates with:

  ```bash
  git -C ./track-repo log --merges --first-parent <default-branch> --format="%ad" --date=short
  ```

---

## Architecture Source Of Truth

The canonical architecture file is the latest
`resources/architecture-<YYYY-MM-DD>.html` file by date.

It should contain the clean, current, high-level architecture without PR or date
highlighting. It should show only major repo areas such as services, shared
libraries, data stores, contracts, delivery/deployment surfaces, and important
data flows.

Use the newest architecture snapshot whose date is less than or equal to the
review or PR date as the base for:
- `repo-day-view/base/architecture.html` - generated copy of the current base view.
- `repo-day-view/<date>/architecture.html` - generated date view with changed/new blocks.
- `repo-prs/pr-<number>.html` - generated PR view with changed/new blocks.

Rules:
- Create a new `resources/architecture-<YYYY-MM-DD>.html` only after a
  meaningful architecture change, such as a service added or removed, a
  data-flow change, a major shared library refactor, or a topology change.
- Build or refresh architecture snapshot files using `theme.html` as the visual
  source of truth. Replace the generic sample nodes, arrows, titles, and menu
  entries with tracked-repo data, but preserve the theme's wrapper, diagram
  structure, legend, pan/zoom controls, modal shape, spacing, and
  interaction patterns.
- Routine PRs should not rewrite the base architecture; they should generate
  overlays on top of it.
- Once a new architecture snapshot exists, every later artifact and view must
  use that snapshot until a newer structural change creates the next one.
- Generated pages must keep the full architecture visible for context, not only
  the changed blocks.
- Generated pages must remain self-contained HTML with inline CSS and JS.

---

## `theme.html` - Generic UI Template

`theme.html` is the reusable UI theme for a generic tracked repo. It shows the
expected wrapper and diagram style with neutral names such as `PR #111`,
`component1`, `component2`, `updatedComponent`, and `newComponent`.

Use it as the template for:
- `index.html` - keep the left menu, view switch, filter, current base item,
  and main window frame behavior.
- `by-date.html` - keep the same wrapper pattern while listing reviewed dates.
- `reviews.html` - keep the same wrapper pattern while listing in-development
  PRs reviewed by the user ("Reviews by you").
- `resources/architecture-<YYYY-MM-DD>.html` - use the diagram-page portion as
  the clean base architecture shape.
- `repo-day-view/<date>/architecture.html`, `repo-prs/pr-<number>.html`, and
  `repo-reviews/pr-<number>.html` - use the same diagram-page portion plus
  changed/new overlays and popups.

Rules:
- Keep `theme.html` generic. Do not put real tracked-repo names, PR numbers,
  dates, tickets, or architecture facts in it.
- Generated views may replace theme placeholders with real data, but should not
  drift from its interaction model: left menu, filter, the three view modes
  ("Merged PRs", "Daily Repo Changes", "Reviews by you"), current base
  architecture entry, scrollable and zoomable diagram, changed/new legend,
  arrowed edges, clickable blocks, and resizable dialogs.
- Use the theme's yellow block for affected existing components and green block
  for new components.
- If the generated UI needs a new behavior, update `theme.html` first, then
  regenerate the concrete views from that updated theme.

---

## Viewer And Static Bundle

The wrapper UI is a static iframe-based viewer, one page per view mode:

- `index.html` - Merged PRs viewer. The list starts with **Current base
  architecture** and then every merged PR. The base item loads
  `repo-day-view/base/architecture.html`; PR items load
  `repo-prs/pr-<number>.html`.
- `by-date.html` - Daily Repo Changes viewer. The list includes the base
  snapshot and each reviewed date. Date items load
  `repo-day-view/<date>/architecture.html`.
- `reviews.html` - Reviews by you viewer. The list includes the base snapshot
  and each in-development PR reviewed by the user. Review items load
  `repo-reviews/pr-<number>.html`.

All viewers use relative paths so they work opened directly from disk and
inside the static bundle.

When updating generator data, keep these outputs synchronized:
- Merged-PR list in `index.html`.
- Date list in `by-date.html`.
- Review list in `reviews.html`.
- Generated `repo-day-view/` pages.
- Generated `repo-prs/` pages.
- Generated `repo-reviews/` pages.
- Static zip bundle.

Build the bundle with:

```bash
bash tools/build-bundle.sh
```

The bundle should contain `index.html`, `by-date.html`, `reviews.html`,
`resources/`, `repo-day-view/`, `repo-prs/`, `repo-reviews/`, and `theme.html`
at the zip root.

---

## Output Links

After a view is built, always end the response with clickable links to what was
generated so the user can open it directly:

- Always link the viewer entry point, `index.html`, so the user can browse the
  full result. (For a Daily Repo Changes build, also link `by-date.html`; for a
  Reviews by you build, also link `reviews.html`.)
- When the user asked for a PR review, also link the specific PR page that was
  built - `repo-prs/pr-<number>.html` for a merged PR (Mode 1) or
  `repo-reviews/pr-<number>.html` for an in-development review (Mode 3) - so the
  user can jump straight to that PR's impact view.
- Use relative paths in the links, matching the viewer's own convention.

---

## Suggested Review Output

For each reviewed PR or merge, capture:

- PR number or commit SHA.
- Ticket or issue id, if present.
- Merge/open date.
- One sentence summary of what changed.
- One sentence summary of why it changed.
- Architecture components touched.
- Component-specific change sentences.
- Component-specific changed-file lists.
- Meaningful changed-file descriptions.
- Non-architecture changes that belong in "Other changes".

The component-specific change sentences and changed-file descriptions must
follow [`pr_generation_rule.md`](rules/pr_generation_rule.md).

---

## Change Log

> Keep this generic. Record review sessions and generated artifact updates, but
> avoid baking repo-specific architecture facts into this template. Put
> repo-specific details in `resources/<date>/summary.md` and in generated data.

<!-- Example entry format:
### YYYY-MM-DD
Reviewed `./track-repo` changes from <date/range>.

- Generated or updated `resources/<date>/summary.md`.
- Updated `theme.html` because <generic UI reason>.
- Added or updated `resources/architecture-<YYYY-MM-DD>.html` because
  <architecture reason>.
- Regenerated `repo-day-view/<date>/architecture.html`.
- Regenerated `repo-prs/pr-<number>.html`.
- Regenerated `repo-reviews/pr-<number>.html` for an in-development review.
- Rebuilt the static bundle.
-->
