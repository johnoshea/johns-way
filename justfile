check: lint test

# Install the checkout for all hosts; rerun after edits for Codex and Antigravity.
install: install-claude install-codex install-antigravity

install-claude:
    mkdir -p ~/.claude/skills
    ln -sfn "{{justfile_directory()}}" ~/.claude/skills/johns-way

install-codex:
    bin/johns-way-install-codex

install-antigravity:
    bin/johns-way-install-antigravity

test:
    tests/run.sh

lint:
    shellcheck hooks/*.sh antigravity/*.sh tests/*.sh bin/*
    claude plugin validate .
