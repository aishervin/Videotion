#!/data/data/com.termux/files/usr/bin/bash
# Videotion / subflow one-line installer for Termux (aarch64)
set -euo pipefail

REPO="aishervin/Videotion"
BRANCH="main"
DEB="subflow_1.0.0_aarch64.deb"

echo "== Videotion installer =="

if ! command -v pkg >/dev/null 2>&1; then
    echo "error: this installer is for Termux only." >&2
    exit 1
fi

if [ "$(uname -m)" != "aarch64" ]; then
    echo "error: only aarch64 (ARM64) devices are supported." >&2
    exit 1
fi

pkg install -y ffmpeg curl python3

TMP="$(mktemp)"
trap 'rm -f "$TMP"' EXIT

echo "==> downloading $DEB ..."
curl -fL --retry 3 --progress-bar \
    -o "$TMP" "https://raw.githubusercontent.com/$REPO/$BRANCH/packages/$DEB"

echo "==> installing ..."
dpkg -i "$TMP"

echo
echo "== done =="
subflow doctor
echo
echo "Next step: subflow model small   (or: subflow model base)"
echo "Example:   subflow sync video.mp4 -l fa -m small -o out.mp4"
