# Lean skill set — 5 skills

1. **canon-tdd** — the TDD loop, simplicity rules, definition of done, and test conventions
2. **writing-specs** — questions → draft → pushback; gates `canon-tdd`
3. **debugging**
4. **prs-and-commits**
5. **github-issues**

## Why simplicity is no longer a standalone skill

The triggering concern proved right: Claude consults skills for tasks it finds hard, and "write simple code" is something it assumes it already does, so a standalone simplicity skill rarely triggers. Simplicity is now a section inside `canon-tdd`, which loads reliably because the `CLAUDE.md` line below requires checking it before any code change. That is the general pattern: cross-cutting rules either live inside a skill with a clear trigger moment or live directly in `CLAUDE.md`.

(Manual invocation is still possible — naming a skill in your prompt or wiring it to a slash command triggers it — but a workflow that relies on remembering special commands is the wrong design.)

## Provenance

**debugging** adapts five ideas from Superpowers' `systematic-debugging` (condensed from 296 lines to roughly 25): check what changed first, instrument boundaries to find the failing layer before investigating it, compare against working code, the three-strikes design rule, and the "no root cause" fallback. Deliberately omitted: repeated enforcement sections (Iron Law / Red Flags / Rationalisations tables that all say "do not guess" three different ways), unverifiable impact statistics, and the defence-in-depth companion technique (adding validation at multiple layers after a fix conflicts with our simplicity rule to handle only error states that can actually occur). Its condition-based-waiting technique (replacing arbitrary sleeps with condition polling) is worth keeping in mind if flaky async tests appear later — revive it as two lines under `canon-tdd`'s test conventions if needed.

## writing-specs: provenance

This redesign borrows two mechanisms:
- **Phase 1 (Clarify)** adapts Matt Pocock's `grill-me`: ask focused questions until requirements are sharp enough to act on instead of letting the agent guess missing details. Batching 2–4 questions and stopping once answers stop changing the design avoids the classic failure mode of asking dozens of low-value questions.
- **Phase 3 (Pushback)** adapts Ovid's `/paad:pushback`: a critical review pass over the draft looking for contradictions, ambiguity, scope problems, and omissions.

Deliberately *not* borrowed: Wayfinder's full mapping machinery (decision tickets on the issue tracker and multi-session orchestration). That solves a different problem — multi-week efforts too large and vague for one session. Pocock himself routes small, well-understood features to `grill-me` instead. If you ever face a genuinely multi-week ambiguous project, install his plugin for that effort rather than rebuilding it here.

## One line for CLAUDE.md (paste this)

> All code changes follow Canon TDD — consult the `canon-tdd` skill before writing any code. Non-trivial changes get a spec first — consult the `writing-specs` skill.

## Cut entirely, with the revival trigger for each

- database-migrations / deployment — revive as soon as Claude starts touching either
- reviewing-prs — revive if Claude starts reviewing weekly
- ci-debugging — revive after the first CI failure that wastes 20 minutes
- error-handling / api-conventions — revive once you have settled conventions worth recording
- wayfinder-style planning — install Pocock's plugin if a multi-session ambiguous project arrives

## Setup

Each file is a draft `SKILL.md` with `[TODO: ...]` placeholders. Drop each into `.claude/skills/<name>/SKILL.md`, fill in the TODOs, and remove any you cannot answer yet.
