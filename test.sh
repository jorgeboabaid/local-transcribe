#!/usr/bin/env bash
# Checks the order, names and failures of transcribe.sh with a fake mlx_whisper.
# No model is downloaded and no audio is read. Usage: ./test.sh
set -euo pipefail
cd "$(dirname "$0")"

tmp="$(mktemp -d)"
trap 'rm -rf "${tmp:?}"' EXIT
mkdir "$tmp/bin" "$tmp/notes"

# The fake one "transcribes" by copying the file. An empty file gives no text
# and a file that says "broken" makes it fail.
cat > "$tmp/bin/mlx_whisper" <<'FAKE'
#!/usr/bin/env bash
file="$1"
[[ "$(cat "$file")" == "broken" ]] && exit 1
while [[ $# -gt 1 && "$1" != "--output-dir" ]]; do shift; done
cat "$file" > "$2/item.txt"
FAKE
printf '#!/usr/bin/env bash\n' > "$tmp/bin/ffmpeg"
# transcribe.sh uses the Mac version of stat. GitHub runs this test on Linux,
# so there a small stand-in gives the same "date name" line.
if [[ "$(uname)" != "Darwin" ]]; then
  printf '#!/usr/bin/env bash\nexec /usr/bin/stat -c "%%Y %%n" "$3"\n' > "$tmp/bin/stat"
fi
chmod +x "$tmp/bin/"*

echo "second" > "$tmp/notes/a 08.36.10.opus"
echo "first" > "$tmp/notes/b 08.34.35.opus"
echo "same name" > "$tmp/notes/b 08.34.35.m4a"
echo "broken" > "$tmp/notes/broken.mp3"
echo "skipped" > "$tmp/notes/_old.opus"
: > "$tmp/notes/silent.m4a"
touch -t 202601010834 "$tmp/notes/b 08.34.35.opus"
touch -t 202601010836 "$tmp/notes/a 08.36.10.opus"
touch -t 202601010837 "$tmp/notes/b 08.34.35.m4a"
touch -t 202601010838 "$tmp/notes/broken.mp3"
touch -t 202601010840 "$tmp/notes/silent.m4a"

PATH="$tmp/bin:$PATH" ./transcribe.sh "$tmp/notes" > /dev/null

diff - "$tmp/notes/transcript.md" <<'EXPECTED'
# Transcript (5 files)

## b 08.34.35.opus

first


## a 08.36.10.opus

second


## b 08.34.35.m4a

same name


## broken.mp3 (failed, or no speech found)

## silent.m4a (failed, or no speech found)

EXPECTED
[[ "$(cat "$tmp/notes/b 08.34.35.opus.txt")" == "first" ]]
[[ "$(cat "$tmp/notes/b 08.34.35.m4a.txt")" == "same name" ]]
echo "OK: order, names and failures"
