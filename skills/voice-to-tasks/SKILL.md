---
name: voice-to-tasks
description: "Transcribe a voice note and extract structured tasks. Triggered by '/voice-to-tasks <path>', 'transcribe this voice note', 'turn this audio into tasks', or any voice/audio file path the user shares. Uses MLX Whisper locally on Apple Silicon (free, private), falls back to OpenAI Whisper API. Returns transcript + a clean task list ready to paste into any tracker."
metadata:
  version: 1.0.0
  source: https://github.com/billylewis/upstream-starter
---

# Voice to Tasks

The user gives you an audio file (or a path to one). You return a transcript plus a structured list of tasks extracted from it.

## Inputs

Accept any of these:
- A local file path: `/path/to/voice.m4a`, `~/Downloads/note.mp3`, `./meeting.wav`
- A URL: `https://...something.mp3`
- The user dropped an audio attachment into the conversation (Claude Code may surface this as a temp path)

## Transcription pipeline

1. **MLX Whisper local** (preferred — Apple Silicon only). Test with:
   ```bash
   command -v mlx_whisper >/dev/null 2>&1 && python -c "import mlx_whisper" 2>/dev/null
   ```
   If available, run:
   ```bash
   python -m mlx_whisper --model mlx-community/whisper-large-v3 \
                          --output-format txt \
                          --output-dir /tmp \
                          "$AUDIO_PATH"
   ```
   Output text file lands in `/tmp/<basename>.txt`. Read it.

2. **OpenAI Whisper API fallback** — if MLX isn't available and `OPENAI_API_KEY` is set:
   ```bash
   curl -s https://api.openai.com/v1/audio/transcriptions \
     -H "Authorization: Bearer $OPENAI_API_KEY" \
     -F model=whisper-1 \
     -F file=@"$AUDIO_PATH"
   ```

3. **Local Whisper.cpp** — if `whisper` (whisper.cpp) is installed:
   ```bash
   whisper --model base --output-txt --output-dir /tmp "$AUDIO_PATH"
   ```

4. **Nothing available** — return: "No transcription backend found. Install one of: `pip install mlx-whisper` (Apple Silicon), `OPENAI_API_KEY` env var, or whisper.cpp."

## Task extraction

After you have the transcript, parse it into tasks. Rules:

- **One task per actionable verb-phrase.** "Email Sarah about the contract" = 1 task. "Email Sarah and call Tom" = 2 tasks.
- **Each task gets:**
  - `title` — imperative form, ≤ 80 chars, the actual action
  - `context` — the surrounding clause from the transcript that gives reason ("because she's leaving Friday")
  - `priority` — high / medium / low — inferred from urgency words ("urgent", "before Friday", "when you get a chance")
  - `due` — ISO date if mentioned ("Friday" → next Friday); empty otherwise
  - `tags` — extracted hashtags or topic noun phrases (project names, person names)

- **Skip non-actionables.** "I was thinking about how X..." is not a task. "Remind me to think about X" is.
- **Don't invent.** If the user didn't say a deadline, don't add one. Empty `due` is fine.

## Output format

Return both:

1. **Full transcript** — verbatim, in a code block, top of response
2. **Task list** — markdown table OR plain bullets. Default to bullets:

```
Tasks extracted (4):

- [ ] Email Sarah re: Q3 contract — high — due Fri 2026-05-16
      ctx: "she's flying out Saturday, needs the redlines"
- [ ] Update onboarding deck slide 7 — medium
      ctx: "before the all-hands"
- [ ] Cancel the Notion AI subscription — low
      ctx: "we're not using it"
- [ ] Send Jamie the feedback doc — high
      ctx: "promised by Friday"
```

If the user asks for JSON, return JSON instead.

## Optional: write to a tracker

If the user says "and create them in Airtable" / "push to Linear" / "add to my tasks.md":

- **Airtable:** require `AIRTABLE_PAT` + `AIRTABLE_BASE`. POST to the Tasks table with the structured fields. Confirm IDs in the response.
- **Linear:** require `LINEAR_API_KEY`. GraphQL `issueCreate` mutation per task.
- **`~/tasks.md`:** append `- [ ] ...` lines under a `## YYYY-MM-DD voice notes` heading.

Don't auto-write. Always ask first unless the user explicitly said "and create them."

## Privacy note (read aloud once if relevant)

If using OpenAI fallback and the audio looks personal (medical, legal, family) — flag it before transcription: "This will send the audio to OpenAI's API. Continue, or want me to set up local Whisper instead?"

MLX local transcription never leaves the user's machine. That's the default for a reason.
