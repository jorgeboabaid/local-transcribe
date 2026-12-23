# Local transcribe

A shell script that turns a folder of voice notes into one text file, on a Mac with Apple Silicon. The audio stays on the computer.

I made it for long WhatsApp voice notes in Portuguese. It puts the notes in order by file date, writes one text file per note and joins them all in `transcript.md`.

## Install

```bash
brew install ffmpeg
```

```bash
python3 -m venv .venv
```

```bash
source .venv/bin/activate && pip install mlx-whisper
```

The first run downloads the Whisper model. After that it works offline.

## Use

```bash
./transcribe.sh ~/Downloads/voice-notes
```

The language is Portuguese unless you change it:

```bash
TRANSCRIBE_LANGUAGE=en ./transcribe.sh interview.m4a
```

Whisper can invent words during silence or music. Listen to the recording before you quote anyone.

The speech recognition is done by [mlx-whisper](https://github.com/ml-explore/mlx-examples/tree/main/whisper), which is not my work. I built this script with AI coding assistants.
