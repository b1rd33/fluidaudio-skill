# Video & Format Conversion

FluidAudio natively supports WAV, M4A, MP3, and CAF. For video files and other audio formats,
use ffmpeg to extract/convert audio first.

## Prerequisites

```bash
brew install ffmpeg
```

## Extract Audio from Video

```bash
# MP4 → WAV (optimal for FluidAudio: 16kHz mono)
ffmpeg -i video.mp4 -ar 16000 -ac 1 -vn /tmp/audio.wav -y

# MOV (iPhone recordings)
ffmpeg -i recording.mov -ar 16000 -ac 1 -vn /tmp/audio.wav -y

# MKV
ffmpeg -i movie.mkv -ar 16000 -ac 1 -vn /tmp/audio.wav -y

# AVI
ffmpeg -i clip.avi -ar 16000 -ac 1 -vn /tmp/audio.wav -y

# WEBM (browser recordings, YouTube downloads)
ffmpeg -i video.webm -ar 16000 -ac 1 -vn /tmp/audio.wav -y
```

## Convert Audio Formats

```bash
# OPUS (WhatsApp, Telegram voice notes)
ffmpeg -i voice.opus -ar 16000 -ac 1 /tmp/voice.wav -y

# OGG
ffmpeg -i audio.ogg -ar 16000 -ac 1 /tmp/audio.wav -y

# FLAC (lossless)
ffmpeg -i audio.flac -ar 16000 -ac 1 /tmp/audio.wav -y

# AAC
ffmpeg -i audio.aac -ar 16000 -ac 1 /tmp/audio.wav -y

# WMA
ffmpeg -i audio.wma -ar 16000 -ac 1 /tmp/audio.wav -y

# AMR (old phone recordings)
ffmpeg -i recording.amr -ar 16000 -ac 1 /tmp/audio.wav -y
```

## Helper Script

Use the included extraction script:

```bash
# Using the included helper script (in skill's scripts/ directory)
# Basic usage (outputs to /tmp/extracted_audio.wav)
bash scripts/extract_audio.sh video.mp4

# Custom output path
bash scripts/extract_audio.sh video.mp4 /tmp/my_audio.wav

# Then transcribe
swift run -c release fluidaudiocli transcribe /tmp/extracted_audio.wav > transcript.txt 2>&1
```

## Full Pipeline: Video → Transcript

```bash
# One-liner: extract + transcribe
ffmpeg -i video.mp4 -ar 16000 -ac 1 -vn /tmp/audio.wav -y 2>/dev/null && \
cd "$FLUIDAUDIO_HOME" && \
swift run -c release fluidaudiocli transcribe /tmp/audio.wav > /tmp/transcript.txt 2>&1

# With diarization (who said what)
ffmpeg -i meeting.mp4 -ar 16000 -ac 1 -vn /tmp/meeting.wav -y 2>/dev/null && \
cd "$FLUIDAUDIO_HOME" && \
swift run -c release fluidaudiocli process /tmp/meeting.wav --mode offline --threshold 0.6 > /tmp/speakers.json 2>&1 && \
swift run -c release fluidaudiocli transcribe /tmp/meeting.wav --word-timestamps > /tmp/transcript.txt 2>&1
```

## Why 16kHz Mono?

FluidAudio's ASR models expect 16kHz mono audio. The flags:
- `-ar 16000` — sample rate 16kHz
- `-ac 1` — mono channel
- `-vn` — strip video track
- `-y` — overwrite output without asking

Higher sample rates work but waste processing time. Stereo is downmixed internally anyway.

## Troubleshooting

| Issue | Solution |
|-------|----------|
| Unicode filenames (WhatsApp) | Copy with glob: `cp /path/to/WhatsApp*Audio*.opus /tmp/simple.opus` |
| "No such file or directory" | Quote paths with spaces: `ffmpeg -i "my file.mp4"` |
| No audio stream in video | Check with `ffprobe video.mp4` — some screen recordings have no audio |
| Corrupt audio | Try: `ffmpeg -i input.mp4 -ar 16000 -ac 1 -acodec pcm_s16le output.wav -y` |
