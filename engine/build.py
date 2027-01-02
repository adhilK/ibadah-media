#!/usr/bin/env python3
"""Build one faceless Islamic reel.
usage: python3 engine/build.py <reel_dir>   (reel_dir holds script.json)
env: GOOGLE_TTS_KEY (Malayalam voice; without it a silent ml timing preview is made)
English narration uses Kokoro (local, free); model files download from GitHub on first use.
"""
import json, os, sys, base64, subprocess, urllib.request, wave, contextlib, shutil
from pathlib import Path

ROOT = Path(__file__).resolve().parent
sys.path.insert(0, str(ROOT))
VOICES = {  # override per script with "voice"
    # Adhil, 2026-12-02: Orus for both languages (Google Chirp 3 HD, free tier). English Arabic phrases are spoken by
    # the same speaker in ar-XA (see _mixed). Old English voice, if ever needed: {"engine": "kokoro", "name": "am_michael"}
    # Adhil, 2026-12-22: English = Indian-English Orus (en-IN) - it says "sallallahu alaihi wasallam" and Arabic names
    # naturally inline; en-US Orus + an ar-XA splice sounded "sooo wrong". Was en-US-Chirp3-HD-Orus.
    "en": {"engine": "google", "languageCode": "en-IN", "name": "en-IN-Chirp3-HD-Orus", "rate": 1.0},
    "ml": {"languageCode": "ml-IN", "name": "ml-IN-Chirp3-HD-Orus"},
}
FALLBACK = {"en": "en-IN-Wavenet-B", "ml": "ml-IN-Wavenet-D", "ar": "ar-XA-Wavenet-B"}
# Arabic dhikr/dua phrases inside English lines are spoken by a native Arabic voice (Adhil, 2026-11-30: Kokoro
# mangled SubhanAllah/Alhamdulillah). Same free Chirp 3 HD tier as Malayalam. Never used for Qur'an recitation.
AR_VOICE = {"languageCode": "ar-XA", "name": "ar-XA-Chirp3-HD-Orus", "rate": 0.9}
# Transliterations written in an English `say` line -> Arabic text the Arabic voice reads. Matched as whole words,
# case-insensitive. For anything else, write {{Arabic text}} in `say` (and give the line a `cap`).
ARABIC_SAY = {
    "subhanallahi wabihamdihi": "سُبْحَانَ اللَّهِ وَبِحَمْدِهِ", "subhanallahil azeem": "سُبْحَانَ اللَّهِ الْعَظِيمِ",
    "subhanallah": "سُبْحَانَ اللَّهِ", "alhamdulillah": "الْحَمْدُ لِلَّهِ", "allahu akbar": "اللَّهُ أَكْبَرُ",
    "la ilaha illallah": "لَا إِلَٰهَ إِلَّا اللَّهُ", "astaghfirullah": "أَسْتَغْفِرُ اللَّهَ",
    "inshallah": "إِنْ شَاءَ اللَّهُ", "insha allah": "إِنْ شَاءَ اللَّهُ", "mashallah": "مَا شَاءَ اللَّهُ",
    "bismillah": "بِسْمِ اللَّهِ", "hasbunallahu wa ni'mal wakeel": "حَسْبُنَا اللَّهُ وَنِعْمَ الْوَكِيلُ",
    "rabbishrahlee sadree, wayassirlee amree": "رَبِّ اشْرَحْ لِي صَدْرِي، وَيَسِّرْ لِي أَمْرِي",
}
FPS = 30


def tts(text, lang, voice, out):
    import hashlib
    cache = ROOT.parent / "cache"; cache.mkdir(exist_ok=True)
    pv = "|pron9|ar1" if voice.get("engine") == "kokoro" else ""  # bump when KOKORO_PRON changes
    ck = cache / (hashlib.sha1(f"{voice['name']}|{voice.get('rate',0.95)}|{text}{pv}".encode()).hexdigest() + ".wav")
    if ck.exists():
        shutil.copy(ck, out); return
    if voice.get("engine") == "kokoro" or (lang == "en" and _split_arabic(text) != [(False, text)]):
        _mixed(text, voice, out, lang); shutil.copy(out, ck); return
    _tts(text, lang, voice, out)
    if os.environ.get("GOOGLE_TTS_KEY"): shutil.copy(out, ck)


def _split_arabic(text):
    """[(is_arabic, text)]: ARABIC_SAY phrases and {{...}} spans become Arabic pieces."""
    import re
    keys = sorted(ARABIC_SAY, key=len, reverse=True)
    pat = re.compile(r"\{\{(.+?)\}\}|\b(" + "|".join(re.escape(k) for k in keys) + r")\b", re.I)
    out, pos = [], 0
    for m in pat.finditer(text):
        if text[pos:m.start()].strip(): out.append((False, text[pos:m.start()]))
        out.append((True, m.group(1) or ARABIC_SAY[m.group(2).lower()]))
        pos = m.end()
    if text[pos:].strip(): out.append((False, text[pos:]))
    return out


