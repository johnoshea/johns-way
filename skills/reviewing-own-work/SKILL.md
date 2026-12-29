---
name: reviewing-own-work
description: The review at the end of every medium and full task, before the done claim. Dispatch one reviewer with fresh context, fix agreed in-design findings, and ask the user only when a finding needs a decision. Consult when the last task is committed.
---

# Reviewing own work

Run one review per task, after the final commit and before saying done.

## Dispatch

Dispatch the `johns-way:reviewer` agent once, giving it:

- the spec's path (or, for medium scope, the full pasted chat design)
- the base commit: the commit before the first task commit, so `git log <base>..HEAD` and `git diff <base>..HEAD` cover the whole change
- the project's check target

The reviewer has fresh context deliberately. Do not summarise the change for it — pass the spec and commit range and let it read them directly.

In Codex, start a fresh subagent with the instructions from `../../agents/reviewer.md` relative to this skill (omitting the YAML frontmatter, which is for Claude Code). If Codex has no subagents, ask the user to run the review in a new thread. Never claim you ran a fresh-context review in the same thread as the implementation.

## Triage

Sort every finding into one of three buckets, and never drop a finding silently:

- **Fix without stopping.** You agree, the fix stays inside the approved design and interfaces, and there is one clear fix. Make all such fixes, run the check target, and commit without a `Task:` trailer. Do not dispatch a second review.
- **Dismiss without stopping.** The reviewer misread the code and you can prove it with a file and line or an existing test. Keep the finding and that proof for the final report.
- **Needs the user.** Any of these applies: the fix changes the approved design, an interface, or scope; several valid fixes exist with real trade-offs; the finding shows the design itself is wrong; or you disagree with the reviewer on a judgment call such as module depth or whether an abstraction earns its keep.

If no finding needs the user, complete the definition of done from `routing` and finish. In the final report, list each fixed finding in one line, along with any dismissed false positive and its file-and-line or test proof.

## Asking the user

Fix the agreed findings first, then ask only about findings that need a decision. For each one, state what the user needs to decide and give a recommendation. For a judgment disagreement, summarise the reviewer's view and yours in one line each before giving your recommendation.

- **One or two decisions:** ask with `AskUserQuestion` and wait. Apply the answers, commit, and complete the definition of done from `routing`.
- **Three or more decisions:** write only those findings to `review-findings.md` in the session's scratchpad directory (or under `$TMPDIR`), including the spec path or pasted design, commit range, each finding with its decision and recommendation, and the output of the check target. Send a `PushNotification` when available, state the number of decisions in chat, print this with the real path, and stop:

    crit <path to review-findings.md>

In a `crit` round, if a comment asks a question, answer it inside the file, reply to the comment, and run another `crit` round. Do not change any other files until a round ends with no open questions. Follow the user's comments where they conflict with the reviewer, make the requested fixes, commit, and complete the definition of done.
