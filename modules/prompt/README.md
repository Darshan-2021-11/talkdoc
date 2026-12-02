# prompt (optional)

Prints slidoc's prompt for an LLM cleanup of each talk's transcript (remove fillers, keep the speaker's wording).

| Script | Command |
|---|---|
| `run.sh` | `talkdoc prompt` |

The template in slidoc is written in Chinese. It is useful only if you want an LLM to clean the text. The default pipeline does not use it, and the docs in this repo show raw Whisper text.