def _mixed(text, voice, out, lang="en"):
    """English line (Kokoro or a Google voice); Arabic phrases spoken by the Arabic voice, level-matched and joined.
    A Google Chirp 3 HD English voice uses the same speaker in ar-XA (e.g. en-US Orus + ar-XA Orus)."""
    import re, tempfile
    parts = _split_arabic(text)
    kok = voice.get("engine") == "kokoro"
    arv = AR_VOICE if kok else {**AR_VOICE, "name": "ar-XA-Chirp3-HD-" + voice["name"].split("-")[-1]}
    if not any(a for a, _ in parts):
        return _kokoro(text, voice, out) if kok else _tts(text, lang, voice, out)
    tmp = Path(tempfile.mkdtemp()); files = []
    for i, (ar, t) in enumerate(parts):
        f = tmp / f"p{i}.wav"
        if ar:
            if not os.environ.get("GOOGLE_TTS_KEY"): raise SystemExit("GOOGLE_TTS_KEY needed for Arabic phrases")
            _tts(t, "ar", arv, str(f))
        else:
            if not re.search(r"[A-Za-z0-9]", t): continue
            _kokoro(t.strip(), voice, str(f)) if kok else _tts(t.strip(), lang, voice, str(f))
        # trim edge silence, resample to 24k mono, level to the same loudness
        g = tmp / f"n{i}.wav"
        subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", str(f), "-af",
                        "silenceremove=start_periods=1:start_threshold=-45dB,areverse,silenceremove=start_periods=1:start_threshold=-45dB,areverse,"
                        "loudnorm=I=-18:TP=-2:LRA=7", "-ar", "24000", "-ac", "1", str(g)], check=True)
        files.append((g, t))
    gaps = {}
    for nm, sec in (("short", 0.14), ("long", 0.38)):
        gaps[nm] = tmp / f"gap_{nm}.wav"
        subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-f", "lavfi", "-i", "anullsrc=r=24000:cl=mono", "-t", str(sec), str(gaps[nm])], check=True)
    seq = []
    for k, (g, t) in enumerate(files):
        if k:  # a sentence or clause break between the pieces gets a real pause
            prev, nxt = files[k - 1][1].strip(), t.strip()
            seq.append(gaps["long" if prev[-1:] in ".?!:;," or nxt[:1] in ".?!:;," else "short"])
        seq.append(g)
    lst = tmp / "l.txt"; lst.write_text("".join(f"file '{x}'\n" for x in seq))
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-f", "concat", "-safe", "0", "-i", str(lst),
                    "-ar", "24000", "-ac", "1", "-c:a", "pcm_s16le", out], check=True)
    shutil.rmtree(tmp, ignore_errors=True)


KOKORO_DIR = Path(os.environ.get("KOKORO_DIR", Path.home() / ".cache" / "kokoro"))
KOKORO_URL = "https://github.com/thewh1teagle/kokoro-onnx/releases/download/model-files-v1.0/"
_KOKORO = None


def _kokoro(text, voice, out):
    """Kokoro-82M via kokoro-onnx (pip install kokoro-onnx soundfile). Model is on GitHub, not Hugging Face."""
    global _KOKORO
    if _KOKORO is None:
        KOKORO_DIR.mkdir(parents=True, exist_ok=True)
        for f in ("kokoro-v1.0.onnx", "voices-v1.0.bin"):
            if not (KOKORO_DIR / f).exists():
                print("downloading", f)
                subprocess.run(["curl", "-sSL", "--fail", "-o", str(KOKORO_DIR / f), KOKORO_URL + f], check=True)
        from kokoro_onnx import Kokoro
        _KOKORO = Kokoro(str(KOKORO_DIR / "kokoro-v1.0.onnx"), str(KOKORO_DIR / "voices-v1.0.bin"))
    import soundfile as sf
    ph = _kokoro_phonemes(text)
    audio, sr = _KOKORO.create(ph, voice=voice["name"], speed=voice.get("rate", 1.0), lang="en-us", is_phonemes=True)
    sf.write(out, audio, sr, subtype="PCM_16")


