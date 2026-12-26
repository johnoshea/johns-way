---
name: spec
description: Writing the one-page spec for full work after requirements are gathered, including the pushback pass and the crit gate. Consult at the spec step of full-scope work, or when the user asks for a spec or design document.
---

# Spec

One file at `docs/specs/YYYY-MM-DD-<topic>.md`, one page unless the approach needs more. No code in it.

## Sections, in order

1. **Problem.** One paragraph: who hits it, what triggers it, what they do today, and how they will tell it is fixed. It contains the purpose agreed in requirements.
2. **Non-goals.** What is out of scope for this change.
3. **Approach.** Components and data. Which parts are core, taking data and returning data, and which are shell, performing effects. For each component, one line with what a caller gives it and gets back. That is its interface, judged for depth here, before any code exists. Apply the design-rules skill.
4. **Alternatives considered.** Rejected options and why. This is the decision record. There are no ADRs.
5. **Open questions.** Carried from requirements. An open question stays open until the user closes it.
6. **Tasks.** A numbered list in build order. Each task is one commit, with a one-line title and the tests added in that commit. A task line starts with its number and a period. The SessionStart hook counts those lines to report progress.
7. **Amendments.** Empty at first. Dated entries, each with what changed and why, added during implementation or after completion. After completion, add an entry only when work reverses or replaces a choice, boundary, or interface in Approach or Alternatives considered. When a new spec supersedes a finished one, add a dated `Superseded by docs/specs/<new>.md` entry in the commit that replaces it. Leave Problem, Non-goals, and Tasks untouched.

Use the terms in CONTEXT.md. Add any new term used in the spec to CONTEXT.md in the same commit. See the domain-language skill.

## Two designs

Before writing Approach, sketch two approaches that differ in where the interfaces fall. Compare them on the design rules: which has the deeper modules, which needs fewer special cases, which is easier to delete. Write the winner as Approach and the loser into Alternatives considered with the reason. If neither design is better on the design rules, the choice is the user's: ask with AskUserQuestion and wait.

## Pushback

Before presenting the draft, read it as an adversary and check for:

- Contradictions between sections.
- Ambiguity an implementer would have to guess at.
- Scope: anything here that is a separate change. Any component or task not needed for the Problem paragraph. Anything implied by the problem but missing from the approach.
- Feasibility against the actual code. Read the files changed by the approach.
- Tasks that are more than one commit's worth, or whose tests are not stated.

Fix contradictions, ambiguity, code mismatches, and oversized or untested tasks directly in the draft before committing it. Ask the user with AskUserQuestion only when pushback uncovers a genuine scope or product choice, and wait before opening the gate.

## Gate

Commit the spec by path, so that a change already staged stays out of the commit. `git add` a new spec first, because `git commit -- <path>` accepts only tracked files. Name CONTEXT.md too when the spec added a term to it:

    git commit -m "<message>" -- docs/specs/<file>.md CONTEXT.md

Send a PushNotification, when the host has that tool, saying the spec is ready for crit. Print this and stop:

    crit docs/specs/<file>.md

Apply the user's comments as revisions, commit them by path, and print the command again. If the user asks a question or for clarification in a comment, the round is not settled. Answer it inside the spec, reply to the comment, and run the next crit round. Change no other file until a round ends with agreements only. Repeat until the user says the spec is approved. Start implementation only then, with the implementing skill.
