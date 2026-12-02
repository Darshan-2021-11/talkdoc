# talkdoc

**Turn a YouTube lecture playlist into slide-by-slide transcript documents.**

For every talk, talkdoc gives you:

- one image per slide change, pulled from the video,
- a Whisper transcript of the speech,
- each slide paired with the words spoken while it was on screen,
- a Markdown file and an HTML page per talk, and an index page for the whole playlist.

No cloud service, no LLM, no account. Runs on Linux, offline after the first setup.

```
 YouTube playlist
        │
        ▼
  ┌───────────┐   ┌───────────┐   ┌────────────┐   ┌──────────┐
  │  fetch    │──▶│  audio    │──▶│ transcribe │──▶│  check   │   quality gate
  └───────────┘   └───────────┘   └────────────┘   └──────────┘
        │                                               │
        ▼                                               ▼
  ┌───────────┐   ┌───────────┐   ┌────────────┐   ┌──────────┐
  │  frames   │──▶│   align   │──▶│    docs    │──▶│   html   │──▶ index.html
  └───────────┘   └───────────┘   └────────────┘   └──────────┘
                                                        │
                                                        ▼
                                                   ┌──────────┐
                                                   │  verify  │
                                                   └──────────┘
```

## Quick start

```bash
git clone <this repo> ~/tools/talkdoc
cd ~/tools/talkdoc
./install.sh                          # puts `talkdoc` on your PATH
export BATCH=~/lectures/my-talks      # where the files go
export PLAYLIST_URL="https://www.youtube.com/playlist?list=PLxxxxxxxx"
talkdoc run-all                       # everything, first run installs its tools
```

Then open `$BATCH/video-doc/index.html` in a browser.

## What you need

| | |
|---|---|
| OS | Linux, x86_64 or arm64 |
| Build tools | `git`, `cmake`, `make`, a C++ compiler, `python3` with `venv`, `curl` or `wget` |
| Disk | about 2 GB for tools and the medium model, plus about 0.5 GB per hour of 360p video |
| CPU | any; more cores transcribe faster (about 2.3 h for 21 talks on 20 cores) |

**Nothing else to install by hand.** Each tool is looked up in this order:

1. the talkdoc cache, `${XDG_CACHE_HOME:-~/.cache}/talkdoc`,
2. your system `PATH` (for example, a distro `ffmpeg`),
3. downloaded into the cache.

```bash
talkdoc doctor                 # what is present
talkdoc deps all               # install what is missing, now
FORCE=1 talkdoc deps whisper   # rebuild one component
```

| Component | Source |
|---|---|
| `yt-dlp`, `markdown`, `slidoc` | Python venv in the cache (slidoc patched for ffmpeg ≥ 6) |
| `whisper-cli` | whisper.cpp, built static from GitHub |
| `ffmpeg` | johnvansickle static build |
| Whisper model | Hugging Face `ggerganov/whisper.cpp` |

## Commands

`talkdoc <command> [batch-dir]`. The batch dir is optional; it defaults to `BATCH`.

### Pipelines (start here)

| Command | Does | Details |
|---|---|---|
| `run-all` | the whole thing | [pipelines](pipelines/README.md) |
| `fetch` | list, download, audio | [fetch](modules/fetch/README.md) |
| `transcribe-all` | transcribe and check | [transcribe](modules/transcribe/README.md) |
| `frames-docs` | frames to HTML | [frames](modules/frames/README.md) |
| `rebuild` | align, docs, HTML; no network | [align](modules/align/README.md), [docs](modules/docs/README.md) |

### Modules (one step each)

