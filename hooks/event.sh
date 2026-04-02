#!/bin/bash
# Atoll — Claude Code Hook
# Writes agent events to ~/.atoll/sessions/ for the notch UI to pick up.
#
# Usage in Claude Code hooks:
#   PreToolUse:  event.sh pre_tool_use
#   PostToolUse: event.sh post_tool_use
#   Notification: event.sh notification
#   Stop:        event.sh stop

EVENT_TYPE="${1:-unknown}"
SESSIONS_DIR="$HOME/.atoll/sessions"
mkdir -p "$SESSIONS_DIR"

# Read hook payload from stdin
INPUT=$(cat)

# Extract session_id from the hook payload
SESSION_ID=$(echo "$INPUT" | python3 -c "
import sys, json
try:
    data = json.load(sys.stdin)
    print(data.get('session_id', ''))
except:
    print('')
" 2>/dev/null)

# If no session_id, try to use CLAUDE_SESSION_ID env var, or generate one from PID
if [ -z "$SESSION_ID" ]; then
    SESSION_ID="${CLAUDE_SESSION_ID:-claude-$$}"
fi

# Extract tool_name if present
TOOL_NAME=$(echo "$INPUT" | python3 -c "
import sys, json
try:
    data = json.load(sys.stdin)
    print(data.get('tool_name', data.get('tool', '')))
except:
    print('')
" 2>/dev/null)

# Extract message if present
MESSAGE=$(echo "$INPUT" | python3 -c "
import sys, json
try:
    data = json.load(sys.stdin)
    # Try various message fields
    msg = data.get('message', data.get('notification', data.get('description', '')))
    if isinstance(msg, dict):
        msg = json.dumps(msg)[:100]
    print(str(msg)[:100])
except:
    print('')
" 2>/dev/null)

# Determine status based on event type
case "$EVENT_TYPE" in
    pre_tool_use)
        STATUS="running"
        ;;
    post_tool_use)
        STATUS="running"
        ;;
    notification)
        STATUS="waiting"
        ;;
    stop)
        STATUS="completed"
        ;;
    *)
        STATUS="running"
        ;;
esac

# Get current timestamp in ISO 8601
TIMESTAMP=$(date -u +"%Y-%m-%dT%H:%M:%SZ")

# Get project path (current working directory of the Claude Code process)
PROJECT_PATH="${PWD}"

# Get iTerm2 session ID if available
ITERM_ID="${ITERM_SESSION_ID:-}"

# Get the Claude Code process PID (parent of this hook script)
CC_PID="${PPID}"

# Detect terminal application
TERMINAL_APP="${TERM_PROGRAM:-}"

# Write session JSON
SESSION_FILE="$SESSIONS_DIR/${SESSION_ID}.json"

cat > "$SESSION_FILE" << EOF
{
  "id": "$SESSION_ID",
  "status": "$STATUS",
  "projectPath": "$PROJECT_PATH",
  "toolName": $([ -n "$TOOL_NAME" ] && echo "\"$TOOL_NAME\"" || echo "null"),
  "lastMessage": $([ -n "$MESSAGE" ] && echo "\"$MESSAGE\"" || echo "null"),
  "itermSessionId": $([ -n "$ITERM_ID" ] && echo "\"$ITERM_ID\"" || echo "null"),
  "pid": $CC_PID,
  "updatedAt": "$TIMESTAMP",
  "taskDescription": $([ -n "$MESSAGE" ] && echo "\"$MESSAGE\"" || echo "null"),
  "terminal": $([ -n "$TERMINAL_APP" ] && echo "\"$TERMINAL_APP\"" || echo "null")
}
EOF

# If completed, schedule cleanup after 5 seconds
if [ "$STATUS" = "completed" ]; then
    (sleep 5 && rm -f "$SESSION_FILE") &
fi
