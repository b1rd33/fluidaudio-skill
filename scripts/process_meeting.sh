#!/bin/bash
# process_meeting.sh - Transcribe and diarize a meeting recording
# Usage: ./process_meeting.sh <audio_file> [output_dir]

set -e

FLUIDAUDIO_HOME="${FLUIDAUDIO_HOME:-$HOME/Projects/FluidAudio}"

AUDIO_FILE="$1"
OUTPUT_DIR="${2:-.}"

if [ -z "$AUDIO_FILE" ]; then
    echo "Usage: $0 <audio_file> [output_dir]"
    echo "Example: $0 meeting.wav ./results"
    exit 1
fi

if [ ! -f "$AUDIO_FILE" ]; then
    echo "Error: File not found: $AUDIO_FILE"
    exit 1
fi

BASENAME=$(basename "$AUDIO_FILE" | sed 's/\.[^.]*$//')
mkdir -p "$OUTPUT_DIR"

echo "=== Processing: $AUDIO_FILE ==="

echo ""
echo "Step 1/3: Voice Activity Detection..."
(cd "$FLUIDAUDIO_HOME" && swift run -c release fluidaudiocli vad-analyze "$AUDIO_FILE") > "$OUTPUT_DIR/${BASENAME}_vad.json" 2>&1 || true

echo ""
echo "Step 2/3: Speaker Diarization (offline mode)..."
(cd "$FLUIDAUDIO_HOME" && swift run -c release fluidaudiocli process "$AUDIO_FILE" \
    --mode offline \
    --threshold 0.6 \
    --export-embeddings "$OUTPUT_DIR/${BASENAME}_embeddings.json") \
    > "$OUTPUT_DIR/${BASENAME}_diarization.json" 2>&1 || true

echo ""
echo "Step 3/3: Transcription..."
(cd "$FLUIDAUDIO_HOME" && swift run -c release fluidaudiocli transcribe "$AUDIO_FILE") \
    > "$OUTPUT_DIR/${BASENAME}_transcript.txt" 2>&1 || true

echo ""
echo "=== Complete ==="
echo "Results in: $OUTPUT_DIR/"
echo "  - ${BASENAME}_vad.json"
echo "  - ${BASENAME}_diarization.json"
echo "  - ${BASENAME}_embeddings.json"
echo "  - ${BASENAME}_transcript.txt"

