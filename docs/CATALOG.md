# Catalog: the ten sources and what was done with each

Reviewed on 26 November 2026 against each repository's current default branch.

| # | Source | What it actually is | Licence | Here | Verdict |
|---|---|---|---|---|---|
| 1 | [HyperFrames](https://github.com/heygen-com/hyperframes) (HeyGen) | Claude Code plugin, 9 skills: HTML/GSAP compositions rendered to MP4, CLI, block registry, captions, Figma, slideshow, Remotion ports | Apache-2.0 | plugin `hyperframes` | **Core.** Best engine for videos made from scratch. Slow on complex briefs (one independent test: 23.5 min for 15 s), so ask for a proxy render first. |
| 2 | [FFmpeg Skill](https://github.com/kajisho5/ffmpeg-skill) | Claude Code plugin, 42 FFmpeg tools with an MCP server and a probe-first / verify-last contract | MIT | plugin `ffmpeg-skill` | **Core.** The everyday editing engine for existing footage. |
| 3 | [Whisper](https://github.com/openai/whisper) (OpenAI) | Speech recognition model and CLI, not a skill | MIT | `brew install openai-whisper` + `transcribe` skill | **Core.** Wrapped by Video Director, with Serbian output converted to Latin script. |
| 4 | [yt-dlp](https://github.com/yt-dlp/yt-dlp) | Downloader CLI, not a skill | Unlicense | `brew install yt-dlp` + `fetch-media` skill | **Core**, with a rights check built into the skill. |
| 5 | [Claude Shorts](https://github.com/AgriciDaniel/claude-shorts) | Claude Code plugin (`shorts`) + Python/Remotion runtime | MIT | plugin `shorts` + `--shorts` setup | **Optional.** Good for conferences, panels, long interviews. Needs its own Python environment (PyTorch, faster-whisper). |
| 6 | [Ghost Editor](https://github.com/kurbaitaev/ghost-editor) | Single skill with many scripts; must live in `~/.claude/skills/ghost-editor` | MIT | `--ghost-editor` setup | **Optional.** Strongest tool for phone talking-head reels. Apple silicon Mac, about 4 GB. B-roll check sends frames to Google Gemini only if you add a key. |
| 7 | [Motion Skills](https://github.com/iart-ai/motion-skills) (iart.ai) | Index of 19 separate packs, 56 skills; the index repo itself has no skills | MIT | 6 packs as plugins | **Optional.** Picked the six packs that fit public communication work: TikTok/Reels, explainer, kinetic typography, lower thirds, b-roll, YouTube intro/outro/audiogram. The README promotes iart.ai's paid service; the skills work without it. Other packs can be added the same way. |
| 8 | [Awesome Claude Video Skills](https://github.com/zhuyansen/awesome-claude-video-skills) | A curated list of 554 repositories with security grades, not a skill | CC0 | reference only | **Use as a directory.** HyperFrames and Motion Skills are both graded SAFE there. Check it before adding anything new. |
| 9 | [Three.js Skills](https://github.com/CloudAI-X/threejs-skills) | 13 skills, no plugin manifest (the marketplace entry acts as the manifest) | MIT | plugin `threejs-skills` | **Optional.** For 3D: globes, maps, product spins. Render through HyperFrames. |
| 10 | [MotionClone](https://github.com/LPengYang/MotionClone) | Research code for an AI video generation model (copies motion from a reference clip onto generated video) | **none stated** | **not included** | **Left out.** Not an editing tool, not a Claude skill, needs an NVIDIA GPU (does not run on a Mac), and has no licence, so it cannot be redistributed or safely built on. |

## Security notes

- The setup script installs only from Homebrew and from the original GitHub
  repositories listed above. It does not run any `curl | sh`.
- Shorts' `setup.sh` and Ghost Editor's `doctor.sh` were read before inclusion:
  no remote script execution; they install Python and Node packages.
- Plugins update from upstream. To freeze a plugin at a reviewed version, add
  `"sha": "<commit>"` to its `source` in `.claude-plugin/marketplace.json`.

## Adding another plugin

1. Check its grade in Awesome Claude Video Skills and read its install scripts.
2. If it has `.claude-plugin/plugin.json`, add an entry with
   `"source": { "source": "github", "repo": "owner/repo" }` and the **same name**
   as in its `plugin.json`.
3. `claude plugin validate .` then push.
