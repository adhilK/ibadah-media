# Ibadah pages — daily reel playbook

Two faceless Instagram Reel pages, posted once a day each:
- **@ibadah.daily** — English (Composio account `instagram_purga-talari`, IG id 29072176985736928)
- **@ibadah.malayalam** — Malayalam (Composio account `instagram_semic-ratio`, IG id 28964248069904574)

Both reels each day cover the **same topic**, written natively for each audience (not a word-for-word translation).

## 0. THE STANDARD SINCE 2026-12-27 (Adhil, on the lamp reel: "remember everything we have done for this and make those the rules for next time")
Read this first. It OVERRIDES everything below it, §0B included, and the older render/sound steps in the scheduled task prompt (`go.sh`, `*_sfx.mp4`). What it does not mention (sources, grading, Qur'an rules, publishing) stays as in §1, §2, §5, §5b, §6.
Worked example to copy from: `engine/stories/lamp.js`, scripts `scripts/2026-12-27-{en,ml}.json`.

**How we got here.** v1 of this story was correct but Adhil stopped it: "very boring and a hard watch". He sent a reel on the same story that was easier to understand, more entertaining, with better visuals and a soothing, subtle sound. v3 was posted, with this verdict: **"this is still hard to understand story tho but we can fix that next time"**. So clarity of the story is the FIRST thing to improve in the next reel.

### A. The story must be understood by someone who has never heard it (top priority)
- Before anything else, write the story as 5-6 plain sentences a 10-year-old would follow. If that version is not clear, the reel will not be.
- **Tell it in order.** At most one jump in time, and say it out loud ("A few hours earlier..."). Likely reasons the lamp reel was hard to follow: it started in the house, jumped back to the mosque without saying so, then returned.
- **Always say who.** Name people by role every time they return (the guest, the husband, his wife); no "he / him / they" when two people could be meant. Introduce each person on screen, alone, the first time they are mentioned.
- **One idea per line, and every step is there:** what they want, what is in the way, what they decide, WHY it will work, what happens. The why of the key action (why put out the lamp?) is said plainly in one line next to the action, not left to be guessed.
- Give an important picture time: 1-2 s for simple beats, 2.5-4 s for a new person, a new place or the key idea. Fast is not the same as clear.
- Talk like a friend: short everyday sentences (3-12 words), people speak in direct words ("One man said: I will."). No report language, no summary lines. Direct speech only when the source has it; never invent details, feelings or dialogue.
- Open with a concrete situation with something at stake (one small dinner left, and it is for the children), not a general question. Close with a person the viewer knows and "send this to them".
- **Clarity test before voicing:** re-read only the spoken lines and answer: who is it about, what is the problem, what did they do, why, how did it end? Rewrite until every answer is in the words. Then do the same with the pictures only.
- Same story and shots in Malayalam, written natively and simply, line by line on the same `bg` ids.

### B. Pictures
- **One spoken line = one shot** (own `bg` id, 10+). Lines over ~2.5 s get two sub-shots. Close camera: hands, the bowl, the flame, one person filling the frame; wide only to show who is where. `orb(u, [x, y, z], {d, az, el, up})` moves around one subject and keeps it above the captions.
- Places look lived in: `S.den()` furnished room, `S.home` street house with arched door, `S.rug2`, `S.coil`, `S.hanging`, `S.pot`, `S.bowl(r, 'stew'|'water'|'empty')`, `S.bread`, `S.oilLamp`, `S.cushion`, `S.sleeper`, `S.shafts`; materials plaster, earth, paint, sadu, kilim, coil. Our own palette (green, terracotta, mustard, cream); never copy another page's characters, colours, script or shots.
- People: `person({kind: 'turban'|'ghutra'|'cap'|'veil'|'glow', beard, tail, light})`. Companions: `light: 1` (a softly lit blank face; `face(k)` sets how strong per scene, no halo). Everyone else has a blank face. **Nothing may look like eyes or eyebrows**: check hair and shadow lines under headwear. Prophets never shown.
- Use light for the mood: warm lamp light, blue moonlight, golden morning; a real change of light at the turning point.
- Captions stay our usual ones; long lines are split into two script lines on the same `bg` so a caption never has 4 lines.

### C. Sound (Adhil 2026-12-27: "keep the hum but lower the volume of it a little and lower the volume of sfx a lot")
- `python3 engine/sound.py work/<dir>` -> publish **`<name>_hum.mp4`**: voice + very quiet effects + soft hum made to sound like voices, no instruments. This replaces "voice only"; still never music or instruments.
- Levels are set in sound.py and approved: hum ~22 dB and effects ~29 dB under the voice. Do not raise them.
- Script fields: `"cues": [{"bg": 24, "k": "puff", "at": .4, "g": 1}]` (k: step, knock, bowl, clink, rustle, puff, thump, whoosh, eat, tick, cricket, birds; `at` seconds or `u` 0-1 of the shot, `every`, `to`, `len`) and `"hum": {"mute": [28], "lift": [34]}`: silence at the turning point, a small swell at the meaning.
- Pace: EN `rate .98`, `breath .2`, `line_breath .3`, `offset .35`, `tail 4`; ML rate 1.05.

### Garden reel, 2026-12-28 (Adhil before posting: "wow, you are doing alot better!" and "keep getting better and improving")
Second worked example: `engine/stories/garden.js`, scripts `scripts/2026-12-28-{en,ml}.json`. Keep what worked, and improve at least one named weakness in every reel.
- **What made it clear:** strictly in order, only two people, each named by role in every line (the traveler, the farmer) and each with one colour all through; a question the next shot answers (where is the garden? whose name?).
- **New in world.js:** `S.cloud`, `S.rain`, `S.curve` + `S.stream` (`grow(k)` lets the water arrive), `S.bushes`, `S.seedling`, `S.spade` (`aim(low, up)`, add it to `userData.top` so it follows the hands), `ground({warp})` for fine channels. Sounds: `rain`, `stream`, `dig`.
- **Fixes to reuse:** give a cloaked person a `sleeve` in the cloak's colour (hides the jagged edge where the arm crosses the cloak); aim close-ups at y ~1.58 so the head stays below the logo; light clouds from the front (az ~50); a yard with a rug needs flat ground (`height: () => 0`); to put something down use `sit`, not a big `lean` (the body comes apart).
- **Still weak after this reel:** faint radial streaks on far ground made with `warp`; people are sometimes behind a caption for a moment during a camera move.

### River reel, 2026-12-29 (story of Musa's mother; third worked example: `engine/stories/river.js`)
- **A prophet as a baby is never shown either:** a box with cloth and warm light inside (`S.chest`, `userData.set(open, glow, t, lid)`; lid `null` = off, `[y, z, rx]` = held above). Say so in the caption.
- **New in world.js:** `S.chest`, `S.reeds`, `S.column`, `S.pyramid`, `S.throne`, `S.spear`; water is dimmed and tinted by `light()`. In river.js: `say()` = talking body (hands, head and lean move), copy it for every speaker.
- **Solved:** logo on bright skies and headwear (soft shade + shadow in build.py); stiff bodies while talking (`say()`).
- **Traps found in preview:** far-bank palms closer than ~8 m to the camera path block it; reeds in front of a shot on the bank; `lean` above ~.25 on a seated person seen from the side opens a hole at the neck; the ML hook has 4 lines, so keep the head below 50 % of the height on the first shot; an ML reel above ~88 s passes 100 MB (re-encode with `-maxrate 8M`).
- English voice: "baby boy" is heard as "baby buy"; use "newborn son".

### Aban reel, 2026-12-30 (a dua told as a story; fourth worked example: `engine/stories/aban.js`)
- **Topic choice:** little-known stories of ordinary people (lamp, garden) reached ~5x more than the well-known river story. Prefer an unfamiliar story with a contradiction in the hook, and hold the answer.
- **New in world.js:** `S.court` (limewashed courtyard), `S.bolster`, texture `lime` (clean wall, also `S.den({wall: 'lime'})`), crossed legs for every seated person, `pose(..., {tilt})`, `person({grey: 1})` for a grey beard.
- **Traps:** `S.canopy` posts block the camera (hide `children[i]`); a hand resting on something needs `y` about .06 higher when the body tilts that way; two seated people 1.7 m apart need orb d ~5.3; a dua card over ~10 s needs a changing background; if `render2.py` shows all frames but not `wrote`, the encode was cut off: run it again.
- **Dua words:** split the Arabic over two `say` lines on one `bg`; the line before the card shares that `bg`, or it gets no time.

### Khawla reel, 2026-12-31 (an ayah told as its story; fifth worked example: `engine/stories/khawla.js`)
- **Topic choice confirmed:** lamp, garden and Aban (little-known stories of ordinary people, contradiction in the hook) all passed 1000 reach on EN; the well-known river story got 223. The dua reel got 38 saves, the most so far.
- **Someone who must not be shown can be the camera:** Aisha's side of the room is only the view past a curtain. Say in the caption who is not shown.
- **New in world.js:** `S.curtain` (`userData.set(open, t)`, call it every frame), `S.book` (blank pages, for "still read today"), `S.den({bare: 1})` for a poor home (a full shelf contradicts "he had nothing"). In khawla.js: `C.userData.lane` + `way(k)` walks people along a winding lane; `O()` now keeps heads below the logo (`up` minus .026).
- **Solved:** straight town corridor with streaky far ground (houses placed along a curve); headwear touching the logo.
- **Accuracy trap:** shortening a hook can change its meaning ("even those in the room did not hear" is wrong, only Aisha did not). Re-check every shortened line against the source, in both languages.
- **Malayalam length:** the voice runs ~1.85 words/s; about 150 words = 86 s. Shorten the text, retakes hardly change it.

### Wood reel, 2027-01-01 (a hadith told as its story; sixth worked example: `engine/stories/wood.js`)
- **Topic choice:** Khawla also passed 1000 reach with the longest watch time so far (31 %), but few shares: make the person in the last line wider ("someone who did all they could, and is still waiting").
- **New in world.js:** `S.sea` (open sea towards +z with breaking foam; ground height `S.beach(x, z)`, plane at y -.3), `S.ship`, `S.jetty`, `S.log` (hollow, `userData.set({coins, letter, plug, dig})`), `S.logHalf`, `S.coins`, `S.letter`, `S.purse`, `S.saw`, `S.chisel`, `S.mallet`, `S.splash`, `S.barkTube`. In wood.js: `front(thing, person, ahead, up)` puts a thing in a person's hands.
- **Solved:** listener off screen (`talkB` / `talkL`: speaker at the back facing us, listener in front with his back to us, each man always on his own side of the picture); hard water line (foam).
- **Traps:** the line before a card loses ~1.3 s unless it shares the card's `bg`: split "The lender said:" into its own line on that `bg`; a person's head goes at 77 % height or lower under a card, or it sits behind the caption; backlit sea shots need `light('golden', 10, {fill: 1.5})`; a beard seen from behind looks like a grey patch, film a walking man from the front side; no `belt` on people who sit.
- `render2.py` needs one more run when the time limit cuts off the encode (all frames there, no `wrote`).
- **Still weak (the rest was solved on 2027-01-02):** the man with a staff does not really grip it.

### Two mothers reel, 2027-01-02 (a hadith about Dawud and Sulayman told through two women; seventh worked example: `engine/stories/twomothers.js`)
- **Topic choice:** the wood reel (hook about money, posted 1 January) got only 122 reach with normal watch time; the other four little-known stories passed 1000. Today's change: a child's life in the hook. Judge after two or three more readings.
- **Prophets in a story of judgement:** they are never in the picture; people speak to somebody outside the frame, seen from the front. Say so in the caption.
- **New in world.js:** `S.baby(band)` (add it to a person's `userData.top`, see `hold()` and `HOLD` in the story), `S.cradle`, `S.knife` (`set(null)` bare, `set(1)` in its sheath), `W.wolf` (`userData.run(ph)`). In the story: a stone gate with studded doors, and `ga` (radians), which turns people AND camera together for another background at the same place.
- **Solved:** headwear under the logo (single person standing: orb `d` 3.3 to 2.95, `el` up to 16, centre y 1.24); many shots at one wall (`ga`); plain sky (clouds).
- **Traps:** palms between a low sun and the people paint stripes on blank faces: `traverse(o => o.castShadow = false)`; people must stand low under a card, lower the camera's aim with `up: -.27` (EN and ML); "boys away" is heard as "bodies away"; check the true peak of the finished file (`alimiter=limit=0.8` before publishing).
- **Still weak, improve next:** two people of the same build are told apart only by colour; bushes too green and round; ML captions of 3 lines cover robes and baskets; birds close to the camera look like paper.

Setup for a fresh session: `pip install kokoro-onnx soundfile librosa scipy scikit-image sherpa-onnx --break-system-packages` (librosa is needed for the Malayalam voice).

### D. Find the bugs before Adhil does ("there are still soooo many bugs in it")
1. `PREVIEW=1 python3 engine/build.py work/en` (voice + timeline), then `python3 engine/shotsheet.py work/en`; same for ml. Open EVERY page at full size and write a bug list. Fix, repeat until the list is empty.
2. `python3 engine/asr.py work/en/vo.wav`: a word it mishears is a word viewers mishear ("But Allah did" came out as "but all I did" -> "But Allah saw it"). The Malayalam voice cannot be checked this way; say so to Adhil.
3. `python3 engine/render2.py work/en`, repeated in the foreground until `wrote` (~20 min a reel); then ml. Then sound.py, then `shotsheet.py work/en final` once more, plus length and loudness.
- Look for: hands, sleeves or cloth passing through bowls, robes or headwear; hands not matching the skin; feet or blobs sticking out; people cut off at the edges or hidden by posts, palms or heads; the camera outside or inside a wall (room: x within +-3.1, z up to 7.5); an action that misses its object (knocking next to the door); white glare; food left where it should be gone; a face hidden by the hook text; the wrong picture for the words; blur that is not a whip pan.
- Known and not yet solved: the jagged edge where an open cloak meets the robe on a seated person (dress main seated characters without a cloak, or fix `FG.cloak`).

## 0B. Earlier version of this format (Adhil, 2026-12-24, second message: "future reels, follow this exact style and direction"): background and the world.js toolbox; §0 wins where they differ
He sent a reference reel (the story of Umar and Uwais al-Qarni). Our version of that look is `"engine": "world"`. (`toon3d` from earlier the same day is retired.) Sources, grading, translations and publishing (§1, §2, §5, §5b, §6) are unchanged. Follow the reference's STYLE and direction; never copy its characters, logo, script or shots.

**What the style is**
- A sunlit, richly textured miniature world: warm sand, cracked mud walls, stone, thatch, lush date palms, grass, mountains, deep blue sky with white clouds, long shadows. Golden evening and starry night for changes of mood.
- Chunky figures in pleated robes with a dark ink outline. Crowds. Everyday props that belong to the story.
- **The camera never rests:** high flights that swoop down to one person, slow pushes, orbits, looking down into things, close-ups of a hand or an object, and a blurred whip pan (`trans`) between places. **A new picture every 2-3 seconds.**
- The picture always shows exactly what the sentence says, at the moment it is said.
- Told as a story: a hook that makes people ask "why?", then who / where / what happened, a turning point, the hadith or verse itself, and what it means for the viewer today.

**Adhil's decisions for it (2026-12-24)**
- **Companions may be shown as robed figures whose face is only light** (`kind: 'glow'`). This replaces "companions only as light". The Prophet ﷺ and ALL prophets are still never shown as a figure in any form: show the listeners from behind, the place, or the path.
- **Everyone else is faceless** (blank head, any headwear). Women modest, `kind: 'veil'`, blank face.
- **Animals:** allowed when the story needs them, no eyes or mouth (dog, sheep, camel, birds are ready).
- **Captions: our usual ones**, not the reference's one-word captions.
- **Length 45-90 s depending on the story**: as short as it can be while keeping full context. EN about 110-200 words.
- No music. Voices as below.

**Voices**
- English: `"voice": {"engine": "kokoro", "name": "af_heart", "rate": 0.92}` (free, local; `pip install kokoro-onnx soundfile`; the model downloads itself from GitHub releases). Write "peace be upon him", never "sallallahu alaihi wasallam"; captions use the sign via `cap`. Easy words, sentences under ~15 words, English instead of Arabic terms (ablution, supplication). New names go in KOKORO_PRON.
- A dua or dhikr in Arabic: `{{Arabic with harakat}}` in the `say` line + a `cap` (spoken by ar-XA-Chirp3-HD-Aoede). Qur'an is never recited by any voice.
- Malayalam: `"voice": {"name": "ml-IN-Chirp3-HD-Orus", "rate": 1.05}`; leave the salawat out of `say`, keep the sign in `cap`.
- The narration is one uninterrupted track. Never cut or re-space it.

**Script fields** as §3, plus `"engine": "world"`, `"story": "<slug>"`, `"voice"`, `"card_hold": false`, a `"bg"` scene id (10+) on every line, `"end_bg"`, `"tail": 5.0`, optional quiet effects `"sfx": [{"bg": 11, "k": "steps", "from": 0.3, "every": 0.6}, {"bg": 14, "k": "thud", "from": 1.2}]` (steps, thud, rumble, whoosh). Example: `pilots/2026-12-24-thirsty-{en,ml}.json`.

**Story file** `engine/stories/<slug>.js`, shared by EN and ML so everything is timed from `ts`/`dur`: read `_world_template.js` (contract, framing numbers) and `thirsty.js` (a full story). In `engine/world.js`:
- Land: `S.ground({height, shade, holes})`, `path`, `S.mountains`, `S.palms`, `S.grass(S.patch())`, `S.rocks`, `S.water`.
- Buildings and props: `S.house` (mud / brick / sandstone / rubble), `S.wall`, `S.tent`, `S.canopy` (early mosque in Madinah), `S.well`, `S.kaaba`, `S.jar`, `S.basket`, `S.sack`, `S.rug`, `S.staff`, `S.fire`, `S.torch`, `box(w,h,d,texture)`.
- People and animals: `person`, `pose` (arms by hand target: HANDS), `crowd(gather(n, x, z))`, `camel`, `dog`, `birds`, `model('sheep' | 'handopen' | 'handcup' | 'handgrip' | 'shoe')`.
- Camera and light: `fly(ts, keyframes)`, `light('day' | 'golden' | 'dusk' | 'night', azimuth)`, `interior()` + `lamp()`.
- New sculpted props: add an SDF to `engine/makemesh.py` (needs scikit-image) and re-run it; new materials: `engine/maketex.py`. Add at least one new prop, set or shot type per reel and keep reusable ones in world.js.

**Build**
```
PREVIEW=1 python3 engine/build.py work/en         # makes the voice + timeline (same for work/ml)
python3 engine/preview.py work/en 1,3,6,8,...     # a still every ~2.5 s -> prev_sheet.jpg; LOOK at it, fix, repeat
bash engine/go.sh work/en work/ml                 # foreground, Bash timeout 600000; repeat until ALL DONE (about 500 frames per reel per pass)
```
Publish `work/en/en_sfx.mp4` and `work/ml/ml_sfx.mp4`.
**The props must not contradict the story, and odd details need a reason (Adhil, 2026-12-24: "why would he go inside the well? thats not how wells work"):** the well had been drawn with a rope and beam, so climbing in made no sense. For each scene ask what a viewer who has never heard the story would find strange, check it in a second narration or commentary, then draw it so it makes sense and say the reason in one short line if a source gives it (he held the shoe in his mouth because he needed both hands to climb: Ibn Hajar, Fath al-Bari). Never invent a reason.

**Check before rendering, in both languages:** every `bg` id shows its own scene and matches the words being spoken; nobody cropped or hidden behind a palm; no stretched textures, floating or sinking objects; heads clear of captions; `OFF-FRAME` empty except where someone deliberately walks into the shot; no page errors. After rendering, look at a contact sheet of the finished MP4 and check its length and sound level.

## 1. Content rules (non-negotiable)
- **No faces, no animals, no depictions of prophets/companions.** Faceless adults, light-faced companions and eyeless animals are allowed only as §0 describes; prophets never.
- **No music, no instruments.** Voice, very quiet effects and the soft voice-like hum of §0 C.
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

**Every day, note what to improve (Adhil, 2026-12-28: "everyday note them as well").** After the final QA and before the last commit, every run:
1. Adds `"review"` to today's post in `log.json`: `{"worked": [...], "weak": [...], "fixed_today": [...]}`, from really looking at the finished reels, plus anything Adhil said.
2. Updates the "Still weak, improve next" list in §0: remove what is solved (and write how), add what is new. Keep it short, most important first.
3. Fixes at least one item from that list in the next reel, and says in the closing message which one was fixed and what is still weak.

## 7. Cartoon style: decisions and lessons (background only; §0 has the current rules)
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
