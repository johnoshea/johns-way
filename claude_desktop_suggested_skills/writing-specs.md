---
name: writing-specs
description: Question-first spec writing. Consult BEFORE writing any code or drafting any document whenever the user asks for a spec, design doc, or feature proposal — or describes a feature idea loosely, even without the word "spec". Never draft a spec as a first response to a loose idea.
---

# Writing specs

A spec is the result of focused questioning, not a first response. Write no code during any phase of this skill.

## Phase 1 — Clarify

Ask questions until the problem is sharp. Rules:

- Batch 2–4 questions at a time, starting with the highest-leverage ones: prefer questions whose answers would *change the design* over questions that fill in details.
- Stop once answers stop changing the shape of the spec; do not keep asking just for completeness.
- Never invent an answer the user did not give. Put unknowns under "Open questions" in the draft rather than guessing.

Cover, as relevant:
- Who hits this problem, what triggers it, and what do they do today?
- What existing code or behaviour does this touch? (Read it before asking further.)
- Scope: what is explicitly out (non-goals)?
- Edge cases: empty states, failure modes, concurrency, and scale.
- Constraints: compatibility, data migration, and performance.
- How will you observe that it is done?

## Phase 2 — Draft

1. **Problem** — one paragraph
2. **Non-goals**
3. **Approach** — components and data, not code
4. **Alternatives considered** — rejected options and why (this is the decision record; no separate ADR)
5. **Open questions** — anything left unresolved from Phase 1
6. **Test list** — concrete scenarios, feeding into `canon-tdd` step 1

Keep it to one page unless genuinely warranted. Include no implementation code and no speculative phases.

## Phase 3 — Pushback

Before presenting the draft as final, review it critically and present numbered challenges for the user to accept or reject:

- Contradictions between sections
- Ambiguity an implementer would have to guess at
- Scope: anything that belongs in a separate change, or anything the problem implies that the approach omits
- Feasibility risks given the actual codebase

Revise according to the user's decisions. A spec with unresolved Phase 3 challenges is not done.

## Exit gate

Implementation (`canon-tdd`) does not begin until the user approves the spec and the test list is non-empty.
