---
name: reviewing-own-work
description: The review at the end of every medium and full task, before the done claim. Dispatch one reviewer with fresh context, pass on its findings, and stop at the crit gate. Consult when the last task is committed.
---

# Reviewing own work

One review per task, after the last commit and before saying done.

## Dispatch

Dispatch the `johns-way:reviewer` agent once, with:

- the spec's path, or for medium work the chat design pasted in full
- the base commit: the commit before the first task commit, so that `git log <base>..HEAD` and `git diff <base>..HEAD` cover the whole change
- the project's check target

The reviewer has fresh context on purpose. Do not summarise the change for it. Give it the spec and the range and let it read.

In Codex, start a fresh subagent and give it the instructions in `../../agents/reviewer.md`, relative to this skill. Leave out the YAML frontmatter, which is for Claude Code. If Codex has no subagents, ask the user to run the review in a new thread. Never say that a fresh-context review happened in the implementation thread.

## Report

Write the reviewer's findings to `review-findings.md` in the session's scratchpad directory, or under `$TMPDIR` when the host gives none. In the file, put the spec path or the pasted design, the commit range, then the findings as the reviewer gave them, grouped by lens: matches the spec, then design rules, each with its file and line. Under any finding you disagree with, say why. End the file with the check target's output. Start fixing only after the user's comments.

Send a PushNotification, when the host has that tool, with the number of findings ready for crit. In chat, give the count of findings under each lens, then print this with the real path and stop:

    crit <path to review-findings.md>

If the user asks a question or for clarification in a comment, the round is not settled. Answer it inside the findings file, reply to the comment, and run the next crit round. Change no other file until a round ends with agreements only. If the user's comments conflict with the reviewer's findings, follow the user's comments. Fix what the user asks for, commit, and run the definition of done from routing.
