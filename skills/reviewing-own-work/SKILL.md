---
name: reviewing-own-work
description: The review at the end of every medium and full task, before the done claim. Dispatch one reviewer with fresh context, fix agreed in-design findings, and ask the user only when a finding needs a decision. Consult when the last task is committed.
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

## Triage

Sort every finding into one of three buckets, and never drop a finding silently:

- **Fix without stopping.** You agree, the fix stays inside the approved design and interfaces, and there is one clear fix. Make all such fixes, run the check target, and commit without a `Task:` trailer. Do not dispatch a second review.
- **Dismiss without stopping.** The reviewer misread the code, and you can prove it with a file and line or an existing test. Keep the finding for the final report with that proof.
- **Needs the user.** Any of these holds: the fix changes the approved design, an external interface, or scope. Several valid fixes exist and the trade-off matters. The finding shows the design itself is wrong. Or you disagree with the reviewer on a judgment call, such as module depth or whether an abstraction earns its keep.

When no finding needs the user, run the definition of done from routing and finish. In the final report, name each fixed finding in one line, and list any dismissed false positive with its file-and-line or test proof.

## Asking the user

Fix the agreed findings first, then ask only about the findings that need a decision. For each one, state what the user has to decide and give a recommendation. For a judgment disagreement, state the reviewer's view and yours in one line each before the recommendation.

- **One or two decisions:** ask with AskUserQuestion and wait. Apply the answers, commit, and run the definition of done from routing.
- **Three or more decisions:** write only those findings to `review-findings.md` in the session's scratchpad directory, or under `$TMPDIR`. Include the spec path or pasted design, the commit range, each finding with the decision needed and your recommendation, and the check target's output. Send a PushNotification when available, give the count of decisions in chat, then print this with the real path and stop:

    crit <path to review-findings.md>

In a crit round, if a comment asks a question, answer inside the file, reply to the comment, and run another crit round. Change no other file until a round ends with decisions only. Follow the user's comments where they conflict with the reviewer, fix what they ask for, commit, and run the definition of done.
