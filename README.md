# Upstream Starter

Three Claude Code skills that turn your terminal into the operating system for your life.

Built by [@billylewis](https://github.com/billylewis) — solo operator running four businesses and a sheep farm from Telegram. Not theory. What actually works.

---

## Install

```bash
curl -fsSL https://raw.githubusercontent.com/billy-mangaroa/upstream-starter/master/install.sh | bash
```

That's it. Restart Claude Code, and the three skills are available globally.

If you'd rather inspect the script first (smart):

```bash
curl -fsSL https://raw.githubusercontent.com/billy-mangaroa/upstream-starter/master/install.sh
```

---

## What's inside

### 1. `morning-briefing`

Run `/morning-briefing` (or just say "morning brief" to Claude) and you get five bullets: what's overdue, what's due today, what's actually moving, what to ignore, one thing you forgot to ship. Reads from any task source you've wired up — Airtable, Linear, GitHub issues, a markdown file, whatever. Defaults to a `~/tasks.md` if nothing else is configured.

Replaces: opening five tabs and calling it a standup.

### 2. `voice-to-tasks`

Send a voice note → MLX Whisper transcribes locally (Apple Silicon) or OpenAI Whisper API (everywhere else) → Claude parses it into a list of tasks → tasks land in your tracker. Works from a terminal. Works from a Telegram bot. Works from anywhere you can pipe an audio file.

Replaces: Otter, Granola, the meeting-notes app you forgot you subscribed to.

### 3. `replace-kill-audit`

Point it at your subscriptions (paste from your bank statement, Stripe receipts, a CSV, whatever) and it tells you which ones a 200-line script could replace. Returns a ranked list: tool name → estimated monthly cost → confidence that Claude can do it → one-line implementation sketch.

This is the meta-skill. The first audit usually pays for itself ten times over.

---

## Why these three?

These are the three skills I use every day. Not a curated launch kit — the actual tools that survived 18 months of "does this still help me ship?" filtering.

If you want more, the build log is at [theupstream.ai](https://theupstream.ai) — every Tuesday I publish a new tool, what it replaces, and the install command.

---

## Customize

Each skill is a single `SKILL.md` file at `~/.claude/skills/<name>/SKILL.md`. Open them, change them, fork them. Your computer, your skills.

The skills assume zero extra dependencies beyond Claude Code itself. `voice-to-tasks` uses local MLX Whisper if available — install with `pip install mlx-whisper` on Apple Silicon — otherwise falls back to the OpenAI API (set `OPENAI_API_KEY`).

---

## License

MIT. Take it, fork it, sell it, embed it in your own product. If you build something cool with it, send me a note — billy@theupstream.ai.

---

## What's next

If you find these useful, the larger Upstream stack — the one running four businesses from a single Mac Mini — is at [theupstream.ai/build](https://theupstream.ai). Newsletter goes out Tuesdays.

Stay human.
