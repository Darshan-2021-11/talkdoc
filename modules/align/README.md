# align

Pairs each slide image with the transcript spoken while it was on screen.

| Script | Command |
|---|---|
| `run.sh` | `talkdoc align` |

## Inputs
- frames: `video-doc/videos/NN-<title>/frames/`
- transcript: `video-doc/subtitles/NN-<title>.srt`

## Output
`video-doc/videos/NN-<title>/raw_segments.json`: one record per slide with `idx`, `ts`, `frame`, and `raw` (the transcript text for that slide's time window).

Implemented by slidoc's `align` command. It is idempotent.
