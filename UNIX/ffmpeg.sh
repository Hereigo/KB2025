#!/bin/bash

# Converts videos to HEVC without audio and renames the result to
# DDDD.DDDDD_SIZE.ext (duration_bytes).
# For every source exactly ONE file remains:
#   1. the HEVC-converted file, if it is good and smaller, else
#   2. the source with audio removed (video copied as is), if it is good and smaller, else
#   3. the source file unchanged.

# Define directories
dir="/home/user/Videos"

# nullglob:   unmatched patterns expand to nothing (not the literal pattern)
# nocaseglob: *.mp4 also matches *.MP4, *.Mp4, ...
shopt -s nullglob nocaseglob

# Only one instance at a time: a second one would delete the first one's *_TMP files
exec 9>"$dir/.ffmpeg.sh.lock"
flock -n 9 || { echo "Already running"; exit 1; }

get_duration() {
    ffprobe -v error -show_entries format=duration -of csv=p=0 "$1"
}

# Duration of the first real video stream. The format duration is the longest
# stream, which may be audio; the output has no audio, so compare video only.
get_video_duration() {
    local d
    d=$(ffprobe -v error -select_streams V:0 -show_entries stream=duration -of csv=p=0 "$1")
    # MKV often has no per-stream duration
    if [[ -z "$d" || "$d" == "N/A" ]]; then
        d=$(get_duration "$1")
    fi
    echo "$d"
}

# Rename a finished file to DDDD.DDDDD_SIZE[_N].ext
# Returns 1 if the file could not be renamed.
rename_final() {
    local file="$1" duration prefix file_dir base size ext newname i

    duration=$(get_duration "$file")
    if [[ -z "$duration" || "$duration" == "N/A" ]]; then
        echo "Cannot read duration, not renaming: $file"
        return 1
    fi

    # Format as 10 digits: (4 decimal before) + . + (5 after)
    # (with leading zeros if necessary)
    # LC_ALL=C: always use '.' as decimal separator (ru_RU, uk_UA, de_DE use ',')
    prefix=$(LC_ALL=C printf "%010.5f" "$duration")

    file_dir=$(dirname -- "$file")
    base=$(basename -- "$file")

    # File size in bytes. -- : filenames beginning with '-' are not options.
    size=$(stat -c '%s' -- "$file")

    ext=""
    # Check the filename only (not the full path), ignore hidden files like ".foo"
    if [[ "$base" == *.* && "$base" != .* ]]; then
        ext=".${base##*.}"
    fi

    newname="${file_dir}/${prefix}_${size}${ext}"

    # Add _1, _2, ... while the name is taken by another file
    i=1
    while [[ -e "$newname" && "$newname" != "$file" ]]; do
        newname="${file_dir}/${prefix}_${size}_${i}${ext}"
        ((i++))
    done

    if [[ "$newname" == "$file" ]]; then
        return 0
    fi

    echo "Renaming:"
    echo "  $base"
    echo "  -> $(basename -- "$newname")"
    mv -- "$file" "$newname"
}

