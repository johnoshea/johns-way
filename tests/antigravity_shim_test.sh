#!/usr/bin/env bash
# Tests for antigravity/hook-shim.sh translating Antigravity protojson hook
# payloads to and from the core hooks/*.sh scripts.

root=${root:?set by tests/run.sh}
shim="$root/antigravity/hook-shim.sh"

run_shim() {
    local target=$1
    JOHNS_WAY_HOOKS_DIR="$root/hooks" PLUGIN_DATA="$CLAUDE_PLUGIN_DATA" \
        env -u CLAUDE_PLUGIN_DATA "$shim" "$target"
}

write_transcript() {
    local file=$1 text=$2
    jq -nc --arg content "$text" \
        '{step_index: 1, source: "MODEL", type: "PLANNER_RESPONSE", status: "DONE", content: $content}' \
        > "$file"
}

test_session_start_injects_routing_and_records_start_under_plugin_data() {
    make_repo
    echo "change" >> README.md
    out=$(jq -n --arg cwd "$PWD" \
        '{hookEventName: "SessionStart", conversationId: "c1", cwd: $cwd}' \
        | run_shim session-start.sh)
    msg=$(printf '%s' "$out" | jq -r '.injectSteps[0].systemMessage.systemMessage')
    assert_contains "$msg" "# Routing"
    assert_contains "$msg" "Tracked files with uncommitted changes: 1"
    [ -f "$CLAUDE_PLUGIN_DATA/sessions/c1.start" ]
}

test_pre_tool_use_denies_direct_python_with_exit_zero_and_deny_json() {
    out=$(jq -n '{hookEventName: "PreToolUse", conversationId: "c1", toolCall: {name: "run_command", args: {CommandLine: "python3 foo.py"}}}' \
        | run_shim enforce-uv.sh)
    assert_eq "deny" "$(printf '%s' "$out" | jq -r '.decision')"
    assert_contains "$(printf '%s' "$out" | jq -r '.reason')" "uv run python"
}

test_pre_tool_use_allows_uv_run_python_without_overriding_permissions() {
    out=$(jq -n '{hookEventName: "PreToolUse", conversationId: "c1", toolCall: {name: "run_command", args: {CommandLine: "uv run python foo.py"}}}' \
        | run_shim enforce-uv.sh)
    assert_eq "{}" "$(printf '%s' "$out" | jq -c '.')"
}

test_pre_tool_use_blocks_no_verify_commit_via_commit_check() {
    make_repo
    out=$(jq -n --arg cwd "$PWD" \
        '{hookEventName: "PreToolUse", conversationId: "c1", cwd: $cwd, toolCall: {name: "run_command", args: {CommandLine: "git commit --no-verify -m \"skip\""}}}' \
        | run_shim commit-check.sh)
    assert_eq "deny" "$(printf '%s' "$out" | jq -r '.decision')"
    assert_contains "$(printf '%s' "$out" | jq -r '.reason')" "--no-verify"
}

test_stop_prefers_transcript_full_and_translates_block_to_continue() {
    write_transcript "$PWD/transcript.jsonl" "truncated text without trigger"
    write_transcript "$PWD/transcript_full.jsonl" "I'll go with option A unless you object."
    out=$(jq -n --arg path "$PWD/transcript.jsonl" \
        '{hookEventName: "Stop", conversationId: "c1", terminationReason: "NO_TOOL_CALL", continuationActive: false, transcriptPath: $path}' \
        | run_shim ask-dont-announce.sh)
    assert_eq "continue" "$(printf '%s' "$out" | jq -r '.decision')"
    assert_contains "$(printf '%s' "$out" | jq -r '.reason')" "AskUserQuestion"
}

test_stop_does_not_block_when_continuation_active_or_user_canceled() {
    write_transcript "$PWD/transcript_full.jsonl" "I'll go with option A unless you object."
    out=$(jq -n --arg path "$PWD/transcript.jsonl" \
        '{hookEventName: "Stop", conversationId: "c1", terminationReason: "NO_TOOL_CALL", continuationActive: true, transcriptPath: $path}' \
        | run_shim ask-dont-announce.sh)
    assert_eq "allow" "$(printf '%s' "$out" | jq -r '.decision')"

    out=$(jq -n --arg path "$PWD/transcript.jsonl" \
        '{hookEventName: "Stop", conversationId: "c1", terminationReason: "USER_CANCELED", continuationActive: false, transcriptPath: $path}' \
        | run_shim ask-dont-announce.sh)
    assert_eq "allow" "$(printf '%s' "$out" | jq -r '.decision')"
}

