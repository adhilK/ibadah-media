#!/usr/bin/env python3
"""Gemini TTS (free tier of the Gemini API, generativelanguage.googleapis.com) for the one-take narration.
Adhil 2026-12-22: wants a consistent, human voice that can also say Arabic words; trying Gemini TTS's free tier.
usage: python3 engine/gemini_tts.py <out.wav> <voice> <text-file> [style]
env: GEMINI_KEY (falls back to GOOGLE_TTS_KEY). Picks the newest *-tts model the key can see."""
import base64, json, os, subprocess, sys, urllib.request

API = "https://generativelanguage.googleapis.com/v1beta"
STYLE = ("Read this as a calm, warm, sincere storyteller narrating a short Islamic reminder: natural pace, gentle "
         "pauses between sentences, no announcer voice. Pronounce Arabic words and names (Allah, Abu Bakr, Hijrah, "
         "SubhanAllah, Bismillah) the way a native Arabic speaker would.")


def key():
    return os.environ.get("GEMINI_KEY") or os.environ["GOOGLE_TTS_KEY"]


def tts_model():
    d = json.load(urllib.request.urlopen(f"{API}/models?key={key()}&pageSize=200", timeout=60))
    names = [m["name"].split("/")[-1] for m in d.get("models", []) if "tts" in m["name"]]
    flash = sorted(n for n in names if "flash" in n)
    return (flash or sorted(names))[-1], names


def synth(text, out, voice="Orus", style=STYLE, model=None):
    model = model or tts_model()[0]
    body = {"contents": [{"parts": [{"text": f"{style}\n\n{text}"}]}],
            "generationConfig": {"responseModalities": ["AUDIO"],
                                 "speechConfig": {"voiceConfig": {"prebuiltVoiceConfig": {"voiceName": voice}}}}}
    req = urllib.request.Request(f"{API}/models/{model}:generateContent?key={key()}", data=json.dumps(body).encode(),
                                 headers={"Content-Type": "application/json"})
    d = json.load(urllib.request.urlopen(req, timeout=300))
    part = d["candidates"][0]["content"]["parts"][0]["inlineData"]
    pcm = out + ".pcm"; open(pcm, "wb").write(base64.b64decode(part["data"]))
    rate = 24000
    for kv in part.get("mimeType", "").split(";"):
        if kv.strip().startswith("rate="): rate = int(kv.split("=")[1])
    subprocess.run(["ffmpeg", "-nostdin", "-y", "-loglevel", "error", "-f", "s16le", "-ar", str(rate), "-ac", "1", "-i", pcm, out], check=True)
    os.remove(pcm); return model


if __name__ == "__main__":
    out, voice, tf = sys.argv[1:4]
    print("model:", synth(open(tf).read(), out, voice, sys.argv[4] if len(sys.argv) > 4 else STYLE))
