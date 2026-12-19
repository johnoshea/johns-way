---
name: brainstorming
description: Exploring and testing ideas with the user over many turns, before any design exists. One topic per turn in plain chat, with differing ideas and one open question. Consult when the user asks to brainstorm, explore, generate ideas, or validate a concept, and the output is a settled concept rather than code or a design.
---

# Brainstorming

A brainstorm widens the set of ideas and tests them before anything is chosen. It takes many turns, and the user decides how many. The requirements skill has the opposite goal, and it starts only after the brainstorm ends.

## Before the first turn

Read what exists: the repo, its docs, and CONTEXT.md. Look facts up. Never ask the user for one.

Open with two things:

- The idea as you understand it, in two or three lines, for the user to correct.
- A short list of the topics you see to explore. Examples: who uses it, what it replaces, what the first version leaves out, what would make it fail.

Then ask which topic to take first. Hold back any design, data model, or list of decisions.

## Each turn

Take one topic per turn, in plain chat, in under 200 words:

- Say in one or two lines what you took from the user's last answer.
- Offer two or three ideas that differ in kind, each with its cost. Make one of them an idea the user has not mentioned.
- When an assumption in the request looks weak, challenge it and give the reason.
- End with one open question. Ask it in chat, without AskUserQuestion and without a recommended answer.

Stay on a topic until the user moves on. When the user changes topic or drops one, follow at once. Keep to the scope the user sets. Mention a later phase only when an idea in hand would block it.

Say which idea you favour only when the user asks. Disagree with reasons at any time.

## Files

Write no files during a brainstorm: no code, no documents, no diagrams, no memory notes. The conversation is the record until the user ends the brainstorm.

## Ending

Only the user ends a brainstorm. While topics are open, never propose a design or a next step. When two turns in a row add nothing new, say so and list the topics still untouched. The user chooses whether to continue.

When the user ends the brainstorm, write back in chat:

- what was settled
- what was dropped, and why
- what is still open

Ask with AskUserQuestion whether that account is correct. Write it to a file only when the user asks for one. Route the user's next request as a new request. The settled ideas are the input to the requirements skill.
