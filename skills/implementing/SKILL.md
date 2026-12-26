---
name: implementing
description: How medium and full work gets built once its design or spec exists. One commit per task, git trailers as the progress record, resuming across sessions, and what to do when the spec turns out wrong. Consult when starting or resuming implementation.
---

# Implementing

Work in the main context. Use the tdd skill for every change and the design-rules skill in every refactor step.

## Full scope: the spec's task list

The spec is committed before the first task. Work the tasks in its Tasks section in order. One task is one commit. Never edit the spec to track progress. The commits are the record.

Add two trailers to each task's commit. The SessionStart hook reads them to compute progress:

    Spec: docs/specs/<file>.md
    Task: <number>

## Medium scope: the chat design

Commit each coherent piece as soon as it is green, with no trailers. On the session check-in, if multiple commits remain, stop and ask with AskUserQuestion whether to continue as medium or upgrade to full. If a medium task is interrupted before its last commit, in the next session, write the chat design into a spec, commit it by path as in the spec skill's Gate section, and continue at full scope.

## Every commit

- The commit check hook runs the dependency cooldown and the project's check target. Fix a failing check. Never skip it.
- If README.md, CLAUDE.md, CONTEXT.md, or an existing architecture document is out of date after a code change, update it in the same commit. Add a new domain term to CONTEXT.md in the commit where it is first used. See the domain-language and architecture-doc skills.
- When a change reverses or replaces a choice, boundary, or interface in a finished spec, update its Amendments section in the same commit. Judge against Approach and Alternatives considered, leaving Problem, Non-goals, and Tasks as historical build records. Give the date, what changed, and why. Find candidate specs from Spec trailers in `git log` on the touched files, falling back to `grep` in `docs/specs/`. Work that changes no spec decision adds no entry.
- Commit straight to main. Put work too big for one releasable commit behind a feature flag, never on a long-lived branch.

## Resuming

The SessionStart hook prints any spec with unfinished tasks, its next task, and any uncommitted changes. Confirm the next task in one line and continue. Read uncommitted changes from a previous session, and never discard them. Work out which task they belong to, finish it, and commit.

## When the spec is wrong

During implementation, you may find that part of the spec is wrong. When the fix changes Problem, Non-goals, an interface in Approach, or an expensive-to-reverse choice, stop and ask with AskUserQuestion. State what is wrong and the proposed amendment, and wait for approval. When only a task detail or code assumption is wrong, such as a helper name or task order, do not stop. In both cases, add a dated entry to Amendments giving what changed and why, commit it by path as in the spec skill's Gate section, and continue. Never change the spec silently.

## Finishing

After the last task: the reviewing-own-work skill, then the definition of done from routing.
