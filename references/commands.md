# FluidAudio CLI — Complete Command Reference

All commands run from: `cd "$FLUIDAUDIO_HOME"`

Prefix all commands with `swift run -c release fluidaudiocli` (or just `swift run fluidaudiocli` for debug builds).

## Commands Overview

| Command | Purpose |
|---------|---------|
| `transcribe` | Speech-to-text (batch or streaming) |
| `process` | Speaker diarization (streaming/offline) |
| `vad-analyze` | Voice activity detection |
| `multi-stream` | Live dual-stream ASR (mic + system audio) |
| `parakeet-eou` | End-of-utterance streaming ASR |
| `sortformer` | Streaming speaker diarization |
| `asr-benchmark` | ASR evaluation on LibriSpeech |
| `fleurs-benchmark` | Multilingual ASR evaluation on FLEURS |
| `diarization-benchmark` | Diarization evaluation on AMI |
| `vad-benchmark` | VAD evaluation |
| `ctc-earnings-benchmark` | CTC keyword spotting on Earnings22 |
| `sortformer-benchmark` | Sortformer evaluation on VoxConverse |
| `download` | Download benchmark datasets |

---

## transcribe

Speech-to-text transcription. Auto-detects language from 25 European languages.

```
swift run -c release fluidaudiocli transcribe <audio_file> [options]
```

| Flag | Default | Description |
|------|---------|-------------|
| `--model-version` | `v3` | Model version: `v2` (English-only, best accuracy) or `v3` (25 languages) |
| `--streaming` | `false` | Enable streaming mode |
| `--word-timestamps` | `false` | Include word-level timestamps |
| `--output-json` | `false` | Output as JSON |
| `--metadata` | `false` | Include metadata in output |
| `--custom-vocab` | - | Path to custom vocabulary file (one term per line) |

---

## process

Speaker diarization — identify who spoke when.

```
swift run -c release fluidaudiocli process <audio_file> [options]
```

| Flag | Default | Description |
|------|---------|-------------|
| `--mode` | `streaming` | Diarization mode: `streaming` or `offline` |
| `--threshold` | `0.7045655` | Speaker change sensitivity (0.5-0.8) |
| `--chunk-seconds` | `10` | Chunk duration for streaming |
| `--overlap-seconds` | `0` | Overlap between chunks |
| `--rttm` | - | Ground truth RTTM file for evaluation |
| `--export-embeddings` | - | Export speaker embeddings to JSON file |
| `--output` | - | Output file path |
| `--debug` | `false` | Verbose output |

---

## vad-analyze

Voice activity detection — find speech vs silence.

```
swift run -c release fluidaudiocli vad-analyze <audio_file> [options]
```

| Flag | Default | Description |
|------|---------|-------------|
| `--streaming` | `false` | Streaming mode |
| `--threshold` | `0.5` | Speech detection sensitivity (0-1) |
| `--min-speech-ms` | `250` | Minimum speech segment (ms) |
| `--min-silence-ms` | `300` | Minimum silence gap (ms) |
| `--max-speech-s` | `30` | Maximum speech segment (s) |
| `--pad-ms` | - | Padding around speech segments |
| `--export-wav` | `false` | Export speech segments as WAV (optional: output path) |
| `--neg-threshold` | - | Negative threshold for silence |
| `--neg-offset` | - | Negative offset |
| `--silence-split-threshold` | - | Threshold for silence-based splitting |
| `--min-silence-max-ms` | - | Maximum silence duration for splitting |
| `--use-last-silence` | `false` | Use last silence for segment boundary |
| `--debug` | `false` | Verbose output |

---

## sortformer

Streaming speaker diarization using Sortformer model.

```
swift run -c release fluidaudiocli sortformer <audio_file> [options]
```

| Flag | Default | Description |
|------|---------|-------------|
| `--onset` | - | Speaker onset threshold |
| `--offset` | - | Speaker offset threshold |
| `--pad-onset` | - | Onset padding (seconds) |
| `--pad-offset` | - | Offset padding (seconds) |
| `--min-duration-on` | `1.0` | Minimum speaker segment (s) |
| `--min-duration-off` | `0.5` | Minimum silence gap (s) |
| `--model-path` | - | Custom model path |
| `--output` | - | Output file path |
| `--debug` | `false` | Verbose output |

---

## parakeet-eou

End-of-utterance streaming ASR with real-time detection.

```
swift run -c release fluidaudiocli parakeet-eou [options]
```

| Flag | Default | Description |
|------|---------|-------------|
| `--input` | - | Input audio file |
| `--chunk-size` | `320` | Chunk size in ms (160, 320, 1600) |
| `--eou-debounce` | `1280` | Silence before EOU triggers (ms) |
| `--benchmark` | `false` | Benchmark mode |
| `--download` | `false` | Download models |
| `--max-files` | - | Max files for benchmark |
| `--compute-units` | - | CoreML compute units |
| `--debug-features` | `false` | Debug feature extraction |
| `--verbose` | `false` | Verbose output |
| `--output` | - | Output file path |

---

## multi-stream

Live dual-stream ASR — transcribe microphone and system audio simultaneously.

```
swift run -c release fluidaudiocli multi-stream [audio_files...]
```

Can also take multiple audio files for parallel batch transcription.

---

## fleurs-benchmark

Multilingual ASR benchmark on FLEURS dataset.

```
swift run -c release fluidaudiocli fleurs-benchmark [options]
```

| Flag | Default | Description |
|------|---------|-------------|
| `--languages` | - | Comma-separated language codes or `all` |
| `--samples` | `10` | Number of samples per language |
| `--output` | - | JSON output file |
| `--debug` | `false` | Verbose output |

**Language codes:** `en_us`, `nl_nl`, `de_de`, `fr_fr`, `es_419`, `it_it`, `pt_br`, `pl_pl`, `ru_ru`, `cs_cz`, `sk_sk`, `hu_hu`, `ro_ro`, `bg_bg`, `hr_hr`, `sr_rs`, `sl_si`, `uk_ua`, `el_gr`, `tr_tr`, `fi_fi`, `sv_se`, `nb_no`, `da_dk`, `ca_es`

---

## download

Download benchmark datasets.

```
swift run -c release fluidaudiocli download --dataset <name> [--force]
```

**Available datasets:** `ami-sdm`, `ami-ihm`, `ami-annotations`, `vad`, `vad-mini50`, `vad-mini100`, `musan-full`, `voices-subset`, `librispeech-test-clean`, `librispeech-test-other`, `earnings22-kws`, `parakeet-models`, `all`
