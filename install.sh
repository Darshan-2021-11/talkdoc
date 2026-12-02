#!/usr/bin/env bash
# Put `talkdoc` on PATH (~/.local/bin). Optional: --deps installs dependencies into the cache now.
set -e
TD="$(cd "$(dirname "$0")" && pwd)"
mkdir -p "$HOME/.local/bin"
ln -sf "$TD/talkdoc" "$HOME/.local/bin/talkdoc"
echo "linked: $HOME/.local/bin/talkdoc -> $TD/talkdoc"
case ":$PATH:" in *":$HOME/.local/bin:"*) ;; *) echo "note: add ~/.local/bin to PATH" ;; esac
if [ "${1:-}" = "--deps" ]; then "$TD/lib/deps.sh" all; fi
