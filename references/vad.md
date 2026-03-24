# Voice Activity Detection (VAD)

Detect speech vs silence/noise in audio.

## Commands

```bash
# Basic offline analysis
swift run -c release fluidaudiocli vad-analyze audio.wav

# Streaming mode
swift run -c release fluidaudiocli vad-analyze audio.wav --streaming

# Custom threshold
swift run -c release fluidaudiocli vad-analyze audio.wav --threshold 0.65

# Adjust silence detection
swift run -c release fluidaudiocli vad-analyze audio.wav --min-silence-ms 400

# Full help
swift run -c release fluidaudiocli vad-analyze --help
```

## Options

| Option | Default | Description |
|--------|---------|-------------|
| `--threshold` | 0.5 | Speech detection sensitivity (0-1) |
| `--min-silence-ms` | 300 | Minimum silence duration to split |
| `--streaming` | false | Enable streaming mode |
| `--debug` | false | Verbose output |

## Threshold Tuning

| Audio Quality | Recommended Threshold |
|---------------|----------------------|
| Clean studio | 0.6-0.8 |
| Normal conversation | 0.5-0.6 |
| Noisy environment | 0.3-0.5 |
| Very noisy | 0.2-0.3 |

## Benchmarking

```bash
# Default mini50 benchmark
swift run -c release fluidaudiocli vad-benchmark --num-files 50 --threshold 0.3

# All files with JSON output
swift run -c release fluidaudiocli vad-benchmark --all-files --output vad_results.json --debug

# Download VAD test dataset
swift run -c release fluidaudiocli download --dataset vad
```

## Output Format

```json
{
  "speech_segments": [
    {"start": 0.5, "end": 3.2, "confidence": 0.92},
    {"start": 4.1, "end": 8.7, "confidence": 0.88}
  ],
  "total_speech_duration": 7.3,
  "total_silence_duration": 2.3,
  "speech_ratio": 0.76
}
```

## Use Cases

1. **Pre-processing for transcription**: Remove silence before ASR
2. **Meeting analysis**: Calculate speaking time per person
3. **Audio editing**: Identify speech regions for cutting
4. **Quality control**: Detect empty/silent recordings

## Model

Uses Silero VAD models optimized for Apple Neural Engine.
