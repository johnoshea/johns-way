---
name: design-rules
description: The design questions applied when writing a spec's approach, in the refactor step of TDD, and as the second lens of review. Consult when shaping an interface, deciding whether to add an abstraction, parameter, or branch, or judging a diff for complexity.
---

# Design rules

Complexity is the enemy. Ask these questions while writing code, not as an afterthought.

- **Is the module deep?** Callers should need to know far less than the module hides. Collapse a function into its caller if its body is shorter than the words needed to describe it. Merge a module into a caller or neighbour if its interface is as complex as its implementation.
- **Could a reviewer follow this diff without reading the rest of the module?** If not, the diff does too much or needs a comment explaining why.
- **If you removed this parameter, option, or branch, who would notice?** If nobody, remove it.
- **Are you patching around a design problem?** Fix the interface instead. If that is out of scope, file an issue and say so.
- **Before a `try/except` or null check: could you change the interface so the error cannot happen?** Make the case normal, return a total result, or handle it once low in the module. Always surface genuine failures.
- **One adapter is a speculative seam. Two adapters make a real one.** Add an interface only when a second implementation exists.
- **The deletion test.** Imagine deleting the module. If no complexity moves elsewhere, it was just a pass-through. If callers would have to repeat the same complexity, it earns its keep.
- **Push complexity down, not out.** When choosing between a simpler interface and a simpler implementation, pick the simpler interface. A caller that has to invoke methods in a fixed order, check sentinel results, or pass settings it does not care about is carrying complexity that belongs inside the module.
- **Functional core, imperative shell.** Pure functions take data and return data. Keep side effects at the edges. Test the core directly and the shell thinly.
- **Strategic DDD only.** Keep project terms in `CONTEXT.md`, with each bounded context as a module boundary. Use aggregates, repositories, and domain events only when a spec gives a reason for them.
- **Prefer easy to delete over easy to extend.** Design for the change you can name today.
- **The change test.** For each change you can name, count how many files you would edit. One is good; many means a decision has leaked.
- **Where is this fact recorded?** If a fact lives only in a comment, move it into the code as a name, type, or test, and use the comment for the reason.
- **Is every attribute's purpose stated?** Give each class attribute a comment stating what its value represents and what it is used for.
- **Is this value one of a known set?** If a value always comes from a known set, give it a dedicated type rather than a bare string or integer, and list its values in `CONTEXT.md`.
- **Would a reader parse this twice?** Extract any dense expression (such as an inline lambda) into a named function.
- **Would a reader ask why?** Explain the reason for any choice a reader would question — for example, why one dataclass is mutable among frozen ones.