# Fixed pronunciations for Arabic words the English voice gets wrong (Adhil, 2026-11-28: "Allah" came out as
# "AL-uh" /ˈælə/). Matched as whole words, case-insensitive; longest keys first. Add words here as they come up.
KOKORO_PRON = {
    "subhanallah": "sˈʊbhɑːn ɐlˈlɑːh", "inshallah": "ɪnʃɐ ɐlˈlɑːh", "insha allah": "ɪnʃɐ ɐlˈlɑːh",
    "mashallah": "mɑːʃɐ ɐlˈlɑːh", "alhamdulillah": "ɐlhˌæmdʊlɪlˈlɑːh", "bismillah": "bɪsmɪlˈlɑːh",
    "allahumma": "ɐlˌlɑːhˈʊmmɐ", "allahu": "ˈɑllɑːhʊ", "allah's": "ˈɑllɑːz", "allah": "ˈɑllɑː",
    "musa": "mˈuːsɑː", "rabbishrahlee sadree": "ɹˈɑbbɪʃ ɹˈɑːh liː sˈɑdɹiː", "wayassirlee amree": "wɐjˈæsɪɹ liː ˈɑmɹiː",
    "surely increase": "ʃˈʊɹli ɪnkɹˈiːs",  # verb stress (2026-11-30, Qur'an 14:7)
    "qur'an": "kʊɹˈɑːn",  # espeak gave kwɚɹˈæn (2026-12-01)
    # 2026-12-23 (Kokoro "Heart" narration): espeak's guesses were Hijrah=heɪɹə, Musalla=mjuːzælə, Bukhari=bʌkɑːɹi ...
    "sallallahu alaihi wasallam": "sˌɑllɑlˈɑːhu ɑlˈeɪhi wɑsˈɑlləm", "abu bakr": "ˈɑbu bˈɑkəɹ", "thawr": "θˈaʊɹ",
    "madinah": "mɑdˈiːnɑː", "hijrah": "hˈɪdʒɹə", "wudu": "wʊdˈuː", "musalla": "mʊsˈɑllɑ", "bukhari": "bʊkˈɑːɹi", "iblis": "ɪblˈiːs",
    "shaytan": "ʃeɪtˈɑːn", "umm salamah": "ˈʊm sˈɑlɑmə", "sunnah": "sˈʊnnə", "hadith": "hɑdˈiːθ", "dua": "dˈuːɑː",
    "aban": "ɑbˈɑːn", "uthman": "ʊθmˈɑːn",  # 2026-12-30
    "dawud": "dɑːwˈuːd", "sulayman": "sˌuleɪmˈɑːn",  # 2027-01-02
    "khawla": "kˈaʊlɑ", "aisha": "ˈɑːɪʃə",  # 2026-12-31
}


def _kokoro_phonemes(text):
    """Phonemize with espeak, but splice in KOKORO_PRON for listed words."""
    import re
    keys = sorted(KOKORO_PRON, key=len, reverse=True)
    pat = re.compile(r"\b(" + "|".join(re.escape(k) for k in keys) + r")\b", re.I)
    out, pos = [], 0
    for m in pat.finditer(text):
        seg = text[pos:m.start()]
        if seg.strip():
            out.append(_KOKORO.tokenizer.phonemize(seg, "en-us"))
        out.append(KOKORO_PRON[m.group(1).lower()])
        pos = m.end()
    tail = text[pos:]
    if tail.strip():
        out.append(_KOKORO.tokenizer.phonemize(tail, "en-us"))
    res = ""
    for p in (p.strip() for p in out):
        if p:
            res += p if (not res or p[0] in ",.:;!?") else " " + p
    return res


def _tts(text, lang, voice, out):
    key = os.environ.get("GOOGLE_TTS_KEY")
    if not key:
        secs = max(1.6, len(text.split()) * (0.42 if lang == "en" else 0.62))
        subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-f", "lavfi", "-i",
                        "anullsrc=r=24000:cl=mono", "-t", f"{secs:.2f}", out], check=True)
        return
    for name in [voice["name"], FALLBACK[lang]]:
        body = {"input": {"text": text},
                "voice": {"languageCode": voice["languageCode"], "name": name},
                "audioConfig": {"audioEncoding": "LINEAR16", "sampleRateHertz": 24000,
                                "speakingRate": voice.get("rate", 0.95)}}
        req = urllib.request.Request(
            "https://texttospeech.googleapis.com/v1/text:synthesize?key=" + key,
            data=json.dumps(body).encode(), headers={"Content-Type": "application/json"})
        for attempt in range(4):  # 429 quota / 5xx: wait and retry the same voice instead of falling back
            try:
                data = json.load(urllib.request.urlopen(req, timeout=60))
                Path(out).write_bytes(base64.b64decode(data["audioContent"]))
                return
            except urllib.error.HTTPError as e:
                print("TTS", name, "failed:", e.code, e.read()[:200])
                if e.code not in (429, 500, 503): break
                import time; time.sleep(30)
    raise SystemExit("TTS failed for all voices")


