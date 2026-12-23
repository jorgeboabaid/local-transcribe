#!/usr/bin/env bash
# Transcribes audio files on a Mac with Apple Silicon. Nothing leaves the computer.
# Usage: transcribe.sh <audio file or folder>
# TRANSCRIBE_LANGUAGE sets the language (default: pt).
# TRANSCRIBE_MODEL sets the Whisper model (default: large-v3-turbo).
set -uo pipefail

for tool in mlx_whisper ffmpeg; do
  command -v "$tool" >/dev/null || { echo "Missing $tool. See the README."; exit 1; }
done

LANGUAGE="${TRANSCRIBE_LANGUAGE:-pt}"
MODEL="${TRANSCRIBE_MODEL:-mlx-community/whisper-large-v3-turbo}"
INPUT="${1:-}"

if [[ -z "$INPUT" ]]; then
  echo "Usage: transcribe.sh <audio file or folder>"; exit 1
fi

tmplist="$(mktemp)"
if [[ -d "$INPUT" ]]; then
  OUTDIR="$INPUT"
  # Oldest first, by modification date. Files starting with _ are skipped.
  find "$INPUT" -maxdepth 1 -type f \( \
      -iname '*.m4a' -o -iname '*.mp3' -o -iname '*.ogg' -o -iname '*.opus' \
      -o -iname '*.wav' -o -iname '*.aiff' -o -iname '*.aif' -o -iname '*.aac' \
      -o -iname '*.flac' -o -iname '*.mp4' -o -iname '*.mov' -o -iname '*.caf' \) \
      ! -name '_*' -exec stat -f '%m %N' {} \; | sort -n | cut -d' ' -f2- > "$tmplist"
else
  OUTDIR="$(dirname "$INPUT")"
  echo "$INPUT" > "$tmplist"
fi

count=$(grep -c . "$tmplist")
if [[ "$count" -eq 0 ]]; then
  echo "No audio files in: $INPUT"; rm -f "$tmplist"; exit 1
fi

COMBINED="$OUTDIR/transcript.md"
: > "$COMBINED"
echo "# Transcript ($count files)" >> "$COMBINED"
echo >> "$COMBINED"

# Work on a copy with a plain name. Names with several dots, such as WhatsApp
# voice notes ("08.34.35.opus"), can confuse the output file name.
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

n=0
while IFS= read -r f; do
  [[ -z "$f" ]] && continue
  n=$((n+1))
  base="$(basename "$f")"
  stem="${base%.*}"
  ext="${base##*.}"
  echo "[$n/$count] $base"

  rm -f "$WORK"/item.* 2>/dev/null
  cp "$f" "$WORK/item.$ext"

  if mlx_whisper "$WORK/item.$ext" --model "$MODEL" --language "$LANGUAGE" \
       --output-dir "$WORK" --output-format txt --verbose False >/dev/null 2>&1 \
       && [[ -s "$WORK/item.txt" ]]; then
    cp "$WORK/item.txt" "$OUTDIR/$stem.txt"
    {
      echo "## $base"
      echo
      cat "$OUTDIR/$stem.txt"
      echo; echo
    } >> "$COMBINED"
  else
    echo "   Failed, or no speech found: $base"
    { echo "## $base (failed, or no speech found)"; echo; } >> "$COMBINED"
  fi
done < "$tmplist"
rm -f "$tmplist"

echo
echo "Done: $count file(s). Transcript: $COMBINED"
