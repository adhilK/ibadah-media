# Ibadah pages — daily reel playbook

Two faceless Instagram Reel pages, posted once a day each:
- **@ibadah.daily** — English (Composio account `instagram_purga-talari`, IG id 29072176985736928)
- **@ibadah.malayalam** — Malayalam (Composio account `instagram_semic-ratio`, IG id 28964248069904574)

Both reels each day cover the **same topic**, written natively for each audience (not a word-for-word translation).

## 0. CURRENT DAILY FORMAT (Adhil, 2026-12-24): read this first; it OVERRIDES anything below that disagrees
Adhil approved the 3D painted-cartoon pilots and the Kokoro "Heart" voice as the daily format, and asked for: **better 3D quality, short but meaningful, easy to understand.** Sources, grading, translations and publishing (§1, §2, §5, §5b, §6) are unchanged, except that the old "no people" line is replaced by the rule below.

**What a daily reel is**
- `"engine": "toon3d"` with a NEW `"story": "<slug>"` = `engine/stories/<slug>.js`, designed for today's topic. EN and ML share the same story file.
- **Short: 35-50 s spoken (6-8 lines, EN about 85-115 words), then the 5 s save card.** One idea per reel. If a hadith or story cannot be told with its full context in ~60 s, pick a smaller piece of it or another topic. Never squeeze out the who/what/why (§7 lessons).
- **Meaning first:** hook (a question or feeling) -> what the source says -> what it means for the viewer today -> one small thing to do -> save/share line. Every line must make sense to someone who has never heard the hadith.
- **Easy words:** sentences under ~15 words, no scholarly terms; English words for Islamic ones (ablution, supplication, "peace be upon him").
- **Pictures explain the line being spoken:** if you mute the reel, the scenes alone should tell the idea. 4-6 scenes, each showing an ACTION or change (walking, giving, a lamp being lit, rain arriving), not just someone standing.
- **People:** adults, always faceless. No animals. Prophets, companions and the Prophet's household are never figures, not even faceless: light, a lantern, a path (§7).

**Voices**
- English: `"voice": {"engine": "kokoro", "name": "af_heart", "rate": 0.92}` (free, local; `pip install kokoro-onnx soundfile`; the model downloads itself from GitHub releases). Write "peace be upon him", never "sallallahu alaihi wasallam"; captions use the sign via `cap`. Avoid Arabic words Kokoro says badly; new names go in KOKORO_PRON.
- A dua or dhikr in Arabic: `{{Arabic with harakat}}` inside the `say` line + a `cap` (spoken by ar-XA-Chirp3-HD-Aoede). Qur'an is never recited by any voice.
- Malayalam: `"voice": {"name": "ml-IN-Chirp3-HD-Orus", "rate": 1.05}`.
- The narration is one uninterrupted track. Never cut or re-space it. Never add music or noise beds.

**Script fields** as §3, plus `"engine"`, `"story"`, `"voice"`, `"card_hold": false`, a `"bg"` scene id (10+) on every line, `"end_bg"`, `"tail": 5.0`, and optional discrete effects, e.g. `"sfx": [{"bg": 12, "k": "steps", "from": 0.5, "to": 4, "every": 0.5}, {"bg": 14, "k": "thud", "from": 1.2}]` (kinds: steps, thud, rumble, whoosh; mixed very low). Example: `pilots/2026-12-21-steps-toon-en.json`.

**Story file:** copy `engine/stories/_template.js` (it documents the contract and framing). Ready-made parts in `engine/sets.js` (`W.sets`): house, street, mosque, hall, room, garden pieces (tree, palm, plant, hills), water, lantern, book, jar, basket, ground. In `toon3d.js`: `person`, `pose({walk, ph, dua, hold, sit})`, `grounded`, `windowArch`, `doorArch`, `gateArch`, `points`, `glow`, `textSprite`, `light(day|golden|dusk|night|dawn)`, `interior`. Build at least one new prop or set the topic needs and add it to sets.js if it is reusable. See `steps.js` for a full story.
- Quality bar: smooth shapes use `TT({color, flat: false})` with 20+ segments; no flat single-colour rectangles for doors or windows; put people through `grounded()`; the camera always moves slowly; call `camAt` BEFORE `light()`; vary light and place between scenes.
- Do not reuse the previous days' scene list: a new place, action or prop every day.