def kokoro_take(S, voice, seg):
    """Kokoro narration (Adhil 2026-12-23, "use this audio"): voice af_heart, every sentence synthesized on its own so
    the stops are clean, a short breath between sentences and a longer one between lines, pace slightly slowed,
    loudness evened per sentence, hard words through KOKORO_PRON. Returns the same per-line dicts as one_take()."""
    import re
    lines = [L["say"] for L in S["lines"]]
    br_s, br_l = S.get("breath", 0.28), S.get("line_breath", 0.5)
    tmp = seg / "kk"; tmp.mkdir(exist_ok=True); seq = []; spans = []; t = 0.0
    def gap(sec):
        g = tmp / f"gap_{int(sec*1000)}.wav"
        if not g.exists(): subprocess.run(["ffmpeg", "-nostdin", "-y", "-loglevel", "error", "-f", "lavfi", "-i", "anullsrc=r=24000:cl=mono", "-t", f"{sec}", str(g)], check=True)
        return g
    for i, line in enumerate(lines):
        sents = [x.strip() for x in re.split(r"(?<=[.?!])\s+(?![^{]*\}\})", line.strip()) if x.strip()]
        a0 = t
        for j, sn in enumerate(sents):
            raw = tmp / f"r{i:02d}_{j}.wav"; out = tmp / f"s{i:02d}_{j}.wav"
            parts = _split_arabic(sn) if "{{" in sn else [(False, sn)]
            if len(parts) == 1 and not parts[0][0]:
                _kokoro(sn, voice, str(raw))
            else:  # Adhil 2026-12-23: Kokoro is bad at Arabic - duas inside a line are spoken by the Arabic voice
                pcs = []
                for k, (ar, txt) in enumerate(parts):
                    pf = tmp / f"p{i:02d}_{j}_{k}.wav"
                    if ar: _tts(txt, "ar", {**AR_VOICE, "name": S.get("ar_voice", "ar-XA-Chirp3-HD-Aoede")}, str(pf))
                    else: _kokoro(txt.strip(), voice, str(pf))
                    pn = tmp / f"q{i:02d}_{j}_{k}.wav"
                    subprocess.run(["ffmpeg", "-nostdin", "-y", "-loglevel", "error", "-i", str(pf), "-af", "loudnorm=I=-18:TP=-2:LRA=7", "-ar", "24000", "-ac", "1", str(pn)], check=True)
                    if pcs: pcs.append(gap(br_s))
                    pcs.append(pn)
                l2 = tmp / f"l{i:02d}_{j}.txt"; l2.write_text("".join(f"file '{x.resolve()}'\n" for x in pcs))
                subprocess.run(["ffmpeg", "-nostdin", "-y", "-loglevel", "error", "-f", "concat", "-safe", "0", "-i", str(l2.resolve()), "-c:a", "pcm_s16le", str(raw)], check=True)
            subprocess.run(["ffmpeg", "-nostdin", "-y", "-loglevel", "error", "-i", str(raw), "-af",
                            "silenceremove=start_periods=1:start_threshold=-50dB,areverse,silenceremove=start_periods=1:start_threshold=-50dB,areverse,"
                            "loudnorm=I=-18:TP=-2:LRA=7", "-ar", "24000", "-ac", "1", str(out)], check=True)
            if j: seq.append(gap(br_s)); t += br_s
            seq.append(out); t += dur(out)
        spans.append((a0, t))
        if i < len(lines) - 1: seq.append(gap(br_l)); t += br_l
    take = seg / "kokoro_take.wav"; lst = tmp / "l.txt"; lst.write_text("".join(f"file '{x.resolve()}'\n" for x in seq))
    subprocess.run(["ffmpeg", "-nostdin", "-y", "-loglevel", "error", "-f", "concat", "-safe", "0", "-i", str(lst.resolve()), "-ar", "24000", "-ac", "1", "-c:a", "pcm_s16le", str(take)], check=True)
    res = []
    for i, (a0, a1) in enumerate(spans):
        f = seg / f"take_{i:02d}.wav"
        subprocess.run(["ffmpeg", "-nostdin", "-y", "-loglevel", "error", "-i", str(take), "-ss", f"{a0:.3f}", "-to", f"{a1:.3f}", str(f)], check=True)
        res.append({"f": f, "start": a0, "end": a1, "take": take})
    print("kokoro take:", " | ".join(f"{b - a:.1f}s" for a, b in spans), flush=True)
    return res


