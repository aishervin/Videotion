#!/data/data/com.termux/files/usr/bin/bash
# subflow selftest - runs every command and checks the outputs
set -uo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
TMP="$(mktemp -d)"
trap "rm -rf '$TMP'" EXIT

PASS=0; FAIL=0; SKIP=0
ok()   { printf '  [PASS] %s\n' "$1"; PASS=$((PASS+1)); }
bad()  { printf '  [FAIL] %s\n' "$1"; FAIL=$((FAIL+1)); }
skip() { printf '  [SKIP] %s\n' "$1"; SKIP=$((SKIP+1)); }

has_stream() { # file, stream_type
  ffprobe -v error -select_streams "$2" -show_entries stream=codec_name \
    -of csv=p=0 "$1" 2>/dev/null | grep -q .
}

echo "=== subflow selftest ==="
echo "workdir: $TMP"
echo

printf '[1] doctor / version\n'
if subflow doctor >/dev/null 2>&1; then ok "doctor"; else bad "doctor"; fi
if subflow version | grep -q '1.0.0'; then ok "version"; else bad "version"; fi

printf '\n[2] sample media\n'
SRC="$HOME/whisper.cpp/samples/jfk.wav"
if [ -f "$SRC" ]; then
  ffmpeg -hide_banner -loglevel error -y -f lavfi -i color=c=navy:s=320x180:d=3 \
    -i "$SRC" -t 3 -c:v libx264 -pix_fmt yuv420p -c:a aac "$TMP/in.mp4"
  HAS_SPEECH=1
else
  ffmpeg -hide_banner -loglevel error -y -f lavfi -i color=c=navy:s=320x180:d=3 \
    -f lavfi -i "sine=frequency=440:duration=3" -c:v libx264 -pix_fmt yuv420p \
    -c:a aac "$TMP/in.mp4"
  HAS_SPEECH=0
fi
[ -s "$TMP/in.mp4" ] && ok "sample video created" || bad "sample video"

printf '\n[3] extract\n'
if subflow extract "$TMP/in.mp4" -o "$TMP/a.wav" >/dev/null 2>&1 && [ -s "$TMP/a.wav" ]; then
  ok "extract -> wav"; else bad "extract"
fi

printf '\n[4] STT (Whisper)\n'
MODELS_LIST="$(subflow models)"
if printf '%s\n' "$MODELS_LIST" | grep -q '\*'; then
  MODEL="$(printf '%s\n' "$MODELS_LIST" | grep '\*' | head -n 1 | awk '{print $2}')"
  if subflow transcribe "$TMP/in.mp4" -m "$MODEL" -l en -t 4 -o "$TMP/out.srt" >/dev/null 2>&1 \
     && [ -s "$TMP/out.srt" ]; then
    ok "transcribe -> srt ($MODEL)"
    if [ "$HAS_SPEECH" -eq 1 ] && grep -qi 'Americans' "$TMP/out.srt"; then
      ok "speech recognized correctly"
    elif [ "$HAS_SPEECH" -eq 1 ]; then
      bad "speech text mismatch"
    else
      skip "speech check (no speech sample)"
    fi
  else
    bad "transcribe"
  fi
else
  skip "STT (no model installed - run: subflow model small)"
fi

printf '\n[5] mux / burn\n'
if [ -s "$TMP/out.srt" ]; then
  if subflow mux "$TMP/in.mp4" "$TMP/out.srt" -l en -o "$TMP/mux.mp4" >/dev/null 2>&1 \
     && has_stream "$TMP/mux.mp4" s; then
    ok "mux -> subtitle track"
    LANG_TAG="$(ffprobe -v error -show_entries stream_tags=language -of csv=p=0 -select_streams s "$TMP/mux.mp4")"
    [ "$LANG_TAG" = "eng" ] && ok "language tag = eng" || bad "language tag ($LANG_TAG)"
  else
    bad "mux"
  fi
  if subflow burn "$TMP/in.mp4" "$TMP/out.srt" -o "$TMP/burn.mp4" >/dev/null 2>&1 \
     && has_stream "$TMP/burn.mp4" v && ! has_stream "$TMP/burn.mp4" s; then
    ok "burn -> no subtitle stream (hardcoded)"
  else
    bad "burn"
  fi
else
  skip "mux / burn (no srt)"
fi

printf '\n[6] editing commands\n'
if subflow trim "$TMP/in.mp4" --start 0 --dur 2 -o "$TMP/trim.mp4" >/dev/null 2>&1 \
   && [ -s "$TMP/trim.mp4" ]; then ok "trim"; else bad "trim"; fi
if subflow compress "$TMP/in.mp4" -o "$TMP/small.mp4" >/dev/null 2>&1 \
   && [ -s "$TMP/small.mp4" ]; then ok "compress"; else bad "compress"; fi
if subflow resize "$TMP/in.mp4" 160x90 -o "$TMP/r.mp4" >/dev/null 2>&1; then
  DIMS="$(ffprobe -v error -show_entries stream=width,height -of csv=p=0 "$TMP/r.mp4" | head -n 1)"
  [ "$DIMS" = "160,90" ] && ok "resize (160x90)" || bad "resize ($DIMS)"
else
  bad "resize"
fi

printf '\n[7] full pipeline (subs)\n'
if [ -s "$TMP/out.srt" ]; then
  if subflow subs "$TMP/in.mp4" -m small -l en -t 4 -o "$TMP/full.mp4" >/dev/null 2>&1 \
     && has_stream "$TMP/full.mp4" s && [ -s "$TMP/full.srt" ]; then
    ok "subs -> video + srt"
  else
    bad "subs"
  fi
else
  skip "full pipeline (no model/srt)"
fi

echo
echo "========================================"
printf 'PASS: %d  FAIL: %d  SKIP: %d\n' "$PASS" "$FAIL" "$SKIP"
[ "$FAIL" -eq 0 ] && echo "RESULT: ALL OK" || echo "RESULT: HAS FAILURES"
exit "$FAIL"
