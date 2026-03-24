# Benchmarking

Test FluidAudio performance on standard datasets.

## Dataset Downloads

```bash
# ASR datasets
swift run -c release fluidaudiocli download --dataset librispeech-test-clean
swift run -c release fluidaudiocli download --dataset librispeech-test-other

# Diarization dataset
swift run -c release fluidaudiocli download --dataset ami-sdm

# VAD dataset
swift run -c release fluidaudiocli download --dataset vad
```

## ASR Benchmarks

### LibriSpeech

```bash
# test-clean (easier, studio quality)
swift run -c release fluidaudiocli asr-benchmark --subset test-clean --max-files 50

# test-other (harder, varied conditions)
swift run -c release fluidaudiocli asr-benchmark --subset test-other --max-files 50

# English-optimized model
swift run -c release fluidaudiocli asr-benchmark --subset test-clean --model-version v2
```

### FLEURS (Multilingual)

```bash
# Multiple languages
swift run -c release fluidaudiocli fleurs-benchmark --languages en_us,de_de,fr_fr --samples 10

# Single language
swift run -c release fluidaudiocli fleurs-benchmark --languages es_419 --samples 20
```

## Diarization Benchmarks

```bash
# Auto-download AMI dataset
swift run -c release fluidaudiocli diarization-benchmark --auto-download

# Specific threshold
swift run -c release fluidaudiocli diarization-benchmark --threshold 0.7 --output results.json

# Single file test
swift run -c release fluidaudiocli diarization-benchmark --single-file ES2004a --threshold 0.8

# Offline vs streaming
swift run -c release fluidaudiocli diarization-benchmark --mode streaming
swift run -c release fluidaudiocli diarization-benchmark --mode offline
```

## VAD Benchmarks

```bash
# Quick benchmark (50 files)
swift run -c release fluidaudiocli vad-benchmark --num-files 50 --threshold 0.3

# Full benchmark
swift run -c release fluidaudiocli vad-benchmark --all-files --output vad_results.json
```

## Performance Reference

**Hardware:** M4 Pro MacBook Pro

| Task | Speed | Notes |
|------|-------|-------|
| ASR | ~190x real-time | 1 hour audio in ~19 seconds |
| Diarization (streaming) | Real-time capable | Low latency |
| Diarization (offline) | ~50x real-time | VBx pipeline |
| VAD | ~500x real-time | Very fast |

## Output JSON Format

All benchmarks can output JSON:

```bash
swift run -c release fluidaudiocli asr-benchmark --output asr_results.json
swift run -c release fluidaudiocli diarization-benchmark --output diar_results.json
swift run -c release fluidaudiocli vad-benchmark --output vad_results.json
```

Results include accuracy metrics (WER for ASR, DER for diarization).
