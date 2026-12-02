#!/usr/bin/env bash
# Install talkdoc dependencies into the cache, only when missing. Idempotent.
# Usage: lib/deps.sh [all|check|venv|whisper|ffmpeg|model]     FORCE=1 reinstalls even if present.
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"

SLIDOC_REPO="https://github.com/shyenx/slidoc.git"
WHISPER_REPO="https://github.com/ggerganov/whisper.cpp.git"
FFMPEG_BASE="https://johnvansickle.com/ffmpeg/releases"
MODEL_BASE="https://huggingface.co/ggerganov/whisper.cpp/resolve/main"

say()  { echo "[talkdoc] $*" >&2; }
have() { command -v "$1" >/dev/null 2>&1; }

pkg_hint() {
  local ID="" ID_LIKE=""
  [ -r /etc/os-release ] && . /etc/os-release
  case " $ID $ID_LIKE " in
    *" arch "*)                echo "sudo pacman -S --needed git cmake base-devel curl" ;;
    *" debian "*|*" ubuntu "*) echo "sudo apt install git cmake build-essential curl python3-venv" ;;
    *" fedora "*|*" rhel "*)   echo "sudo dnf install git cmake gcc-c++ make curl python3" ;;
    *)                         echo "install: git cmake g++ make curl python3 (with venv)" ;;
  esac
}
need_tools() { local t; for t in "$@"; do have "$t" || die "missing '$t'. Install: $(pkg_hint)"; done; }

fetch() { # fetch <url> <dest>
  if have curl; then curl -fL --retry 3 -o "$2" "$1"
  elif have wget; then wget -q -O "$2" "$1"
  else die "need curl or wget to download $1"; fi
}

# ---- presence checks -------------------------------------------------------
ok_venv()    { [ -x "$TD_CACHE/venv/bin/slidoc" ] && [ -x "$TD_CACHE/venv/bin/yt-dlp" ] && "$TD_CACHE/venv/bin/python" -c 'import markdown' 2>/dev/null; }
ok_whisper() { [ -x "$TD_CACHE/bin/whisper-cli" ] || have whisper-cli; }
ok_ffmpeg()  { [ -x "$TD_CACHE/bin/ffmpeg" ] || have ffmpeg; }
ok_model()   { [ -s "$TD_CACHE/models/ggml-$MODEL.bin" ] || [ -s "$HOME/.cache/whisper/ggml-$MODEL.bin" ]; }

# ---- installers ------------------------------------------------------------
install_venv() {
  need_tools python3 git
  say "python venv: yt-dlp, markdown, slidoc"
  mkdir -p "$TD_CACHE"
  [ -x "$TD_CACHE/venv/bin/python" ] || python3 -m venv "$TD_CACHE/venv"
  "$TD_CACHE/venv/bin/pip" install -q --upgrade yt-dlp markdown
  local src="$TD_CACHE/src/slidoc"
  if [ ! -d "$src/.git" ]; then mkdir -p "$TD_CACHE/src"; git clone -q "$SLIDOC_REPO" "$src"; fi
  [ -n "$SLIDOC_REF" ] && git -C "$src" checkout -q "$SLIDOC_REF"
  # Patch: current ffmpeg rejects -vsync, so slidoc frames fails. Use -fps_mode. Idempotent.
  sed -i 's/"-vsync", "vfr"/"-fps_mode", "vfr"/' "$src/slidoc/frames.py"
  "$TD_CACHE/venv/bin/pip" install -q "$src"
}

install_whisper() {
  need_tools git cmake make
  have g++ || have c++ || die "missing a C++ compiler. Install: $(pkg_hint)"
  say "whisper.cpp: building static whisper-cli (a few minutes)"
  local src="$TD_CACHE/src/whisper.cpp"
  if [ ! -d "$src/.git" ]; then mkdir -p "$TD_CACHE/src"; git clone -q "$WHISPER_REPO" "$src"; fi
  [ -n "$WHISPER_REF" ] && git -C "$src" checkout -q "$WHISPER_REF"
  cmake -S "$src" -B "$src/build" -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=OFF >/dev/null
  cmake --build "$src/build" -j"$(nproc)" --config Release -t whisper-cli >/dev/null
  mkdir -p "$TD_CACHE/bin"
  install -m755 "$src/build/bin/whisper-cli" "$TD_CACHE/bin/whisper-cli"
}

install_ffmpeg() {
  local arch
  case "$(uname -m)" in
    x86_64)        arch=amd64 ;;
    aarch64|arm64) arch=arm64 ;;
    *) die "no static ffmpeg for $(uname -m). Install ffmpeg with your package manager." ;;
  esac
  say "ffmpeg: static $arch build"
  need_tools tar xz
  local tmp; tmp="$(mktemp -d)"
  fetch "$FFMPEG_BASE/ffmpeg-release-$arch-static.tar.xz" "$tmp/ffmpeg.tar.xz"
  tar -xf "$tmp/ffmpeg.tar.xz" -C "$tmp"
  mkdir -p "$TD_CACHE/bin"
  install -m755 "$tmp"/ffmpeg-*-static/ffmpeg "$TD_CACHE/bin/ffmpeg"
  rm -rf "$tmp"
}

install_model() {
  say "whisper model ggml-$MODEL.bin (about 1.5 GB for medium)"
  local dir="$TD_CACHE/models"; mkdir -p "$dir"
  fetch "$MODEL_BASE/ggml-$MODEL.bin" "$dir/ggml-$MODEL.bin.part"
  [ "$(stat -c %s "$dir/ggml-$MODEL.bin.part")" -gt 10000000 ] || die "model download too small; check network"
  mv "$dir/ggml-$MODEL.bin.part" "$dir/ggml-$MODEL.bin"
}

# ---- dispatch --------------------------------------------------------------
want() { [ -n "${FORCE:-}" ] && return 0; ! "ok_$1"; }

case "${1:-all}" in
  check)
    for c in venv whisper ffmpeg model; do
      if "ok_$c"; then say "ok       $c"; else say "missing  $c"; fi
    done ;;
  all)
    want venv    && install_venv
    want whisper && install_whisper
    want ffmpeg  && install_ffmpeg
    want model   && install_model
    say "done" ;;
  venv)    want venv    && install_venv ;;
  whisper) want whisper && install_whisper ;;
  ffmpeg)  want ffmpeg  && install_ffmpeg ;;
  model)   want model   && install_model ;;
  *) die "unknown component: $1" ;;
esac
