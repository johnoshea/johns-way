---
name: implementing
description: How medium and full work gets built once its design or spec exists. One commit per task, git trailers as the progress record, resuming across sessions, and what to do when the spec turns out wrong. Consult when starting or resuming implementation.
---

# Implementing

Work in the main context. Follow the `tdd` skill for every change and apply the `design-rules` skill in every refactor step.

## Full scope: the spec's task list

Commit the spec before starting the first task. Work through the tasks in its Tasks section in order, making one commit per task. Never edit the spec to track progress; the commits are the progress record.

Add two trailers to each task commit so the SessionStart hook can track progress:

    Spec: docs/specs/<file>.md
    Task: <number>

## Medium scope: the chat design

Commit each coherent piece as soon as tests are green, without trailers. On a session check-in, if multiple commits remain, stop and ask with `AskUserQuestion` whether to stay at medium scope or upgrade to full. If a medium-scope task is interrupted before its final commit, start the next session by writing the chat design into a spec, committing it by path (as described in the `spec` skill's Gate section), and continuing at full scope.

## Every commit

- The commit check hook runs the dependency cooldown check and the project's check target. Fix any failure; never skip the check.
- If a code change leaves `README.md`, `CLAUDE.md`, `CONTEXT.md`, or an existing architecture document out of date, update it in the same commit. Add any new domain term to `CONTEXT.md` in the commit where it is first used (see the `domain-language` and `architecture-doc` skills).
- When a change reverses or replaces a choice, boundary, or interface in a finished spec, add a dated entry (what changed and why) to its Amendments section in the same commit. Judge against Approach and Alternatives considered, leaving Problem, Non-goals, and Tasks untouched as historical build records. Find candidate specs from `Spec` trailers in `git log` on touched files, falling back to `grep` in `docs/specs/`. Work that leaves spec decisions intact needs no entry.
- Commit straight to `main`. If work is too big for one releasable commit, put it behind a feature flag rather than on a long-lived branch.

## Resuming

The SessionStart hook prints any spec with unfinished tasks, its next task, and any uncommitted changes. Confirm the next task in one line and continue. Inspect uncommitted changes from a previous session rather than discarding them: work out which task they belong to, finish it, and commit.

## When the spec is wrong

Implementation may reveal that part of the spec is wrong. If the fix changes Problem, Non-goals, an interface in Approach, or an expensive-to-reverse choice, stop and ask with `AskUserQuestion`: state what is wrong and propose the amendment, then wait for approval. If only a task detail or code assumption is wrong (such as a helper name or task order), do not stop. In both cases, add a dated entry to Amendments explaining what changed and why, commit it by path (as in the `spec` skill's Gate section), and continue. Never alter a spec silently.

## Finishing

After the final task, run the `reviewing-own-work` skill, then follow the definition of done from `routing`.
