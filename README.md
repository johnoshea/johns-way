# johns-way

johns-way is a plugin for Claude Code and Codex. It gives the agent an opinionated way of working on code, based in part on John Ousterhout's "A Philosophy of Software Design".

With the plugin installed, the agent:

- sets the scope of each request (small, medium, or full) before it starts work
- writes tests before writing code
- writes a one-page spec before large work
- makes one commit per task
- sends finished work to a second agent for review
- rewrites every commit message in plain language before it commits

The plugin adds the following hooks:

- Tests pass on every commit.
- Commit messages and replies use short sentences.
- A 14-day cooldown period for dependencies.
- Python runs through uv.
- The agent asks before it acts on a choice. A reply such as "I'll do X unless you object" is blocked.

See the [design docs](docs/design.md) for more details.

## Install

### Claude Code

Add this repository as a marketplace, then install the plugin from it:

    /plugin marketplace add johnoshea/johns-way
    /plugin install johns-way@johns-way

Each skill is then available as `/johns-way:<skill>`. The SessionStart hook loads the routing rules at the start of every session.

The plugin assumes these tools are available:

- `bash`, `git`, and `jq`, for the hooks
- `curl` and `gh`, for the dependency cooldown, which looks up release dates on PyPI and GitHub
- `uv`, for Python projects
- `just`, for projects with a justfile
- `crit`, for the spec and review gates

### Codex

Add this repository as a marketplace, then install the plugin from it:

    codex plugin marketplace add johnoshea/johns-way
    codex plugin add johns-way@johns-way

Codex runs a plugin's hooks only after you trust them. After you install the plugin:

1. Start a new thread.
2. In the CLI, open `/hooks`, review the plugin's hooks, and trust them.
3. Start another new thread, so that the SessionStart hook loads the routing rules.

In the CLI, select a skill with the skill picker (`$`). In the app, ask Codex to use johns-way, or choose a skill from the composer.

Both hosts use the same skills and hooks. Codex differs from Claude Code in five ways:

- Where a skill names AskUserQuestion, Codex uses its own question tool, `request_user_input`. By default that tool is available only in Plan mode. In other modes, the agent asks in chat and waits.
- For the review, Codex starts a general subagent and gives it the instructions in `agents/reviewer.md`. Codex has no named reviewer agent. If your Codex has no subagents, run the review in a separate thread.
- Codex leaves `bin/` off the PATH, so the agent runs each helper command by its path inside the plugin.
- Codex reads `AGENTS.md` and ignores `CLAUDE.md`. Put your own judgment rules in `AGENTS.md`.
- Codex has no notices for finished background tasks, so the gate hook only blocks tool calls until your next message.

The hooks run only in a Codex build that supports plugin hooks, and only after you trust them. Without the hooks, the skills still work. You then ask for the routing skill yourself, and no script enforces the mechanical rules. Install the same tools as for Claude Code.

To update a copy installed from the public marketplace:

    codex plugin marketplace upgrade johns-way
    codex plugin add johns-way@johns-way

Then start a new thread and trust the hooks again in `/hooks`. Codex asks for trust again whenever a file in the plugin changes, and runs no hook until you give it. To uninstall:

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

Before it starts work, the agent chooses a scope for the request. The scope sets the process that the agent follows, as the table shows. The agent picks the smallest scope that fits the request, and tells you its pick in one line. You can name a scope in your request. You can also ask for a smaller scope at any time.

| Scope | When | Process |
| --- | --- | --- |
| Small | The change stays inside one module and fits in one commit | A test first, then one commit |
| Medium | The change is to an interface, a second module, or a persisted shape, in a flow that already exists | A design in one chat message, test-first commits, then a review |
| Full | The work is a new flow or subsystem, or includes a decision that is expensive to reverse | Requirements, a spec with an ordered task list, one commit per task, then a review |
| Spike | The request is a question | Throwaway code on a branch, then a one-paragraph answer. The agent deletes the branch |
| Brainstorm | You ask to brainstorm, explore, or validate ideas | Many turns in plain chat, one topic per turn. The agent writes a file only when you stop with a big topic undecided, or when you ask for one |

The agent moves to a larger scope only after you confirm. It asks you in four cases:

- The change includes a second module's interface.
- The change includes a persisted data shape.
- The work includes a decision that is expensive to reverse.
- The agent has worked for 60 minutes in the session, and medium implementation still has multiple commits ahead. The agent then asks whether to continue as medium or upgrade to full. A wait for you of more than five minutes is left out of the 60.

### Specs and progress

For full-scope work, the agent writes a spec to `docs/specs/YYYY-MM-DD-<topic>.md`. The spec contains the design and a numbered task list. The agent makes one commit per task, and ends each commit message with two metadata items:

    Spec: docs/specs/2026-09-02-foo.md
    Task: 3

The commits are the progress record, so the spec is never edited to track progress. When later work changes a finished spec's decisions or interfaces, the agent adds a dated entry to its Amendments section in the same commit. At the start of every session, the SessionStart hook lists each spec that has unfinished tasks, the next task in each, and any uncommitted changes.

### Skills

