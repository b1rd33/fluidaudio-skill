# Live Transcription

Real-time speech-to-text from microphone or system audio using Apple Neural Engine.

## Multi-Stream (Microphone + System Audio)

Transcribe both your microphone and system audio simultaneously — useful for meetings
where you want to capture both sides of a call.

```bash
swift run -c release fluidaudiocli multi-stream
```

This creates two parallel decoder states (one per audio source) and transcribes both in real-time.

## End-of-Utterance Streaming (Parakeet EOU)

Low-latency streaming ASR with automatic end-of-utterance detection.

```bash
# From audio file (simulates streaming)
swift run -c release fluidaudiocli parakeet-eou --input audio.wav

# Custom chunk size (lower = more responsive, higher = more accurate)
swift run -c release fluidaudiocli parakeet-eou --input audio.wav --chunk-size 160   # 160ms chunks
swift run -c release fluidaudiocli parakeet-eou --input audio.wav --chunk-size 320   # 320ms chunks (default)
swift run -c release fluidaudiocli parakeet-eou --input audio.wav --chunk-size 1600  # 1600ms chunks

# Custom silence threshold before EOU triggers
swift run -c release fluidaudiocli parakeet-eou --input audio.wav --eou-debounce 1280

# Download streaming models
swift run -c release fluidaudiocli parakeet-eou --download

# Benchmark streaming performance
swift run -c release fluidaudiocli parakeet-eou --benchmark --max-files 10
```

## Streaming Transcription

```bash
# File-based streaming (processes in chunks)
swift run -c release fluidaudiocli transcribe audio.wav --streaming > transcript.txt 2>&1
```

## Architecture

The live transcription pipeline uses:

1. **VAD gating** — only process audio when speech is detected
2. **Streaming ASR** — Parakeet EOU model with 160/320/1600ms chunks
3. **TDT refinement** — background actor refines hypotheses
4. **Partial stability** — stable-prefix diff algorithm reduces UI jitter
5. **Sortformer diarization** — optional real-time speaker labeling

## Audio Sources

| Source | Description | Command |
|--------|-------------|---------|
| Microphone | Built-in or external mic | `multi-stream` |
| System audio | macOS system audio capture | `multi-stream` |
| File (streaming) | Simulates real-time from file | `transcribe --streaming` or `parakeet-eou --input` |

## Tips

- Chunk size 320ms is a good balance between latency and accuracy
- EOU debounce of 1280ms prevents premature sentence endings
- Use `--streaming` for transcribe when you want incremental output
- Multi-stream captures both sides of a video call automatically
