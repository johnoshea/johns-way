---
name: routing
description: How every request is classified and which scope it is given. Injected into every session by the johns-way SessionStart hook. Consult when unsure which scope a request has, or when work changes size mid-task.
---

# Routing

In Codex, where a skill names AskUserQuestion, use `request_user_input`. When that tool is unavailable, ask in chat and wait. Find plugin skills by name in the installed skills list. Find `bin/` commands and `agents/reviewer.md` under the plugin root, which is `../..` from this skill, because Codex leaves `bin/` off the PATH. The project's judgment rules are in AGENTS.md for Codex and in CLAUDE.md for Claude Code.

Classify every request before starting work. If the user names a scope, use it as stated. Otherwise pick the smallest scope that fits the facts below, announce it in one line, and proceed. The classification has no approval gate. If the session status below includes an unfinished spec or uncommitted changes, mention that in one line before starting.

## Scopes

**Small.** The change is inside one module's internals, with no change to an interface another module calls or to a persisted data shape, and fits in one commit. Ask only if the request is ambiguous. The tdd skill, the definition of done, commit. No documents, no review.

**Medium.** The change is to an interface, a second module, or a persisted shape, and the flow being changed already exists in the repo. The requirements skill, one round if needed. Give the design in one chat message: purpose, approach, any new interface in one line, files touched, tests. If the design includes a choice, ask it with AskUserQuestion and wait. Otherwise start. The implementing skill, then reviewing-own-work, then the definition of done. No documents.

**Full.** A new flow, subsystem, or project, or a decision that is expensive to reverse: persistence, concurrency, an external system, authentication, deployment target. The requirements skill, then the spec skill with its crit gate, then the implementing skill one commit per task, then reviewing-own-work, then the definition of done.

**Spike.** The request is a question and the output is an answer rather than code to keep. The spike skill.

**Brainstorm.** The user asks to brainstorm, explore, or validate ideas, and the output is settled ideas. The brainstorming skill. Start no design until the user ends the brainstorm, and write only the file that skill names.

Any bug, failing test, or unexpected behaviour: the debugging skill before any fix, at whichever scope the fix then has.

## Changing scope

Downgrade whenever the remaining work fits a smaller scope: say so in one line and continue. When the user names a smaller scope, drop to it at once.

Upgrade only on one of these triggers: the change includes a second module's interface; the change includes a persisted data shape; you find a decision that is expensive to reverse. State the trigger and ask with AskUserQuestion whether to step up. Keep the current scope until the user confirms. A feeling that the work is getting complex is never a trigger. When you receive the session check-in message, stop and ask with AskUserQuestion whether to continue as medium or upgrade to full only when medium implementation still has multiple commits ahead.

## Subagents

Run implementation in the main context. Use subagents for two jobs only: background fact-finding during requirements, and one review of each medium or full task.

## Definition of done

Before saying done, fixed, or works: run the project's check target, which is `just check` where a justfile exists and otherwise the test and lint commands, and paste the real output. "Should work" means unfinished. Say what was skipped and why. When review fixed agreed findings or dismissed a false positive, list each in one line. Update README.md, CLAUDE.md, CONTEXT.md, and any architecture document to match what the code now does, in the same commit as the code. When a change reverses or replaces a choice, boundary, or interface in a finished spec's Approach or Alternatives considered, update its Amendments section. Add a dated entry with what changed and why in the same commit as the code. Write the commit subject in the imperative, under 72 characters, as a statement of the change to the files. For a rule or prose change, name the file and its new content. Put the rule's own wording in the body. In the body, give the reason whenever it is not visible in the diff. Leave test evidence out of the message. Run the plainly skill on the message before committing. The commit check blocks a sentence over 25 words or a semicolon.
