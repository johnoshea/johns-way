---
name: spec
description: Writing the one-page spec for full work after requirements are gathered, including the pushback pass and the crit gate. Consult at the spec step of full-scope work, or when the user asks for a spec or design document.
---

# Spec

Write one file at `docs/specs/YYYY-MM-DD-<topic>.md`. Keep it to one page unless the approach genuinely needs more, and include no code.

## Sections, in order

1. **Problem.** One paragraph covering who hits the problem, what triggers it, what they do today, and how they will tell it is fixed — incorporating the purpose agreed in requirements.
2. **Non-goals.** What is explicitly out of scope for this change.
3. **Approach.** Components and data, separating core (pure functions taking data and returning data) from shell (side effects). For each component, write one line stating what a caller passes in and gets back; that is its interface, judged for depth here before any code exists. Apply `design-rules`.
4. **Alternatives considered.** Rejected options and why. This is the decision record; do not create separate architecture decision records (ADRs).
5. **Open questions.** Carried over from requirements. An open question stays open until the user closes it.
6. **Tasks.** A numbered list in build order, where each task is one commit with a one-line title and the tests added in that commit. Start each task line with its number and a period, as the SessionStart hook counts those lines to track progress.
7. **Amendments.** Initially empty. Add dated entries explaining what changed and why during implementation or after completion. After completion, add an entry only when later work reverses or replaces a choice, boundary, or interface in Approach or Alternatives considered. When a new spec supersedes a finished one, add a dated `Superseded by docs/specs/<new>.md` entry in the commit that replaces it. Leave Problem, Non-goals, and Tasks untouched.

Use the terms in `CONTEXT.md`, and add any new term introduced by the spec to `CONTEXT.md` in the same commit (see `domain-language`).

## Two designs

Before writing Approach, sketch two designs that differ in where their interfaces fall. Compare them against `design-rules`: which yields deeper modules, needs fewer special cases, and is easier to delete. Write the winner into Approach and the loser into Alternatives considered with the reason. If `design-rules` do not clearly settle it, ask the user with `AskUserQuestion` and wait.

## Pushback

Before presenting the draft, review it critically and check for:

- Contradictions between sections.
- Ambiguity an implementer would have to guess at.
- Scope creep: anything that belongs in a separate change, any component or task not needed for the Problem paragraph, or anything implied by the problem but missing from the approach.
- Feasibility against the actual codebase — read the files the approach touches.
- Tasks too large for one commit, tasks whose tests are not stated, or stated tests that target internals rather than the interfaces in Approach or fail the deletion test in `tdd`.

Fix contradictions, ambiguity, code mismatches, and oversized or untested tasks directly in the draft before committing. Ask the user with `AskUserQuestion` only when pushback uncovers a genuine scope or product choice, and wait before opening the gate.

## Gate

Commit the spec by path so any unrelated staged changes stay out of the commit (`git add` a new spec first, since `git commit -- <path>` accepts only tracked files). Include `CONTEXT.md` if the spec added terms to it:

    git commit -m "<message>" -- docs/specs/<file>.md CONTEXT.md

Send a `PushNotification` (when the host supports it) noting that the spec is ready for `crit`. Print this and stop:

    crit docs/specs/<file>.md

Apply the user's comments as revisions, commit them by path, and print the command again. If a comment asks a question or requests clarification, the round is not settled: answer it inside the spec, reply to the comment, and run the next `crit` round. Do not modify any other files until a round ends with no open questions. Repeat until the user approves the spec, then start implementation with the `implementing` skill.
