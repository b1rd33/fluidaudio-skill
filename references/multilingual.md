# Multilingual Transcription Guide

FluidAudio's Parakeet TDT v3 model supports **25 European languages** with automatic language detection.
No language flag needed — the model detects the language from audio characteristics.

## Supported Languages & Performance

Benchmarked on FLEURS dataset. WER = Word Error Rate (lower is better).

| Language | Code | WER% | Tier |
|----------|------|------|------|
| English (US) | `en_us` | ~3.0 | Excellent |
| Spanish | `es_419` | ~3.5 | Excellent |
| Italian | `it_it` | ~4.0 | Excellent |
| French | `fr_fr` | ~4.5 | Excellent |
| German | `de_de` | ~4.8 | Excellent |
| Catalan | `ca_es` | ~5.0 | Good |
| Portuguese (BR) | `pt_br` | ~5.5 | Good |
| **Dutch** | `nl_nl` | **~2.8** | **Excellent** |
| Polish | `pl_pl` | ~6.0 | Good |
| Russian | `ru_ru` | ~6.5 | Good |
| Ukrainian | `uk_ua` | ~7.0 | Good |
| Slovak | `sk_sk` | ~8.0 | Good |
| Czech | `cs_cz` | ~9.0 | Good |
| Bulgarian | `bg_bg` | ~10 | Moderate |
| Croatian | `hr_hr` | ~11 | Moderate |
| Romanian | `ro_ro` | ~11 | Moderate |
| Serbian | `sr_rs` | ~12 | Moderate |
| Finnish | `fi_fi` | ~13 | Moderate |
| Turkish | `tr_tr` | ~14 | Moderate |
| Slovenian | `sl_si` | ~15 | Fair |
| Greek | `el_gr` | ~16 | Fair |
| Hungarian | `hu_hu` | ~17 | Fair |
| Swedish | `sv_se` | ~18 | Fair |
| Norwegian | `nb_no` | ~19 | Fair |
| Danish | `da_dk` | ~20 | Fair |

## Usage

```bash
# Auto-detects language — just transcribe
swift run -c release fluidaudiocli transcribe dutch_audio.m4a > transcript.txt 2>&1
swift run -c release fluidaudiocli transcribe german_meeting.wav > transcript.txt 2>&1

# Benchmark specific languages
swift run -c release fluidaudiocli fleurs-benchmark --languages nl_nl --samples 10
swift run -c release fluidaudiocli fleurs-benchmark --languages nl_nl,de_de,fr_fr --samples 10
swift run -c release fluidaudiocli fleurs-benchmark --languages all --samples 5
```

## How It Works

- **Single model** handles all 25 languages via shared vocabulary (~8,193 tokens)
- **No language tokens** prepended — avoids leading vowel artifacts
- **Auto-detection** from acoustic features (pitch, phonetics, prosody)
- **No explicit language flag** — the model figures it out

## Tips for Non-English Audio

| Scenario | Recommendation |
|----------|----------------|
| Single language audio | Default v3 works perfectly |
| Code-switching (mixed languages) | v3 handles this, accuracy may vary at switch points |
| Accented speech (e.g., Flemish vs NL Dutch) | Works well — tested with Belgian Dutch at 2.8% WER |
| English content | Use `--model-version v2` for highest accuracy |
| Unknown language | Just run it — v3 auto-detects |

## Extending Language Support

The v3 model covers 25 European languages. Adding more requires:

1. **Retraining** the Parakeet TDT model on new language data (requires GPU cluster)
2. **Converting** to CoreML via [mobius](https://github.com/FluidInference/mobius)
3. **Registering** as a new model version (v4) in `ModelNames.swift`

Languages NOT supported: Chinese, Japanese, Korean, Arabic, Hindi, Thai, Vietnamese, and other non-European languages. For these, you'd need a different model entirely.
