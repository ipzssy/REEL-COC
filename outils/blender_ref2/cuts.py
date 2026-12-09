import numpy as np, subprocess, sys, json
src,out=sys.argv[1],sys.argv[2]; thr=float(sys.argv[3]) if len(sys.argv)>3 else 30
W,H=72,128
raw=subprocess.run(['ffmpeg','-loglevel','error','-i',src,'-vf',f'scale={W}:{H},format=gray','-f','rawvideo','-'],capture_output=True).stdout
f=np.frombuffer(raw,np.uint8).reshape(-1,H,W).astype(np.float32)
# ignore caption band
mask=np.ones((H,W),bool); mask[int(.66*H):int(.77*H)]=False
d=np.array([0]+[np.abs(f[i]-f[i-1])[mask].mean() for i in range(1,len(f))])
cuts=[0]
for i in range(1,len(d)):
    loc=d[max(0,i-3):i+4]
    if d[i]>thr*0+max(8,2.5*np.median(d[max(0,i-15):i+15])) and d[i]==loc.max() and i-cuts[-1]>=4: cuts.append(i)
cuts.append(len(f)-1)
json.dump(cuts,open(out,'w')); print(len(cuts))
