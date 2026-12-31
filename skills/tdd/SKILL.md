---
name: tdd
description: The Canon TDD loop for every code change, whether feature, bug fix, or refactor, small or large, and what a test must prove to earn its place. Consult before writing or changing production code, even when the user does not mention tests, and when judging a test someone else wrote.
---

# TDD

Follow this loop for every code change:

1. Write the test list: the concrete behaviours this change must have, each paired with the defect its test catches. For a spec task, use the tests listed in the task; for a bug, start with one test that reproduces it. If an item expects an error, ask whether changing the contract could make that case normal. Keep genuine failures on the list.
2. Pick one item and write it as a runnable test.
3. Run it and watch it fail on missing behaviour (not just a missing import or stub), showing the failing output. A test that passes immediately is testing nothing — fix the test.
4. Write the minimum code needed to make it pass alongside all earlier tests.
5. Refactor as a separate step, with all tests green before and after, applying `design-rules`. Delete or merge any test that collapsing branches or deepening an interface made redundant.
6. Cross the item off and repeat until the list is empty.

Rules:

- Work on one failing test at a time.
- When an existing test fails, fix the code. Change or delete a test only when the test itself is wrong or simplifying the code removed the branch it covered, and explain why in the commit body. Loosening an assertion, updating an expected value to match broken output, and skipping a test all count as changing the test.
- Start every bug fix with a failing test that reproduces the bug, then write the fix.
- Scale the loop to the change. Work through a list for a feature, write one test for a one-line fix, and write no new tests for a pure refactor with no behaviour change (such as a rename) where existing tests already cover it.
- If a test is awkward to write, the interface is wrong. Fix the interface instead of writing a contorted test.
- Test through the module's public interface. A test that reaches past it into internal details is testing the wrong thing.
- Never mock code you own. Fake only boundaries you do not own: the network, the clock, the filesystem, or external processes. Assert observable outcomes or final state on the fake, and assert call order only when order is part of the contract.
- Match the project's existing test layout and naming; read a neighbouring test file before writing your first test.

## What a test proves

A test earns its place when a plausible defect in the code under test would make it fail, and no other test catches that defect. Apply the deletion test: imagine deleting the test, then name the defect that would go uncaught. A valid answer identifies a branch or boundary in the code under test and the wrong behaviour that fails the assertion. The test is vacuous if the answer is nothing, the same defect another test already catches, a broken library, a fake returning a different value, or a refactor.

Test shapes that cannot fail:

- Assertions that hold by construction: comparing a value with itself, reading fields or defaults back off a plain data type or config with no custom logic, checking `isinstance` on an object the test just created, or checking `is not None` when the exact value is known.
- Expected values computed with the same logic as the production code — write the literal instead.
- Assertions satisfied by a fake's fixed return value regardless of what the code under test does.
- Error checks that accept any exception.
- Mocking every collaborator the module owns and asserting that a mock was called.
- Asserting on call counts, private state, or log lines — these fail only during refactors, and a refactor is not a defect.

Test shapes that repeat another test:

- No assertion, on a code path another test already runs.
- A duplicate parameter row exercising the same branch. Add a row only for an uncovered boundary (empty, zero, negative, maximum, unicode, or another branch) and name the boundary as its ID. For broad input ranges, write a property test instead.
- The same assertion made through an entry point that only delegates.
- An assertion that is a subset of a sibling test's assertion.

Do not write standalone tests for thin glue or pass-through wrappers; they would only exercise their fakes.

In review, a test that cannot fail is a blocking finding, and a test that repeats another gets a note asking for its deletion.

Do not write tests during a spike, and never merge a spike branch (see `spike`).
