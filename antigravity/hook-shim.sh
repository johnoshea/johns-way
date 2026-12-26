#!/usr/bin/env bash
# Translates Antigravity camelCase protojson hook payloads to and from the
# Claude Code / Codex hook scripts under hooks/.
set -euo pipefail

target=${1:?hook script name required}
script_dir=$(cd "$(dirname "$0")" && pwd)
hooks_dir=${JOHNS_WAY_HOOKS_DIR:-$script_dir}
hook_script="$hooks_dir/$target"

if [ -z "${CLAUDE_PLUGIN_DATA:-}" ] && [ -n "${PLUGIN_DATA:-}" ]; then
    export CLAUDE_PLUGIN_DATA="$PLUGIN_DATA"
fi

input=$(cat)
event=$(printf '%s' "$input" | jq -r '.hookEventName // empty')

emit_system_message() {
    local msg=$1
    if [ -n "$msg" ]; then
        jq -nc --arg msg "$msg" '{injectSteps: [{systemMessage: {systemMessage: $msg}}]}'
    else
        printf '{}\n'
    fi
}

# Reads the last non-empty assistant reply from Antigravity's transcript.
# Prefers transcript_full.jsonl over the compact transcript.jsonl, which truncates long replies.
extract_last_message() {
    local transcript full_path source_file
    transcript=$(printf '%s' "$input" | jq -r '.transcriptPath // ""')
    [ -n "$transcript" ] || return 0
    full_path="$(dirname "$transcript")/transcript_full.jsonl"
    if [ -f "$full_path" ]; then
        source_file=$full_path
    elif [ -f "$transcript" ]; then
        source_file=$transcript
    else
        return 0
    fi
    tail -n 400 "$source_file" 2>/dev/null \
        | jq -R 'fromjson? // empty' 2>/dev/null \
        | jq -s -r '[.[]
            | select(.type == "PLANNER_RESPONSE" and (.content | type == "string") and (.content | length > 0))
            | .content] | last // ""' 2>/dev/null
}

translate_pre_tool_input() {
    printf '%s' "$input" | jq -c '
        (.toolCall.name // "") as $name |
        (.toolCall.args // {}) as $args |
        (if $name == "run_command" then {tool_name: "Bash", tool_input: {command: ($args.CommandLine // "")}}
         elif $name == "ask_question" then {tool_name: "AskUserQuestion", tool_input: $args}
         elif $name == "read_file" then {tool_name: "Read", tool_input: {file_path: ($args.Path // "")}}
         else {tool_name: $name, tool_input: $args}
         end) + {
            hook_event_name: "PreToolUse",
            session_id: (.conversationId // ""),
            cwd: (.cwd // .workspacePaths[0] // "")
        }
    '
}

handle_session_start() {
    local payload out context
    payload=$(printf '%s' "$input" | jq -c '{
        hook_event_name: "SessionStart",
        session_id: (.conversationId // ""),
        cwd: (.cwd // .workspacePaths[0] // "")
    }')
    out=$(printf '%s' "$payload" | "$hook_script")
    context=$(printf '%s' "$out" | jq -r '.hookSpecificOutput.additionalContext // empty')
    emit_system_message "$context"
}

handle_pre_tool_use() {
    local payload err_file err rc=0
    payload=$(translate_pre_tool_input)
    err_file=$(mktemp)
    printf '%s' "$payload" | "$hook_script" >/dev/null 2>"$err_file" || rc=$?
    err=$(cat "$err_file")
    rm -f "$err_file"
    if [ "$rc" -eq 2 ]; then
        jq -nc --arg reason "$err" '{decision: "deny", reason: $reason}'
        return 0
    fi
    if [ "$rc" -eq 0 ]; then
        printf '{}\n'
        return 0
    fi
    printf '%s\n' "$err" >&2
    return "$rc"
}

handle_pre_invocation() {
    local invocation_num payload out context
    invocation_num=$(printf '%s' "$input" | jq -r '.invocationNum // 0')
    case "$target" in
        gate.sh)
            if [ "$invocation_num" -ne 0 ]; then
                printf '{}\n'
                return 0
            fi
            payload=$(printf '%s' "$input" | jq -c '{
                hook_event_name: "UserPromptSubmit",
                session_id: (.conversationId // ""),
                prompt: (.lastUserInput // "")
            }')
            ;;
        check-in.sh)
            if [ "$invocation_num" -eq 0 ]; then
                payload=$(printf '%s' "$input" | jq -c '{
                    hook_event_name: "UserPromptSubmit",
                    session_id: (.conversationId // ""),
                    prompt: (.lastUserInput // "")
                }')
            else
                payload=$(printf '%s' "$input" | jq -c '{
                    hook_event_name: "PostToolUse",
                    session_id: (.conversationId // ""),
                    tool_name: "Bash"
                }')
            fi
            ;;
        *)
            printf '{}\n'
            return 0
            ;;
    esac
    out=$(printf '%s' "$payload" | "$hook_script")
    context=$(printf '%s' "$out" | jq -r '.hookSpecificOutput.additionalContext // empty')
    emit_system_message "$context"
}

handle_stop() {
    local reason payload last out decision block_reason
    reason=$(printf '%s' "$input" | jq -r '.terminationReason // ""')
    if [ "$target" = "check-in.sh" ]; then
        payload=$(printf '%s' "$input" | jq -c '{
            hook_event_name: "Stop",
            session_id: (.conversationId // "")
        }')
        printf '%s' "$payload" | "$hook_script" >/dev/null
        printf '{"decision":"allow"}\n'
        return 0
    fi
    if [ -n "$reason" ] && [ "$reason" != "NO_TOOL_CALL" ]; then
        printf '{"decision":"allow"}\n'
        return 0
    fi
    last=$(extract_last_message)
    payload=$(printf '%s' "$input" | jq -c --arg last "$last" '{
        hook_event_name: "Stop",
        session_id: (.conversationId // ""),
        stop_hook_active: (.continuationActive // false),
        last_assistant_message: $last
    }')
    out=$(printf '%s' "$payload" | "$hook_script")
    decision=$(printf '%s' "$out" | jq -r '.decision // ""')
    block_reason=$(printf '%s' "$out" | jq -r '.reason // ""')
    if [ "$decision" = "block" ]; then
        jq -nc --arg reason "$block_reason" '{decision: "continue", reason: $reason}'
    else
        printf '{"decision":"allow"}\n'
    fi
}

case "$event" in
    SessionStart) handle_session_start ;;
    PreToolUse) handle_pre_tool_use ;;
    PreInvocation) handle_pre_invocation ;;
    Stop) handle_stop ;;
    *) printf '{}\n' ;;
esac