def one_take(S, lang, voice, seg):
    """Voice every `say` line in ONE Google request (natural flow between sentences), then cut it back into lines at
    the pauses that DTW against per-line reference takes puts at each line end (engine/take_align.py). Returns per-line wav paths, or None to fall back to per-line
    synthesis (script sets "one_take": false, Kokoro voice, Arabic splices, or no TTS key)."""
    import hashlib
    lines = [L["say"] for L in S["lines"]]
    if not S.get("one_take", True) or voice.get("engine") == "kokoro" or not os.environ.get("GOOGLE_TTS_KEY"):
        return None
    if any(_split_arabic(t) != [(False, t)] for t in lines) and lang == "en":
        return None
    cache = ROOT.parent / "cache"; cache.mkdir(exist_ok=True)
    full = " ".join(t.strip() for t in lines)
    ck = cache / ("take_" + hashlib.sha1(f"{voice['name']}|{voice.get('rate',0.95)}|{full}".encode()).hexdigest() + ".wav")
    if not ck.exists():  # plain text, no pause markup: Adhil preferred this take's flow (voice "B", 2026-12-20)
        # Chirp 3 HD varies per request. Adhil (2026-12-21) heard the fast, tightly paced takes as robotic; his
        # "voice B" ran ~3.0 words/s with ~25 % pauses. Record a few takes and keep the one closest to that.
        words = len(full.split()); best = None
        # Google's limit is 5000 bytes per request (Malayalam is 3 bytes/char): long scripts are voiced in a few
        # chunks of whole lines, joined with a natural pause
        chunks, cur = [], ""
        for ln in lines:
            nxt = (cur + " " + ln.strip()).strip()
            if cur and len(nxt.encode()) > 4600: chunks.append(cur); cur = ln.strip()
            else: cur = nxt
        chunks.append(cur)
        def synth_full(out):
            if len(chunks) == 1: _tts(full, lang, voice, str(out)); return
            parts = []
            for c, txt in enumerate(chunks):
                pc = seg / f"chunk_{c}.wav"; _tts(txt, lang, voice, str(pc)); parts.append(pc)
            g = seg / "chunk_gap.wav"
            subprocess.run(["ffmpeg", "-nostdin", "-y", "-loglevel", "error", "-f", "lavfi", "-i", "anullsrc=r=24000:cl=mono", "-t", "0.45", str(g)], check=True)
            seq = []
            for c, pc in enumerate(parts): seq += ([g] if c else []) + [pc]
            lst = seg / "chunks.txt"; lst.write_text("".join(f"file '{x.resolve()}'\n" for x in seq))
            subprocess.run(["ffmpeg", "-nostdin", "-y", "-loglevel", "error", "-f", "concat", "-safe", "0", "-i", str(lst.resolve()), "-ar", "24000", "-ac", "1", "-c:a", "pcm_s16le", str(out)], check=True)
        for k in range(4 if lang == "en" else 1):
            tk = seg / f"cand_{k}.wav"; synth_full(tk); n = dur(tk)
            ps = sum(b - a for a, b in silences(tk, -34, 0.12)) / n; wps = words / n
            score = abs(wps - 3.0) + max(0.0, 0.24 - ps) * 4
            print(f"take {k}: {wps:.2f} words/s, pauses {ps:.0%}, score {score:.2f}", flush=True)
            if best is None or score < best[0]: best = (score, tk)
        shutil.copy(best[1], ck)
    refs = []  # each line voiced alone too, only as an alignment reference (DTW) for where to cut the one take
    for i, t in enumerate(lines):
        r = seg / f"ref_{i:02d}.wav"; tts(t, lang, voice, str(r)); refs.append(r)
    import take_align
    n = dur(ck)
    bounds = [0.0] + take_align.cut_points(ck, refs, silences(ck, -34, 0.12)) + [n]
    # The take itself is NEVER cut or re-spaced in the final audio (Adhil 2026-12-20: cut pieces sounded choppy).
    # Each line's piece is only used to time its captions; its start/end in the take place the line on the timeline.
    out = []
    for i in range(len(lines)):
        raw = seg / f"raw_{i:02d}.wav"
        subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", str(ck), "-ss", f"{bounds[i]:.3f}", "-to", f"{bounds[i+1]:.3f}",
                        "-ar", "24000", "-ac", "1", str(raw)], check=True)
        n0 = dur(raw); sl = silences(raw, -40, 0.05)
        a0 = sl[0][1] if sl and sl[0][0] <= 0.02 else 0.0
        a1 = sl[-1][0] if sl and sl[-1][1] >= n0 - 0.02 else n0
        f = seg / f"take_{i:02d}.wav"
        subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", str(raw), "-ss", f"{a0:.3f}", "-to", f"{a1:.3f}", str(f)], check=True)
        out.append({"f": f, "start": bounds[i] + a0, "end": bounds[i] + a1, "take": ck})
    print("one take:", " | ".join(f"{o['end'] - o['start']:.1f}s" for o in out), flush=True)
    return out


