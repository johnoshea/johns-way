#!/usr/bin/env bash
# The session check-in: once per session, after the agent has worked for
# JOHNS_WAY_CHECKIN_MINUTES (60 by default), tells the model to check in
# about any medium task in progress.
#
# Time the agent spends waiting for the user is left out. A wait starts when
# the turn ends, when a permission prompt appears, and when the model asks a
# question. It ends at the next hook event. session-start.sh records the
# session's start time, and a wait of more than five minutes moves that start
# time forward by the length of the wait.
#
# The script runs on Stop, UserPromptSubmit, PermissionRequest, PreToolUse,
# and PostToolUse. It delivers the check-in on PostToolUse, the one of those
# events where additionalContext reaches the model mid-turn.
# Tests set JOHNS_WAY_NOW to a time in epoch seconds in place of the clock.
set -euo pipefail

input=$(cat)
session_id=$(printf '%s' "$input" | jq -r '.session_id // empty')
[ -n "$session_id" ] || exit 0
event=$(printf '%s' "$input" | jq -r '.hook_event_name // empty')
tool=$(printf '%s' "$input" | jq -r '.tool_name // empty')

sessions=${CLAUDE_PLUGIN_DATA:-${TMPDIR:-/tmp}/johns-way}/sessions
start_file=$sessions/$session_id.start
waiting_file=$sessions/$session_id.waiting
notified_file=$sessions/$session_id.notified
[ -f "$start_file" ] || exit 0

now=${JOHNS_WAY_NOW:-$(date +%s)}
longest_counted_wait=300

if [ -f "$waiting_file" ]; then
    waited=$(( now - $(cat "$waiting_file") ))
    rm -f "$waiting_file"
    if [ "$waited" -gt "$longest_counted_wait" ]; then
        echo $(( $(cat "$start_file") + waited )) > "$start_file"
    fi
fi

# The question tool is AskUserQuestion in Claude Code and request_user_input in Codex.
case "$event $tool" in
"Stop "* | "PermissionRequest "* | "PreToolUse AskUserQuestion" | "PreToolUse request_user_input")
    echo "$now" > "$waiting_file"
    ;;
esac

[ "$event" = PostToolUse ] || exit 0
[ -f "$notified_file" ] && exit 0

limit=${JOHNS_WAY_CHECKIN_MINUTES:-60}
worked=$(( (now - $(cat "$start_file")) / 60 ))
[ "$worked" -ge "$limit" ] || exit 0

touch "$notified_file"
jq -n --arg minutes "$worked" '{hookSpecificOutput: {hookEventName: "PostToolUse",
    additionalContext: ("Session check-in: the agent has worked for " + $minutes
        + " minutes in this session. If a medium task is in progress, stop and ask with AskUserQuestion"
        + " whether to continue as medium or upgrade to full. Otherwise carry on.")}}'