test_gate_opens_on_stop_blocks_non_question_tools_and_closes_on_new_turn() {
    write_transcript "$PWD/transcript_full.jsonl" $'Spec ready.\n\n```\ncrit docs/specs/2026-12-25-port.md\n```'
    jq -n --arg path "$PWD/transcript.jsonl" \
        '{hookEventName: "Stop", conversationId: "c1", terminationReason: "NO_TOOL_CALL", transcriptPath: $path}' \
        | run_shim gate.sh >/dev/null
    assert_eq "gate" "$(cat "$CLAUDE_PLUGIN_DATA/sessions/c1.gate")"

    out=$(jq -n '{hookEventName: "PreToolUse", conversationId: "c1", toolCall: {name: "run_command", args: {CommandLine: "ls"}}}' \
        | run_shim gate.sh)
    assert_eq "deny" "$(printf '%s' "$out" | jq -r '.decision')"
    assert_contains "$(printf '%s' "$out" | jq -r '.reason')" "gate is open"

    out=$(jq -n '{hookEventName: "PreToolUse", conversationId: "c1", toolCall: {name: "ask_question", args: {questions: []}}}' \
        | run_shim gate.sh)
    assert_eq "{}" "$(printf '%s' "$out" | jq -c '.')"

    # Follow-up model call within the same turn must not close the gate.
    jq -n '{hookEventName: "PreInvocation", conversationId: "c1", invocationNum: 1, lastUserInput: "old"}' \
        | run_shim gate.sh >/dev/null
    [ -f "$CLAUDE_PLUGIN_DATA/sessions/c1.gate" ]

    # Next user turn starts at invocationNum 0 and closes the gate.
    jq -n '{hookEventName: "PreInvocation", conversationId: "c1", invocationNum: 0, lastUserInput: "Approved"}' \
        | run_shim gate.sh >/dev/null
    [ ! -f "$CLAUDE_PLUGIN_DATA/sessions/c1.gate" ]
}

test_check_in_delivers_once_on_pre_invocation_after_tools_and_excludes_waits() {
    mkdir -p "$CLAUDE_PLUGIN_DATA/sessions"
    echo $(( $(date +%s) - 65 * 60 )) > "$CLAUDE_PLUGIN_DATA/sessions/c1.start"

    # invocationNum 0 starts the turn and does not emit the check-in.
    out=$(jq -n '{hookEventName: "PreInvocation", conversationId: "c1", invocationNum: 0, lastUserInput: "go"}' \
        | run_shim check-in.sh)
    assert_eq "{}" "$(printf '%s' "$out" | jq -c '.')"

    # invocationNum > 0 delivers the check-in once as a systemMessage.
    out=$(jq -n '{hookEventName: "PreInvocation", conversationId: "c1", invocationNum: 1, lastUserInput: "go"}' \
        | run_shim check-in.sh)
    assert_contains "$(printf '%s' "$out" | jq -r '.injectSteps[0].systemMessage.systemMessage')" "Session check-in"

    out=$(jq -n '{hookEventName: "PreInvocation", conversationId: "c1", invocationNum: 2, lastUserInput: "go"}' \
        | run_shim check-in.sh)
    assert_eq "{}" "$(printf '%s' "$out" | jq -c '.')"
}

test_check_in_excludes_long_waits_for_ask_question_and_canceled_stop() {
    mkdir -p "$CLAUDE_PLUGIN_DATA/sessions"
    now=$(date +%s)
    echo $(( now - 70 * 60 )) > "$CLAUDE_PLUGIN_DATA/sessions/c1.start"

    jq -n '{hookEventName: "PreToolUse", conversationId: "c1", toolCall: {name: "ask_question", args: {}}}' \
        | JOHNS_WAY_NOW=$(( now - 30 * 60 )) run_shim check-in.sh >/dev/null
    out=$(jq -n '{hookEventName: "PreInvocation", conversationId: "c1", invocationNum: 1}' \
        | JOHNS_WAY_NOW="$now" run_shim check-in.sh)
    assert_eq "{}" "$(printf '%s' "$out" | jq -c '.')"

    echo $(( now - 70 * 60 )) > "$CLAUDE_PLUGIN_DATA/sessions/c2.start"
    jq -n '{hookEventName: "Stop", conversationId: "c2", terminationReason: "USER_CANCELED"}' \
        | JOHNS_WAY_NOW=$(( now - 30 * 60 )) run_shim check-in.sh >/dev/null
    jq -n '{hookEventName: "PreInvocation", conversationId: "c2", invocationNum: 0}' \
        | JOHNS_WAY_NOW=$(( now - 10 * 60 )) run_shim check-in.sh >/dev/null
    out=$(jq -n '{hookEventName: "PreInvocation", conversationId: "c2", invocationNum: 1}' \
        | JOHNS_WAY_NOW="$now" run_shim check-in.sh)
    assert_eq "{}" "$(printf '%s' "$out" | jq -c '.')"
}

test_shim_exits_cleanly_without_plugin_data() {
    out=$(jq -n '{hookEventName: "PreInvocation", conversationId: "c1", invocationNum: 1}' \
        | JOHNS_WAY_HOOKS_DIR="$root/hooks" env -u CLAUDE_PLUGIN_DATA -u PLUGIN_DATA "$shim" check-in.sh)
    assert_eq "{}" "$(printf '%s' "$out" | jq -c '.')"
}
