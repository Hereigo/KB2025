```sh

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

    converted_file="${dir}/${filename_noext}_AAA.mp4"

    # to CUT:
    # ffmpeg -ss 00:00:00 -to 23:59:59 -i "$file" -c:v ....

    # -nostdin          : never wait for keyboard input (no overwrite prompt)
    # -map 0:v:0        : first video stream only
    # -an               : no audio (all audio tracks are removed)
    # -map_metadata 0   : keep metadata (creation date etc.)
    # -crf 24           : lower = better quality / bigger file (22..28 is sane)
    # -preset slow      : smaller files than "fast" at the same quality
    # yuv420p10le       : 10-bit, better compression and less banding for x265
    # -tag:v hvc1       : makes HEVC playable on Apple devices / QuickTime
    # -tune animation   : add only for cartoons / anime
    if ! ffmpeg -nostdin -hide_banner -y -i "$source_file" \
        -map 0:v:0 -map_metadata 0 \
        -c:v libx265 -crf 24 -preset slow -pix_fmt yuv420p10le -tag:v hvc1 \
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

    source_size=$(stat -c %s -- "$source_file")
    converted_size=$(stat -c %s -- "$converted_file")

    if [ "$source_size" -gt "$converted_size" ]; then
        rm -- "$source_file"
    else
        echo "Converted file is not smaller, keeping source: $source_file"
        rm -- "$converted_file"
    fi
done

echo "Convertation done."

find "$dir" -maxdepth 1 -type f \( -iname '*.mp4' -o -iname '*.mov' -o -iname '*.mkv' \) |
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

```