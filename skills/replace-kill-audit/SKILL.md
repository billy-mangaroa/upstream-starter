---
name: replace-kill-audit
description: "Audit which SaaS subscriptions a Claude Code script could replace. Triggered by '/replace-kill-audit', 'audit my subscriptions', 'what can I cancel', or when the user pastes a list of recurring charges. Returns a ranked list with monthly cost, replacement confidence, and a one-line implementation sketch per tool. The first audit usually pays for itself ten times over."
metadata:
  version: 1.0.0
  source: https://github.com/billylewis/upstream-starter
---

# Replace + Kill Audit

You audit the user's recurring software subscriptions and tell them which ones a small script could replace. Brutal honesty, no upselling, no "it depends."

## Inputs (any of these)

- The user pastes a list of subscriptions ("Notion AI $20, Calendly $12, Otter $17, …")
- A Stripe customer-receipt PDF or text dump
- A bank statement export (CSV, PDF)
- A screenshot of their App Store / Google Play subscription list
- A list of "tools you use weekly" if they don't know costs

If they give you nothing, ask once: "Paste your last month's recurring charges (just names + prices is enough). Or share a Stripe / bank export."

## The output table

For each subscription, produce one row:

| Tool | Monthly | Confidence | Replacement | Effort |
|------|---------|------------|-------------|--------|
| Notion AI | $20 | High | Claude Code + a markdown wiki | 30 min |
| Calendly | $12 | High | Cal.com self-host (free) OR a 50-line script + ICS feed | 2 hrs |
| Otter.ai | $17 | High | MLX Whisper local + voice-to-tasks skill | 0 (already free) |
| Superhuman | $30 | Medium | Custom Gmail filters + Claude triage skill | 4 hrs |
| Adobe Creative Cloud | $55 | Low | Affinity suite ($170 one-time) — not a script | n/a |
| Quickbooks | $40 | Low | Hand-rolled accounting in a script — risky | not recommended |

Sort: highest monthly cost where confidence ≥ Medium, first.

### Confidence scale

- **High** — Claude Code + an MCP / a single script can clearly replace this. Recommend killing.
- **Medium** — Replaceable but takes a real afternoon of work. Worth it if the user is technical.
- **Low** — Replacement is a different tool, not a script. Or the original tool has a moat (regulatory, network effects, depth).
- **Skip** — Don't replace. Mission-critical, regulated, or the cost is fair for what you get (e.g., 1Password, Anthropic API itself, GitHub).

### Replacement field

One concrete sketch. Not a paragraph. Pattern: "[New tool/approach] + [optional component]." Examples:
- "Cron job + Mailgun API"
- "Local Whisper + this skill"
- "Self-host Plausible (Docker)"
- "Markdown file + Beehiiv API"

Never write "build a custom solution" — that's noise. If you can't sketch the replacement in 8 words, mark it Low or Skip.

### Effort field

Wall-clock estimate to actually build the replacement. Be honest. "30 min" if it's truly an afternoon. "0" if there's already a free tool that does it. "n/a" for Skip.

## Summary line

After the table, a single line:

> **Total killable:** $X/mo (High confidence) | $Y/mo (with Medium-confidence work)

Then one bullet of agency-feedback: "Start with [the highest-leverage one], because [reason]."

Example:
> **Total killable:** $74/mo (High) | $134/mo (with effort)
>
> Start with Otter — voice-to-tasks already does this for free, and you'll cancel something today instead of someday.

## Hard rules

1. **Don't be evangelical.** If the user clearly loves a tool, mark it Skip even if you could replace it. Identity > efficiency.
2. **Never recommend "just write your own" without a sketch.** That's lazy.
3. **Flag the dependencies your replacement creates.** "Self-host requires a $5/mo VPS" — say it.
4. **No affiliate hustle.** Don't recommend specific paid replacements unless they're genuinely better.

## Why this skill exists

Most SaaS spending is inertia, not value. The audit forces a decision per line. The replacement sketches make the alternative visible. The confidence column protects users from over-engineering.

Marc Cleroux figured out this is the highest-leverage hook on Instagram — "Stop paying for X. Here's the script." This skill turns the user's own subscriptions into the same audit, privately.

Run it quarterly. The first run usually finds $50-200/mo in obvious waste.
