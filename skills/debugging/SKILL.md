---
name: debugging
description: Systematic debugging for any bug, failing test, error, build failure, or unexpected behaviour. Consult before proposing any fix, especially when a quick fix seems obvious.
---

# Debugging

Do not write a fix until you understand the cause.

1. **Read the whole error.** Read the full message, stack trace, and line numbers before forming a theory.
2. **Reproduce it on demand.** If you cannot trigger it reliably, gather more data first.
3. **Check what changed.** Inspect recent commits, new dependencies, config, and environment — a recent change is the most likely cause.
4. **Run the cheapest test that settles the question** before adding instrumentation. Often that is a single command, an existing test with one changed input, or one print statement.
5. **Locate before investigating.** Along a path spanning several components, log the inputs and outputs at each boundary, run once to pinpoint the failing layer, and investigate only that layer.
6. **Compare against working code.** Find the nearest working equivalent and list every difference, however small.
7. **Test one hypothesis at a time.** State it before touching code ("X, because Y") and test it with the smallest change. If it fails, revert completely before forming the next hypothesis. Never stack fixes.
8. **Write a failing test that reproduces the bug**, then fix the root cause with the smallest change using the `tdd` skill.
9. **Explain why it happened.** A passing test with an unexplained cause is only a symptom fix, not done.

**Three strikes.** Three failed fixes mean you are facing a design problem, not a simple bug. Stop and discuss the design with the user before a fourth attempt.

**No root cause found.** For issues involving timing, environment, or external systems, there is sometimes no clear root cause to find. Treat that as a claim requiring evidence: state what you investigated, handle the failure explicitly with a retry, timeout, or clear error, and add logging that will catch it next time.

Even for an obvious one-line fix, write the failing test first; you may skip the rest of this process.
