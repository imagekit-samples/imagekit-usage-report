#!/bin/bash
# Runs the weekly usage report with no one at the keyboard. Meant for cron.
# Read-only on ImageKit: only the four Admin MCP read tools are allowed, and the
# only place it may write is monitor/reports/.
REPO="/path/to/imagekit-usage-report"
CLAUDE="/path/to/claude"
cd "$REPO" || exit 1
# Optional sign-in for schedulers that cannot reach the CLI's saved sign-in (cron
# on macOS). The file holds a token made with `claude setup-token`. It lives
# outside the repo and must be readable only by its owner.
TOKEN_FILE="$HOME/.config/imagekit-usage-report/claude-token"
if [ -r "$TOKEN_FILE" ]; then
  export CLAUDE_CODE_OAUTH_TOKEN="$(tr -d '[:space:]' < "$TOKEN_FILE")"
fi
mkdir -p monitor/logs
DAY=$(date -u +%F)
"$CLAUDE" -p "$(cat monitor/usage-report.prompt.md)" \
  --allowedTools "mcp__imagekit_admin__get_account_usage" "mcp__imagekit_admin__get_account_usage_analytics" "mcp__imagekit_admin__get_vpu_daily_usage" "mcp__imagekit_admin__list_vpu_assets" "Edit(monitor/reports/**)" "Read" \
  --output-format json < /dev/null > "monitor/logs/cron-$DAY.json" 2>> monitor/logs/cron.log
CODE=$?
# The CLI exits 0 even when the run failed (for example "Not logged in"), so the
# outcome is read from the JSON it printed, not from the exit code.
STATUS=$(/usr/bin/python3 -c 'import json,sys
try:
    d=json.load(open(sys.argv[1]))
    print("FAILED: "+str(d.get("result"))[:120] if d.get("is_error") else "ok")
except Exception as e:
    print("FAILED: no JSON output")' "monitor/logs/cron-$DAY.json")
echo "$(date -u +%FT%TZ) exit=$CODE status=$STATUS report=monitor/reports/$DAY.md" >> monitor/logs/cron.log
