import sherpa_onnx, numpy as np, json, sys, subprocess, re
src, out = sys.argv[1], sys.argv[2]
d='stt/sherpa-onnx-whisper-small/'
rec=sherpa_onnx.OfflineRecognizer.from_whisper(encoder=d+'small-encoder.int8.onnx',decoder=d+'small-decoder.int8.onnx',tokens=d+'small-tokens.txt',language='fr',task='transcribe',num_threads=4)
a=np.frombuffer(subprocess.run(['ffmpeg','-loglevel','error','-i',src,'-ac','1','-ar','16000','-f','s16le','-'],capture_output=True).stdout,np.int16).astype(np.float32)/32768
sr=16000; T=len(a)/sr
log=subprocess.run(['ffmpeg','-i',src,'-af','silencedetect=n=-38dB:d=0.16','-f','null','-'],capture_output=True,text=True).stderr
ss=[float(x) for x in re.findall(r'silence_start: ([\d.]+)',log)]; se=[float(x) for x in re.findall(r'silence_end: ([\d.]+)',log)]
# speech segments = gaps between silences
segs=[]; cur=0.0
for s,e in zip(ss,se):
    if s-cur>0.15: segs.append([cur,s])
    cur=e
if T-cur>0.15: segs.append([cur,T])
# merge to <= 7s chunks
m=[]
for s,e in segs:
    if m and e-m[-1][0]<6.5 and s-m[-1][1]<0.25: m[-1][1]=e
    else: m.append([s,e])
res=[]
for s,e in m:
    st=rec.create_stream(); st.accept_waveform(sr,np.concatenate([np.zeros(1600,np.float32),a[int(s*sr):int(e*sr)],np.zeros(4800,np.float32)])); rec.decode_stream(st)
    res.append({'s':round(s,3),'e':round(e,3),'t':st.result.text.strip()}); print(res[-1],flush=True)
json.dump(res,open(out,'w'),ensure_ascii=False,indent=0)
