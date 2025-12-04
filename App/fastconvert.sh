#!/bin/bash


IMAGE_FORMATS=(
    "img"
    "webp"
    "png"
    "ico"
)

AUDIO_FORMATS=(
    "ogg"
    "wav"
    "mp3"
    "flac"
    "aac"
)

VIDEO_FORMATS=(
    "mp4"
    "webm"
    "mkv"
    "mov"
)

is_include() {
    local item="$1"
    local in
    shift

    for in; do
        if [ "$in" == "$item" ]; then
            return 0
        fi 
    done
    return 1
}

if ! command -v magick &> /dev/null
then 
    echo "Error: 'magick' isn't exist"
    exit 1 
fi

INPUT_FILE="$1"
NEW_FORMAT="$2"

if [ ! -f "$INPUT_FILE" ]; then
    echo "Error: this file doesn't exist"
    exit 1
fi

FILENAME_BASE=$(basename -- "$INPUT_FILE")
CLEAN_FILENAME="${FILENAME_BASE%.*}"

OUTPUT_FILE="${CLEAN_FILENAME}.${NEW_FORMAT}"

if is_include "$NEW_FORMAT" "${IMAGE_FORMATS[@]}"; then
    magick "$INPUT_FILE" "$OUTPUT_FILE"
fi

if is_include "$NEW_FORMAT" "${AUDIO_FORMATS[@]}"; then
    ffmpeg -i "$INPUT_FILE" -vn -q:a 0 "$OUTPUT_FILE"
fi

if is_include "$NEW_FORMAT" "${VIDEO_FORMATS[@]}"; then
    ffmpeg -i "$INPUT_FILE" -c:v libx264 -crf 23 -c:a aac -b:a 128k -pix_fmt yuv420p "$OUTPUT_FILE"
fi