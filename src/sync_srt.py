#!/data/data/com.termux/files/usr/bin/python3
"""Convert whisper.cpp full JSON (word timestamps) into a progressive SRT.

Each cue accumulates words up to that point, so the subtitle is typed out
word by word, synchronized with speech.
"""
import json
import sys


def ts(sec):
    ms = int(round(sec * 1000))
    h, ms = divmod(ms, 3600000)
    m, ms = divmod(ms, 60000)
    s, ms = divmod(ms, 1000)
    return f"{h:02d}:{m:02d}:{s:02d},{ms:03d}"


def groups_from_tokens(tokens):
    """Group sub-word tokens into words (leading space = new word)."""
    words = []
    cur, start, end = "", None, None
    for t in tokens:
        txt = t.get("text", "")
        if txt.startswith("[_"):
            continue
        offs = t.get("offsets", {})
        s = offs.get("from", 0) / 1000.0
        e = offs.get("to", 0) / 1000.0
        if txt.startswith(" "):
            if cur:
                words.append((start, end, cur))
            cur, start = txt.strip(), s
        else:
            cur += txt
        end = e
    if cur:
        words.append((start, end, cur))
    return words


def build(words):
    lines = []
    for i, (ws, we, w) in enumerate(words):
        cs = ws
        ce = words[i + 1][0] if i + 1 < len(words) else we + 0.5
        text = " ".join(x[2] for x in words[: i + 1]).strip()
        if not text:
            continue
        lines.append(f"{len(lines) + 1}\n{ts(cs)} --> {ts(ce)}\n{text}\n")
    return "\n".join(lines)


def main():
    if len(sys.argv) != 3:
        print("usage: sync_srt.py <whisper.json> <output.srt>", file=sys.stderr)
        return 1
    with open(sys.argv[1], encoding="utf-8") as f:
        data = json.load(f)
    segments = data.get("transcription", [])
    tokens = []
    for seg in segments:
        tokens.extend(seg.get("tokens", []))
    words = groups_from_tokens(tokens)
    if not words:
        print("error: no words found in JSON", file=sys.stderr)
        return 1
    with open(sys.argv[2], "w", encoding="utf-8") as f:
        f.write(build(words))
    print(f"wrote {sys.argv[2]} ({len(words)} words)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