# Usage: try_convert MAX_PERCENT VIDEO_OPTIONS...
# Write $source_file to $tmp_file without audio, using the given video options.
# Returns 0 if the result is good: complete, and smaller than MAX_PERCENT % of
# the source size (100 = any gain, 90 = at least 10% smaller).
# Otherwise deletes $tmp_file and returns 1.
#
# -nostdin          : never wait for keyboard input (no overwrite prompt)
# -map 0:V:0        : first video stream only (capital V skips cover images)
# -an               : no audio (all audio tracks are removed)
# -map_metadata 0   : keep metadata (creation date etc.)
# +faststart        : moov atom at the start, playback starts at once over network
try_convert() {
    local max_percent="$1"
    shift
    local source_duration converted_duration src_size out_size

    if ! ffmpeg -nostdin -hide_banner -y -i "$source_file" \
        -map 0:V:0 -map_metadata 0 \
        "$@" \
        -an -movflags +faststart \
        "$tmp_file"; then
        echo "FAILED: $source_file"
        rm -f -- "$tmp_file"
        return 1
    fi

    # Durations must match within 1 second, otherwise the output is probably truncated.
    source_duration=$(get_video_duration "$source_file")
    converted_duration=$(get_duration "$tmp_file")
    if ! awk -v a="$source_duration" -v b="$converted_duration" \
        'BEGIN { exit !(a != "" && b != "" && (a - b) ^ 2 < 1) }'; then
        echo "Duration mismatch ($source_duration vs $converted_duration): $source_file"
        rm -f -- "$tmp_file"
        return 1
    fi

    # The result must be smaller than max_percent % of the source
    src_size=$(stat -c '%s' -- "$source_file")
    out_size=$(stat -c '%s' -- "$tmp_file")
    if (( out_size * 100 >= src_size * max_percent )); then
        echo "Not enough size gain ($src_size -> $out_size, need < ${max_percent}%): $source_file"
        rm -f -- "$tmp_file"
        return 1
    fi

    echo "Created ($src_size -> $out_size bytes): $tmp_file"
    return 0
}

# Usage: worth_encoding MAX_PERCENT VIDEO_OPTIONS...
# Quick estimate before a long full re-encode: encode 3 short samples (at 20%,
# 50%, 80% of the video) and compare with the source video bytes of the same
# parts. Returns 1 if the full encode will almost surely miss MAX_PERCENT
# (5% safety margin), else 0. Short videos are always worth a try.
# The samples are written to $tmp_file (overwritten later, removed on Ctrl+C).
worth_encoding() {
    local max_percent="$1"
    shift
    local sample_len=10 dur pct pos src_bytes=0 out_bytes=0 b

    dur=$(get_video_duration "$source_file")
    # Short video (< 90 s): a full encode is cheap enough
    awk -v d="$dur" 'BEGIN { exit !(d != "" && d != "N/A" && d >= 90) }' || return 0

    for pct in 20 50 80; do
        pos=$(awk -v d="$dur" -v p="$pct" 'BEGIN { printf "%.3f", d * p / 100 }')

        # Source video bytes from $pos for $sample_len seconds (starts at the
        # keyframe before $pos, so slightly too big: errs towards encoding)
        b=$(ffprobe -v error -select_streams V:0 -read_intervals "${pos}%+${sample_len}" \
            -show_entries packet=size -of csv=p=0 "$source_file" |
            awk -F, '{ s += $1 } END { print s + 0 }')
        (( src_bytes += b ))

        ffmpeg -nostdin -v error -y -ss "$pos" -t "$sample_len" -i "$source_file" \
            -map 0:V:0 "$@" -an "$tmp_file" || { rm -f -- "$tmp_file"; return 0; }
        (( out_bytes += $(stat -c '%s' -- "$tmp_file") ))
    done
    rm -f -- "$tmp_file"

    if (( src_bytes > 0 && out_bytes * 100 >= src_bytes * (max_percent + 5) )); then
        echo "Samples: $src_bytes -> $out_bytes bytes, too little gain expected"
        return 1
    fi
    echo "Samples: $src_bytes -> $out_bytes bytes, encoding"
    return 0
}

# If the script is interrupted (Ctrl+C, kill), remove the unfinished output
tmp_file=""
cleanup() {
    [[ -n "$tmp_file" ]] && rm -f -- "$tmp_file"
    exit "$1"
}
trap 'cleanup 130' INT
trap 'cleanup 143' TERM

