#!/usr/bin/env bash
# Transcribe a video/audio file with Whisper: SRT, VTT, TXT, word-level JSON.
# Usage: transcribe.sh <input> [language|auto] [model]
# Serbian (sr) output is converted to Latin script.
set -euo pipefail

IN="${1:?usage: transcribe.sh <input> [language|auto] [model]}"
LANG_CODE="${2:-auto}"
MODEL="${3:-turbo}"
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

[ -f "$IN" ] || { echo "error: no such file: $IN" >&2; exit 1; }
command -v whisper >/dev/null || { echo "error: whisper not installed. Run: brew install openai-whisper" >&2; exit 1; }
command -v ffmpeg  >/dev/null || { echo "error: ffmpeg not installed. Run: brew install ffmpeg" >&2; exit 1; }

OUT_DIR="$(cd "$(dirname "$IN")" && pwd)/transcript"
mkdir -p "$OUT_DIR"

ARGS=(--model "$MODEL" --output_format all --output_dir "$OUT_DIR" --word_timestamps True --verbose False)
[ "$LANG_CODE" != "auto" ] && ARGS+=(--language "$LANG_CODE")

echo "Transcribing $(basename "$IN") (model: $MODEL, language: $LANG_CODE) ..."
whisper "$IN" "${ARGS[@]}"

BASE="$(basename "${IN%.*}")"
if [ "$LANG_CODE" = "sr" ]; then
  for ext in srt vtt txt json tsv; do
    f="$OUT_DIR/$BASE.$ext"
    [ -f "$f" ] && python3 -I "$HERE/cyr2lat.py" "$f"
  done
fi

echo "Done. Files in: $OUT_DIR"
ls -1 "$OUT_DIR" | grep -F "$BASE" || true
