# Automatic Speech Recognition (ASR)

## ⚠️ Always Save Output to Files

**CRITICAL:** For long audio files or when using with Claude Code, always redirect output to a file to prevent freezing.

## Commands

```bash
# Basic transcription (save to file!)
swift run -c release fluidaudiocli transcribe audio.wav > transcript.txt 2>&1

# English-optimized (v2 model)
swift run -c release fluidaudiocli transcribe audio.wav --model-version v2 > transcript.txt 2>&1

# Multiple files
swift run -c release fluidaudiocli multi-stream file1.wav file2.wav file3.wav > transcripts.txt 2>&1
```

## Models

| Model | Languages | Best For |
|-------|-----------|----------|
| v3 (default) | 25 European | Multilingual content |
| v2 | English only | Highest English accuracy |

**Supported Languages (v3):** English, German, French, Spanish, Italian, Portuguese, Dutch, Polish, Russian, Czech, Slovak, Hungarian, Romanian, Bulgarian, Croatian, Serbian, Slovenian, Ukrainian, Greek, Turkish, Finnish, Swedish, Norwegian, Danish, Catalan

## Benchmarking

```bash
# LibriSpeech test-clean (standard benchmark)
swift run -c release fluidaudiocli asr-benchmark --subset test-clean --max-files 50

# LibriSpeech test-other (harder)
swift run -c release fluidaudiocli asr-benchmark --subset test-other --max-files 50

# With English preset
swift run -c release fluidaudiocli asr-benchmark --subset test-clean --max-files 50 --model-version v2

# Multilingual FLEURS benchmark
swift run -c release fluidaudiocli fleurs-benchmark --languages en_us,de_de,fr_fr --samples 10
```

## Output Format

Transcription returns text with word-level timestamps:

```json
{
  "text": "Hello, this is a test.",
  "segments": [
    {
      "text": "Hello,",
      "start": 0.0,
      "end": 0.5
    },
    {
      "text": "this is a test.",
      "start": 0.6,
      "end": 2.1
    }
  ]
}
```

## Best Practices

- **Always redirect output to a file:** `> transcript.txt 2>&1`
- **Especially important when using with Claude Code** to prevent freezing
- Use `--model-version v2` for English-only content (faster, more accurate)
- Use default v3 for multilingual or non-English content
- Process long files in chunks for better memory usage
- Use `multi-stream` for batch processing multiple files