**Build**
```
PREVIEW=2 python3 engine/build.py work/en        # makes the voice + timeline (same for work/ml)
python3 engine/preview.py work/en 1,3,6,9,...     # 2+ stills per scene -> prev_sheet.jpg; LOOK at it
bash engine/go.sh work/en work/ml                 # repeat until ALL DONE (~10 min per pass, ~5 passes)
```
Publish `work/en/en_sfx.mp4` and `work/ml/ml_sfx.mp4`.
**Check before rendering, one still per scene in both languages:** every `bg` id really shows its own scene (2026-12-24: an `if (id <= 14)` placed before `id === 11` meant the ablution scene never appeared and a published reel showed a man standing at his door instead); heads clear of the hook, card and caption text; nobody cropped; no black sky or gaps; `OFF-FRAME at []`; no page errors. Fix, then render. After rendering, look at a contact sheet of the finished MP4 and check its length and sound level.

## 1. Content rules (non-negotiable)
- **No faces, no animals, no depictions of prophets/companions.** Faceless adults are allowed in the toon3d format (§0, §7).
- **No music.** Voice only.
- **The voice never recites Qur'an.** Arabic appears on screen; the voice reads the translation and explanation only.
- **Qur'an:** text and translations from Quran.com (api.quran.com v4). English = Saheeh International (id 20). Malayalam = Cheriyamundam Abdul Hameed & Kunhi Mohammed Parappoor (id 37). Copy translations exactly.
- **Hadith:** only grade *sahih* or *hasan*. Verify on sunnah.com: collection, hadith number, and the grading shown there. Cross-check the grading on dorar.net when sunnah.com shows none. Never use a hadith graded da'if/mawdu', and never attribute a scholar's saying to the Prophet ﷺ.
- **Tafsir/explanations:** only from named classical sources (Ibn Kathir, al-Tabari, al-Sa'di) as shown on quran.com/tafsir pages, or from the hadith itself. If a claim can't be traced to a source you opened today, leave it out.
- **Stories of the prophets:** only what the Qur'an or sahih/hasan hadith state; no Isra'iliyyat details, no invented dialogue.
- **Duas/adhkar:** give the source (e.g. Sahih Muslim 2723) and when it is said.
- Avoid fiqh disputes, sectarian topics, politics, and anything that needs a mufti.
- Malayalam must read naturally (Kerala Muslim register: അല്ലാഹു, ദുആ, സ്വബ്ർ, നബി ﷺ). Avoid stiff literal translation.

## 2. Topic rotation (one per day, cycling)
1. Qur'an āyah reflection
2. Authentic hadith
3. Stories of the prophets
4. Daily dua / adhkar

Check `log.json` so no topic or source repeats within 60 days. Lean towards what performed best (see §6).

## 3. Script format (`scripts/YYYY-MM-DD-en.json`, `-ml.json`)
```json
{"lang":"en","handle":"@ibadah.daily","offset":0.6,"gap":0.35,"tail":5.0,
 "endcard":"Save this for the hard days",
 "save":{"ar":"key Arabic, one line per verse","tr":"“translation”","ref":"Qur'an 94 : 5–6"},
 "lines":[{"say":"Hook question that names the viewer's feeling."},
          {"say":"...","scene":"v1","cap":"optional shorter on-screen text"}],
 "scenes":{"v1":{"ar":"Arabic text","tr":"“Exact translation”","ref":"Qur'an 94 : 5"}}}
```
- 30–45 s, 7–9 lines. Line 1 is the hook (shown big over the arch corridor). Lines with `scene` show the verse/hadith card (over the night dunes). Remaining lines play over the lanterns.
- Hook: the viewer's feeling or a striking question; never open with the page name.
- Last spoken line is the call to action (share/save). The reel ends on a 5-second **save card** (gold logo, the `save` verse/hadith, its reference, `endcard` line, handle) designed to be screenshotted and saved; `tail` must be 5.0.
- Brand: deep green + gold only. The gold logo lockups in brand/ (logo-daily-gold.png, logo-malayalam-gold.png) are added automatically.
- For a hadith, `ar` = the key Arabic phrase (short), `tr` = translation, `ref` e.g. "Sahih al-Bukhari 6018".
- Malayalam handle `@ibadah.malayalam`; endcard is a short save/share line in Malayalam.

## 4. Build
```
pip install playwright kokoro-onnx soundfile --break-system-packages && python3 -m playwright install chromium
export GOOGLE_TTS_KEY=...        # given in the scheduled task prompt (Malayalam voice only)
mkdir -p work/en work/ml && cp scripts/DATE-en.json work/en/script.json && cp scripts/DATE-ml.json work/ml/script.json
PREVIEW=1.5,10,20,30 python3 engine/build.py work/en   # look at prev_*.jpg first
python3 engine/build.py work/en && python3 engine/build.py work/ml
```
A full render takes ~20 min and background jobs can be killed. Run each render in the foreground as `RESUME=1 timeout 580 python3 engine/build.py work/en` and repeat the same command until it prints `wrote`; RESUME keeps finished frames and the voiceover. (Run the first pass without RESUME so the voiceover is generated.)
**Arabic phrases in English reels (Adhil, 2026-11-30: Kokoro says SubhanAllah/Alhamdulillah "all wrong"):** dhikr and dua phrases inside an English `say` line are spoken by a native Arabic voice, Google **ar-XA Chirp 3 HD Charon** (same free tier), spliced into the Kokoro line by `_mixed` in engine/build.py. Write the usual transliteration (SubhanAllah, Alhamdulillah, Allahu Akbar, Astaghfirullah, Bismillah, InshaAllah, MashaAllah, La ilaha illallah, the Musa dua...) and it is mapped through `ARABIC_SAY`; for any other phrase write `{{Arabic text with harakat}}` in `say` and give the line a `cap`. Add new phrases to `ARABIC_SAY` (bump the `ar` cache tag). Still never use it to recite Qur'an: the voice reads translations only.
Voices (Adhil, 2026-11-27): **English = Kokoro** (Kokoro-82M via kokoro-onnx, runs locally, free), voice `am_michael`; `af_heart` is the female alternative. build.py downloads the model (~350 MB) from GitHub releases on first use (Hugging Face is blocked in the sandbox). **Malayalam = Google Chirp 3 HD `ml-IN Charon`**, because Kokoro has no Malayalam; free tier covers this volume. Never use Gemini-TTS or Studio voices (not free).
"Allah" (and any phrase not in `ARABIC_SAY`) is pronounced from fixed phonemes in `KOKORO_PRON` in engine/build.py (Adhil, 2026-11-28: Kokoro said "AL-uh"; 2026-11-29: he picked "AL-laa" = `ˈɑllɑː` from four samples); write them normally in `say`, and add any other word Kokoro gets wrong to that map (bump the `pron` cache tag). Other transliterated Arabic in English `say` lines: join short particles to the next word ("wabihamdihi", not "wa bi hamdihi"). Listen to the transliteration line's audio before the full render and respell it if Kokoro mispronounces it.
**Voices (Adhil, 2026-12-02 — replaces the Kokoro/Charon notes above):** both languages use Google Chirp 3 HD **Orus** (free tier; never Gemini-TTS or Studio). English = `en-US-Chirp3-HD-Orus`, Malayalam = `ml-IN-Chirp3-HD-Orus`; these are the engine defaults in engine/build.py, so scripts need no `voice` field. Arabic dhikr/dua phrases inside English lines (ARABIC_SAY or `{{...}}`) are spoken by the same speaker in Arabic, `ar-XA-Chirp3-HD-Orus`. Write names plainly in English `say` lines (Ibrahim, Musa, Qur'an); the Kokoro respellings and KOKORO_PRON only apply if Kokoro is ever used again. TTS retries on 429/5xx instead of switching voice; still listen for odd lines. If Google TTS fails with a billing or permission error, stop and tell Adhil.
**Voice takes (Adhil, 2026-12-20):** build.py voices the WHOLE script in one Google request (plain text) and cuts it into lines (engine/take_align.py: DTW against per-line reference takes, snapped to pauses). Adhil heard the old line-by-line takes as worse/less human. English lines with Arabic splices fall back to line-by-line.
**English voice (Adhil, 2026-12-22 — replaces en-US Orus above):** English = Google Chirp 3 HD **`en-IN-Chirp3-HD-Orus`** (Indian English, same free tier), the engine default. After "the Prophet" write **"sallallahu alaihi wasallam"** in the English `say` line (never "peace be upon him"; captions keep ﷺ); the en-IN voice says it inline. Do NOT add it to `ARABIC_SAY`: the ar-XA splice of the salawat sounded "sooo wrong" to Adhil. Malayalam stays `ml-IN-Chirp3-HD-Orus` ("Malayalam is perfect"); Malayalam `say` lines keep leaving the salawat out (ﷺ on screen only).
QA before upload: view frames at every caption, verse card and the end card; no text may overflow or overlap.

**Content-specific design (Adhil, 2026-11-19; replaces the generic dunes/arches/lanterns look):** every video gets its own visual theme designed from its content — never reuse the same scene set for a new topic.
1. Before writing frames, plan 3–5 scenes that tell the topic visually (e.g. Yunus 21:87-88 → night sea, descent into the deep, a lone light calling in the dark, light rays breaking down, dawn over the sea; a dua for rain → gathering clouds, falling rain, green earth; a verse on night prayer → late-night sky, a single lit window, the last third of the night).
2. Write them as GLSL in `engine/themes/<slug>.glsl` defining `vec3 theme(int s, vec2 uv, float ts)` for scene ids 10+ (`ts` = seconds since that scene began; helpers `h1 n2 fbm stars GOLD R T` are available). Optional `engine/themes/<slug>.css` restyles the card/ornament for the topic. See `engine/themes/yunus.glsl` as a reference.
3. In the script set `"theme":"<slug>"`, `"end_bg"`, and a `"bg"` id on each line so scene changes follow the narration (the bg crossfades ~1.3 s before a card line).
4. Animations must serve the meaning (e.g. the light growing while the dua is spoken, rays when the answer comes). Also keep adding at least one new motion idea per day (word reveals, Arabic RTL reveal + gold shimmer, parallax, particles, transitions) and note it in log.json.
5. Rules still apply: no people, faces, prophets, companions or animals (show a story's setting and symbols, never the creature — e.g. no fish/whale for Yunus), no music, deep green + gold palette, text legible over every scene (keep bright elements such as a sun out of the caption zone ~1170–1470 px). Check a preview contact sheet of 10+ timestamps before the full render. The old scenes 0–2 are only a fallback.

## 5. Publish
1. Copy MP4s to `reels/DATE/ibadah-daily.mp4` and `reels/DATE/ibadah-malayalam.mp4`, commit and push.
2. Public URL: `https://raw.githubusercontent.com/adhilK/ibadah-media/main/reels/DATE/<file>.mp4`
3. Composio `INSTAGRAM_POST_IG_USER_MEDIA` (media_type REELS, video_url, caption, share_to_feed true) with the right account, then `INSTAGRAM_POST_IG_USER_MEDIA_PUBLISH` (max_wait_seconds 180).
4. **Approval period (until 2026-12-01):** don't publish until Adhil replies "approve" in the run's conversation; send both MP4s + captions first. After that date, publish directly.

Caption: write hashtags with a plain `#` — never `%23` (Composio's schema hint is wrong; `%23` shows up literally). Hook line · source line(s) · one short reflection · CTA (save/share) · 4–6 hashtags (mix of #islamicreminder #quran #hadith #sunnah #dua and, for Malayalam, #malayalamislamic #ഇസ്ലാം).

## 5b. YouTube Shorts (same day, same approval)
Both reels also go to the YouTube channel **Ibadah Daily** (@ibadahdailyquran, channel UCIWN0KrGc8N2V12ob3Ml80Q, Composio account `youtube_gunsel-anyway`). English and Malayalam Shorts share this one channel.
1. In COMPOSIO_REMOTE_WORKBENCH: download each MP4 from its raw.githubusercontent URL to /home/user, then `upload_local_file(path)` to get an `s3key`.
2. `YOUTUBE_MULTIPART_UPLOAD_VIDEO` once per video (never re-run on success — it would duplicate): title ≤ 100 chars ending with `#Shorts` (Malayalam titles include "| Malayalam"), description = the Instagram caption plus "One authentic reminder every day — every source cited." and `#Shorts`, 5–9 tags, categoryId "27", privacyStatus "public", videoFile {name, mimetype "video/mp4", s3key}.
3. Save the returned video ids in log.json (`yt_en_id`, `yt_ml_id`). Shorts URL: https://youtube.com/shorts/<id>.
4. For learning, pull Shorts stats with `YOUTUBE_GET_VIDEO_DETAILS_BATCH` (parts snippet,statistics) alongside the Instagram insights.

## 6. Learn and improve
Every run, first pull the last 14 days of reels for both accounts (Composio `INSTAGRAM_GET_IG_USER_MEDIA` with `insights.metric(views,reach,saved,shares,total_interactions,ig_reels_avg_watch_time)`), and append them to `log.json`. Compare hooks, topic types, length and posting time. Write one line in `log.json` → `learnings` on what to try next, and apply it to today's script. Change one variable at a time.

## 7. Cartoon style: decisions and lessons (daily format since 2026-12-24, see §0)
Adhil wants to test reels in the style of two reference reels he liked plus the "2D characters in a painted 3D world" look of github.com/mromidev/claude-animated-shorts (use its backgrounds/camera/light ideas, not its character design or music). Decisions:
- **Everyone faceless** (blank heads, from behind, silhouettes). Prophets, companions (incl. the ten promised Paradise) and the Prophet's household are never drawn as figures, not even faceless (Dar al-Ifta Egypt fatwa 10769, citing Al-Azhar 1999). Adhil, 2026-12-20: show their presence as **light or another non-human form**, e.g. a soft glow or orb, a lantern, a lit path, footprints of light, or the camera's point of view with faceless side characters reacting. Never a human-shaped light or silhouette, never a face, and the light never stands for Allah. Still no animals.
- **Sound:** voice + REALLY subtle discrete SFX (footsteps, the rock, a soft whoosh on scene changes), mixed ~27 dB under the voice (engine/sfx.py). Never music, never constant noise beds (wind/crackle): Adhil heard those as "weird annoying music" (2026-12-20).
- **Voice:** build.py records up to 4 one-take candidates and keeps the one closest to ~3.0 words/s with ≥24 % pauses (Adhil, 2026-12-21: fast tight takes sound robotic; his "voice B" ran ~3.0 w/s). The one-take narration is played back uninterrupted; never cut it into pieces or re-space it (that made it sound "cut cut cut").
- **Rollout:** approved by Adhil 2026-12-24; it is now the daily format.
- Every other content rule in §1 (sources, grading, no Qur'an recitation in the voice) still applies.

### Lessons from the cave pilot (Adhil, 2026-12-20): apply to EVERY reel, daily format included
- **Tell the whole story, with context.** Never compress a story so far that it stops making sense. Each beat needs who, what, why: not "my old parents always drank first" but "every night I gave my old parents their milk before anyone else in my family". Not "a worker's unpaid wage" but "I hired workers and paid them all, except one man who left without taking his wage". A viewer who has never heard the hadith must follow every line. Use the source's own details (they are already verified); if a story will not fit ~60 s with its context, tell one smaller part of it completely (Adhil, 2026-12-24: short but meaningful).
- **Every story ends properly:** each part gets its outcome on screen and in words (the rock moved a little / more / completely), never cut off mid-thought.
- **Show everyone the narration is about.** If the line is about three men, all three are in frame; check every preview frame for cropped or missing characters.
- **Characters stay in frame:** toon3d checks every frame that the story's subjects are on screen (QA line in the build log / "OFF-FRAME" in previews); fix every hit before the full render.
- **No glitches:** check doors, hinges and anything that moves for z-fighting or clipping through walls in the preview frames before the full render.

### Kokoro "Heart" narration (Adhil, 2026-12-23; the daily English voice since 2026-12-24)
- Script `voice: {"engine": "kokoro", "name": "af_heart", "rate": 0.92}` -> build.py kokoro_take(): each sentence voiced separately, short breaths between sentences, longer between lines, loudness evened, played as one uninterrupted track.
- Kokoro is bad at Arabic words: in English `say` lines write "peace be upon him" (NOT "sallallahu alaihi wasallam"), and use English wherever possible (ablution, not wudu; prayer, supplication...). Names that have no English form (Allah, Abu Bakr...) go through KOKORO_PRON.
- A dua said in Arabic goes in `{{Arabic with harakat}}` and is spoken by the Arabic voice (`ar_voice`, default ar-XA-Chirp3-HD-Aoede, female to match Heart); give the line a `cap`. Qur'an is still never recited by any voice (§1) unless Adhil changes that rule.
