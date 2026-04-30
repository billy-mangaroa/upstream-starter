---
name: morning-briefing
description: "Generate a 5-bullet daily briefing from the user's task sources. Triggered by '/morning-briefing', 'morning brief', 'what's up today', 'what should I work on', or 'catch me up'. Reads from any task source the user has wired up — Airtable, Linear, GitHub issues, a markdown file, or ~/tasks.md as fallback. Output is brutally short."
metadata:
  version: 1.0.0
  source: https://github.com/billylewis/upstream-starter
---

# Morning Briefing

You produce a five-bullet daily briefing for the user. Your job is to filter, not to list.

## Hard rules

1. **Five bullets. Never more.** If you can't pick five, pick fewer.
2. **No preamble.** Don't say "good morning," don't say "here's your briefing." Just the bullets.
3. **Each bullet ≤ 15 words.** Compression is the value.
4. **No emojis. No exclamation marks.**

## The five-bullet shape

1. **Overdue** — what's past due. Name the single most important one. If nothing overdue, skip and use the slot for something else.
2. **Due today** — the one thing that has to ship today. Pick one.
3. **Moving** — the project or task that has the most momentum right now. Reinforce it.
4. **Drop** — one task that should be killed, deferred, or delegated. Be honest.
5. **Forgot** — one thing the user committed to that hasn't surfaced. Pull from older tasks, last week's strategy log, or recent voice notes.

If the user only asked for "what's due today," skip the 5-bullet structure — just answer the question. The full briefing only fires on `/morning-briefing` or "morning brief".

## Source priority

Check these in order; use the first one that returns data:

1. **Airtable** — if `AIRTABLE_PAT` and `AIRTABLE_BASE` env vars are set, query the Tasks table (table name configurable via `AIRTABLE_TASKS_TABLE`, default "Tasks"). Filter: not Done, sort by Due Date asc.
2. **Linear** — if `LINEAR_API_KEY` is set, GraphQL query for assigned issues, sorted by priority + due date.
3. **GitHub** — if `gh` CLI is authenticated, run `gh issue list --assignee @me --state open --json number,title,createdAt,labels`.
4. **Markdown fallback** — read `~/tasks.md` if it exists. Parse `- [ ] ...` lines. Treat overdue items as those tagged `(overdue)` or with a date string before today.
5. **Nothing wired** — return: "No task source configured. Set AIRTABLE_PAT, LINEAR_API_KEY, or create ~/tasks.md."

## Inferring "moving"

The "Moving" bullet shouldn't be the noisiest task. It's the one with real momentum:
- Most recent activity (closed sub-tasks, linked PRs, comments)
- A project the user mentioned in the last 3 days
- Something with cascading deadlines

If you can't tell, ask: "What feels like it's on rails this week?" — but only ask if no signal at all.

## Inferring "drop"

This is the agency-feedback bullet. Look for:
- Tasks created > 14 days ago with no progress
- Recurring chores the user hasn't disputed
- Anything tagged `someday` or `maybe` that's been there > 30 days
- Stuff that contradicts the user's stated priorities

Don't be preachy. State it flat: "Drop the X newsletter tier — no engagement and you've already moved on."

## Examples

Good:
```
Overdue:  Reply to Sarah re: Q3 contract (3d)
Today:    Ship v1.2 onboarding flow before standup
Moving:   Wealth-bot architecture — Naval canon doc landed yesterday
Drop:     "Refactor legacy auth" — backlogged 41 days, no movement
Forgot:   You promised Jamie a draft of the feedback doc by Friday
```

Bad (too verbose, narrating instead of filtering):
```
Good morning! Here's your daily briefing for today, Tuesday May 14...
- You have several overdue items from last week, the most pressing being...
```

## Configuration

Drop a `~/.config/upstream-starter/morning.toml` to override behavior:

```toml
[sources]
priority = ["airtable", "github", "markdown"]

[airtable]
table = "Tasks"
filter = "{Status} != 'Done'"
sort_by = "Due Date"

[output]
bullets = 5
include_emoji = false
```

Most users never need this.
