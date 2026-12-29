---
name: spike
description: Answering a feasibility question with throwaway code. Consult when the request is a question such as "can we", "is it possible", or "how hard would it be", and the output is an answer rather than code to keep.
---

# Spike

A spike answers a feasibility question. Never merge its code.

## Before starting

State in chat, in three lines: the question, the turn budget, and what evidence will answer it.

## During

Work on a throwaway branch (`git switch -c spike/<topic>`) or a worktree, with no tests, no review, and no design rules. Find the answer as cheaply as correctness allows, committing on the branch as often as is useful. You will delete the entire branch at the end.

## Ending

Finish with a one-paragraph written answer in chat covering what you tried, what you found, and your recommendation. If a spec exists, run `git switch main`, add the answer to its Alternatives considered or Open questions section, and commit the spec by path (as in the `spec` skill's Gate section).

Then delete the branch: `git switch main` and `git branch -D spike/<topic>`. Start any real implementation from `main`, test-first, as a new request through `routing`. You may read the spike before deleting it, but never merge or cherry-pick it.

If the budget runs out without an answer, report the spike as failed along with what you learned — that is still a useful result.
