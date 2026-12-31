# johns-way

johns-way is a plugin for Claude Code, Codex, and Antigravity. It gives the agent an opinionated development workflow, inspired in part by John Ousterhout's *A Philosophy of Software Design*.

With the plugin installed, the agent:

- picks a scope for each request (small, medium, or full) before starting work
- writes tests before writing code
- writes a one-page spec before large changes
- makes one commit per task
- sends finished work to a second agent for review
- rewrites every commit message in plain language before committing

The plugin also adds hooks that enforce these rules:

- Tests must pass on every commit.
- Commit messages and replies must use short sentences without semicolons.
- New dependencies must be at least 14 days old.
- Python commands must run through `uv`.
- The agent must ask before acting on a user choice (replies such as "I'll do X unless you object" are blocked).

See the [design doc](docs/design.md) for full details.

## Install

### Claude Code

Add this repository as a marketplace, then install the plugin from it:

    /plugin marketplace add johnoshea/johns-way
    /plugin install johns-way@johns-way

Each skill is then available as `/johns-way:<skill>`. The SessionStart hook loads the routing rules at the start of every session.

The plugin expects these tools to be installed:

- `bash`, `git`, and `jq` for the hooks
- `curl` and `gh` for the dependency cooldown, which checks release dates on PyPI and GitHub
- `uv` for Python projects
- `just` for projects with a `justfile`
- `crit` for the spec and review gates

### Codex

Add this repository as a marketplace, then install the plugin from it:

    codex plugin marketplace add johnoshea/johns-way
    codex plugin add johns-way@johns-way

Codex runs a plugin's hooks only after you trust them. After you install the plugin:

1. Start a new thread.
2. In the CLI, open `/hooks`, review the plugin's hooks, and trust them.
3. Start another new thread so the SessionStart hook loads the routing rules.

In the CLI, select a skill with the skill picker (`$`). In the app, ask Codex to use `johns-way`, or choose a skill from the composer.

Both hosts use the same skills and hooks. Codex differs from Claude Code in five ways:

- Where a skill names `AskUserQuestion`, Codex uses its own question tool, `request_user_input`. By default that tool is available only in Plan mode; in other modes, the agent asks in chat and waits.
- For the review, Codex starts a general subagent and gives it the instructions in `agents/reviewer.md`, since Codex has no named reviewer agent. If your Codex setup has no subagents, run the review in a separate thread.
- Codex leaves `bin/` off the `PATH`, so the agent runs each helper command by its path inside the plugin.
- Codex reads `AGENTS.md` and ignores `CLAUDE.md`. Put your project judgment rules in `AGENTS.md`.
- Codex does not send notifications for finished background tasks, so the gate hook blocks tool calls only until your next message.

The hooks run only in a Codex build that supports plugin hooks, and only after you trust them. Without hooks, the skills still work, but you have to invoke the routing skill yourself and no scripts enforce the mechanical rules. Install the same tools as for Claude Code.

To update a copy installed from the public marketplace:

    codex plugin marketplace upgrade johns-way
    codex plugin add johns-way@johns-way

Then start a new thread and trust the hooks again in `/hooks`. Codex asks you to trust the hooks again whenever a plugin file changes, and does not run any hooks until you do. To uninstall:

    codex plugin remove johns-way@johns-way
    codex plugin marketplace remove johns-way

### Antigravity

Clone this repository and run the Antigravity installer:

    just install-antigravity

The installer stages a native Antigravity copy of the plugin under `.local/antigravity/johns-way/` and installs it with `agy plugin install`. It requires `agy`, `jq`, and `rsync`.

The Antigravity copy leaves the core skills and hooks untouched, with a few host adaptations:

- A hook shim translates Antigravity's camelCase protojson payloads to and from the shared scripts under `hooks/`.
- `plain-reply.sh` is omitted, `commit-check.sh` skips the sentence-length and semicolon checks, and the staged `routing`, `pull-requests`, and `issues` skills omit calls to the `plainly` skill. If `plainly` is also installed globally under `~/.agents/skills/`, exclude it in `~/.gemini/config/skills.json` so Antigravity does not trigger it on its own.
- `agents/reviewer.md` is staged with Antigravity tool names (`read_file`, `run_command`, `send_message`) so it registers as a native subagent.
- Plugin rules in `rules/AGENTS.md` map `AskUserQuestion` to `ask_question` and locate `bin/` helper scripts relative to the plugin root.

To uninstall:

    agy plugin uninstall johns-way

## How it works

### Scope

Before starting work, the agent chooses a scope for your request. Each scope defines the process to follow, as shown below. The agent picks the smallest scope that fits and announces its choice in one line. You can name a scope in your request, or ask to downgrade to a smaller scope at any time.

