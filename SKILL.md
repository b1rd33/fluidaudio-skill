---
name: fluidaudio
description: |
  Local audio AI on macOS — speech-to-text (25 languages), speaker diarization,
  voice activity detection, and live transcription. Runs on Apple Neural Engine, ~190x faster
  than real-time. Supports video audio extraction via ffmpeg. Zero cloud dependencies.
  MANDATORY TRIGGERS: FluidAudio, transcribe, transcription, speech-to-text, STT, ASR,
  diarization, diarize, speaker identification, who is speaking, VAD, voice activity,
  speaker embedding, audio processing, meeting transcription, podcast transcription,
  interview transcription, multilingual transcription, extract audio, video to text,
  mp4 transcribe, voice memo, voice note, caption, subtitle
---

# FluidAudio — Local Audio AI for macOS

Frontier CoreML audio models on Apple Neural Engine. Speech-to-text, speaker
diarization, voice activity detection — all local, all fast.

**Performance:** ~190x real-time on M4 Pro (1 hour of audio in ~19 seconds)

## Prerequisites

```bash
# Requires Xcode Command Line Tools
xcode-select --install

# ffmpeg for video/format conversion (install if missing)
brew install ffmpeg
```

**Setup:** Set `FLUIDAUDIO_HOME` to your FluidAudio clone location:
```bash
export FLUIDAUDIO_HOME="$HOME/Projects/FluidAudio"  # adjust to your path
```
Add to `~/.zshrc` or `~/.bashrc` to persist. All commands assume:
```bash
cd "$FLUIDAUDIO_HOME"
```

## CRITICAL: Always Save Output to Files

```bash
# CORRECT — save to file
swift run -c release fluidaudiocli transcribe audio.wav > transcript.txt 2>&1

# WRONG — will freeze terminal on long audio
swift run -c release fluidaudiocli transcribe audio.wav
```

## Reference Documentation

| Topic | File | Use When |
|-------|------|----------|
| All CLI Commands | [commands.md](references/commands.md) | Full command reference with every flag |
| Transcription (ASR) | [asr.md](references/asr.md) | Speech-to-text, languages, models |
| Speaker Diarization | [diarization.md](references/diarization.md) | Who spoke when |
| Voice Activity Detection | [vad.md](references/vad.md) | Speech vs silence detection |
| Multilingual Guide | [multilingual.md](references/multilingual.md) | Language support, WER benchmarks |
| Video & Format Conversion | [video.md](references/video.md) | Extract audio from video, convert formats |
| Benchmarks | [benchmarks.md](references/benchmarks.md) | Performance testing |
| Live Transcription | [live.md](references/live.md) | Real-time microphone/system audio |

---

## Quick Start

### Transcribe Audio (any of 25 languages — auto-detected)

```bash
swift run -c release fluidaudiocli transcribe audio.m4a > transcript.txt 2>&1
```

### Transcribe Video (extract audio first)

```bash
# Extract audio from video, then transcribe
# Using the included helper script (in skill's scripts/ directory)
bash scripts/extract_audio.sh video.mp4
swift run -c release fluidaudiocli transcribe /tmp/extracted_audio.wav > transcript.txt 2>&1

# Or one-liner
ffmpeg -i video.mp4 -ar 16000 -ac 1 -vn /tmp/audio.wav -y 2>/dev/null && \
swift run -c release fluidaudiocli transcribe /tmp/audio.wav > transcript.txt 2>&1
```

### Identify Speakers

```bash
swift run -c release fluidaudiocli process meeting.wav --mode offline --threshold 0.6 > speakers.json 2>&1
```

### Live Transcription (Microphone)

```bash
swift run -c release fluidaudiocli multi-stream
```

---

## Supported Formats

