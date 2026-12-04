#!/data/data/com.termux/files/usr/bin/bash
# Build the subflow .deb from source + vendored whisper.cpp binaries.
# Works on any Termux aarch64 device, no internet needed.
set -euo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
PFX="data/data/com.termux/files/usr"
ROOT="$HERE/.build"

rm -rf "$ROOT" "$HERE/packages"
mkdir -p "$ROOT/DEBIAN" "$ROOT/$PFX/bin" "$ROOT/$PFX/share/subflow/bin" "$HERE/packages"

cp "$HERE/DEBIAN/control" "$ROOT/DEBIAN/control"
cp "$HERE/src/subflow" "$ROOT/$PFX/bin/subflow"
cp "$HERE/src/sync_srt.py" "$ROOT/$PFX/share/subflow/sync_srt.py"
cp -a "$HERE/vendor/whisper/bin/." "$ROOT/$PFX/share/subflow/bin/"
cp "$HERE/README.md" "$ROOT/$PFX/share/subflow/README.md"

chmod 755 "$ROOT/$PFX/bin/subflow" "$ROOT/$PFX/share/subflow/bin/"* \
    "$ROOT/$PFX/share/subflow/sync_srt.py"
chmod 644 "$ROOT/$PFX/share/subflow/README.md" "$ROOT/DEBIAN/control"
find "$ROOT" -type d -exec chmod 755 {} \;

dpkg-deb --build "$ROOT" "$HERE/packages/subflow_1.0.0_aarch64.deb"
rm -rf "$ROOT"
echo "built: $HERE/packages/subflow_1.0.0_aarch64.deb"
