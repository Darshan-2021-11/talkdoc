# frames

Pulls one image per slide change out of each video, using ffmpeg scene detection through slidoc.

| Script | Command |
|---|---|
| `run.sh` | `talkdoc frames` |

## Inputs
`$BATCH/*.mp4`

## Outputs
`$BATCH/video-doc/videos/NN-<title>/frames/k_NNNN.jpg`, plus `frame_log.txt`.

## Settings

| Variable | Default | Meaning |
|---|---|---|
| `SCENE_THRESHOLD` | `0.30` | How different a frame must be to count as a new slide. Lower = more frames. |

## Tuning

- Too many frames (speaker moving, animations): raise `SCENE_THRESHOLD` to `0.40`.
- Too few frames (slides change but are not captured): lower it to `0.20`.
- After changing it, delete that talk's `frames/` folder, because the step skips talks that already have frames.

```
rm -r "$BATCH/video-doc/videos/<talk>/frames"
SCENE_THRESHOLD=0.20 talkdoc frames
talkdoc align && talkdoc docs && talkdoc html
```

## Known limitation

Scene detection reports changes, so the opening slide at t=0 is often missing. Check the first frame of each talk against the video.
