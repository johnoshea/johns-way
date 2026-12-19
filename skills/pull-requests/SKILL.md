---
name: pull-requests
description: Creating pull requests with gh. Consult before opening or updating a pull request, and when work on a repository that uses pull requests is ready to share.
---

# Pull requests

Before a pull request is opened, the commit check has passed on every commit and you have run the reviewing-own-work skill.

## Description

Write the description for a reviewer who was not in the session:

1. What changed and why, in a few sentences, with the why first.
2. Alternatives rejected, one line each, when there were any.
3. How to verify: the command to run, and what to look at by hand if anything.
4. Breaking changes, if any.

Link the issue with a closing keyword when the pull request contains all the work for it. Leave test evidence out of the description. The checks show it.

## Size

For a diff above roughly 400 changed lines, propose a split before you open the pull request. One pull request per concern.

## Mechanics

Run the plainly skill on the description. Then `gh pr create` with the description as the body. Draft when the work is not ready for review. Follow the repository's branch naming and merge conventions. To learn them, read a recent merged pull request before you open the first one. Never force-push a branch someone else has commits on.
