#!/bin/bash
# extract_audio.sh — Extract audio from video files for FluidAudio processing
# Usage: ./extract_audio.sh <input_file> [output_file]
#
# Supports: MP4, MOV, MKV, AVI, WEBM, FLV, WMV, OGG, OPUS, FLAC, AAC, WMA
# Output: 16kHz mono WAV (optimal for FluidAudio ASR)

FLUIDAUDIO_HOME="${FLUIDAUDIO_HOME:-$HOME/Projects/FluidAudio}"

INPUT="$1"
OUTPUT="${2:-/tmp/extracted_audio.wav}"

if [ -z "$INPUT" ]; then
    echo "Usage: $0 <input_file> [output_file]"
    echo ""
    echo "Extract audio from video/audio files for FluidAudio transcription."
    echo "Default output: /tmp/extracted_audio.wav"
    echo ""
    echo "Supported input formats:"
    echo "  Video: MP4, MOV, MKV, AVI, WEBM, FLV, WMV"
    echo "  Audio: OGG, OPUS, FLAC, AAC, WMA, AMR, APE"
    echo ""
    echo "Examples:"
    echo "  $0 meeting.mp4"
    echo "  $0 recording.mkv /tmp/meeting.wav"
    echo "  $0 voice_note.opus /tmp/voice.wav"
    exit 1
fi

if [ ! -f "$INPUT" ]; then
    echo "Error: File not found: $INPUT"
    exit 1
fi

if ! command -v ffmpeg &> /dev/null; then
    echo "Error: ffmpeg not found. Install with: brew install ffmpeg"
    exit 1
fi

BASENAME=$(basename "$INPUT")
EXTENSION="${BASENAME##*.}"

echo "=== FluidAudio Audio Extraction ==="
echo "Input:  $INPUT"
echo "Output: $OUTPUT"
echo "Format: ${EXTENSION^^} → WAV (16kHz mono)"

# Get input duration
DURATION=$(ffprobe -v error -show_entries format=duration -of csv=p=0 "$INPUT" 2>/dev/null || echo "unknown")
if [ "$DURATION" != "unknown" ]; then
    MINS=$(echo "$DURATION / 60" | bc 2>/dev/null || echo "?")
    echo "Duration: ~${MINS} minutes"
fi

echo ""
echo "Extracting..."

# Extract audio: 16kHz, mono, 16-bit PCM WAV — optimal for Parakeet ASR
ffmpeg -y -i "$INPUT" \
    -vn \
    -ar 16000 \
    -ac 1 \
    -acodec pcm_s16le \
    "$OUTPUT" \
    2>/dev/null

if [ $? -eq 0 ]; then
    SIZE=$(ls -lh "$OUTPUT" | awk '{print $5}')
    echo "Done! Output: $OUTPUT ($SIZE)"
    echo ""
    echo "Next step — transcribe with FluidAudio:"
    echo "  cd \"\$FLUIDAUDIO_HOME\" && swift run -c release fluidaudiocli transcribe $OUTPUT > transcript.txt 2>&1"
else
    echo "Error: Audio extraction failed."
    echo "Try manually: ffmpeg -i \"$INPUT\" -ar 16000 -ac 1 -vn \"$OUTPUT\" -y"
    exit 1
fi