def dur(path):
    with contextlib.closing(wave.open(str(path))) as w:
        return w.getnframes() / w.getframerate()


def silences(path, db=-34, mind=0.09):
    r = subprocess.run(["ffmpeg", "-hide_banner", "-i", str(path), "-af", f"silencedetect=n={db}dB:d={mind}", "-f", "null", "-"],
                       capture_output=True, text=True).stderr
    out, st = [], None
    for ln in r.splitlines():
        if "silence_start:" in ln: st = float(ln.split("silence_start:")[1].split()[0])
        elif "silence_end:" in ln and st is not None:
            out.append((max(0.0, st), float(ln.split("silence_end:")[1].split()[0]))); st = None
    return out


def split_chunks(text, lang, lim=24):
    words, parts, cur = text.split(), [], ""
    for w in words:
        if cur and len(cur + " " + w) > lim:
            parts.append(cur); cur = w
        else:
            cur = (cur + " " + w) if cur else w
        if w[-1:] in ".,:;?!" and len(cur) > 5:
            parts.append(cur); cur = ""
    if cur: parts.append(cur)
    if len(parts) > 1 and len(parts[-1]) < 8:
        last = parts.pop(); parts[-1] += " " + last
    return parts


def time_chunks(text, lang, wav, t0):
    """Place caption phrases on the real speech: snap each boundary to the nearest pause."""
    n = dur(wav); sil = silences(wav)
    s0 = sil[0][1] if sil and sil[0][0] <= 0.05 else 0.0
    s1 = sil[-1][0] if sil and sil[-1][1] >= n - 0.05 else n
    inner = [(a + b) / 2 for a, b in sil if a > s0 + 0.05 and b < s1 - 0.05]
    parts = split_chunks(text, lang, 30 if lang == "ml" else 24)
    tot = sum(len(p) for p in parts); acc = 0; bounds = [s0]
    for p in parts[:-1]:
        acc += len(p); est = s0 + (s1 - s0) * acc / tot
        near = min(inner, key=lambda x: abs(x - est)) if inner else None
        b = near if near is not None and abs(near - est) < 0.75 and near > bounds[-1] + 0.3 else est
        bounds.append(b)
    bounds.append(s1)
    segs = [[bounds[i], bounds[i + 1], p] for i, p in enumerate(parts)]
    # merge phrases too short to read (< 0.9 s) into a neighbour
    changed = True
    while changed and len(segs) > 1:
        changed = False
        for i, (a, b, p) in enumerate(segs):
            if b - a < 0.9:
                j = i - 1 if i == len(segs) - 1 or (i > 0 and p.rstrip()[-1:] in '.?!:') or (i > 0 and segs[i - 1][1] - segs[i - 1][0] < segs[i + 1][1] - segs[i + 1][0]) else i + 1
                lo, hi = min(i, j), max(i, j)
                segs[lo:hi + 1] = [[segs[lo][0], segs[hi][1], segs[lo][2] + " " + segs[hi][2]]]
                changed = True; break
    return [{"start": round(t0 + max(0, a - 0.08), 3), "end": round(t0 + b + (0.25 if k == len(segs) - 1 else 0.02), 3), "text": p}
            for k, (a, b, p) in enumerate(segs)], s0, s1


