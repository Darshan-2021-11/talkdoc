# transcribe

Speech-to-text with whisper.cpp. Runs several files in parallel and checks the result for repeat loops.

| Script | Command | Does |
|---|---|---|
| `run.sh` | `talkdoc transcribe` | Whisper on every WAV → SRT. Parallel. |
| `check.py` | `talkdoc check` | Quality per SRT. Flags files below 80% unique lines. |

## Inputs
`$BATCH/audio/*.wav`

## Outputs
- `$BATCH/video-doc/subtitles/NN-<title>.srt`
- `$BATCH/logs/NN-<title>.log`: Whisper's output per talk.

## Settings

| Variable | Default | Meaning |
|---|---|---|
| `WORKERS` | `4` | files transcribed at once |
| `THREADS` | `5` | Whisper threads per file. `WORKERS x THREADS` should be about your CPU core count. |
| `MODEL` | `medium` | `base`, `small`, `medium`, `large-v3` |
| `LANG_CODE` | `en` | language. Keep it set: slidoc's default is `zh`. |

## Reading the quality check

```
NN-<title>.srt: 1234/1300 (95%)
low-quality: 0
```

The unique-line ratio measures repeated lines. A low ratio usually means Whisper got stuck in a loop. Fix: `MODEL=large-v3 talkdoc transcribe` after deleting that talk's SRT.

## Example

```
WORKERS=4 THREADS=5 LANG_CODE=en MODEL=medium talkdoc transcribe
talkdoc check
```

Timing reference: about 2.3 hours for 21 talks (8.6 hours of audio), 4 workers x 5 threads, medium model, CPU only.
