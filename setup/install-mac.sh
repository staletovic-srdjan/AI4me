#!/usr/bin/env bash
# One-time Mac setup for Claude video editing.
#
#   bash setup/install-mac.sh                 core tools + marketplace + core plugins
#   bash setup/install-mac.sh --all           also every motion pack, Ghost Editor and Shorts runtime
#   bash setup/install-mac.sh --ghost-editor  add Ghost Editor (talking-head reels, ~4 GB)
#   bash setup/install-mac.sh --shorts        add the Shorts runtime (long video to Shorts)
#   bash setup/install-mac.sh --motion        add the iart.ai motion graphics packs + Three.js
#
# Safe to run again: everything already installed is skipped.
set -euo pipefail

MARKET="staletovic-srdjan/AI4me"
MARKET_NAME="claude-video-editing"
WANT_GHOST=0; WANT_SHORTS=0; WANT_MOTION=0
for a in "$@"; do
  case "$a" in
    --all) WANT_GHOST=1; WANT_SHORTS=1; WANT_MOTION=1 ;;
    --ghost-editor) WANT_GHOST=1 ;;
    --shorts) WANT_SHORTS=1 ;;
    --motion) WANT_MOTION=1 ;;
    -h|--help) sed -n 2,10p "$0"; exit 0 ;;
    *) echo "unknown option: $a" >&2; exit 1 ;;
  esac
done

say() { printf "\n\033[1m==> %s\033[0m\n" "$1"; }

[ "$(uname)" = "Darwin" ] || { echo "This script is for macOS. On Linux, install ffmpeg, yt-dlp, openai-whisper and node with your package manager."; exit 1; }

say "Homebrew"
if ! command -v brew >/dev/null; then
  echo "Homebrew is missing. Install it from https://brew.sh (it asks for your password), then run this script again."
  exit 1
fi
echo "found $(brew --version | head -1)"

say "Command-line tools: ffmpeg, yt-dlp, Whisper, Node, jq"
for f in ffmpeg yt-dlp openai-whisper node jq; do
  if brew list --formula "$f" >/dev/null 2>&1; then echo "  $f: already installed"; else brew install "$f"; fi
done

say "Claude Code"
if ! command -v claude >/dev/null; then
  echo "Claude Code CLI not found. Install it (https://code.claude.com), then run this script again."
  exit 1
fi

say "Marketplace: $MARKET"
if claude plugin marketplace list 2>/dev/null | grep -q "$MARKET_NAME"; then
  claude plugin marketplace update "$MARKET_NAME" || true
else
  claude plugin marketplace add "$MARKET"
fi

install_plugin() {
  if claude plugin list 2>/dev/null | grep -q "$1@$MARKET_NAME"; then echo "  $1: already installed"
  else claude plugin install "$1@$MARKET_NAME"; fi
}

say "Core plugins"
for p in video-director ffmpeg-skill hyperframes; do install_plugin "$p"; done

if [ "$WANT_MOTION" = 1 ]; then
  say "Motion graphics packs"
  for p in tiktok-video-skills explainer-video-skills kinetic-typography-skills lower-thirds-skills b-roll-skills youtube-video-skills threejs-skills; do install_plugin "$p"; done
fi

if [ "$WANT_SHORTS" = 1 ]; then
  say "Shorts (long video to Shorts/Reels)"
  install_plugin shorts
  SRC="$HOME/.cache/claude-video-editing/claude-shorts"
  if [ -d "$SRC/.git" ]; then git -C "$SRC" pull --ff-only; else mkdir -p "$(dirname "$SRC")"; git clone --depth 1 https://github.com/AgriciDaniel/claude-shorts.git "$SRC"; fi
  (cd "$SRC" && bash setup.sh)
fi

if [ "$WANT_GHOST" = 1 ]; then
  say "Ghost Editor (talking-head reels)"
  if [ "$(uname -m)" != "arm64" ]; then echo "  Note: Ghost Editor is built and tested on Apple silicon only."; fi
  G="$HOME/.claude/skills/ghost-editor"
  if [ -d "$G/.git" ]; then git -C "$G" pull --ff-only; else git clone --depth 1 https://github.com/kurbaitaev/ghost-editor "$G"; fi
  bash "$G/scripts/doctor.sh" || true
  echo
  echo "  Ghost Editor needs a few more steps (sound library, optional Gemini key)."
  echo "  Easiest: open Claude Code and say:"
  echo "    \"Finish installing ghost-editor by following ~/.claude/skills/ghost-editor/docs/INSTALL.md\""
fi

say "Check"
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
bash "$HERE/plugins/video-director/scripts/doctor.sh" || true

cat <<'EOF'

Ready. Start a new Claude Code session in a folder with your footage and try:
  "Cut ~/Movies/intervju.mp4 into a 45-second Instagram Reel with Serbian captions."
The first Whisper run downloads its model (about 1.5 GB).
EOF
