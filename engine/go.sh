#!/bin/bash
# Render both reels in parallel, resumable: `bash engine/go.sh work/en work/ml` (Bash timeout 600000). Repeat the same
# command until it prints ALL DONE (about 5 passes for two 50-second reels). Preview first: a PREVIEW run of build.py makes the audio.
# Finished files: work/<x>/<x>_sfx.mp4 (voice + subtle effects) -> that is the one to publish.
cd "$(dirname "$0")/.."
todo() { local d=$1 n=$(basename $1); [ -f $d/$n.mp4 ] && [ $d/$n.mp4 -nt $d/script.json ] && [ ! -d $d/frames ] && return 1; return 0; }
for d in "$@"; do if todo $d; then mkdir -p $d/frames; RESUME=1 timeout 570 python3 engine/build.py $d > $d/render.log 2>&1 & fi; done; wait
ok=1; for d in "$@"; do n=$(basename $d); if todo $d; then ok=0; echo "$n: $(ls $d/frames | wc -l) of $(python3 -c "import json;print(int(json.load(open('$d/timeline.json'))['duration']*30))") frames"; else
  [ $d/${n}_sfx.mp4 -nt $d/$n.mp4 ] || python3 engine/sfx.py $d; fi; grep -hE "PAGE ERROR|QA:|Traceback|Error" $d/render.log; done
[ $ok = 1 ] && echo "ALL DONE"; exit 0
