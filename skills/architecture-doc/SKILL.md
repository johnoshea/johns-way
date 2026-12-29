---
name: architecture-doc
description: Keeping the project's architecture document current. Consult whenever reading or editing the architecture document, or when a commit changes modules, calls between modules, external systems, or stored entities.
---

# Architecture document

A project may keep an architecture document at `docs/architecture.md`. If it keeps the document elsewhere, `CLAUDE.md` or `AGENTS.md` names the path.

## What it contains

It describes the system as it is today:

- The modules, apps, or services, and how they call each other, with a module diagram where one helps.
- External systems the project talks to.
- Stored entities and how they relate, in a data diagram when the project stores data.

Keep plans, open questions, and the history of decisions out of it. Those belong in specs and issues.

## When

- Update the document only when the project already has one. Create one only when the user asks. In a project without one, do nothing.
- Update it in the same commit as a change that does any of these:
  - adds, removes, or renames a module, app, or service
  - changes how modules call each other
  - adds or removes an external system
  - adds, removes, or renames a stored entity, or changes how two entities relate, including in the data diagram
- Leave the document alone when a change stays inside one module.
