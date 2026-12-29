---
name: debugging
description: Systematic debugging method. Consult when investigating any bug, failing test, error, build failure, or unexpected behaviour — before proposing any fix, especially under time pressure or when a "quick fix" seems obvious.
---

# Debugging

Do not propose a fix until you understand the cause.

1. **Read the actual error** — the full message, complete stack trace, and line numbers — before forming a theory.
2. **Reproduce reliably.** If you cannot trigger it on demand, gather more data instead of guessing.
3. **Check what changed.** Inspect `git diff`, `git log`, new dependencies, and config — a recent change is the most likely cause.
4. **Locate before investigating.** Along multi-component paths (e.g., CI → build → deploy, API → service → DB), log what enters and exits each boundary, run once to identify the failing layer, and investigate only that layer.
5. **Compare against working code.** Find the nearest similar thing that works and list every difference, however small — never assume "that cannot matter".
6. **Test one hypothesis at a time:** state "I think X because Y" before touching code, and test with the smallest possible change. If wrong, revert completely and form a new hypothesis — never stack fixes.
7. **Turn the reproduction into a failing test** (`canon-tdd`), then fix the root cause minimally.
8. **Explain why it happened.** A passing test with an unexplained cause is only a symptom fix, not done.

**Three-strikes rule:** three failed fix attempts usually signal a design problem rather than a simple bug. Stop and discuss the architecture with the user before attempting a fourth.

**Genuinely no root cause?** For truly environmental, timing-dependent, or external issues: state what you investigated, handle the failure explicitly (retry, timeout, or clear error), and add logging for next time. Treat "no root cause" as a claim requiring evidence, since it usually means the investigation is incomplete.

Escape hatch: even for an obvious one-line fix, write the failing test first; you may skip the rest of this process.
