---
name: pull-requests
description: Creating pull requests with gh. Consult before opening or updating a pull request, and when work on a repository that uses pull requests is ready to share.
---

# Pull requests

Before opening a pull request, ensure every commit passed the commit check and you have run the `reviewing-own-work` skill.

## Description

Write the description for a reviewer who was not in the session:

1. What changed and why in a few sentences, leading with why.
2. Alternatives rejected, one line each, if any.
3. How to verify: the command to run, and anything to check manually.
4. Breaking changes, if any.

Link the issue with a closing keyword if the pull request completes all of its work. Leave test output out of the description; CI checks show it.

## Size

If the diff exceeds roughly 400 changed lines, propose splitting it before opening the pull request — one pull request per concern.

## Mechanics

Run the plainly skill on the description. Then `gh pr create` with the description as the body. Open it as a draft if the work is not ready for review. Follow the repository's branch-naming and merge conventions (read a recent merged pull request before opening your first one). Never force-push to a branch that contains someone else's commits.
