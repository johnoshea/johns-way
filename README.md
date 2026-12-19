# johns-way

johns-way is a plugin for Claude Code and Codex. It gives the agent one fixed way of working on a codebase.

With the plugin installed, the agent:

- puts every request on a path before it starts work
- writes a test before it writes the code
- writes a one-page spec before large work
- makes one commit per task, so that git is the progress record
- hands finished work to a second agent for review
- rewrites every commit message in plain language before it commits

Hooks enforce the rules that a script can check:

- Every commit passes the project's checks.
- Commit messages and replies use short sentences.
- A dependency version is at least 14 days old.
- Python runs through uv.
- The agent asks you about any decision that is yours to make.

The plugin is for one person who works alone and commits straight to main. It is opinionated. Read the [design](docs/design.md) for what the plugin does and why.

## Install

### Claude Code

Add this repository as a marketplace, then install the plugin from it:

    /plugin marketplace add johnoshea/johns-way
    /plugin install johns-way@johns-way

Each skill is then available as `/johns-way:<skill>`. The SessionStart hook loads the routing rules at the start of every session.

Install these tools:

- `bash`, `git`, and `jq`, for the hooks
- `curl` and `gh`, for the dependency cooldown, which looks up release dates on PyPI and GitHub
- `uv`, for Python projects
- `just`, for projects with a justfile
- `crit`, for the spec and review gates

### Codex

Use a Codex CLI that has the `codex plugin` command. The plugin was tested with version 0.153.4. Add this repository as a marketplace, then install the plugin from it:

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

OpenAI documents [plugin packaging](https://developers.openai.com/plugins/build/plugins) and [hook setup](https://learn.chatgpt.com/docs/hooks).

## How it works

### Paths

The agent puts every request on a path before it starts work. It picks the smallest path that fits the request and names that path in one line. You can name a path in your request. You can also ask for a smaller path at any time.

| Path | When | Process |
| --- | --- | --- |
| Small | The change stays inside one module and fits in one commit | A test first, then one commit |
| Medium | The change is to an interface, a second module, or a persisted shape, in a flow that already exists | A design in one chat message, test-first commits, then a review |
| Full | The work is a new flow or subsystem, or includes a decision that is expensive to reverse | Requirements, a spec with an ordered task list, one commit per task, then a review |
| Spike | The request is a question | Throwaway code on a branch, then a one-paragraph answer. The agent deletes the branch |
| Brainstorm | You ask to brainstorm, explore, or validate ideas | Many turns in plain chat, one topic per turn. The agent writes no files until you end the brainstorm |

The agent moves to a larger path only after you confirm, and only for one of three reasons:

- The change includes a second module's interface.
- The change includes a persisted data shape.
- The work includes a decision that is expensive to reverse.

### Specs and progress

On the full path, the agent writes a spec to `docs/specs/YYYY-MM-DD-<topic>.md`. The spec contains the design and a numbered task list. The agent makes one commit per task, and ends each commit message with two trailers:

    Spec: docs/specs/2026-09-02-foo.md
    Task: 3

The commits are the progress record, so the spec is never edited to track progress. At the start of every session, the SessionStart hook lists each spec that has unfinished tasks, the next task in each, and any uncommitted changes.

### Skills

| Skill | When the agent uses it, and what it covers |
| --- | --- |
| routing | In every session. The SessionStart hook loads it. It contains the paths and the definition of done |
| requirements | Before it designs medium or full work. The agent states the purpose for you to correct. It then asks numbered questions in rounds, each with a recommended answer |
| spec | For full work. The agent sketches two approaches, writes the spec, and lists challenges to its own draft. It then notifies you and stops for your review |
| tdd | For every code change. It contains the Canon TDD loop and the deletion test that every test must pass |
| implementing | While it works through a task list. It covers one commit per task, resuming in a later session, and amending a spec that proves wrong |
| debugging | For any bug or failing test. The agent finds the cause before it writes a fix |
| reviewing-own-work | After the last commit of medium or full work. The agent starts the reviewer agent and writes the reviewer's findings to a file for crit. It then notifies you and stops for your comments |
| design-rules | When it designs an interface, or judges how complex a diff is |
| domain-language | When it reads or edits the project's glossary in `CONTEXT.md` |
| spike | To answer a feasibility question with throwaway code |
| brainstorming | To explore and test ideas before any design exists. Each turn covers one topic, offers two or three different ideas, and ends with one open question. You decide when the brainstorm ends |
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
| check-in | PostToolUse | Once per session, after 60 minutes, tells the agent to ask you whether medium work should upgrade to full. Set `JOHNS_WAY_CHECKIN_MINUTES` to change the limit |
| enforce-uv | PreToolUse on Bash | Blocks a command that calls python or pip directly, and tells the agent to use uv |
| ask-dont-announce | Stop | Blocks a reply in which the agent announces its own decision and invites you to object. Tells the agent to ask you instead |
| plain-reply | Stop | Blocks a reply that has a semicolon or a sentence of more than 25 words. Also blocks a reply of more than 250 words, unless its first heading is Summary. Tells the agent to rewrite the reply |
| gate | Stop, PreToolUse, PostToolUse, UserPromptSubmit | Holds the session while a crit gate is open. Blocks tool calls until your next message, including when a background task finishes in the meantime |

The check target is `just check` when the justfile has a check recipe. Otherwise, in a project with a pyproject.toml, the check target is pytest and ruff, run through uv. The cooldown check reads the staged `uv.lock` and any `uses:` lines added to workflow files. It blocks a version that was released less than 14 days ago.

In Claude Code, while the plugin is enabled, two commands are on the Bash PATH. `johns-way-install-pre-commit` installs the commit check as the current repository's git pre-commit hook, so that commits made outside the agent pass the same check. `johns-way-release-date` prints the release date of a package version or an Action ref.

## Developing

Clone the repository, then install the checkout for Claude Code and Codex:

    just install

To install for one host only, run `just install-claude` or `just install-codex`.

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
bin/                              helper commands, on the Bash PATH in Claude Code
tests/                            test runner, helpers, and tests
docs/design.md                    the design
docs/2026-09-07-ousterhout-review.md  how the plugin applies three ideas from A Philosophy of Software Design
CONTEXT.md                        the glossary
CLAUDE.md                         the rules for work on this repository
AGENTS.md                         a link to CLAUDE.md, which Codex reads under this name
```

`claude_desktop_suggested_skills/` contains earlier drafts, kept for reference.
