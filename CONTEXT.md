# Glossary

**Scope**: the size class of a request, one of small, medium, full, spike, or brainstorm, each with its own process.
_Avoid_: path, tier, mode, track, level.

**Routing**: choosing the scope of a request before work starts.
_Avoid_: triage, sizing.

**Upgrade**: moving a request to a larger scope mid-task, on one of three named triggers and with the user's confirmation.
_Avoid_: escalate, promote.

**Downgrade**: moving a request to a smaller scope mid-task, at once and without asking.
_Avoid_: de-escalate, demote.

**Purpose**: the outcome the user is after, who it is for, and how the user will tell it worked.
_Avoid_: intent, goal, motivation.

**Brainstorm**: a multi-turn conversation that widens and tests ideas before any design begins, ended only by the user.
_Avoid_: ideation, discovery, exploration phase.

**Spec**: the single file per full-scope feature, under `docs/specs/`, holding the design and its ordered task list.
_Avoid_: plan, design doc, RFC.

**Architecture document**: the optional file, at `docs/architecture.md` unless `CLAUDE.md` or `AGENTS.md` names another path, describing the project's current modules, external systems, and stored entities.
_Avoid_: architecture spec, system design doc, living spec.

**Task**: one numbered line under a spec's Tasks heading, completed by exactly one commit.
_Avoid_: step, ticket, story.

**Trailer**: a Spec line and a Task line at the end of a commit message, for the spec and the task completed by the commit.
_Avoid_: tag, footer, label.

**Amendment**: a dated entry in a spec giving what changed and why, added during implementation or when later work changes its decisions.
_Avoid_: revision, edit, changelog.

**Check target**: the command a project runs to test and lint itself, found in its justfile or pyproject.toml.
_Avoid_: check command, check recipe, test suite.

**Check**: what every commit must pass: the dependency cooldown followed by the check target.
_Avoid_: pre-commit, validation, gate.

**Cooldown**: the rule that a dependency version is adopted only once it is at least 14 days old.
_Avoid_: quarantine, embargo, waiting period.

**Session check-in**: the once-per-session reminder, sent after a set amount of working time, asking whether a medium-scope task with multiple commits ahead should upgrade to full.
_Avoid_: reminder, timer, nudge.

**Gate**: a point where work stops for a user decision: the spec crit round, a crit round on three or more review decisions, or AskUserQuestion. The gate hook blocks tool calls while a crit gate is open.
_Avoid_: checkpoint, approval, sign-off.

**Definition of done**: running the check target, pasting its real output, reporting any review findings fixed or dismissed without stopping, updating README.md, CLAUDE.md, CONTEXT.md, any architecture document, and any finished spec whose decisions changed in the same commit, and writing a plain-language commit message (a subject stating the change to the files, and a body giving the reason).
_Avoid_: done criteria, acceptance, DoD.

**Reviewer**: the plugin's subagent that reviews a finished change with fresh context, against its spec and the design rules.
_Avoid_: critic, auditor, second opinion.

**Cold reader**: a subagent given a draft (a commit message with its staged diff, or a reply) with no session context, which reports anything it cannot understand from that alone.
_Avoid_: fresh reader, stranger, second pair of eyes.

**Deletion test**: imagining a module or a test deleted and naming what is lost: complexity that must be repeated in its callers, or a defect that is no longer caught.
_Avoid_: removal check, ablation.

**Vacuous test**: a test that would pass with any plausible defect in the code under test, or that fails only on a defect another test already catches.
_Avoid_: trivial test, redundant test, weak test, useless test.

**Local install**: the development checkout linked into Claude Code, copied into a generated Codex marketplace, and staged for Antigravity, refreshed with `just install`.
_Avoid_: deployment, release.

## Relationships

A **Spec** contains many **Tasks**, and each **Task** is completed by one commit with **Trailers**.
A **Spec**'s Problem paragraph contains the **Purpose**.
Each request has one **Scope**. The agent chooses it during **Routing**, and changes it with an **Upgrade** or a **Downgrade**.
The **Check** is the **Cooldown** followed by the **Check target**.