| Format | Support | Notes |
|--------|---------|-------|
| WAV | Native | Best quality, no conversion needed |
| M4A | Native | Common on macOS/iOS |
| MP3 | Native | Compressed audio |
| CAF | Native | Core Audio Format |
| MP4/MOV/MKV/AVI | Via ffmpeg | Extract audio first (see [video.md](references/video.md)) |
| OPUS/OGG | Via ffmpeg | Common in WhatsApp/Telegram |
| FLAC | Via ffmpeg | Lossless compressed |
| WEBM | Via ffmpeg | Browser recordings |

**Convert any format:**
```bash
ffmpeg -i input.opus -ar 16000 -ac 1 /tmp/output.wav -y
```

> **Unicode filenames:** WhatsApp embeds hidden Unicode characters. Use glob patterns:
> ```bash
> cp /path/to/WhatsApp*Audio*.opus /tmp/simple_name.opus
> ```

---

## Models

### ASR (Speech-to-Text)

| Model | Flag | Languages | Best For |
|-------|------|-----------|----------|
| Parakeet TDT v3 | `--model-version v3` (default) | 25 European | Multilingual, auto-detects language |
| Parakeet TDT v2 | `--model-version v2` | English only | Highest English accuracy |
| Parakeet CTC 110M | Internal | English | Keyword spotting, vocabulary boost |
| Parakeet EOU 120M | `parakeet-eou` command | English | End-of-utterance streaming |

### Other Models

| Model | Purpose |
|-------|---------|
| Silero VAD v6 | Voice activity detection |
| Pyannote 3.1 | Speaker segmentation |
| WeSpeaker v2 | Speaker embeddings |
| Sortformer | Streaming diarization |

---

## Core Commands

### 1. Transcription (`transcribe`)

```bash
# Basic (auto-detects language from 25 supported)
swift run -c release fluidaudiocli transcribe audio.wav > transcript.txt 2>&1

# English-optimized
swift run -c release fluidaudiocli transcribe audio.wav --model-version v2 > transcript.txt 2>&1

# With word-level timestamps
swift run -c release fluidaudiocli transcribe audio.wav --word-timestamps > transcript.txt 2>&1

# JSON output with metadata
swift run -c release fluidaudiocli transcribe audio.wav --output-json transcript.json --metadata 2>&1

# Streaming mode (real-time)
swift run -c release fluidaudiocli transcribe audio.wav --streaming > transcript.txt 2>&1

# Custom vocabulary boost (domain-specific terms)
swift run -c release fluidaudiocli transcribe audio.wav --custom-vocab terms.txt > transcript.txt 2>&1
```

### 3. Speaker Diarization (`process`)

```bash
# Offline mode (highest accuracy)
swift run -c release fluidaudiocli process meeting.wav --mode offline --threshold 0.6 > diarization.json 2>&1

# Streaming mode (lower latency)
swift run -c release fluidaudiocli process meeting.wav --mode streaming --threshold 0.7 > diarization.json 2>&1

# Export speaker embeddings
swift run -c release fluidaudiocli process meeting.wav --mode offline --export-embeddings embeddings.json > diarization.json 2>&1

# Compare against ground truth
swift run -c release fluidaudiocli process meeting.wav --rttm ground_truth.rttm > results.json 2>&1

# Tune chunk/overlap for streaming
swift run -c release fluidaudiocli process meeting.wav --mode streaming --chunk-seconds 3 --overlap-seconds 2
```

### 4. Voice Activity Detection (`vad-analyze`)

```bash
# Basic analysis
swift run -c release fluidaudiocli vad-analyze audio.wav > vad.json 2>&1

# Streaming mode
swift run -c release fluidaudiocli vad-analyze audio.wav --streaming > vad.json 2>&1

# Export speech segments as WAV files
swift run -c release fluidaudiocli vad-analyze audio.wav --export-wav > vad.json 2>&1

# Fine-tune detection
swift run -c release fluidaudiocli vad-analyze audio.wav \
  --threshold 0.5 \
  --min-speech-ms 250 \
  --min-silence-ms 400 \
  --max-speech-s 30 \
  > vad.json 2>&1
```

