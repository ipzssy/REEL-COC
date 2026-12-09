import numpy as np, wave, sys
SR=44100; DUR=float(sys.argv[1]); bpm=72; beat=60/bpm
out=np.zeros(int(SR*(DUR+4)))
def note(f,t,d,amp,kind='piano'):
    n=int(SR*d); tt=np.arange(n)/SR
    if kind=='piano':
        w=sum(np.sin(2*np.pi*f*h*tt)*(.6**(h-1)) for h in range(1,6))*np.exp(-tt*(2.2+f/600))
        w*=np.minimum(1,tt/0.005)
    else:
        w=sum(np.sin(2*np.pi*f*(1+dt)*tt) for dt in (-.003,0,.003))/3*np.minimum(1,tt/1.2)*np.minimum(1,(d-tt)/1.2)
    i=int(SR*t); seg=out[i:i+n]; seg+=w[:len(seg)]*amp
mid=lambda m:440*2**((m-69)/12)
A=[57,60,64];F=[53,57,60];C=[48,52,55];G=[55,59,62];Em=[52,55,59]
sad=[A,F,C,G]; hope=[F,G,C,A]
bar=4*beat; t=0; k=0
switch=DUR*0.62
while t<DUR:
    prog=hope if t>switch else sad; ch=prog[k%4]
    for b in range(8):
        m=ch[[0,1,2,1,2,0,1,2][b]]+12+(12 if b==4 else 0)
        note(mid(m),t+b*beat/2,1.6,.10 if t>switch else .085)
    note(mid(ch[0]-12),t,bar,.06,'pad'); note(mid(ch[1]),t,bar,.03,'pad')
    if t>switch: note(mid(ch[2]+24),t+2*beat,1.2,.05)
    t+=bar; k+=1
# reverb
ir_n=int(SR*2.2); ir=np.random.RandomState(1).randn(ir_n)*np.exp(-np.arange(ir_n)/SR*3.0)*.02
from numpy.fft import rfft,irfft
L=len(out)+ir_n; nf=1<<(L-1).bit_length()
wet=irfft(rfft(out,nf)*rfft(ir,nf),nf)[:len(out)]
y=out*.8+wet*.6; y=y[:int(SR*DUR)]
fade=int(SR*2.5); y[-fade:]*=np.linspace(1,0,fade); y[:int(SR*1)]*=np.linspace(0,1,int(SR*1))
y=y/np.abs(y).max()*.5
w=wave.open('music.wav','wb'); w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes((y*32767).astype(np.int16).tobytes()); w.close()
