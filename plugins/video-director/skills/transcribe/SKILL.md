---
name: transcribe
description: Turn the speech in a video or audio file into timestamped text with Whisper (SRT, VTT, word-level JSON) so the video can be edited by words, subtitled or quoted. Use for "transcribe", "subtitles", "captions", "what does she say at", "cut the part about", or any edit that depends on what is said. Serbian output is converted to Latin script automatically.
---

# Transcribe with Whisper

Whisper (OpenAI, open source) runs locally. Nothing is uploaded.

## Run it

```bash
bash "${CLAUDE_PLUGIN_ROOT}/scripts/transcribe.sh" <input-file> [language] [model]
```

- `language`: ISO code, for example `sr` (Serbian), `en`, `de`, `fr`. Default: auto-detect.
  Always pass it when you know it: auto-detect on short or mixed clips is unreliable,
  and it often mistakes Serbian for Croatian or Bosnian, which changes spelling.
- `model`: `turbo` (default, fast and accurate), `medium`, `large-v3` (slowest, best for
  noisy audio or many speakers), `small` (quick drafts).

The script writes next to the input, in a `transcript/` folder:

| File | Use |
|---|---|
| `name.srt` | Subtitles for upload or burning in |
| `name.vtt` | Web players |
| `name.txt` | Plain text for reading, quotes, summaries |
| `name.json` | Word-level timestamps: use these for cutting by words |

For `sr`, every output is passed through `cyr2lat.py`, because Whisper usually
writes Serbian in Cyrillic. The Latin versions replace the originals; the Cyrillic
ones are kept as `*.cyr.*` in case the user wants them.

## Editing by words

1. Transcribe with word timestamps (the script always does this).
2. Find the words in `name.json` (`segments[].words[]` with `start`, `end`, `word`).
3. Pad each cut by about 0.08 s before and 0.12 s after so words are not clipped,
   and snap to the nearest silence if one is within 0.3 s.
4. Hand the timecodes to ffmpeg-skill.

## Check before delivering subtitles

- Names of people, institutions and places: Whisper guesses them. Fix them by hand
  (for EU content, check against official names, for example "Delegacija Evropske
  unije u Srbiji", "Evropska kuća").
- Lines over about 42 characters or 2 lines: re-split.
- Read three random subtitles against the audio.

## Not installed?

`brew install openai-whisper` (or run `setup/install-mac.sh` from the repository).
First run downloads the model (turbo is about 1.5 GB).
