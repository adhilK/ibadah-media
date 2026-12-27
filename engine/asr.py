"""What does the voice actually say? python3 engine/asr.py work/en/vo.wav  -> English transcript with times. Read it: any word it mishears, viewers may mishear too: reword it.
Needs: pip install sherpa-onnx librosa; the model (~600 MB) downloads itself once from GitHub releases."""
import sys,glob,subprocess,numpy as np,sherpa_onnx
import os
D=os.path.expanduser('~/.cache/whisper_sm'); N='sherpa-onnx-whisper-small.en'
if not glob.glob(D+'/*/*tokens.txt'): os.makedirs(D,exist_ok=True); subprocess.run(f'curl -sL https://github.com/k2-fsa/sherpa-onnx/releases/download/asr-models/{N}.tar.bz2 | tar xj -C {D}',shell=True,check=True)
d=glob.glob(D+'/*')[0]; g=lambda p:[f for f in glob.glob(d+'/*'+p) if 'int8' in f][0]
r=sherpa_onnx.OfflineRecognizer.from_whisper(encoder=g('encoder*.onnx'),decoder=g('decoder*.onnx'),tokens=glob.glob(d+'/*tokens.txt')[0],num_threads=2)
a=np.frombuffer(subprocess.run(['ffmpeg','-v','error','-i',sys.argv[1],'-ac','1','-ar','16000','-f','f32le','-'],capture_output=True).stdout,np.float32)
import librosa
iv=librosa.effects.split(a,top_db=float(sys.argv[2]) if len(sys.argv)>2 else 22,frame_length=1600,hop_length=400)
c=[];s,e=iv[0]
for x,y in iv[1:]:
    if (y-s)/16000>14: c.append((s,e)); s=x
    e=y
c.append((s,e))
for s,e in c:
    st=r.create_stream(); st.accept_waveform(16000,a[max(0,s-1600):e+3200]); r.decode_stream(st); print(round(s/16000,1),round(e/16000,1),st.result.text)
