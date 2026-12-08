#!/bin/bash

# Define directories
dir="/home/user/Videos"

# nullglob:   unmatched patterns expand to nothing (not the literal pattern)
# nocaseglob: *.mp4 also matches *.MP4, *.Mp4, ...
shopt -s nullglob nocaseglob

get_duration() {
    ffprobe -v error -show_entries format=duration -of csv=p=0 "$1"
}

for source_file in "$dir"/*.{mp4,mov,mkv}; do

    filename=$(basename -- "$source_file")
    filename_noext="${filename%.*}"

    # Skip files that were already converted:
    #   - leftover outputs of this script (*_AAA.mp4)
    #   - files already renamed by the second part (DDDD.DDDDD_SIZE[_N].ext)
    if [[ "$filename_noext" == *_AAA || "$filename_noext" =~ ^[0-9]{4}\.[0-9]{5}_[0-9]+(_[0-9]+)?$ ]]; then
        echo "Skipping (already converted): $filename"
        continue
    fi

    # Keep the original extension in the name (clip.mov -> clip.mov_AAA.mp4),
    # so clip.mov and clip.mp4 don't both write clip_AAA.mp4 and overwrite each other.
    converted_file="${dir}/${filename}_AAA.mp4"

    # to CUT:
    # ffmpeg -ss 00:00:00 -to 23:59:59 -i "$file" -c:v ....

    # Codec of the first real video stream (V = skip embedded cover images)
    codec=$(ffprobe -v error -select_streams V:0 -show_entries stream=codec_name -of csv=p=0 "$source_file")

    # -crf 22           : lower = better quality / bigger file (20..22 ~ looks like source)
    # -preset slow      : smaller files than "fast" at the same quality
    # yuv420p10le       : 10-bit, better compression and less banding for x265
    # -tag:v hvc1       : makes HEVC playable on Apple devices / QuickTime
    # -tune animation   : add only for cartoons / anime
    case "$codec" in
        hevc)
            # Already HEVC: copy video as is (no quality loss), only drop audio
            echo "Already $codec, removing audio only: $filename"
            video_opts=(-c:v copy -tag:v hvc1)
            ;;
        av1)
            # Already AV1: copy video as is (no quality loss), only drop audio
            echo "Already $codec, removing audio only: $filename"
            video_opts=(-c:v copy)
            ;;
        *)
            video_opts=(-c:v libx265 -crf 22 -preset slow -pix_fmt yuv420p10le -tag:v hvc1)
            ;;
    esac

    # -nostdin          : never wait for keyboard input (no overwrite prompt)
    # -map 0:V:0        : first video stream only (capital V skips cover images)
    # -an               : no audio (all audio tracks are removed)
    # -map_metadata 0   : keep metadata (creation date etc.)
    if ! ffmpeg -nostdin -hide_banner -y -i "$source_file" \
        -map 0:V:0 -map_metadata 0 \
        "${video_opts[@]}" \
        -an \
        "$converted_file"; then
        echo "FAILED, keeping source: $source_file"
        rm -f -- "$converted_file"
        continue
    fi
    echo "Created - $converted_file"

    # Sanity check: durations must match within 1 second,
    # otherwise the output is probably truncated.
    source_duration=$(get_duration "$source_file")
    converted_duration=$(get_duration "$converted_file")
    if ! awk -v a="$source_duration" -v b="$converted_duration" \
        'BEGIN { exit !(a != "" && b != "" && (a - b) ^ 2 < 1) }'; then
        echo "Duration mismatch ($source_duration vs $converted_duration), keeping source: $source_file"
        rm -f -- "$converted_file"
        continue
    fi

    # Re-encoding can make already well-compressed files bigger:
    # keep the source in that case.
    src_size=$(stat -c '%s' -- "$source_file")
    out_size=$(stat -c '%s' -- "$converted_file")
    if (( out_size >= src_size )); then
        echo "No size gain ($src_size -> $out_size), keeping source: $source_file"
        rm -f -- "$converted_file"
        continue
    fi

    # Keep the original file modification time
    touch -r "$source_file" -- "$converted_file"

    rm -- "$source_file"
done

echo "Convertation done."

# Rename only successful outputs of the first part (*_AAA.mp4).
# Sources that failed are left untouched, so the next run retries them.
find "$dir" -maxdepth 1 -type f -iname '*_AAA.mp4' |
while IFS= read -r file; do
    duration=$(get_duration "$file")

    if [[ -z "$duration" || "$duration" == "N/A" ]]; then
        echo "Cannot read duration, skipping: $file"
        continue
    fi

    # Format as 10 digits: (4 decimal before) + . + (5 after)
    # (with leading zeros if necessary)
    prefix=$(printf "%010.5f" "$duration")

    file_dir=$(dirname -- "$file")
    base=$(basename -- "$file")

    # Get the file size in bytes.
    # stat -c '%s' prints only the size.
    # -- marks the end of command options so filenames beginning with '-'
    # are treated as filenames instead of options.
    size=$(stat -c '%s' -- "$file")

    ext=""
    # Check the filename only (not the full path), ignore hidden files like ".foo"
    if [[ "$base" == *.* && "$base" != .* ]]; then
        ext=".${base##*.}"
    fi

    newname="${file_dir}/${prefix}_${size}${ext}"

    i=1
    # Repeat while:
    #   1. A file with the desired name already exists, and
    #   2. That existing file is not the file we're currently processing.
    #
    # The second condition prevents treating the current file as a collision
    # if it already has the desired name.
    while [[ -e "$newname" && "$newname" != "$file" ]]; do
        newname="${file_dir}/${prefix}_${size}_${i}${ext}"
        ((i++))
    done

    if [[ "$newname" == "$file" ]]; then
        continue
    fi

    echo "Renaming:"
    echo "  $base"
    echo "  -> $(basename -- "$newname")"

    # Rename the file.
    # -- prevents filenames beginning with '-' from being treated as options.
    mv -- "$file" "$newname"
done

# poweroff
