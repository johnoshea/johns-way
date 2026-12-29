#!/usr/bin/env bash
# Tests for hooks/check-in.sh, the session check-in.
# tests/run.sh sets CLAUDE_PLUGIN_DATA to a fresh directory for every test.

root=${root:?set by tests/run.sh}

# Records a session start $1 minutes ago, the way session-start.sh does.
started_minutes_ago() {
    mkdir -p "$CLAUDE_PLUGIN_DATA/sessions"
    echo $(( $(date +%s) - $1 * 60 )) > "$CLAUDE_PLUGIN_DATA/sessions/s1.start"
}

check_in() {
    echo '{"hook_event_name": "PostToolUse", "session_id": "s1", "tool_name": "Bash"}' \
        | "$root/hooks/check-in.sh" \
        | jq -r '.hookSpecificOutput.additionalContext // empty'
}

test_no_start_record_prints_nothing() {
    assert_eq "" "$(check_in)"
}

test_before_the_limit_prints_nothing() {
    started_minutes_ago 30
    assert_eq "" "$(check_in)"
}

test_after_the_limit_delivers_the_check_in_once() {
    started_minutes_ago 61
    first=$(check_in)
    assert_contains "$first" "Session check-in"
    assert_contains "$first" "AskUserQuestion"
    assert_contains "$first" "multiple commits ahead"
    assert_contains "$first" "During review, final checks"
    assert_eq "" "$(check_in)"
}

test_the_limit_is_configurable() {
    started_minutes_ago 5
    assert_eq "" "$(check_in)"
    assert_contains "$(JOHNS_WAY_CHECKIN_MINUTES=4 check_in)" "Session check-in"
}

test_compaction_keeps_the_start_time() {
    started_minutes_ago 61
    echo '{"hook_event_name": "SessionStart", "session_id": "s1", "source": "compact"}' | "$root/hooks/session-start.sh" >/dev/null
    assert_contains "$(check_in)" "Session check-in"
}

test_session_start_records_the_start_and_clears_a_previous_notification() {
    mkdir -p "$CLAUDE_PLUGIN_DATA/sessions"
    touch "$CLAUDE_PLUGIN_DATA/sessions/s1.notified"
    echo '{"hook_event_name": "SessionStart", "session_id": "s1"}' | "$root/hooks/session-start.sh" >/dev/null
    [ -f "$CLAUDE_PLUGIN_DATA/sessions/s1.start" ]
    [ ! -f "$CLAUDE_PLUGIN_DATA/sessions/s1.notified" ]
    assert_eq "" "$(check_in)"
}

# Sends hook event JSON $2 to check-in.sh as if it arrived $1 minutes ago.
event_minutes_ago() {
    printf '%s' "$2" | JOHNS_WAY_NOW=$(( $(date +%s) - $1 * 60 )) "$root/hooks/check-in.sh" >/dev/null
}

stop_event='{"hook_event_name": "Stop", "session_id": "s1"}'
prompt_event='{"hook_event_name": "UserPromptSubmit", "session_id": "s1", "prompt": "carry on"}'

test_a_long_wait_for_the_user_after_a_turn_is_not_counted() {
    started_minutes_ago 70
    event_minutes_ago 30 "$stop_event"
    event_minutes_ago 10 "$prompt_event"
    assert_eq "" "$(check_in)"
}

test_a_wait_of_under_five_minutes_is_counted() {
    started_minutes_ago 62
    event_minutes_ago 30 "$stop_event"
    event_minutes_ago 27 "$prompt_event"
    assert_contains "$(check_in)" "Session check-in"
}

test_a_long_wait_for_an_answer_to_a_question_is_not_counted() {
    started_minutes_ago 70
    event_minutes_ago 30 '{"hook_event_name": "PreToolUse", "session_id": "s1", "tool_name": "AskUserQuestion"}'
    assert_eq "" "$(check_in)"
}

test_a_long_wait_for_an_answer_in_codex_is_not_counted() {
    started_minutes_ago 70
    event_minutes_ago 30 '{"hook_event_name": "PreToolUse", "session_id": "s1", "tool_name": "request_user_input"}'
    assert_eq "" "$(check_in)"
}

test_a_long_wait_at_a_permission_prompt_is_not_counted() {
    started_minutes_ago 70
    event_minutes_ago 30 '{"hook_event_name": "PermissionRequest", "session_id": "s1", "tool_name": "Bash"}'
    assert_eq "" "$(check_in)"
}

test_a_slow_command_is_counted() {
    started_minutes_ago 70
    event_minutes_ago 30 '{"hook_event_name": "PreToolUse", "session_id": "s1", "tool_name": "Bash"}'
    assert_contains "$(check_in)" "Session check-in"
}

test_a_new_session_drops_a_wait_left_by_the_last_one() {
    started_minutes_ago 70
    event_minutes_ago 30 "$stop_event"
    echo '{"hook_event_name": "SessionStart", "session_id": "s1", "source": "clear"}' | "$root/hooks/session-start.sh" >/dev/null
    assert_contains "$(JOHNS_WAY_CHECKIN_MINUTES=0 check_in)" "Session check-in"
}

test_a_long_wait_after_an_interrupt_is_not_counted() {
    started_minutes_ago 70
    event_minutes_ago 30 '{"hook_event_name": "Interrupt", "session_id": "s1", "source": "user", "reason": "stop"}'
    event_minutes_ago 10 "$prompt_event"
    assert_eq "" "$(check_in)"
}

test_the_check_in_is_delivered_only_on_post_tool_use() {
    started_minutes_ago 61
    assert_eq "" "$(printf '%s' "$prompt_event" | "$root/hooks/check-in.sh")"
    assert_contains "$(check_in)" "Session check-in"
}

test_text_in_a_state_file_is_never_run_as_a_command() {
    started_minutes_ago 70
    # The values are written literally: bash arithmetic would execute the embedded command if unvalidated.
    # shellcheck disable=SC2016
    echo 'a[$(touch ran-from-waiting)]' > "$CLAUDE_PLUGIN_DATA/sessions/s1.waiting"
    check_in >/dev/null
    # shellcheck disable=SC2016
    echo 'a[$(touch ran-from-start)]' > "$CLAUDE_PLUGIN_DATA/sessions/s1.start"
    check_in >/dev/null
    [ ! -e ran-from-waiting ]
    [ ! -e ran-from-start ]
}

test_a_long_wait_after_an_api_error_ends_the_turn_is_not_counted() {
    started_minutes_ago 70
    event_minutes_ago 30 '{"hook_event_name": "StopFailure", "session_id": "s1", "error": "rate_limit"}'
    event_minutes_ago 10 "$prompt_event"
    assert_eq "" "$(check_in)"
}

test_without_a_plugin_data_directory_exits_cleanly_and_prints_nothing() {
    output=$(unset CLAUDE_PLUGIN_DATA; check_in)
    assert_eq "" "$output"
}
