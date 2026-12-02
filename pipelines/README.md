# pipelines

Combinations of modules, run with one command each. Each pipeline skips finished work, so re-running after a failure is safe.

| Command | Runs | Use when |
|---|---|---|
| `talkdoc fetch` | list → download → audio → verify | new talks in the playlist |
| `talkdoc transcribe-all` | transcribe → check | audio exists; redo transcripts |
| `talkdoc frames-docs` | frames → align → docs → html → verify | transcripts exist |
| `talkdoc rebuild` | align → docs → html → verify | changed settings or code; no network |
| `talkdoc run-all` | list → download → audio → transcribe → check → frames → align → docs → html → verify | new playlist, start to finish |

Not in any pipeline: `captions` (reference only) and `prompt` (optional LLM cleanup).

## Typical use

```
export BATCH=~/lectures/my-talks PLAYLIST_URL="https://www.youtube.com/playlist?list=XXXX"
talkdoc run-all
```