| Skill | When the agent uses it, and what it covers |
| --- | --- |
| routing | In every session. The SessionStart hook loads it. It contains the scopes and the definition of done |
| requirements | Before it designs medium or full work. The agent states the purpose, giving you the option to amend it. It then asks numbered questions in rounds, each with a recommended answer |
| spec | For full work. The agent sketches two approaches, writes the spec, fixes self-check issues in the draft, and notifies you for review |
| tdd | For every code change. It contains the Canon TDD loop and the deletion test that every test must pass |
| implementing | While it works through a task list. It covers one commit per task, resuming in a later session, and amending a spec when it proves wrong |
| debugging | For any bug or failing test. The agent finds the cause before it writes a fix |
| reviewing-own-work | After the last commit of medium or full work. The agent starts the reviewer, fixes agreed in-design findings, and stops only when a finding needs your decision (`AskUserQuestion` for 1–2, `crit` for 3+) |
| design-rules | When it designs an interface, or judges how complex a diff is |
| domain-language | When it reads or edits the project's glossary in `CONTEXT.md` |
| architecture-doc | When it reads or edits the project's architecture document, or changes modules, cross-module calls, external systems, or stored entities |
| spike | To answer a feasibility question with throwaway code |
| brainstorming | To explore and test ideas before any design exists. Each turn covers one topic, offers two or three different ideas, and ends with one open question. Big topics come first, and turns get shorter when your answers do. If you stop with a big topic undecided, the agent saves the account to `docs/brainstorms/`. You decide when the brainstorm ends |
| issues | To file and read GitHub issues |
| pull-requests | To write a pull request |
| reviewing-prs | To review other people's pull requests |
| dependencies | To add or update a dependency, or to edit CI |
| review-architecture | Only when you ask. A deep design review in the style of A Philosophy of Software Design |
| review-security | Only when you ask. A deep security review in the style of Designing Secure Software |
| install-pre-commit | Only when you ask. The agent installs the commit check as the repository's git pre-commit hook |

### Hooks

| Hook | Event | What it does |
| --- | --- | --- |
| session-start | SessionStart | Loads the routing skill. Reports unfinished specs and uncommitted changes. Records the session's start time |
| commit-check | PreToolUse on Bash | Before each `git commit`, runs the dependency cooldown, then the project's check target. Blocks a commit that uses `--no-verify`. Blocks a commit message that has a semicolon or a sentence of more than 25 words |
| check-in | PostToolUse, PreToolUse, PermissionRequest, UserPromptSubmit, Stop, StopFailure, Interrupt | Once per session, after the agent has worked for 60 minutes, tells the agent to ask you whether medium implementation with multiple commits ahead should upgrade to full. Leaves out any wait for you of more than five minutes. Set `JOHNS_WAY_CHECKIN_MINUTES` to change the limit |
| enforce-uv | PreToolUse on Bash | Blocks a command that calls python or pip directly, and tells the agent to use uv |
| ask-dont-announce | Stop | Blocks a reply in which the agent announces its own decision and invites you to object. Tells the agent to ask you instead |
| plain-reply | Stop | Blocks a reply that has a semicolon or a sentence of more than 25 words. Also blocks a reply of more than 250 words, unless its first heading is Summary. Tells the agent to rewrite the reply |
| gate | Stop, PreToolUse, PostToolUse, UserPromptSubmit | Holds the session while a crit gate is open. Blocks tool calls until your next message, including when a background task finishes in the meantime |

If a `justfile` is present with a `just check` recipe, that's used to check code. Otherwise, in a project with a pyproject.toml, the check target is pytest and ruff, run through uv. The cooldown check reads the staged `uv.lock` and any `uses:` lines added to workflow files. It blocks a version that is still within our 14-day cooldown period.

In Claude Code, while the plugin is enabled, two commands are on the Bash PATH. `johns-way-install-pre-commit` installs the commit check as the current repository's git pre-commit hook, so that commits made outside the agent pass the same check. `johns-way-release-date` prints the release date of a package version or an Action ref.

## Developing

Clone the repository, then install the checkout for Claude Code, Codex, and Antigravity:

    just install

To install for one host only, run `just install-claude`, `just install-codex`, or `just install-antigravity`.

### Claude Code

`just install` links the checkout into `~/.claude/skills/`, and Claude Code loads it as `johns-way@skills-dir`. If the marketplace copy is also installed, enable only one of the two. With both enabled, every hook runs twice. To turn the marketplace copy off, run `claude plugin disable johns-way@johns-way`.

An edit to a skill takes effect at once. After an edit to a hook, run `/reload-plugins` or start a new session. To load the checkout for one session without the link, run `claude --plugin-dir .`.

### Codex

`just install` copies the checkout into `.local/codex/plugins/johns-way/`, which git ignores. It registers that copy as a local marketplace and installs `johns-way@johns-way-local`. It requires `codex`, `jq`, and `rsync`.

Run `just install` again after every edit, including after you delete a skill. Each run replaces the copy and gives it a new version suffix, so that Codex loads the new copy. The version in the tracked manifest stays the same. After each install, start a new thread and trust the hooks again in `/hooks`.

If the public Codex copy is installed, remove it first with `codex plugin remove johns-way@johns-way`. With both copies installed, Codex loads every skill and hook twice. To switch back to the public copy, remove `johns-way@johns-way-local` and the `johns-way-local` marketplace, then follow the Codex install steps above.

The local marketplace points at the checkout. If you move the checkout, run `just install` again.

### Checks

    just check

`just check` runs shellcheck on the scripts, then the plugin validator, then the tests. The tests are plain bash. The test runner runs every function named `test_*` in `tests/*_test.sh` in its own temporary directory. GitHub Actions runs the same check on every push.

### Releases

To release, raise `version` in both `.claude-plugin/plugin.json` and `.codex-plugin/plugin.json`. Claude Code updates an installed copy only when the version changes.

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
