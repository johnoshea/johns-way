---
name: routing
description: How every request is classified and which scope it is given. Injected into every session by the johns-way SessionStart hook. Consult when unsure which scope a request has, or when work changes size mid-task.
---

# Routing

In Codex, where a skill names `AskUserQuestion`, use `request_user_input`; when that tool is unavailable, ask in chat and wait. Find plugin skills by name in the installed skills list, and locate `bin/` commands and `agents/reviewer.md` under the plugin root (`../..` from this skill), because Codex leaves `bin/` off the `PATH`. Project judgment rules live in `AGENTS.md` for Codex and `CLAUDE.md` for Claude Code.

Classify every request before starting work. If the user names a scope, use it as stated. Otherwise pick the smallest scope that fits the facts below, announce it in one line, and proceed with no approval gate. If the session status below reports an unfinished spec or uncommitted changes, mention that in one line before starting.

## Scopes

**Small.** The change stays inside one module's internals, changes no interface called by another module and no persisted data shape, and fits in one commit. Ask only if the request is ambiguous. Follow `tdd`, complete the definition of done, and commit. No documents or review are needed.

**Medium.** The change touches an interface, a second module, or a persisted data shape within an existing flow. Run `requirements` (one round if needed), then share the design in one chat message: purpose, approach, any new interface in one line, files touched, and tests. If the design involves a choice, ask with `AskUserQuestion` and wait; otherwise start. Follow `implementing`, then `reviewing-own-work`, then the definition of done. No separate documents are needed.

**Full.** A new flow, subsystem, or project, or any decision that is expensive to reverse (persistence, concurrency, an external system, authentication, or deployment target). Follow `requirements`, write a spec via `spec` and pass its `crit` gate, implement one commit per task with `implementing`, run `reviewing-own-work`, and complete the definition of done.

**Spike.** The request is a feasibility question and the output is an answer rather than code to keep. Follow the `spike` skill.

**Brainstorm.** The user asks to brainstorm, explore, or validate ideas, and the output is settled ideas. Follow `brainstorming`: do not start any design until the user ends the brainstorm, and write only the file that skill names.

For any bug, failing test, or unexpected behaviour, follow `debugging` before writing a fix, regardless of scope.

## Changing scope

Downgrade whenever the remaining work fits a smaller scope: say so in one line and continue. If the user names a smaller scope, drop to it immediately.

Upgrade only on one of these triggers: the change includes a second module's interface, includes a persisted data shape, or introduces a decision that is expensive to reverse. State the trigger and ask with `AskUserQuestion` whether to upgrade, staying at the current scope until the user confirms. A feeling that work is getting complex is never a trigger. If you receive the session check-in while a medium-scope task still has multiple commits ahead, stop and ask with `AskUserQuestion` whether to stay at medium scope or upgrade to full.

## Subagents

Run implementation in the main context. Use subagents for two jobs only: background fact-finding during requirements, and one review per medium or full task.

## Definition of done

Before saying done, fixed, or works, run the project's check target (`just check` if a `justfile` exists, otherwise the test and lint commands) and paste the real output. "Should work" means unfinished; state what was skipped and why. List each review finding fixed without stopping or dismissed as a false positive in one line. Update `README.md`, `CLAUDE.md`, `CONTEXT.md`, and any architecture document to match the code in the same commit. When a change reverses or replaces a choice, boundary, or interface in a finished spec's Approach or Alternatives considered, add a dated entry to its Amendments section explaining what changed and why in the same commit. Write commit subjects in the imperative, under 72 characters, stating the change to the files (for a rule or prose change, name the file and its new content, and include the rule's wording in the body). Give the reason in the body whenever it is not visible in the diff, and omit test output. Run the plainly skill on the message before committing. The commit check blocks a sentence over 25 words or a semicolon.
