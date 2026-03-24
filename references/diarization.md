# Speaker Diarization

Identify who spoke when in audio files.

## Commands

```bash
# Streaming mode (lower latency)
swift run -c release fluidaudiocli process meeting.wav --mode streaming --threshold 0.7

# Offline mode (VBx pipeline, higher accuracy)
swift run -c release fluidaudiocli process meeting.wav --mode offline --threshold 0.6

# With debug output
swift run -c release fluidaudiocli process meeting.wav --mode offline --debug

# Export speaker embeddings for later analysis
swift run -c release fluidaudiocli process meeting.wav --export-embeddings embeddings.json

# Compare against ground truth (RTTM format)
swift run -c release fluidaudiocli process meeting.wav --rttm ground_truth.rttm
```

## Modes

| Mode | Latency | Accuracy | Use Case |
|------|---------|----------|----------|
| `streaming` | Low | Good | Real-time, live audio |
| `offline` | Higher | Best | Post-processing, accuracy critical |

## Streaming Options

```bash
# Chunk and overlap settings
swift run -c release fluidaudiocli process audio.wav --mode streaming --chunk-seconds 3 --overlap-seconds 2
```

## Threshold Tuning

The threshold controls speaker change sensitivity:
- **Lower (0.5-0.6)**: More sensitive, may over-segment
- **Higher (0.7-0.8)**: Less sensitive, may under-segment

```bash
# Test different thresholds
swift run -c release fluidaudiocli diarization-benchmark --threshold 0.6 --output results.json
swift run -c release fluidaudiocli diarization-benchmark --threshold 0.7 --output results.json
```

## Benchmarking

```bash
# AMI SDM dataset (standard diarization benchmark)
swift run -c release fluidaudiocli diarization-benchmark --auto-download

# Single file from dataset
swift run -c release fluidaudiocli diarization-benchmark --single-file ES2004a --threshold 0.8

# Offline mode benchmark
swift run -c release fluidaudiocli diarization-benchmark --mode offline --dataset ami-sdm --threshold 0.6
```

## Output Format

```json
{
  "segments": [
    {
      "speaker": "SPEAKER_00",
      "start": 0.0,
      "end": 5.2,
      "confidence": 0.95
    },
    {
      "speaker": "SPEAKER_01",
      "start": 5.5,
      "end": 12.3,
      "confidence": 0.92
    }
  ],
  "num_speakers": 2
}
```

## Metrics (with RTTM ground truth)

- **DER (Diarization Error Rate)**: Combined measure of miss, false alarm, speaker confusion
- **JER (Jaccard Error Rate)**: Overlap-based error metric

## Pipeline Components

The offline VBx pipeline uses:
1. **Pyannote segmentation**: Detects speaker boundaries
2. **WeSpeaker embeddings**: Creates voice fingerprints
3. **VBx clustering**: Groups similar voices together
4. **PLDA refinement**: Improves clustering accuracy
