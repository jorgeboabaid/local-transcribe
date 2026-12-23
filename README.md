# Local transcribe

[![Tests](https://github.com/jorgeboabaid/local-transcribe/actions/workflows/test.yml/badge.svg)](https://github.com/jorgeboabaid/local-transcribe/actions/workflows/test.yml)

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

`transcript.md` looks like this. I made these two notes with the Mac's Portuguese voice, so they are nobody's messages:

```
# Transcript (2 files)

## WhatsApp Audio 08.34.35.opus

A reunião de amanhã passou para as 10h30.
Leva as chaves do armazém.


## WhatsApp Audio 08.36.10.opus

Já falei com a papelaria.
Os cadernos chegam na quinta de manhã.
```

The first voice said "dez e meia" and Whisper wrote 10h30. It tidies numbers like that.

The language is Portuguese unless you change it:

```bash
TRANSCRIBE_LANGUAGE=en ./transcribe.sh interview.m4a
```

Whisper can invent words during silence or music. Listen to the recording before you quote anyone.

`./test.sh` checks the file order, the names and what happens when a note fails or has no speech. It uses a fake recogniser, so it runs in a second.

The speech recognition is done by [mlx-whisper](https://github.com/ml-explore/mlx-examples/tree/main/whisper), which is not my work. I built this script with AI coding assistants.
