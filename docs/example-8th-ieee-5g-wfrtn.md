# Example: 8th IEEE 5G WFRTN playlist, end to end

Real run of talkdoc on one public YouTube playlist (21 talks, about 8.6 hours of audio). Use it as a reference for commands, settings, and what to expect.

Playlist: `https://www.youtube.com/playlist?list=PLMhkVx04umDg`

## 0. Settings used

`talkdoc.conf` values for this run (set in the file, or pass as env vars):

```
BATCH=$HOME/lectures/8th-ieee-5g-wfrtn
PLAYLIST_URL=https://www.youtube.com/playlist?list=PLMhkVx04umDg
LANG_CODE=en          # required: slidoc's default is zh
MODEL=medium
WORKERS=4 THREADS=5   # 4 parallel jobs x 5 threads ~ 20 cores
HEIGHT=720
SCENE_THRESHOLD=0.30
```

## 1. Check dependencies

```
talkdoc doctor
```

Expected: `ok` for `venv`, `whisper`, `ffmpeg`, `model`. If anything is `missing`, `talkdoc deps all` installs it into `~/.cache/talkdoc`.

## 2. List the playlist (no download)

```
talkdoc list
```

Expected: 21 lines, `NN | video-id | title | seconds`, written to `$BATCH/playlist.txt`.

## 3. Download videos

```
talkdoc download
```

Expected: `NN-<title>.mp4` per talk, plus `.archive.txt` so reruns skip finished items.

What we hit:
- Default format failed with `HTTP Error 503` after retries, and stopped at 1 of 21.
- Some talks returned `Requested format is not available` (only storyboard images listed).
- Fix that worked: the Android client with format `18` (360p, video + audio in one file), no cookies:
  `--extractor-args "youtube:player_client=android"`, `-f "18/bv*[height<=720]+ba/b"`. talkdoc uses this by default.
- Cookies from Firefox did not fix the format errors. They are off by default.

Rerun `talkdoc download` any time after a failure; it resumes.

## 4. Extract audio

```
talkdoc audio
```

Expected: `audio/NN-<title>.wav`, 16 kHz mono, one per talk.

## 5. Transcribe

```
WORKERS=4 THREADS=5 LANG_CODE=en MODEL=medium talkdoc transcribe
```

Expected: `video-doc/subtitles/NN-<title>.srt`, and `logs/NN-<title>.log` per talk.

What we hit:
- With the slidoc default language (`zh`), whisper wrote Chinese for English talks. Always pass `LANG_CODE=en`.
- Running one file at a time took much longer. Four parallel workers with five threads each used the 20 cores fully.
- Timing: about 2.3 hours for the whole playlist.

Then check quality:

```
talkdoc check
```

Expected: one line per SRT with `unique/total (%)`, and `low-quality: 0`. Any file under 80% is probably a Whisper repeat loop. Rerun it with `MODEL=large-v3`.

## 6. Slide frames, alignment, docs, HTML

```
talkdoc frames
talkdoc align
talkdoc docs
talkdoc html
```

Or as one combo: `talkdoc frames-docs`.

Expected: `video-doc/videos/NN-<title>/frames/k_NNNN.jpg`, `raw_segments.json`, `video-doc.md`, `video-doc.html`, and `video-doc/index.html`.

Known limitation: scene detection starts at the first slide change. The opening slide of a talk (often the title slide) can be missing. Check the first `frames` entry against the video.

## 7. Verify

```
talkdoc verify
```

Result from this run (21 talks):

```
videos (mp4):                21
transcripts (srt):           21
talks with frames:           21
aligned (raw_segments.json): 21
docs (video-doc.md):         21
html (video-doc.html):       21
index.html:                  yes
```

`talkdoc check` reported `low-quality: 0`. Slide counts per talk varied from 3 to 33. The low counts (3 to 6 slides) are worth a look: lower `SCENE_THRESHOLD`, delete that talk's `frames/`, and rerun `talkdoc frames`, `align`, `docs`, `html`.

## 8. Open the result

Open `$BATCH/video-doc/index.html` in a browser. Each talk page shows a slide image followed by the transcript spoken during it. Text is raw Whisper output: fillers and transcription errors are left in, by design.

## 9. Rebuild after a change

```
talkdoc rebuild
```

Regenerates alignment, docs, and HTML from existing transcripts and frames. Hand edits to `video-doc.md` are overwritten.

## One-shot version

```
export BATCH=$HOME/lectures/8th-ieee-5g-wfrtn PLAYLIST_URL="https://www.youtube.com/playlist?list=PLMhkVx04umDg" LANG_CODE=en MODEL=medium
talkdoc run-all
```

`run-all` skips finished work at each step, so after a failure, fix the cause and run it again.
