#!/usr/bin/env bash
# The session check-in: once per session, after the agent has worked for
# JOHNS_WAY_CHECKIN_MINUTES (60 by default), tells the model to check in
# when a medium-scope task still has multiple commits ahead.
#
# Time spent waiting for the user is excluded. A wait starts when the turn
# ends, when an API error or the user interrupts the turn, when a permission
# prompt appears, or when the model asks a question. It ends at the next hook
# event. session-start.sh records the session start time, and any wait over
# five minutes shifts that start time forward by the wait's duration.
#
# The script runs on Stop, StopFailure, Interrupt, UserPromptSubmit,
# PermissionRequest, PreToolUse, and PostToolUse. It delivers the check-in on
# PostToolUse, the only one of those events where additionalContext reaches
# the model mid-turn.
# Tests set JOHNS_WAY_NOW to an epoch timestamp in seconds to stub the clock.
set -euo pipefail

input=$(cat)
session_id=$(printf '%s' "$input" | jq -r '.session_id // empty')
[ -n "$session_id" ] || exit 0
event=$(printf '%s' "$input" | jq -r '.hook_event_name // empty')
tool=$(printf '%s' "$input" | jq -r '.tool_name // empty')

# Session state is kept only in the plugin data directory, which belongs to the user.
[ -n "${CLAUDE_PLUGIN_DATA:-}" ] || exit 0
sessions=$CLAUDE_PLUGIN_DATA/sessions
start_file=$sessions/$session_id.start
waiting_file=$sessions/$session_id.waiting
notified_file=$sessions/$session_id.notified
[ -f "$start_file" ] || exit 0
[ -f "$notified_file" ] && exit 0

# Prints the timestamp in file $1, or nothing when the file holds anything but
# digits. Bash arithmetic runs a command that it finds in its operands, so only
# digits may reach it.
timestamp_in() {
    local text
    text=$(cat "$1")
    case $text in "" | *[!0-9]*) ;; *) printf "%s" "$text" ;; esac
}

started=$(timestamp_in "$start_file")
[ -n "$started" ] || exit 0

now=${JOHNS_WAY_NOW:-$(date +%s)}
longest_counted_wait=300

if [ -f "$waiting_file" ]; then
    wait_began=$(timestamp_in "$waiting_file")
    rm -f "$waiting_file"
    if [ -n "$wait_began" ] && [ $(( now - wait_began )) -gt "$longest_counted_wait" ]; then
        started=$(( started + now - wait_began ))
        echo "$started" > "$start_file"
    fi
fi

# The question tool is AskUserQuestion in Claude Code and request_user_input in Codex.
case "$event $tool" in
"Stop "* | "StopFailure "* | "Interrupt "* | "PermissionRequest "* | "PreToolUse AskUserQuestion" | "PreToolUse request_user_input")
    echo "$now" > "$waiting_file"
    ;;
esac

[ "$event" = PostToolUse ] || exit 0

limit=${JOHNS_WAY_CHECKIN_MINUTES:-60}
worked=$(( (now - started) / 60 ))
[ "$worked" -ge "$limit" ] || exit 0

touch "$notified_file"
jq -n --arg minutes "$worked" '{hookSpecificOutput: {hookEventName: "PostToolUse",
    additionalContext: ("Session check-in: the agent has worked for " + $minutes
        + " minutes in this session. If a medium-scope task still has multiple commits ahead,"
        + " stop and ask with AskUserQuestion whether to stay at medium scope or upgrade to full."
        + " During review, final checks, or other scopes, carry on.")}}'