def main(d):
    d = Path(d)
    if os.environ.get("RESUME") and (d / "timeline.json").exists() and (d / "vo.wav").exists():
        return render(d, json.loads((d / "timeline.json").read_text()))
    S = json.loads((d / "script.json").read_text())
    lang = S["lang"]
    voice = {**VOICES[lang], **S.get("voice", {})}
    gap, t = S.get("gap", 0.35), S.get("offset", 0.6)
    seg = d / "seg"; shutil.rmtree(seg, ignore_errors=True); seg.mkdir()
    parts, caps, spans, bg, chunks = [], [], {}, [], []
    sil = seg / "gap.wav"
    take = (kokoro_take(S, voice, seg) if voice.get("engine") == "kokoro"
            else one_take(S, lang, voice, seg))  # Adhil 2026-12-20: whole script in ONE take, played back uninterrupted
    t0 = t
    for i, L in enumerate(S["lines"]):
        f = seg / f"{i:02d}.wav"
        if take:
            shutil.copy(take[i]["f"], f); t = t0 + take[i]["start"]; n = take[i]["end"] - take[i]["start"]
        else:
            tts(L["say"], lang, voice, str(f)); n = dur(f)
        caps.append({"start": round(t, 3), "end": round(t + n + gap * .8, 3), "text": L.get("cap", L["say"])})
        if i > 0 or L.get("scene"):  # line 0 with a scene = visual-first hook: shown as caption under the card
            cap_text = L.get("cap", L["say"])
            if cap_text == L["say"]:
                ch, _, _ = time_chunks(cap_text, lang, f, t)
            else:  # custom on-screen text: show it across the spoken span
                ch = [{"start": round(t, 3), "end": round(t + n, 3), "text": x} for x in [cap_text]]
            chunks += ch
        if L.get("scene"):
            a, b = spans.get(L["scene"], (t, t))
            spans[L["scene"]] = (min(a, t), t + n)
        b = L.get("bg", 1 if i == 0 else (0 if L.get("scene") else 2))
        if not bg or bg[-1]["scene"] != b:
            bg.append({"start": round(max(0, t - (1.3 if L.get("scene") else .3)), 3), "scene": b})
        parts.append(f)
        t += n + gap + L.get("pause", 0)
    total = t + S.get("tail", 1.8)
    bg.append({"start": round(t - .2, 3), "scene": S.get("end_bg", 0)})
    # audio: place each segment at its caption start
    if take:  # the untouched take, starting at the offset
        t = max(t, t0 + dur(take[0]["take"]))
        total = t + S.get("tail", 1.8)
        parts, caps_a = [take[0]["take"]], [{"start": t0}]
    else:
        caps_a = caps
    inputs, filt = [], []
    for i, (f, c) in enumerate(zip(parts, caps_a)):
        inputs += ["-i", str(f)]
        ms = int(c["start"] * 1000)
        filt.append(f"[{i}]adelay={ms}|{ms}[a{i}]")
    filt.append("".join(f"[a{i}]" for i in range(len(parts))) +
                f"amix=inputs={len(parts)}:normalize=0,apad,atrim=0:{total:.2f},"
                "loudnorm=I=-15:TP=-1.5:LRA=7[out]")
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", *inputs, "-filter_complex",
                    ";".join(filt), "-map", "[out]", "-ar", "48000", str(d / "vo.wav")], check=True)
    keys = list(spans)
    scenes = []
    for j, k in enumerate(keys):
        a, b = spans[k]
        a = (0.0 if S["lines"][0].get("scene") else a - .3) if j == 0 else a
        # a card stays up until the next card, unless the script sets "card_hold": false (then it leaves after its
        # own line, so the theme's scene shows under the caption lines in between; 2026-12-07)
        hold = S.get("card_hold", True)
        b = spans[keys[j + 1]][0] if (j + 1 < len(keys) and hold) else b + .6
        scenes.append({"start": round(a, 3), "end": round(b, 3), **S["scenes"][k]})
    TL = {"lang": lang, "duration": total, "handle": S["handle"], "scenes": scenes, "caps": caps, "endcard": S.get("endcard", ""), "bg": bg, "chunks": chunks, "seed": S.get("seed", 3), "save": S.get("save"), "hook_on_card": bool(S["lines"][0].get("scene")), "card_hold": S.get("card_hold", True), "theme": S.get("theme"), "engine": S.get("engine"), "walk": S.get("walk"), "sfx": S.get("sfx"), "source": S.get("source"), "story": S.get("story"), "lines": [{"hi": L.get("hi", [])} for L in S["lines"]],
          "logo": (ROOT.parent / "brand" / ("logo-daily-gold.png" if lang == "en" else "logo-malayalam-gold.png")).as_uri()}
    (d / "timeline.json").write_text(json.dumps(TL, ensure_ascii=False, indent=1))
    render(d, TL)


def toon_page(d, TL):
    html = (ROOT / "reel.html").read_text().replace("<!--W3-->", '<script src="vendor/three-0.150.1.min.js"></script>' + (
        '<script src="meshes.js"></script><script src="world.js"></script>' if TL.get("engine") == "world" else '<script src="toon3d.js"></script><script src="sets.js"></script>')
        + f'<script src="stories/{TL["story"]}.js"></script>')
    # bright skies wash the white logo out: a deeper top scrim for this engine only
    html = html.replace("/*THEMECSS*/", "#shade{background:radial-gradient(ellipse 430px 210px at 50% 262px,rgba(2,12,9,.3),rgba(2,12,9,0) 100%),"
                        "linear-gradient(180deg,rgba(2,12,9,.62) 0%,rgba(2,12,9,.42) 13%,rgba(2,12,9,0) 27%,rgba(2,12,9,0) 58%,rgba(2,12,9,.5) 100%)}/*THEMECSS*/")
    if TL.get("engine") == "world":  # the reference is clean and bright: no film grain, only a light scrim behind logo and captions
        html = html.replace("/*THEMECSS*/", "#grain{display:none}#logo{filter:brightness(1.12) drop-shadow(0 2px 3px rgba(6,10,18,.75)) drop-shadow(0 0 14px rgba(6,10,18,.55))}#shade{background:radial-gradient(ellipse 620px 300px at 50% 290px,rgba(8,12,22,.34),rgba(8,12,22,.25) 30%,rgba(8,12,22,.1) 65%,rgba(8,12,22,0) 100%),linear-gradient(180deg,rgba(10,16,30,.42) 0%,rgba(10,16,30,.22) 14%,rgba(10,16,30,0) 26%,rgba(20,10,4,0) 56%,rgba(20,10,4,.22) 66%,rgba(20,10,4,.3) 100%)}.txt{text-shadow:0 2px 5px rgba(0,0,0,.75),0 4px 26px rgba(0,0,0,.6)}")
    page = ROOT / f"_reel_{d.name}.html"; page.write_text(html)
    return page