| Command | Module | Purpose |
|---|---|---|
| `list` | [fetch](modules/fetch/README.md) | playlist entries |
| `download` | [fetch](modules/fetch/README.md) | videos (resumable) |
| `captions` | [fetch](modules/fetch/README.md) | YouTube captions (optional) |
| `audio` | [audio](modules/audio/README.md) | MP4 to 16 kHz WAV |
| `transcribe` | [transcribe](modules/transcribe/README.md) | Whisper to SRT, in parallel |
| `check` | [transcribe](modules/transcribe/README.md) | transcript quality |
| `frames` | [frames](modules/frames/README.md) | one image per slide |
| `align` | [align](modules/align/README.md) | slides × transcript |
| `docs` | [docs](modules/docs/README.md) | `video-doc.md` per talk |
| `html` | [docs](modules/docs/README.md) | `video-doc.html` and `index.html` |
| `verify` | [verify](modules/verify/README.md) | counts at each stage |
| `prompt` | [prompt](modules/prompt/README.md) | LLM cleanup prompts (optional) |

## Configuration

Set values in `talkdoc.conf`, or per run with environment variables:

```bash
WORKERS=6 THREADS=3 talkdoc transcribe
```

| Variable | Default | What it controls |
|---|---|---|
| `BATCH` | `~/lectures/talks` | output folder |
| `PLAYLIST_URL` | *(empty)* | the playlist to fetch |
| `MODEL` | `medium` | Whisper model: `base`, `small`, `medium`, `large-v3` |
| `LANG_CODE` | `en` | spoken language |
| `WORKERS` / `THREADS` | `4` / `5` | parallel transcription (`WORKERS × THREADS` ≈ cores) |
| `SCENE_THRESHOLD` | `0.30` | slide-change sensitivity; lower = more frames |
| `HEIGHT` | `720` | video height for the download fallback |
| `COOKIES_BROWSER` | *(empty)* | e.g. `firefox`, for talks that need a login |
| `SLIDOC_REF`, `WHISPER_REF` | *(empty)* | pin a git tag or commit |

## Output

```
$BATCH/
├── NN-<title>.mp4                  downloaded video
├── audio/NN-<title>.wav            16 kHz mono audio
├── logs/                           Whisper output per talk
└── video-doc/
    ├── index.html                  all talks
    ├── subtitles/NN-<title>.srt    timestamped transcript
    └── videos/NN-<title>/
        ├── frames/k_NNNN.jpg       one image per slide
        ├── raw_segments.json       slide ↔ transcript pairs
        ├── video-doc.md            the document
        └── video-doc.html          the page
```

## Example

[docs/example-8th-ieee-5g-wfrtn.md](docs/example-8th-ieee-5g-wfrtn.md) walks through a real 21-talk playlist: the commands, the settings, the expected output, and the problems met along the way.

## Tests

```bash
tests/smoke.sh     # offline end-to-end test; prints SMOKE PASS
```

It builds a short test talk and checks every offline stage. Details: [tests/README.md](tests/README.md).

## Troubleshooting

| Symptom | Fix |
|---|---|
| `HTTP Error 503` during download | wait, then run `talkdoc download` again; finished talks are skipped |
| `Requested format is not available` | the default client is already the Android one; retry, or try `COOKIES_BROWSER=firefox` |
| transcript in Chinese for an English talk | set `LANG_CODE=en` (slidoc defaults to `zh`) |
| transcript repeats one line | `talkdoc check`, then `MODEL=large-v3 talkdoc transcribe` on that talk |
| too few or too many slides | adjust `SCENE_THRESHOLD`; see [frames](modules/frames/README.md) |
| `cannot resolve 'X'` | `talkdoc deps X` shows the full error |
| `missing 'cmake'` (or g++, git) | install the line printed by `talkdoc deps` |

## Limits

- Transcripts are raw Whisper output. Fillers and mistakes are kept on purpose.
- The opening slide at t=0 can be missed by scene detection.
- Downloading YouTube videos breaks YouTube's terms. Use talks you have rights to.
- Static ffmpeg is provided for x86_64 and arm64 only; other systems need a system ffmpeg.

## Layout

```
talkdoc               command-line entry point
talkdoc.conf          settings
install.sh            puts talkdoc on PATH
lib/                  shared setup (common.sh) and dependency installer (deps.sh)
modules/<step>/       one folder per step: script(s) + README
pipelines/            combined runs: fetch, transcribe, frames-docs, rebuild, run-all
tests/                smoke test
docs/                 worked example
```

## License

Not chosen yet.
