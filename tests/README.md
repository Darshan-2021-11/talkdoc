# tests

## smoke.sh

An end-to-end check that needs no YouTube access.

1. Builds a 16-second test talk: a red slide, a blue slide, and a public-domain speech sample from whisper.cpp.
2. Runs the offline modules: audio, transcribe, check, frames, align, docs, html.
3. Asserts the outputs: WAV, timestamped SRT, at least one frame, `raw_segments.json`, slide images in the markdown and HTML, and `index.html`.

```
tests/smoke.sh               # prints "SMOKE PASS" on success
KEEP=1 tests/smoke.sh        # keep the temp batch dir for inspection
MODEL=medium tests/smoke.sh  # use the default model instead of base
```

The first run downloads the `base` model (about 140 MB) into the talkdoc cache.

Passing this test shows the code path works. It does not test YouTube downloads or real-talk quality.
