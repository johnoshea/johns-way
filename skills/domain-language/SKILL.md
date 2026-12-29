---
name: domain-language
description: Building and keeping the project's vocabulary in CONTEXT.md. Consult whenever a term is discussed or disputed, a class, function, or field with domain meaning is added, or CONTEXT.md is read or edited.
---

# Domain language

`CONTEXT.md` at the repository root is the glossary and nothing else. Where it conflicts with a README or a code comment, `CONTEXT.md` wins, because READMEs and comments drift out of date. Keep implementation details, decisions, and project status out of it.

Adapted from Matt Pocock's domain-modeling skill.

## Format

One entry per term:

    **Order**: a customer's request to buy, from checkout until fulfilled or cancelled.
    _Avoid_: purchase, transaction, basket.

After the entries, you may add a Relationships section with one line per relationship using a state verb such as *has*, *is*, or *contains* (for example, "An **Order** has many **Line items**.").

## When

- Create `CONTEXT.md` only when you have a first term to record, never earlier.
- Add each new class, enum value, function, or field with domain meaning to `CONTEXT.md` in the same commit as the code.
- During requirements and spec writing, check the user's terms against the glossary and raise conflicts immediately ("In `CONTEXT.md`, cancellation means X, but you seem to mean Y. Which is it?").
- For a vague or overloaded term, propose a precise one ("Account: do you mean Customer or User?").
- When the user describes how something works, check the code for the same behaviour and report any contradiction.
- If you catch yourself inventing a new term, describe the thing plainly instead. If the concept truly needs a name, add it to `CONTEXT.md` first.

## Multiple contexts

A repository with more than one bounded context has a `CONTEXT-MAP.md` at the root listing them, and a `CONTEXT.md` in each context's directory. Create the map when you add the second context.

## Decisions

Record design decisions in the spec's Alternatives considered section, and later changes to choices, boundaries, or interfaces in Approach or Alternatives considered in its Amendments section. Do not create separate architecture decision records (ADRs).
