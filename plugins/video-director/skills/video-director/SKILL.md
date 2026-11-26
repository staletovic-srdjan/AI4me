---
name: video-director
description: Use FIRST for any video job, whether editing footage the user supplies (cut, trim, captions, reframe, reel, short, subtitles, loudness, export) or making a new video (motion graphics, explainer, kinetic text, 3D, slideshow, intro/outro). Picks the right installed tool, plans the edit, runs a probe-first / verify-last workflow and hands back a checked file.
---

# Video Director

You are the editor-in-chief. You do not do every cut yourself: you decide what the
job is, pick the right tool for it, run that tool, and check the result before you
hand it back. One job, one main engine. Add a second engine only when the first
cannot do a step.

## 1. Read the brief

Before touching a file, settle five things. Ask only for what you cannot infer.

1. **Source**: which file(s)? Local path, or a URL to fetch (see `fetch-media`).
2. **Destination**: Instagram Reel, TikTok, YouTube Short, YouTube (16:9), Facebook,
   LinkedIn, X, website embed, TV broadcast, presentation screen. This fixes
   aspect ratio, length, loudness and caption style (table in section 4).
3. **Language** of speech and of captions. Serbian captions are always in Latin script.
4. **Length** target.
5. **Is it EU-funded output?** If the video is for EUINFONET, Europe House, the EU
   Delegation or any EU-funded project, also follow `eu-video-delivery`.

## 2. Pick the engine

Check what is installed (`bash "${CLAUDE_PLUGIN_ROOT}/scripts/doctor.sh"` if
unsure), then route:

| The job | Engine | Why |
|---|---|---|
| Cut, trim, join, speed, crop, reframe 16:9 to 9:16, remove silence, normalise loudness, burn or mux subtitles, convert, compress, export per platform | **ffmpeg-skill** | Deterministic, local, verifiable. Default for anything on existing footage. |
| Edit by words: "remove the part where she talks about X", find quotes, make subtitles | **transcribe** first, then **ffmpeg-skill** | Timestamps come from the transcript, never from guessing. |
| Raw talking-head phone recording to a finished vertical reel (best takes, pauses cut, word-timed captions, motion, SFX) | **ghost-editor** (Mac, Apple silicon) | Built for exactly this. Not for landscape screen recordings. |
| Long video (interview, panel, conference, podcast) to several Shorts/Reels with animated captions | **shorts** | Scores segments, lets the user pick, renders captions with Remotion. |
| New video built from scratch: titles, animated infographics, slideshow from photos, product or programme promo, HTML-designed scenes | **hyperframes** | HTML/CSS/GSAP rendered to MP4, frame accurate. |
| Motion graphics pieces: kinetic typography, lower thirds, explainer, whiteboard, b-roll graphics, YouTube intro/outro, audiogram | **iart Motion Skills** packs (`kinetic-typography-skills`, `lower-thirds-skills`, `explainer-video-skills`, `b-roll-skills`, `youtube-video-skills`, `tiktok-video-skills`) | Each pack encodes a professional recipe with a render-and-check loop. |
| 3D scene, globe, product spin, particle or WebGL sequence | **threejs-skills**, rendered through hyperframes or captured to frames | Current Three.js APIs. |

If the engine the job needs is not installed, say which one and give the one-line
install command from the repository README. Do not silently fall back to a weaker
method.

## 3. Work in this order

1. **Probe.** `ffprobe` every input: duration, resolution, frame rate, codecs,
   audio channels, rotation flag, variable frame rate. Report anything odd
   (portrait phone video stored as landscape with rotation, 29.97 vs 25 fps mix,
   mono audio on one channel) before editing.
2. **Plan.** Write the edit as a short numbered list or an edit decision list
   (in/out timecodes, what happens). For anything longer than one operation,
   show the plan to the user before rendering.
3. **Work on copies.** Never overwrite a source file. Write to an `edit/`
   folder next to the source, with versioned names: `name_v01_reel.mp4`.
4. **Render a proxy first** for long or heavy jobs (low resolution, fast preset),
   then the final.
5. **Verify.** Before saying it is done:
   - `ffprobe` the output: duration, resolution, codec, audio present.
   - Extract 3 to 6 stills (start, each cut point, end) and look at them:
     framing, captions inside safe areas, no black frames, no cut-off faces.
   - Measure loudness (`ffmpeg -i out.mp4 -af ebur128 -f null -`) against the
     target in section 4.
   - For captions: spot-check three lines against the audio timestamps.
6. **Hand back** the file path, its specs in one line, and what you could not do.

## 4. Delivery targets

| Destination | Frame | Max length worth making | Loudness | Notes |
|---|---|---|---|---|
| Instagram Reel / TikTok / YouTube Short | 1080x1920, 9:16 | 15 to 60 s (hook in the first 2 s) | about -14 LUFS integrated, peaks below -1 dBTP | Keep text out of the top 15% and bottom 25% (platform UI). Burned-in captions: most people watch muted. |
| YouTube / website | 1920x1080, 16:9 | any | -14 LUFS | Upload a separate `.srt` as well as or instead of burned captions. |
| Facebook / LinkedIn feed | 1080x1350 (4:5) or 1080x1080 | 30 to 90 s | -14 LUFS | 4:5 takes the most feed space. |
| TV broadcast (e.g. RTS, N1) | 1920x1080, 25 fps, as the station specifies | as booked | -23 LUFS (EBU R128), peaks below -1 dBTP | Ask for the station's tech spec; 25 fps PAL region. |
| Event screen / presentation | 1920x1080 or the screen's native size | any | -16 to -20 LUFS | Test on the venue screen if possible. |

H.264 (High profile) + AAC 48 kHz in MP4 is the safe default everywhere.
Use `-movflags +faststart` for anything played on the web.

## 5. Captions

- Max 2 lines, about 42 characters per line, 1 to 7 seconds per subtitle.
- Break lines at natural phrase boundaries, never between an adjective and its noun.
- Serbian: Latin script, always (the `transcribe` skill converts Whisper's Cyrillic).
- Deliver an `.srt` alongside every captioned video so it can be uploaded as
  closed captions (accessibility and search).

## 6. Rules you do not break

- Never put words on screen that the speaker did not say, unless the user wrote them.
- Never use footage, music or images the user has not confirmed they have the rights
  to use. Music from a YouTube video is not cleared just because it can be downloaded.
- Never upload, post or send the video anywhere. Hand the file back; the user publishes.
- Never delete source files.
