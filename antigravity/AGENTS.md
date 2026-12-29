# johns-way in Antigravity

When following `johns-way` skills in Antigravity:

- Where a skill names `AskUserQuestion`, use `ask_question` for multiple-choice questions, or ask in plain text and wait for yes/no or open-ended questions.
- Where `reviewing-own-work` dispatches the `johns-way:reviewer` agent, invoke the bundled `reviewer` subagent with `invoke_subagent`.
- Helper commands in `bin/` (`johns-way-install-pre-commit`, `johns-way-release-date`) are not on PATH. Run them by path under this plugin's root (`../..` from any `johns-way` skill).
- Do not invoke the `plainly` skill on commit messages, pull request descriptions, or issue text unless the user explicitly asks for a rewrite.
- Project judgment rules live in `AGENTS.md` or `GEMINI.md` (and `CLAUDE.md` when linked).
