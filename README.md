# Claude Video Editing

Edit and make video by talking to Claude Code: cut, caption, reframe, transcribe,
turn long recordings into Reels, build motion graphics and render to MP4, all on
your own Mac. Nothing is uploaded.

This repository is a **Claude Code plugin marketplace**. It does not copy other
people's skills. It points to their official repositories, so you always get
their current version, and adds one plugin of its own, **video-director**, that
decides which tool fits each job and checks the result.

## Install (Mac, about 10 minutes)

You need [Homebrew](https://brew.sh) and [Claude Code](https://code.claude.com).

```bash
git clone https://github.com/staletovic-srdjan/AI4me.git ~/Sistem/video-editing
cd ~/Sistem/video-editing
bash setup/install-mac.sh            # core: FFmpeg, Whisper, yt-dlp, Node + 3 core plugins
bash setup/install-mac.sh --motion   # add: motion graphics packs + Three.js
bash setup/install-mac.sh --shorts   # add: long video to Shorts/Reels
bash setup/install-mac.sh --ghost-editor   # add: talking-head phone video to finished reel (~4 GB)
```

Or, inside Claude Code, only the plugins:

```text
/plugin marketplace add staletovic-srdjan/AI4me
/plugin install video-director@claude-video-editing
/plugin install ffmpeg-skill@claude-video-editing
/plugin install hyperframes@claude-video-editing
```

Check what is installed at any time: `bash plugins/video-director/scripts/doctor.sh`

## Use

Open Claude Code in the folder with your footage and say what you want:

- *Make a 45-second Instagram Reel from `intervju.mp4`, Serbian captions, EU end card.*
- *Transcribe `panel.mp4` in Serbian and give me the SRT.*
- *Remove the part where he talks about the budget.*
- *Download this YouTube video from our channel and cut 12:30 to 15:00:* `URL`
- *Turn this 50-minute conference recording into five Shorts.*
- *Make a 20-second animated infographic: 3 numbers, EU colours, 16:9.*
- *Add lower thirds for the three speakers.*

Video Director plans the edit, shows you the plan for anything non-trivial, works
on copies in an `edit/` folder, and verifies duration, framing, captions and
loudness before handing the file back.

## What is in the marketplace

| Plugin | What it does | Source |
|---|---|---|
| **video-director** | Start here. Routes jobs, Whisper transcription (Serbian to Latin), yt-dlp downloads, EU delivery rules | this repo |
| **ffmpeg-skill** | 42 local FFmpeg tools: cut, join, reframe, captions, silence removal, loudness, platform exports | [kajisho5/ffmpeg-skill](https://github.com/kajisho5/ffmpeg-skill) · MIT |
| **hyperframes** | HTML to MP4: titles, infographics, slideshows, overlays, captions | [heygen-com/hyperframes](https://github.com/heygen-com/hyperframes) · Apache-2.0 |
| **shorts** | Long video to vertical Shorts with animated captions | [AgriciDaniel/claude-shorts](https://github.com/AgriciDaniel/claude-shorts) · MIT |
| **threejs-skills** | 13 Three.js skills for 3D scenes and animation | [CloudAI-X/threejs-skills](https://github.com/CloudAI-X/threejs-skills) · MIT |
| **tiktok-video-skills**, **explainer-video-skills**, **kinetic-typography-skills**, **lower-thirds-skills**, **b-roll-skills**, **youtube-video-skills** | iart.ai Motion Skills packs | [iart-ai/motion-skills](https://github.com/iart-ai/motion-skills) · MIT |

Installed by the setup script, not as plugins: **FFmpeg**, **Whisper**, **yt-dlp**
(command-line tools) and **Ghost Editor** (its scripts expect to live in
`~/.claude/skills/ghost-editor`). Full notes on all ten sources, including what was
left out and why, are in [docs/CATALOG.md](docs/CATALOG.md).

## Video Director skills

| Skill | Use |
|---|---|
| `video-director` | Brief, engine choice, probe, plan, render, verify. Delivery specs per platform. |
| `transcribe` | Whisper to SRT / VTT / TXT / word-level JSON. Serbian Cyrillic converted to Latin. |
| `fetch-media` | yt-dlp downloads, sections, existing subtitles, with a rights check. |
| `eu-video-delivery` | EU emblem and funding statement, disclaimer, Serbian terminology, accessibility, hand-back checklist. |

`plugins/video-director/scripts/cyr2lat.py` also works on its own:
`python3 cyr2lat.py titlovi.srt`.

## Updating

```bash
claude plugin marketplace update claude-video-editing
```

Upstream plugins update from their own repositories. To change Video Director,
edit the files under `plugins/video-director/`, bump `version` in its
`plugin.json`, and push.

## Licence

Video Director and the setup scripts: MIT (see [LICENSE](LICENSE)). Every other
plugin keeps its own licence; see [NOTICE.md](NOTICE.md).
