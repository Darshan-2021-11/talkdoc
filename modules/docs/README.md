# docs

Builds the reading material from the aligned data.

| Script | Command | Output |
|---|---|---|
| `build_md.py` | `talkdoc docs` | `video-doc.md` per talk |
| `build_html.py` | `talkdoc html` | `video-doc.html` per talk and `video-doc/index.html` |

## Format

Each slide becomes a section:

```markdown
## 00:04:52

![slide](frames/k_0003.jpg)

<transcript text for that slide, verbatim>
```

The transcript text is copied as Whisper produced it. Nothing is rewritten. Sections with no speech read `_(no speech)_`.

## Notes

- `build_md.py` uses only the standard library.
- `build_html.py` needs the `markdown` package. The talkdoc venv has it.
- Hand edits to `video-doc.md` are overwritten by the next `talkdoc docs` or `talkdoc rebuild`.
