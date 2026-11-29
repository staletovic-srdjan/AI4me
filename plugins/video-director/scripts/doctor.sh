#!/usr/bin/env bash
# Report which video tools and engines are installed. Changes nothing.
set -u

ok()   { printf "  \033[32mOK\033[0m    %-22s %s\n" "$1" "$2"; }
miss() { printf "  \033[31mMISS\033[0m  %-22s %s\n" "$1" "$2"; MISSING=$((MISSING+1)); }
opt()  { printf "  \033[33mopt\033[0m   %-22s %s\n" "$1" "$2"; }
MISSING=0

echo "Command-line tools"
for t in ffmpeg ffprobe; do
  if command -v $t >/dev/null; then ok "$t" "$($t -version 2>/dev/null | head -1 | cut -d' ' -f3)"; else miss "$t" "brew install ffmpeg"; fi
done
if command -v whisper >/dev/null; then ok whisper "$(command -v whisper)"; else miss whisper "brew install openai-whisper"; fi
if command -v yt-dlp  >/dev/null; then ok yt-dlp "$(yt-dlp --version 2>/dev/null)"; else miss yt-dlp "brew install yt-dlp"; fi
if command -v python3 >/dev/null; then ok python3 "$(python3 --version 2>&1 | cut -d' ' -f2)"; else miss python3 "brew install python"; fi
if command -v node    >/dev/null; then ok node "$(node --version)"; else miss node "brew install node   (needed by HyperFrames, Shorts, Remotion)"; fi
if command -v jq      >/dev/null; then ok jq "$(jq --version)"; else opt jq "brew install jq   (needed by Shorts)"; fi

echo
echo "Claude Code plugins (from this marketplace)"
if command -v claude >/dev/null; then
  LIST="$(claude plugin list 2>/dev/null || true)"
  for p in video-director ffmpeg-skill hyperframes; do
    if grep -q "$p@claude-video-editing" <<<"$LIST"; then ok "$p" "installed"; else miss "$p" "claude plugin install $p@claude-video-editing"; fi
  done
  for p in shorts threejs-skills tiktok-video-skills explainer-video-skills kinetic-typography-skills lower-thirds-skills b-roll-skills youtube-video-skills; do
    if grep -q "$p@claude-video-editing" <<<"$LIST"; then ok "$p" "installed"; else opt "$p" "claude plugin install $p@claude-video-editing"; fi
  done
else
  opt "claude" "Claude Code CLI not found on PATH; check plugins with /plugin inside Claude Code"
fi

echo
echo "Skills installed outside the marketplace"
if [ -f "$HOME/.claude/skills/ghost-editor/SKILL.md" ]; then ok ghost-editor "~/.claude/skills/ghost-editor"; else opt ghost-editor "setup/install-mac.sh --ghost-editor"; fi
if [ -d "$HOME/.shorts-skill" ] || [ -d "$HOME/.video-skill" ]; then ok "shorts runtime" "python venv present"; else opt "shorts runtime" "setup/install-mac.sh --shorts   (only if you use the shorts plugin)"; fi

echo
if [ "$MISSING" -eq 0 ]; then echo "0 missing. Ready to edit."; else echo "$MISSING missing. Run the commands shown above, or setup/install-mac.sh"; fi
