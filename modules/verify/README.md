# verify

Counts what exists at each stage. Read-only. Use it after any run to see where the pipeline stopped.

```
$ talkdoc verify
videos (mp4):                21
audio (wav):                 21
transcripts (srt):           21
talks with frames:           21
aligned (raw_segments.json): 21
docs (video-doc.md):         21
html (video-doc.html):       21
index.html:                  yes
```

A number lower than `videos` shows the first stage that did not finish.
