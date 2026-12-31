#!/usr/bin/env bash
# Tests for bin/johns-way-install-antigravity.

root=${root:?set by tests/run.sh}

make_checkout() {
    local dest=$1
    mkdir -p "$dest"
    cp -R "$root/.claude-plugin" "$root/antigravity" "$root/bin" "$root/hooks" "$root/skills" "$root/agents" "$dest/"
}

test_antigravity_install_stages_plugin_without_plainly() {
    make_checkout 'checkout with spaces'
    mkdir -p fake-bin
    cat > fake-bin/agy <<'EOF'
#!/usr/bin/env bash
printf '%s\n' "$*" >> "$INSTALL_LOG"
EOF
    chmod +x fake-bin/agy
    export INSTALL_LOG="$PWD/install.log"

    PATH="$PWD/fake-bin:$PATH" bash 'checkout with spaces/bin/johns-way-install-antigravity'

    local plugin='checkout with spaces/.local/antigravity/johns-way'
    [ -f "$plugin/plugin.json" ]
    [ -f "$plugin/hooks.json" ]
    [ -f "$plugin/rules/AGENTS.md" ]
    [ -x "$plugin/hooks/antigravity-shim.sh" ]
    [ ! -e "$plugin/hooks/hooks.json" ]
    [ ! -e "$plugin/hooks/plain-reply.sh" ]
    [ ! -e "$plugin/.claude-plugin" ]

    assert_eq "johns-way" "$(jq -r .name "$plugin/plugin.json")"
    assert_eq "$(jq -r .version "$root/.claude-plugin/plugin.json")" "$(jq -r .version "$plugin/plugin.json")"
    assert_not_contains "$(cat "$plugin/hooks.json")" "plain-reply.sh"

    assert_not_contains "$(cat "$plugin/skills/routing/SKILL.md")" "plainly"
    assert_not_contains "$(cat "$plugin/skills/routing/SKILL.md")" "over 25 words"
    assert_not_contains "$(cat "$plugin/skills/pull-requests/SKILL.md")" "plainly"
    assert_not_contains "$(cat "$plugin/skills/issues/SKILL.md")" "plainly"

    assert_contains "$(cat 'checkout with spaces/skills/routing/SKILL.md')" "Run the plainly skill"
    assert_contains "$(cat 'checkout with spaces/skills/pull-requests/SKILL.md')" "Run the plainly skill"
    assert_contains "$(cat 'checkout with spaces/skills/issues/SKILL.md')" "Run the plainly skill"
    assert_contains "$(cat install.log)" "plugin install"
}

test_staged_commit_check_allows_long_sentences_and_blocks_no_verify() {
    make_checkout checkout
    mkdir -p fake-bin repo
    printf '#!/usr/bin/env bash\nexit 0\n' > fake-bin/agy
    chmod +x fake-bin/agy
    PATH="$PWD/fake-bin:$PATH" bash checkout/bin/johns-way-install-antigravity

    local plugin='checkout/.local/antigravity/johns-way'
    (cd repo && make_repo)
    local long_msg="This commit message intentionally contains more than twenty five words in a single sentence; it also includes a semicolon to verify that the staged Antigravity commit check allows it."
    out=$(jq -n --arg cwd "$PWD/repo" --arg msg "$long_msg" \
        '{hookEventName: "PreToolUse", conversationId: "c1", cwd: $cwd, toolCall: {name: "run_command", args: {CommandLine: ("git commit -m \"" + $msg + "\"")}}}' \
        | "$plugin/hooks/antigravity-shim.sh" commit-check.sh)
    assert_eq "{}" "$(printf '%s' "$out" | jq -c '.')"

    out=$(jq -n --arg cwd "$PWD/repo" \
        '{hookEventName: "PreToolUse", conversationId: "c1", cwd: $cwd, toolCall: {name: "run_command", args: {CommandLine: "git commit --no-verify -m \"short\""}}}' \
        | "$plugin/hooks/antigravity-shim.sh" commit-check.sh)
    assert_eq "deny" "$(printf '%s' "$out" | jq -r '.decision')"
}

test_antigravity_install_refreshes_edits_and_removes_deleted_files() {
    make_checkout checkout
    mkdir -p fake-bin
    printf '#!/usr/bin/env bash\nexit 0\n' > fake-bin/agy
    chmod +x fake-bin/agy

    echo obsolete > checkout/skills/routing/obsolete.md
    PATH="$PWD/fake-bin:$PATH" bash checkout/bin/johns-way-install-antigravity
    local plugin='checkout/.local/antigravity/johns-way'
    [ -f "$plugin/skills/routing/obsolete.md" ]

    rm checkout/skills/routing/obsolete.md
    PATH="$PWD/fake-bin:$PATH" bash checkout/bin/johns-way-install-antigravity
    [ ! -e "$plugin/skills/routing/obsolete.md" ]
}

test_antigravity_install_stops_when_agy_install_fails() {
    make_checkout checkout
    mkdir -p fake-bin
    printf '#!/usr/bin/env bash\nexit 17\n' > fake-bin/agy
    chmod +x fake-bin/agy

    local status=0
    PATH="$PWD/fake-bin:$PATH" bash checkout/bin/johns-way-install-antigravity || status=$?
    assert_eq 17 "$status"
}

test_staged_antigravity_plugin_passes_agy_validate_when_available() {
    command -v agy >/dev/null || return 0
    make_checkout checkout
    mkdir -p fake-bin
    # Stub only plugin install so the test does not touch ~/.gemini/config;
    # forward validate to the real agy binary.
    real_agy=$(command -v agy)
    cat > fake-bin/agy <<EOF
#!/usr/bin/env bash
if [ "\${1:-}" = plugin ] && [ "\${2:-}" = install ]; then
    exit 0
fi
exec "$real_agy" "\$@"
EOF
    chmod +x fake-bin/agy

    local expected_skills
    expected_skills=$(printf '%s\n' checkout/skills/*/SKILL.md | wc -l | tr -d ' ')
    PATH="$PWD/fake-bin:$PATH" bash checkout/bin/johns-way-install-antigravity
    out=$("$real_agy" plugin validate --strict checkout/.local/antigravity/johns-way)
    assert_contains "$out" "skills $expected_skills"
    assert_contains "$out" "agents 1"
    assert_contains "$out" "rules 1"
    assert_contains "$out" "hooks 1"
}
