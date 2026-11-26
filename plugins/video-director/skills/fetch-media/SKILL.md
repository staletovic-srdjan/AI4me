---
name: fetch-media
description: Download a video or its audio from YouTube, Facebook, Instagram, X, Vimeo and thousands of other sites with yt-dlp, ready to edit. Use when the user gives a URL instead of a file, or asks to "download", "grab", "save" or "get" a video or its audio.
---

# Fetch media with yt-dlp

## Rights first

Before downloading, be clear with the user about use:

- **Own channels** (for example EU u Srbiji on YouTube, Europe House social accounts):
  fine to download for re-editing.
- **Someone else's content**: downloading it for internal review or analysis is one
  thing; re-publishing any part of it needs the owner's permission, unless it is a
  short quote used for commentary and clearly credited. Say so when it applies.
- Never try to get around a paywall, login or DRM.

## Commands

Best quality MP4 (video + audio), named by title, into `downloads/`:

```bash
yt-dlp -f "bv*[ext=mp4]+ba[ext=m4a]/b[ext=mp4]/b" --merge-output-format mp4 \
  -o "downloads/%(title).80B [%(id)s].%(ext)s" "URL"
```

Audio only (for transcription or podcast cuts):

```bash
yt-dlp -x --audio-format m4a -o "downloads/%(title).80B [%(id)s].%(ext)s" "URL"
```

Only a section (saves time on long streams), for example 12:30 to 15:00:

```bash
yt-dlp --download-sections "*12:30-15:00" --force-keyframes-at-cuts \
  -f "bv*[ext=mp4]+ba[ext=m4a]/b" --merge-output-format mp4 -o "downloads/%(title).60B_clip.%(ext)s" "URL"
```

Existing subtitles (often faster than transcribing):

```bash
yt-dlp --skip-download --write-subs --write-auto-subs --sub-langs "sr.*,en.*" --convert-subs srt "URL"
```

Check what is available before a big download: `yt-dlp -F "URL"`.

## After download

Run `ffprobe` on the file and continue with `video-director`.

## Problems

- "Sign in to confirm you're not a bot" or age-gated: the user can add
  `--cookies-from-browser safari` (or `chrome`). Ask before using their browser cookies.
- Errors on a site that used to work: `brew upgrade yt-dlp` (sites change often).