### 5. Streaming Diarization (`sortformer`)

```bash
# Real-time speaker tracking
swift run -c release fluidaudiocli sortformer audio.wav > sortformer.json 2>&1

# Low-latency variant (1.04s chunks)
swift run -c release fluidaudiocli sortformer audio.wav --onset 0.5 --offset 0.3

# Tune speaker detection
swift run -c release fluidaudiocli sortformer audio.wav \
  --min-duration-on 1.0 \
  --min-duration-off 0.5 \
  --pad-onset 0.1 \
  --pad-offset 0.1
```

### 6. End-of-Utterance Streaming (`parakeet-eou`)

```bash
# Streaming ASR with EOU detection
swift run -c release fluidaudiocli parakeet-eou --input audio.wav

# Custom chunk size and debounce
swift run -c release fluidaudiocli parakeet-eou --input audio.wav --chunk-size 320 --eou-debounce 1280

# Benchmark mode
swift run -c release fluidaudiocli parakeet-eou --benchmark --max-files 10
```

### 7. Live Multi-Stream (`multi-stream`)

```bash
# Transcribe microphone + system audio simultaneously
swift run -c release fluidaudiocli multi-stream
```

---

## Common Workflows

### Video Transcription

```bash
# Step 1: Extract audio
ffmpeg -i video.mp4 -ar 16000 -ac 1 -vn /tmp/video_audio.wav -y 2>/dev/null

# Step 2: Transcribe
swift run -c release fluidaudiocli transcribe /tmp/video_audio.wav > transcript.txt 2>&1
```

Or use the helper script:
```bash
# Using the included helper script (in skill's scripts/ directory)
bash scripts/extract_audio.sh video.mp4
swift run -c release fluidaudiocli transcribe /tmp/extracted_audio.wav > transcript.txt 2>&1
```

### Meeting with Speaker Labels

```bash
# Step 1: Diarize
swift run -c release fluidaudiocli process meeting.wav --mode offline --threshold 0.6 \
  --export-embeddings speakers.json > diarization.json 2>&1

# Step 2: Transcribe
swift run -c release fluidaudiocli transcribe meeting.wav --word-timestamps > transcript.txt 2>&1
```

### Batch Transcription

```bash
# Multiple files in parallel
swift run -c release fluidaudiocli multi-stream file1.wav file2.wav file3.wav > batch.txt 2>&1

# Or use the batch script
# Using the included helper script (in skill's scripts/ directory)
bash scripts/batch_transcribe.sh ./recordings/
```

### Multilingual Content

```bash
# Auto-detects from 25 European languages — no flag needed
swift run -c release fluidaudiocli transcribe dutch_audio.m4a > transcript.txt 2>&1
swift run -c release fluidaudiocli transcribe german_audio.wav > transcript.txt 2>&1

# Benchmark specific languages
swift run -c release fluidaudiocli fleurs-benchmark --languages nl_nl,de_de,fr_fr --samples 10
```

---

## Tips

| Situation | Recommendation |
|-----------|----------------|
| Long audio files | **Always** redirect: `> output.txt 2>&1` |
| English content | Use `--model-version v2` for best accuracy |
| Non-English content | Use default v3 (auto-detects language) |
| Video files | Extract audio with ffmpeg first |
| WhatsApp voice notes | Convert `.opus` via ffmpeg, watch for Unicode filenames |
| Real-time transcription | Use `--streaming` or `multi-stream` |
| High accuracy diarization | Use `--mode offline` with threshold 0.6-0.7 |
| Low latency diarization | Use `--mode streaming` or `sortformer` |
| Noisy audio | Lower VAD threshold (0.3-0.5) |
| Domain-specific terms | Use `--custom-vocab terms.txt` |
| Debug issues | Add `--debug` flag (`process`, `vad-analyze`, `sortformer` only) |
