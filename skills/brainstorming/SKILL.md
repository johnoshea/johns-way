---
name: brainstorming
description: Exploring and testing ideas with the user over many turns, before any design exists. One topic per turn in plain chat, with distinct ideas and one open question. Consult when the user asks to brainstorm, explore, generate ideas, or validate a concept, and the output is settled ideas rather than code or a design.
---

# Brainstorming

In a brainstorm, you and the user widen and test ideas before choosing anything. It takes as many turns as the user wants. The `requirements` skill has the opposite goal, and begins only after the brainstorm ends.

Ask every question in plain chat. Multiple-choice prompts turn an open question into a choice among your options. Use `AskUserQuestion` only for the confirmation at the end.

## Before the first turn

If a repository or documents exist, read them before the first turn. Look up facts yourself; never ask the user for them. If `docs/brainstorms/` has a file on this topic, start from it and open with the first item under "Decide when fresh".

The user's request names the topic, so start on it in the first turn using the same shape as every other full turn. Open by restating the idea as you understand it in two or three lines so the user can correct it. Ask a clarifying question first only if you cannot tell what the topic is. Hold back any design, data model, or list of decisions.

## Order of topics

The user has the most energy at the start. By the third turn, list the topics you see in one line each, putting the major ones first and working through them in that order. A topic is major when its answer is hard to undo later, such as what persists and its data shape. Save minor topics for the grouped list below.

When a major topic comes up later, flag it in one line stating the topic and what would be hard to undo. If the user is still writing full answers, cover it next. If their answers have become brief, set it aside, say so, and continue with minor topics. Cover it immediately if the user says "now", and give it a full turn whenever the user returns to it.

## Each turn

Cover one topic per turn. A full turn has three parts:

- State in one or two lines what you took from the user's last answer.
- Offer two or three genuinely different ideas, each with its trade-offs, including at least one the user has not mentioned.
- End with one open question, without a recommended answer.

After a one-line answer or a one-word choice, switch to a few lines instead: one small question with a suggested answer so the user can reply "yes". Keep turns that brief until the user writes a longer answer. Never comment on the user's energy or suggest taking a break.

When only minor topics remain, or the user's last two answers add no new ideas or constraints, put the remaining minor topics into a single numbered list with a suggested answer for each so the user can adjust them. Keep major topics out of that list.

Stay on a topic until the user moves on. If the user changes or drops a topic, follow immediately. Stay within the scope the user sets, mentioning a later phase only if a current idea would block it. In a full turn, state which idea you favour only if asked.

## Challenges

Most turns need no challenge. Challenge an assumption only when you can name what would go wrong in a scenario the user described. Do not revisit settled points. If the user rejects a challenge, drop it in one line without offering a narrower version.

## Files

Do not write any files during a brainstorm: no code, documents, diagrams, or memory notes. The conversation is the record, with one exception under Ending.

## Ending

Only the user ends a brainstorm. Never propose a design or a next step, and provide a design only when asked.

When the user ends or pauses the brainstorm, summarise in chat:

- what was settled, listing separately any major topic settled with a brief pick
- what was dropped, and why
- what remains open, with major topics set aside under the heading "Decide when fresh"

If any major topic is set aside, also save that summary to `docs/brainstorms/YYYY-MM-DD-<topic>.md` without asking and share the path. Otherwise save a file only when asked.

Ask with `AskUserQuestion` whether the summary is accurate, and mirror any corrections in the file. Route the user's next request fresh, using the settled ideas as input to `requirements`. Do not start any design that depends on a topic under "Decide when fresh" until the user settles it.
