---
name: prs-and-commits
description: House conventions for commits, branches, and pull requests. Consult before any git commit, branch creation, or PR — including via the gh CLI.
---

# PRs and commits

## Commits
- Format: `[TODO: e.g. conventional commits]`. Imperative subject, 72 characters or fewer.
- Add a body only when the diff does not explain itself.
- Never commit until the `canon-tdd` definition of done passes.

## Branches
- Naming: `[TODO: scheme]`

## Pull requests
- Create with: `[TODO: gh pr create flags — draft? base branch?]`
- Description: what changed and why in 2–4 sentences; test evidence (which tests were added first, red → green); and breaking changes, if any.
- Link the issue.
- If the diff exceeds roughly 400 lines, propose splitting it before opening the PR.
