---
name: brainstorming
description: Exploring and testing ideas with the user over many turns, before any design exists. One topic per turn in plain chat, with differing ideas and one open question. Consult when the user asks to brainstorm, explore, generate ideas, or validate a concept, and the output is settled ideas rather than code or a design.
---

# Brainstorming

In a brainstorm, you and the user widen the set of ideas and test them before choosing anything. It takes many turns, and the user decides how many. The requirements skill has the opposite goal, and it starts only after the brainstorm ends.

Ask every question in plain chat. With a chooser, an open question becomes a pick between your options. AskUserQuestion is only for the confirmation at the end.

## Before the first turn

When a repo or documents exist, read them before the first turn. Look facts up. Never ask the user for one.

The user's request names the topic. Start on it in the first turn, which has the same shape as every other turn. Open that turn with the idea as you understand it, in two or three lines, for the user to correct. Ask a clarifying question first only when you cannot tell what the topic is. Hold back any design, data model, or list of decisions.

## Each turn

Take one topic per turn:

- Say in one or two lines what you took from the user's last answer.
- Offer two or three ideas that differ in kind, each with its cost. Make one of them an idea the user has not mentioned.
- When an assumption in the request or in the user's last answer looks weak, challenge it and give the reason.
- End with one open question, without a recommended answer.

Stay on a topic until the user moves on. When the user changes topic or drops one, follow at once. Keep to the scope the user sets. Mention a later phase only when an idea in hand would block it.

Say which idea you favour only when the user asks. Disagree with reasons at any time.

## Files

Write no files during a brainstorm: no code, no documents, no diagrams, no memory notes. The conversation is the record until the user ends the brainstorm.

## Ending

Only the user ends a brainstorm. Never propose a design or a next step. Give a design only when the user asks for one. When the user's last two answers add no new idea or constraint, say so and list the topics still untouched. The user chooses whether to continue.

When the user ends the brainstorm, write back in chat:

- what was settled
- what was dropped, and why
- what is still open

Ask with AskUserQuestion whether that account is correct. Write it to a file only when the user asks for one. Route the user's next request as a new request. The settled ideas are the input to the requirements skill.
