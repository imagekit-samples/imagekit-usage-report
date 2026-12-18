# Weekly ImageKit usage report

You are writing a usage report for an ImageKit account. Follow these steps exactly, every time, so that two runs on the same day give the same report.

## Rules

- Read only. Call only these four tools from the ImageKit Admin MCP server: `get_account_usage`, `get_account_usage_analytics`, `get_vpu_daily_usage` and `list_vpu_assets`. Never call a tool that creates, updates or deletes anything.
- Make the calls one at a time. If a call answers with a 429, wait two seconds and repeat that call once.
- Use only numbers the tools returned. Do the arithmetic yourself and show it. If a number is missing, say so; do not estimate it.
- Write nothing except the report file and the one-line summary described at the end.

## Periods

All dates are UTC calendar days.

- **This week:** the seven full days that ended yesterday.
- **Last week:** the seven days before that.

`get_account_usage` treats its end date as exclusive, so pass the day after the last day. `get_account_usage_analytics` treats both dates as inclusive.

## Step 1: the totals

Call `get_account_usage` for this week and for last week. Record bandwidth in bytes, video processing units (VPU) and extension units for each.

## Step 2: the breakdown

Call `get_account_usage_analytics` for this week and for last week. From each, record: the request count, the cache hit rate (hits divided by hits plus misses), the three assets that used the most bandwidth, the bandwidth by format, and the extension operations by name.

If either week has any VPU, also call `get_vpu_daily_usage` for each week that has some (both of its dates are inclusive) and record the VPU by job type, then call `list_vpu_assets` for this week and record the three videos that used the most. Its per-video figures are rounded up one by one, so they can add up to more than the billed total; say so if you quote them.

## Step 3: what changed

For bandwidth, requests, cache hit rate, VPU and extension units, work out the change from last week to this week.

Flag a metric when both of these are true:

- it moved by 20% or more, and
- the move is large enough to matter: at least 50 MB of bandwidth, 100 requests, 5 points of cache hit rate, 100 VPU, or 100 extension units.

If last week's value was zero there is no percentage. Say "up from zero" and give the amount.

## Step 4: the cause

For each flagged metric, name what drove it, using the breakdown:

- Bandwidth: the assets and formats whose bandwidth grew the most.
- Cache hit rate: whether misses or errors grew.
- VPU: the job types (video transformation, adaptive bitrate, thumbnail, GIF to video) and the videos behind the change.
- Extension units: the operations that ran more often, with their unit cost (generative fill 90, change background 60, edit 50, remove.bg background removal 130, ImageKit background removal 10, retouch 5, upscale 5, drop shadow 1, AI tasks 4).

## Step 5: the report

Write the report to `monitor/reports/<today's UTC date>.md` in this shape:

```markdown
# ImageKit usage, <first day> to <last day>

<One sentence: the headline. If nothing was flagged, write "Nothing unusual this week." and stop after the table.>

| Metric | Last week | This week | Change |
| --- | --- | --- | --- |
| Bandwidth | | | |
| Requests | | | |
| Cache hit rate | | | |
| Video processing units | | | |
| Extension units | | | |

## What changed
<One short paragraph per flagged metric: what moved, by how much, and what drove it, naming the assets or operations.>

## What to check
<Up to three plain suggestions, each tied to something above.>
```

Then reply with one line only: the headline sentence.
