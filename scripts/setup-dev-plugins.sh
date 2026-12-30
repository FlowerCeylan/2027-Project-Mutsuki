#!/usr/bin/env bash
# Reproducible cross-device installer for Project Mutsuki third-party dev plugins.
# Clones/pins the pixel-art dev plugins into .dev-tools/ and provisions .venv-art/.
# (LÖVE runtime libraries in lib/ are already vendored inside the git repository.)
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DEV_DIR="$ROOT_DIR/.dev-tools"
VENV_DIR="$ROOT_DIR/.venv-art"

mkdir -p "$DEV_DIR"

clone_or_pin() {
  local name="$1"
  local url="$2"
  local commit="$3"
  local target="$DEV_DIR/$name"

  if [ ! -d "$target/.git" ]; then
    echo "[dev-plugins] Cloning $name ..."
    git clone "$url" "$target"
  else
    echo "[dev-plugins] Updating $name ..."
    git -C "$target" fetch --all --tags --quiet || true
  fi

  if git -C "$target" cat-file -e "${commit}^{commit}" 2>/dev/null; then
    git -C "$target" checkout --quiet "$commit"
  else
    git -C "$target" fetch origin "$commit" --depth 1 --quiet 2>/dev/null || true
    git -C "$target" checkout --quiet "$commit" || true
  fi
  echo "[dev-plugins] $name @ $(git -C "$target" rev-parse --short HEAD)"
}

clone_or_pin "nb3-pixel-craft" "https://github.com/cayden970207/nb3-pixel-craft.git" "4735224b41d8a8e888bca3c7c32e063b5e872add"
clone_or_pin "pixelwright"     "https://github.com/m4bwav/pixelwright.git"         "6cd2ddec60a5520331ffae9e240cd1bbbcce1709"
clone_or_pin "PixelOE"         "https://github.com/KohakuBlueleaf/PixelOE.git"     "7ce444b36d3876a151d845d4493240e904454d89"

PYTHON_BIN="${PYTHON_BIN:-python3}"
if ! command -v "$PYTHON_BIN" >/dev/null 2>&1; then
  echo "[dev-plugins] ERROR: python3 not found. Please install Python 3.10+ first." >&2
  exit 1
fi

if [ ! -d "$VENV_DIR" ]; then
  echo "[dev-plugins] Creating Python virtualenv at .venv-art ..."
  "$PYTHON_BIN" -m venv "$VENV_DIR"
fi

PIP="$VENV_DIR/bin/pip"
PY="$VENV_DIR/bin/python"
if [ ! -x "$PIP" ] && [ -x "$VENV_DIR/Scripts/pip.exe" ]; then
  PIP="$VENV_DIR/Scripts/pip.exe"
  PY="$VENV_DIR/Scripts/python.exe"
fi

echo "[dev-plugins] Installing Python packages (pillow, numpy, opencv-python-headless, scipy, torch, torchvision, kornia, PixelOE) ..."
"$PIP" install --quiet --upgrade pip
"$PIP" install --quiet pillow numpy opencv-python-headless scipy
if [ "$(uname -s)" = "Linux" ]; then
  "$PIP" install --quiet --index-url https://download.pytorch.org/whl/cpu torch torchvision
else
  "$PIP" install --quiet torch torchvision
fi
"$PIP" install --quiet kornia
"$PIP" install --quiet --no-deps -e "$DEV_DIR/PixelOE"

echo "[dev-plugins] Verifying all installed plugins ..."
"$PY" "$DEV_DIR/pixelwright/skills/pixelwright/scripts/pxw.py" --help >/dev/null
"$PY" "$DEV_DIR/nb3-pixel-craft/tools/extract_nb3_strip.py" --help >/dev/null
"$PY" -c "import PIL, numpy, cv2, scipy, torch, kornia, pixeloe; print('Python art stack OK:', PIL.__version__, numpy.__version__, torch.__version__)"

echo "[dev-plugins] Verifying vendored LÖVE runtime libraries in lib/ ..."
for f in lib/moonshine/init.lua lib/flux.lua lib/anim8.lua lib/bump.lua; do
  if [ ! -f "$ROOT_DIR/$f" ]; then
    echo "[dev-plugins] WARNING: Missing vendored runtime library: $f" >&2
    exit 1
  fi
done

echo "[dev-plugins] All 7 third-party plugins are ready."