for source_file in "$dir"/*.{mp4,mov,mkv,m4v,avi,webm,3gp,mts,wmv}; do

    filename=$(basename -- "$source_file")
    filename_noext="${filename%.*}"

    # Unfinished output of an interrupted run: delete it, the source is still there
    if [[ "$filename_noext" == *_TMP ]]; then
        echo "Removing unfinished output: $filename"
        rm -f -- "$source_file"
        continue
    fi

    # Already final (DDDD.DDDDD_SIZE[_N].ext): nothing to do
    if [[ "$filename_noext" =~ ^[0-9]{4,}\.[0-9]{5}_[0-9]+(_[0-9]+)?$ ]]; then
        echo "Skipping (already converted): $filename"
        continue
    fi

    # Finished output of an older version of this script: just rename it
    if [[ "$filename_noext" == *_AAA ]]; then
        rename_final "$source_file"
        continue
    fi

    # Keep the original extension in the name (clip.mov -> clip.mov_TMP.mp4),
    # so clip.mov and clip.mp4 don't both write clip_TMP.mp4 and overwrite each other.
    tmp_file="${dir}/${filename}_TMP.mp4"

    # to CUT:
    # ffmpeg -ss 00:00:00 -to 23:59:59 -i "$file" -c:v ....

    # Codec of the first real video stream (V = skip embedded cover images)
    codec=$(ffprobe -v error -select_streams V:0 -show_entries stream=codec_name -of csv=p=0 "$source_file")

    # -crf 21           : lower = better quality / bigger file (20..22 ~ looks like source)
    # -preset medium    : ~2.3x faster than "slow"; -1 CRF compensates the quality
    #                     (files ~5-10% bigger). Use "slow" for max compression.
    # yuv420p10le       : 10-bit, better compression and less banding for x265
    # -tag:v hvc1       : makes HEVC playable on Apple devices / QuickTime
    # -tune animation   : add only for cartoons / anime
    case "$codec" in
        hevc)
            # Already HEVC: copy video as is (no quality loss), only drop audio
            echo "Already $codec, removing audio only: $filename"
            video_opts=(-c:v copy -tag:v hvc1)
            copy_only=1
            max_percent=100   # lossless: any size gain is worth it
            ;;
        av1|vp9)
            # Already AV1 / VP9 (efficient codecs, x265 gains little): copy video as is (no quality loss), only drop audio
            echo "Already $codec, removing audio only: $filename"
            video_opts=(-c:v copy)
            copy_only=1
            max_percent=100   # lossless: any size gain is worth it
            ;;
        *)
            video_opts=(-c:v libx265 -crf 21 -preset medium -pix_fmt yuv420p10le -tag:v hvc1
                        -x265-params log-level=error)
            copy_only=0
            max_percent=90    # re-encode loses some quality: require >= 10% gain
            ;;
    esac

    # Efficient codec and no audio: nothing to gain, just rename
    if (( copy_only )); then
        has_audio=$(ffprobe -v error -select_streams a -show_entries stream=index -of csv=p=0 "$source_file")
        if [[ -z "$has_audio" ]]; then
            echo "No audio, already $codec, nothing to do: $filename"
            tmp_file=""
            rename_final "$source_file"
            continue
        fi
    fi

    if (( ! copy_only )) && ! worth_encoding "$max_percent" "${video_opts[@]}"; then
        # Samples show HEVC won't help: skip the slow full encode
        echo "Fallback, removing audio only: $filename"
        try_convert 100 -c:v copy || {
            echo "Keeping source unchanged: $source_file"
            tmp_file=""
            rename_final "$source_file"
            continue
        }
    elif try_convert "$max_percent" "${video_opts[@]}"; then
        :   # HEVC conversion is good
    elif (( ! copy_only )) && {
            # Fallback: HEVC conversion not usable -> keep the original video
            # stream as is (no quality loss) and only remove audio
            echo "Fallback, removing audio only: $filename"
            try_convert 100 -c:v copy
        }; then
        :   # audio-only removal is good
    else
        echo "Keeping source unchanged: $source_file"
        tmp_file=""
        rename_final "$source_file"
        continue
    fi

    # Converted file is good and smaller: keep it, remove the source

    # Keep the original file modification time
    touch -r "$source_file" -- "$tmp_file"

    # Rename first, delete the source only after a successful rename:
    # an interrupt or failure here leaves at worst a duplicate, never a loss
    # (a *_TMP file is deleted by the next run).
    final_file="$tmp_file"
    tmp_file=""
    if rename_final "$final_file"; then
        rm -- "$source_file"
    else
        echo "Rename failed, keeping source: $source_file"
    fi
done

echo "Convertation done."

# poweroff
