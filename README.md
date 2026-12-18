# Weekly ImageKit usage report

A prompt file that has Claude write a week-over-week usage report for an ImageKit account, using the read-only tools of ImageKit's Admin MCP server. It goes with the blog post on scheduling a weekly usage report.

## What is here

| File | What it is |
| --- | --- |
| `monitor/usage-report.prompt.md` | The prompt. It fixes the dates, the rule for flagging a change, and the shape of the report. |
| `.mcp.json` | Connects Claude Code to the Admin MCP server under the name `imagekit_admin`. |
| `monitor/run-report.sh` | Optional. Runs the prompt with Claude Code's headless mode and logs whether the run worked. |
| `monitor/com.imagekit.usage-report.plist` | Optional. A macOS launchd agent that runs the script every Monday at 9:00. |

Reports are written to `monitor/reports/` and logs to `monitor/logs/`. Both are in `.gitignore`, because they hold your account's usage numbers.

## Run it

1. Connect the Admin MCP server and sign in with view access. The report only reads.
2. From the repo's root, ask Claude to read `monitor/usage-report.prompt.md` and follow it.

To run it on a schedule, ask Claude in the desktop app to run the prompt file every Monday, as the post describes.

## Run it from a script

`monitor/run-report.sh` wraps this command:

```bash
claude -p "$(cat monitor/usage-report.prompt.md)" \
  --allowedTools "mcp__imagekit_admin__get_account_usage" "mcp__imagekit_admin__get_account_usage_analytics" "mcp__imagekit_admin__get_vpu_daily_usage" "mcp__imagekit_admin__list_vpu_assets" "Edit(monitor/reports/**)" "Read" \
  --output-format json < /dev/null
```

Before using the script or the launchd agent, replace the placeholder paths:

- `/path/to/imagekit-usage-report`: where you cloned this repo (in `run-report.sh` and three times in the plist)
- `/path/to/claude`: the output of `which claude` (in `run-report.sh`)