def render(d, TL):
    from playwright.sync_api import sync_playwright
    frames = d / "frames"
    resume = bool(os.environ.get("RESUME")) and frames.exists()
    if not resume:
        shutil.rmtree(frames, ignore_errors=True); frames.mkdir()
    done = sorted(frames.glob("*.jpg"))
    start = max(0, len(done) - 2) if resume else 0
    N = int(TL["duration"] * FPS)
    with sync_playwright() as p:
        b = p.chromium.launch(args=["--use-angle=swiftshader", "--enable-unsafe-swiftshader", "--ignore-gpu-blocklist", "--allow-file-access-from-files"])
        pg = b.new_page(viewport={"width": 1080, "height": 1920})
        page = ROOT / {"flat": "flat.html", "world3d": "world3d.html"}.get(TL.get("engine"), "reel.html")  # flat = cartoon pilot (2026-12-20)
        if TL.get("engine") in ("toon3d", "world"):  # painted 3D world (engine/toon3d.js + engine/stories/<story>.js) under our usual captions
            page = toon_page(d, TL)
        if TL.get("theme") and not TL.get("engine"):  # per-video design: engine/themes/<theme>.glsl (+ optional .css)
            import re
            th = ROOT / "themes" / TL["theme"]
            html = page.read_text()
            html = re.sub(r"//THEME_BEGIN.*?//THEME_END", lambda m: (th.with_suffix(".glsl")).read_text(), html, flags=re.S)
            if th.with_suffix(".css").exists():
                html = html.replace("/*THEMECSS*/", th.with_suffix(".css").read_text())
            page = ROOT / f"_reel_{d.name}.html"; page.write_text(html)
        pg.on("pageerror", lambda e: print("PAGE ERROR:", e, flush=True))
        pg.goto(page.as_uri())
        pg.evaluate("tl => { window.TL = tl }", TL)
        pg.wait_for_function("window.READY === true")
        if TL.get("engine"):
            pg.evaluate("renderAt(0)"); pg.wait_for_timeout(800); pg.wait_for_function("!W3.ready||W3.ready()"); pg.evaluate("renderAt(0)")
        err = pg.evaluate("window.SHERR || ''")
        if err: raise SystemExit("shader: " + err)
        if os.environ.get("PREVIEW"):
            for ts in os.environ["PREVIEW"].split(","):
                pg.evaluate(f"renderAt({ts})"); pg.screenshot(path=str(d / f"prev_{ts}.jpg"), type="jpeg", quality=85)
            print("OFF-FRAME subjects at t =", pg.evaluate("JSON.stringify((window.W3MISS||[]).slice(0,60))")); b.close(); print("preview done"); return
        for i in range(start, N):
            pg.evaluate(f"renderAt({i / FPS})")
            pg.screenshot(path=str(frames / f"{i:05d}.jpg"), type="jpeg", quality=92)
            if i % 150 == 0:
                print(f"frame {i}/{N}", flush=True)
        miss = pg.evaluate("(window.W3MISS||[]).length")
        if miss: print(f"QA: {miss} frames with a subject off-frame:", pg.evaluate("JSON.stringify((window.W3MISS||[]).filter((x,i)=>i%15==0).slice(0,40))"), flush=True)
        b.close()
    out = d / (d.name + ".mp4")
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-framerate", str(FPS), "-i", str(frames / "%05d.jpg"),
                    "-i", str(d / "vo.wav"), "-c:v", "libx264", "-preset", "veryfast", "-crf", {"toon3d": "24", "world": "24"}.get(TL.get("engine"), "18"),
                    *(["-maxrate", "9M", "-bufsize", "18M"] if TL.get("engine") == "world" else []),  # GitHub refuses files over 100 MB
                    "-pix_fmt", "yuv420p", "-c:a", "aac", "-b:a", "192k", "-shortest",
                    "-movflags", "+faststart", str(out)], check=True)
    shutil.rmtree(frames)
    print("wrote", out)


if __name__ == "__main__":
    main(sys.argv[1])
