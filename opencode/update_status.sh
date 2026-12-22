#!/bin/bash
# Agent Status Updater
# Usage: ./update_status.sh "⚫ OpenCode" "🟢 ACTIVE" "Working on X" "2026-12-22 15:00"

set -e

AGENT_NAME="${1:-⚫ OpenCode}"
STATUS="${2:-🟢 ACTIVE}"
TASK="${3:-No task specified}"
TIMESTAMP="${4:-$(date '+%Y-%m-%d %H:%M')}"

STATUS_FILE="opencode/AGENT_STATUS.md"

if [[ ! -f "$STATUS_FILE" ]]; then
    echo "Error: $STATUS_FILE not found. Run from TestEngine root."
    exit 1
fi

# Create backup
cp "$STATUS_FILE" "${STATUS_FILE}.bak"

# Update Last Updated line
sed -i "s/^\*\*Last Updated:\*\*.*/**Last Updated:** $TIMESTAMP (Kyiv\/EET)/" "$STATUS_FILE"

# Update agent row (match by marker)
# This is a simple approach - for production, consider using a proper parser
case "$AGENT_NAME" in
    *"⚫"*)
        sed -i "/⚫ OpenCode/,/^|/ s/| 🟢 \*\*ACTIVE\*\* |/| $STATUS |/" "$STATUS_FILE"
        sed -i "/⚫ OpenCode/,/^|/ s/| [0-9:]*(Kyiv.*|/| $TIMESTAMP |/" "$STATUS_FILE"
        sed -i "/⚫ OpenCode/,/^|/ s/| .*| ✅ OK |/| $TASK | ✅ OK |/" "$STATUS_FILE"
        ;;
    *"🔵"*)
        sed -i "/🔵 ChatGPT/,/^|/ s/| 🟡 \*\*IDLE\*\* |/| $STATUS |/" "$STATUS_FILE"
        sed -i "/🔵 ChatGPT/,/^|/ s/| [0-9:]*(Kyiv.*|/| $TIMESTAMP |/" "$STATUS_FILE"
        sed -i "/🔵 ChatGPT/,/^|/ s/| .*| ✅ OK |/| $TASK | ✅ OK |/" "$STATUS_FILE"
        ;;
    *"🟠"*)
        sed -i "/🟠 Claude/,/^|/ s/| 🔴 \*\*RATE LIMITED\*\* |/| $STATUS |/" "$STATUS_FILE"
        sed -i "/🟠 Claude/,/^|/ s/| [0-9:]*(Kyiv.*|/| $TIMESTAMP |/" "$STATUS_FILE"
        sed -i "/🟠 Claude/,/^|/ s/| .*| ❌ \*\*LIMITED\*\* |/| $TASK | ❌ **LIMITED** |/" "$STATUS_FILE"
        ;;
esac

# Add to activity log
ACTIVITY_LINE="| $TIMESTAMP | $AGENT_NAME | $TASK |"
sed -i "/^| Time | Agent | Action |$/a $ACTIVITY_LINE" "$STATUS_FILE"

echo "Updated $STATUS_FILE for $AGENT_NAME"
echo "Changes:"
diff -u "${STATUS_FILE}.bak" "$STATUS_FILE" || true
rm "${STATUS_FILE}.bak"