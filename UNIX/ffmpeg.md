Encoding is now about 2.3× faster, files come out a bit bigger, and long videos that x265 can't shrink skip the full encode.

**What changed in [ffmpeg.sh](UNIX/ffmpeg.sh):**
- **Faster settings:** x265 now uses `-preset medium -crf 21` instead of `-preset slow -crf 22`. The lower CRF makes up for most of the quality drop from the faster preset.
- **Sample check before long encodes:** for videos of 90 seconds or more, the script first encodes three 10-second samples, at 20%, 50% and 80% of the video. If the samples show the full encode would clearly miss the 10% saving, it skips the encode and only removes the audio. The check is cautious, so the script only skips when the result is clearly bad. Every full encode still goes through the old size and duration checks.
- **Quieter output:** x265 now prints only errors.

**Hardware encoding isn't possible yet:**
- **NVIDIA RTX 4060:** the proprietary driver isn't installed (`libcuda` is missing).
- **AMD 780M:** Fedora's Mesa ships with HEVC encoding turned off.

If you install the NVIDIA driver (akmod-nvidia), or `mesa-va-drivers-freeworld`, both from RPM Fusion, encoding could be another 5–10× faster. Files would be 10–30% bigger at the same quality. I can add that as an option with x265 as a fallback.

**Benchmark** on a synthetic 20-second 1080p clip:

| Settings | Time | Size | VMAF (quality score, 100 = identical to source) |
|---|---|---|---|
| slow, CRF 22 (before) | 48.2 s | 31.6 MB | 99.3 |
| medium, CRF 21 (now) | 20.5 s | 33.8 MB | 98.1 |

A VMAF of 98 is generally considered visually indistinguishable from the source. The clip was mostly noise, so expect a different speed and size ratio on real footage. For maximum compression when time doesn't matter, change `medium` back to `slow`.

**Tests:** I ran three generated videos through the new script:
- **2-minute low-bitrate H.264:** the samples predicted the output would be about 3× bigger than the source, so the full encode was skipped and only the audio was removed.
- **100-second high-bitrate MOV:** the samples predicted a big saving. It was converted to HEVC, going from 40 MB to 11.6 MB.
- **5-second MKV:** too short for the sample check, so it was converted straight away.

One more possible speedup: on small videos (360p) x265 kept only about 4 of your 16 threads busy. Running two files at once would help batches of low-resolution clips, but the script would get noticeably more complex. Tell me if you want it, or if you want me to commit these changes.