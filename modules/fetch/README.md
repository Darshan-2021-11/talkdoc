# fetch

Gets the talks from a YouTube playlist: the list, the videos, and (optionally) the captions.

| Script | Command | Does |
|---|---|---|
| `list.sh` | `talkdoc list` | Lists entries (index, id, title, seconds) → `playlist.txt`. No download. |
| `download.sh` | `talkdoc download` | Downloads each video as `NN-<title>.mp4`. Resumable. |
| `captions.sh` | `talkdoc captions` | YouTube captions only (`.srt`). Optional; not used by the main path. |

## Inputs

- `PLAYLIST_URL` (required), `HEIGHT` (default `720`), `COOKIES_BROWSER` (default empty).

## Outputs

- `$BATCH/playlist.txt`
- `$BATCH/NN-<title>.mp4`
- `$BATCH/.archive.txt`: IDs already downloaded. Delete a line to fetch that talk again.

## How the download works

YouTube often withholds the normal formats from the default client. `download.sh` therefore:

1. uses the **Android** player client (`--extractor-args youtube:player_client=android`),
2. asks for format **18** (360p, video + audio in one file) first, then falls back to the best video at `HEIGHT` plus audio,
3. retries and throttles (`--retries 10 --sleep-requests 1 --sleep-interval 2`) to reduce HTTP 503 errors,
4. skips talks already in the archive.

If a run stops with `HTTP Error 503`, wait a while and run it again. If you get `Requested format is not available`, see the troubleshooting table in the main README.

## Example

```
export BATCH=~/lectures/my-talks PLAYLIST_URL="https://www.youtube.com/playlist?list=XXXX"
talkdoc list
talkdoc download
```

## Notes

- Downloading YouTube videos breaks YouTube's terms. Use talks you have rights to.
- `COOKIES_BROWSER=firefox` adds your logged-in browser cookies. The Android client skips cookies, so this changes which formats are served.
