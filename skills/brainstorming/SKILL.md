---
name: brainstorming
description: Exploring and testing ideas with the user over many turns, before any design exists. One topic per turn in plain chat, with differing ideas and one open question. Consult when the user asks to brainstorm, explore, generate ideas, or validate a concept, and the output is settled ideas rather than code or a design.
---

# Brainstorming

In a brainstorm, you and the user widen the set of ideas and test them before choosing anything. It takes many turns, and the user decides how many. The requirements skill has the opposite goal, and it starts only after the brainstorm ends.

Ask every question in plain chat. With a chooser, an open question becomes a pick between your options. AskUserQuestion is only for the confirmation at the end.

## Before the first turn

When a repo or documents exist, read them before the first turn. Look facts up. Never ask the user for one. When `docs/brainstorms/` has a file on this topic, start from it, and open with the first topic under "Decide when fresh".

The user's request names the topic. Start on it in the first turn, which has the same shape as every other full turn. Open that turn with the idea as you understand it, in two or three lines, for the user to correct. Ask a clarifying question first only when you cannot tell what the topic is. Hold back any design, data model, or list of decisions.

## Order of topics

The user has the most energy at the start. By the third turn, list the topics you can see in one line each. Put the big ones first and take them in that order. A topic is big when its answer is hard to undo later, such as what persists and its shape. Keep the small ones for the grouped list below.

When a big topic turns up later, flag it in one line: the topic, and what would be hard to undo. If the user is still writing full answers, take it next. If their answers have become short, set it aside, say so, and carry on with small topics. Take it at once when the user says "now". When the user returns to it, give it a full turn.

## Each turn

Take one topic per turn. A full turn has three parts:

- Say in one or two lines what you took from the user's last answer.
- Offer two or three ideas that differ in kind, each with its cost. Make one of them an idea the user has not mentioned.
- End with one open question, without a recommended answer.

After a one-line answer or a bare pick, write a few lines instead: one small question with a suggested answer, so that the user can reply "yes". Keep to that length until the user writes a longer answer. Never comment on the user's energy or suggest a break.

When only small topics remain, or the user's last two answers add no new idea or constraint, put the small topics in one numbered list. Give each a suggested answer, for the user to correct. Keep big topics out of that list.

Stay on a topic until the user moves on. When the user changes topic or drops one, follow at once. Keep to the scope the user sets. Mention a later phase only when an idea in hand would block it. In a full turn, say which idea you favour only when the user asks.

## Challenges

Most turns have no challenge. Challenge an assumption only when you can name what would go wrong in a situation the user described. Leave settled points settled. When the user rejects a challenge, drop it in one line, without a narrower version of it.

## Files

Write no files during a brainstorm: no code, no documents, no diagrams, no memory notes. The conversation is the record. The one exception is the file under Ending.

## Ending

Only the user ends a brainstorm. Never propose a design or a next step. Give a design only when the user asks for one.

When the user ends the brainstorm or stops for now, write back in chat:

- what was settled, with a separate list of any big topic the user settled with a short pick
- what was dropped, and why
- what is still open, with the big topics set aside under the heading "Decide when fresh"

When a big topic is set aside, also save that account to `docs/brainstorms/YYYY-MM-DD-<topic>.md` without asking, and give the user the path. Otherwise write it to a file only when the user asks.

Ask with AskUserQuestion whether the account is correct, and put any correction in the file too. Route the user's next request as a new request. The settled ideas are the input to the requirements skill. Start no design that depends on a topic under "Decide when fresh" until the user settles it.
