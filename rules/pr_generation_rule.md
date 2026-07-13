# PR Generation Rule

This rule governs how per-component and per-file change content is written
for any generated PR-impact output (`repo-prs/pr-<number>.html`, and the
`resources/<date>/summary.md` a PR view is built from). `CLAUDE.md` links to
this file from every section that generates or documents that content -
update it there rather than duplicating these rules per section.

## Diagram-first framing

The components diagram is the centerpiece of the PR view. Reviewing a PR
means understanding, for each changed or new component, what the PR actually
did to it - not just restating the PR title. Build the diagram overlay from
that understanding, not the other way around.

## Component labels (UI/UX)

- Check every component label for length before rendering. When a component
  name is too long to fit its block, truncate it with an ellipsis (`…`) and
  expose the full name in a tooltip (the SVG group's `<title>`, and/or a
  `title`/`aria-label` attribute) so the complete name is still available on
  hover and to screen readers.
- This keeps long component names from overflowing or distorting the diagram
  blocks while preserving the full name for the user.

## Component-level change sentences

For every changed or new component touched by the PR, write one simple
sentence capturing the main idea of what the PR did to that component.

- Write it from understanding the component's actual change, not by
  copy-pasting the overall PR summary.
- Component descriptions must be specific. Do not reuse a generic PR summary
  for every changed component when the PR touched multiple areas.

## File-level change sentences

For each file in a component's changed-file list, inspect what that file's
change contributes to the component's change, and summarize it in one simple
sentence (what the file did within the component's overall change, or why it
needed to change).

- Skip per-file descriptions for rename-only, whitespace-only,
  alignment-only, or import-cleanup-only changes.

## Component-to-file assignment

- Component-specific changed-file lists must not repeat the entire PR file
  list. Store explicit component-to-file assignments in generator data when
  prefix mapping is ambiguous.
- Cross-cutting files such as specs, broad docs, lockfiles, and E2E tests
  should stay out of component popups unless they clearly belong to one
  architecture block.

## File links

- Every changed-file entry must link the filename to that file on GitHub,
  pinned to the PR's **head commit SHA** (not the branch name), e.g.
  `https://github.com/<org>/<repo>/blob/<head-commit-sha>/<path>`.
- Use the immutable commit SHA, never the branch: a branch-based link
  (`blob/<branch>/…`) breaks with a 404 once the PR merges and the head branch
  is deleted, and can silently point at different code after a force-push. The
  commit SHA always resolves and pins to exactly the reviewed state. Get it
  with `gh pr view <n> --json headRefOid`.
- Never leave a changed-file link as `#` or otherwise unlinked in generated
  output.
