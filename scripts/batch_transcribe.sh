#!/bin/bash
# batch_transcribe.sh - Transcribe multiple audio files
# Usage: ./batch_transcribe.sh <directory> [--english]

set -e

FLUIDAUDIO_HOME="${FLUIDAUDIO_HOME:-$HOME/Projects/FluidAudio}"

DIR="$1"
MODEL_VERSION="v3"

if [ "$2" = "--english" ]; then
    MODEL_VERSION="v2"
fi

if [ -z "$DIR" ]; then
    echo "Usage: $0 <directory> [--english]"
    echo "Example: $0 ./recordings"
    echo "         $0 ./recordings --english  # Use English-optimized model"
    exit 1
fi

if [ ! -d "$DIR" ]; then
    echo "Error: Directory not found: $DIR"
    exit 1
fi

OUTPUT_DIR="${DIR}/transcripts"
mkdir -p "$OUTPUT_DIR"

echo "=== Batch Transcription ==="
echo "Directory: $DIR"
echo "Model: $MODEL_VERSION"
echo "Output: $OUTPUT_DIR"
echo ""

# Find audio files (process substitution avoids subshell variable scoping)
COUNT=0
while IFS= read -r -d '' FILE; do
    COUNT=$((COUNT + 1))
    BASENAME=$(basename "$FILE" | sed 's/\.[^.]*$//')
    echo "[$COUNT] Processing: $BASENAME"

    (cd "$FLUIDAUDIO_HOME" && swift run -c release fluidaudiocli transcribe "$FILE" --model-version "$MODEL_VERSION") \
        > "$OUTPUT_DIR/${BASENAME}.txt" 2>&1 || echo "  Warning: Failed to process $FILE"
done < <(find "$DIR" -maxdepth 1 -type f \( -name "*.wav" -o -name "*.mp3" -o -name "*.m4a" -o -name "*.flac" \) -print0 | sort -z)

if [ $COUNT -eq 0 ]; then
    echo "No audio files found in $DIR"
    exit 1
fi

echo ""
echo "=== Complete ==="
echo "Processed $COUNT files"
echo "Transcripts saved to: $OUTPUT_DIR/"