| Scope | When to use | Process |
| --- | --- | --- |
| Small | The change stays inside one module and fits in one commit | Write a failing test first, then make one commit |
| Medium | The change touches an interface, a second module, or a persisted data shape in an existing flow | Share the design in one chat message, make test-first commits, then run a review |
| Full | The work introduces a new flow or subsystem, or involves a decision that is expensive to reverse | Gather requirements, write a spec with an ordered task list, make one commit per task, then run a review |
| Spike | The request is a feasibility question | Write throwaway code on a branch, give a one-paragraph answer, then delete the branch |
| Brainstorm | You want to brainstorm, explore, or validate ideas | Discuss back and forth in plain chat, one topic per turn. The agent saves a file only if you stop with a major topic undecided, or if you ask for one |

The agent upgrades to a larger scope only with your confirmation. It asks in four cases:

- The change includes a second module's interface.
- The change includes a persisted data shape.
- The work includes a decision that is expensive to reverse.
- The agent has worked for 60 minutes in the session and a medium-scope task still has multiple commits ahead. It asks whether to stay at medium scope or upgrade to full. Waits for you longer than five minutes do not count towards the 60 minutes.

### Specs and progress

For full-scope work, the agent writes a spec to `docs/specs/YYYY-MM-DD-<topic>.md`. The spec contains the design and a numbered task list. The agent makes one commit per task, ending each commit message with two trailers:

    Spec: docs/specs/2026-09-02-foo.md
    Task: 3

The commits serve as the progress record, so the spec is never edited to track progress. When later work changes a finished spec's decisions or interfaces, the agent adds a dated entry to its Amendments section in the same commit. At the start of every session, the SessionStart hook lists each spec with unfinished tasks, its next task, and any uncommitted changes.

### Skills

| Skill | When the agent uses it, and what it covers |
| --- | --- |
| routing | In every session, loaded by the SessionStart hook. Defines the scopes and the definition of done |
| requirements | Before designing medium or full work. The agent restates the purpose so you can correct it, then asks numbered questions in rounds, each with a recommended answer |
| spec | For full work. The agent sketches two approaches, writes the spec, fixes issues found during a self-review pass, and notifies you for review |
| tdd | For every code change. Covers the Canon TDD loop, pruning redundant tests during refactoring, and the deletion test that every test must pass |
| implementing | While working through a task list. Covers one commit per task, resuming in a later session, and amending a spec when it proves wrong |
| debugging | For any bug or failing test. The agent finds the root cause before writing a fix |
| reviewing-own-work | After the last commit of medium or full work. The agent dispatches the reviewer, fixes agreed in-design findings, and stops only when a finding needs your decision (`AskUserQuestion` for 1–2, `crit` for 3+) |
| design-rules | When designing an interface or judging how complex a diff is |
| domain-language | When reading or editing the project's glossary in `CONTEXT.md` |
| architecture-doc | When reading or editing the project's architecture document, or changing modules, calls between modules, external systems, or stored entities |
| spike | To answer a feasibility question with throwaway code |
| brainstorming | To explore and test ideas before any design exists. Each turn covers one topic, offers two or three distinct ideas, and ends with one open question. Major topics come first, and turns get shorter when your answers do. If you stop with a major topic undecided, the agent saves a summary to `docs/brainstorms/`. You decide when the brainstorm ends |
| issues | To file and read GitHub issues |
| pull-requests | To write a pull request |
| reviewing-prs | To review other people's pull requests |
| dependencies | To add or update a dependency, or edit CI |
| review-architecture | Only when you ask. A deep design review in the style of *A Philosophy of Software Design* |
| review-security | Only when you ask. A deep security review in the style of *Designing Secure Software* |
| install-pre-commit | Only when you ask. Installs the commit check as the repository's git pre-commit hook |

### Hooks

| Hook | Event | What it does |
| --- | --- | --- |
| session-start | SessionStart | Loads the routing skill, reports unfinished specs and uncommitted changes, and records the session start time |
| commit-check | PreToolUse on Bash | Before each `git commit`, runs the dependency cooldown check and the project's check target. Blocks commits using `--no-verify`, and blocks commit messages with a semicolon or a sentence over 25 words |
| check-in | PostToolUse, PreToolUse, PermissionRequest, UserPromptSubmit, Stop, StopFailure, Interrupt | Once per session, after 60 minutes of working time, prompts the agent to ask whether a medium-scope task with multiple commits ahead should upgrade to full. Excludes waits for you longer than five minutes. Set `JOHNS_WAY_CHECKIN_MINUTES` to change the limit |
| enforce-uv | PreToolUse on Bash | Blocks commands that call `python` or `pip` directly and tells the agent to use `uv` |
| ask-dont-announce | Stop | Blocks replies where the agent announces its own decision and invites you to object, telling it to ask you instead |
| plain-reply | Stop | Blocks replies with a semicolon or a sentence over 25 words, and replies over 250 words whose first heading is not `Summary`. Tells the agent to rewrite the reply |
| gate | Stop, PreToolUse, PostToolUse, UserPromptSubmit | Holds the session while a `crit` gate is open, blocking tool calls until your next message even if a background task finishes in the meantime |

If a repository has a `justfile` with a `check` recipe, the commit check runs `just check`. Otherwise, in a project with a `pyproject.toml`, it runs `pytest` and `ruff` through `uv`. The cooldown check inspects staged changes to `uv.lock` and any `uses:` lines added to workflow files, blocking versions younger than 14 days.

In Claude Code, while the plugin is enabled, two commands are on the Bash `PATH`. `johns-way-install-pre-commit` installs the commit check as the current repository's git pre-commit hook, so commits made outside the agent pass the same check. `johns-way-release-date` prints the release date of a package version or a GitHub Action ref.

## Developing

Clone the repository, then install the checkout for Claude Code, Codex, and Antigravity:

    just install

To install for one host only, run `just install-claude`, `just install-codex`, or `just install-antigravity`.

### Claude Code

`just install` links the checkout into `~/.claude/skills/`, and Claude Code loads it as `johns-way@skills-dir`. If the marketplace copy is also installed, enable only one of the two. With both enabled, every hook runs twice. To turn the marketplace copy off, run `claude plugin disable johns-way@johns-way`.

An edit to a skill takes effect at once. After editing a hook, run `/reload-plugins` or start a new session. To load the checkout for a single session without the link, run `claude --plugin-dir .`.

### Codex

`just install` copies the checkout into `.local/codex/plugins/johns-way/`, which git ignores. It registers that copy as a local marketplace and installs `johns-way@johns-way-local`. It requires `codex`, `jq`, and `rsync`.

Run `just install` again after every edit, including after deleting a skill. Each run replaces the copy and gives it a new version suffix so Codex loads the updated files. The version in the tracked manifest stays unchanged. After each install, start a new thread and trust the hooks again in `/hooks`.

If the public Codex copy is installed, remove it first with `codex plugin remove johns-way@johns-way`. With both copies installed, Codex loads every skill and hook twice. To switch back to the public copy, remove `johns-way@johns-way-local` and the `johns-way-local` marketplace, then follow the Codex install steps above.

The local marketplace points to the checkout. If you move the checkout, run `just install` again.

### Antigravity

`just install` (or `just install-antigravity`) runs `bin/johns-way-install-antigravity`, which stages a fresh native copy under `.local/antigravity/johns-way/` (gitignored) and installs it with `agy plugin install`. It requires `agy`, `jq`, and `rsync`.

Run `just install-antigravity` again after every edit to skills, hooks, or files under `antigravity/`, including after deleting a file. Each run rebuilds the staged directory from scratch, then reinstalls it into Antigravity. Start a new conversation so Antigravity loads the updated hooks and rules.

The staging script rewrites specific lines in the staged copies of `skills/routing/SKILL.md`, `skills/pull-requests/SKILL.md`, `skills/issues/SKILL.md`, and `agents/reviewer.md` by exact string match. After editing those files, run `just check` — `tests/install_antigravity_test.sh` verifies the staged output and runs `agy plugin validate --strict` when `agy` is installed.

### Checks

    just check

`just check` runs `shellcheck` on the scripts, then the plugin validator, then the test suite. The tests are plain bash: the runner executes `tests/*_test.sh` files in parallel, running every function named `test_*` inside its own temporary directory. GitHub Actions runs the same check on every push.

### Releases

To release a new version, increment `version` in both `.claude-plugin/plugin.json` and `.codex-plugin/plugin.json`. Claude Code updates an installed copy only when the version changes.

## Layout

```
.codex-plugin/plugin.json         Codex manifest
.agents/plugins/marketplace.json  Codex public marketplace
.claude-plugin/plugin.json        Claude Code manifest
.claude-plugin/marketplace.json   lists this repository as a one-plugin marketplace
skills/<name>/SKILL.md            one skill per folder
skills/<name>/references/         reference material a review skill loads on demand
hooks/hooks.json                  hook registrations
hooks/*.sh                        hook scripts
agents/reviewer.md                the review subagent
antigravity/                      Antigravity hook shim, hooks.json, and plugin rules
bin/                              helper commands, on the Bash PATH in Claude Code
tests/                            test runner, helpers, and tests
docs/design.md                    the design
docs/2026-09-07-ousterhout-review.md  how the plugin applies three ideas from A Philosophy of Software Design
CONTEXT.md                        the glossary
CLAUDE.md                         the rules for work on this repository
AGENTS.md                         a link to CLAUDE.md, which Codex reads under this name
```

`claude_desktop_suggested_skills/` contains earlier drafts, kept for reference.
