import numpy as np,subprocess,json,wave
from pathlib import Path
from scipy.ndimage import maximum_filter1d,gaussian_filter1d
import os
p=Path(__file__).resolve().parents[1]
rate=24000
v=[]
for station in json.load(open(p/'timeline.json'))['stations']:
 for f in station['clips']:
  w=wave.open(str(p/'lines'/('%d.wav'%f['id'])))
  v.append(np.frombuffer(w.readframes(w.getnframes()),'<i2'))
v=np.concatenate(v).astype('f')/32768
rms=np.sqrt(np.mean(v.reshape(-1,240)**2,axis=1))
duck=1-.54*gaussian_filter1d(maximum_filter1d(np.clip((rms-.003)*75,0,1),30,origin=5),7)
def raw(name):
 return np.frombuffer(subprocess.check_output(['ffmpeg','-loglevel','error','-i',str(Path(os.environ['WIKIWALK_SOURCES'])/name),'-ar','24000','-ac','1','-f','f32le','-']),'f')
def save(n,x):
 print(n,len(x),abs(x).max(),flush=True)
 subprocess.run(['ffmpeg','-y','-loglevel','error','-ar','24000','-ac','1','-f','f32le','-i','-','-c:a','libvorbis','-q:a','5','-f','ogg',str(p/'sound'/(n+'.stream'))],input=x.astype('f').tobytes(),check=True)
def add(a,b,src,g,start=0,fade=1.):
 x=src[start*rate:start*rate+round((b-a)*rate)].copy()
 x*=min(16,10**(g/20)/max(.0001,np.sqrt(np.mean(x*x))))
 x=np.clip(x,-.072,.072)
 n=min(int(fade*rate),len(x)//2)
 x[:n]*=np.linspace(0,1,n);x[-n:]*=np.linspace(1,0,n)
 dst[round(a*rate):round(a*rate)+len(x)]+=x
dst=np.zeros_like(v)
sea=raw('Oceanwavescrushing.ogg'); rain=raw('Summer_thunderstorm_in_the_woods.ogg'); bird=raw('Columba_palumbus_birdsong.ogg'); horse=raw('Six_Horses_Galloping_By.ogg')
for i,j in [(0,9.8),(217,231),(395,413),(552,578),(861,900),(963,990)]:add(i,j,rain,-43,20)
for i,j in [(7.6,18.3),(183,204),(536,550),(883,890),(978,1025)]:add(i,j,sea,-38 if i<20 else -45,19)
for t in [208,350,367,410,447,490,532,941,995]:add(t,t+8,bird,-40)
k=np.argmax(np.mean(horse[:len(horse)//2400*2400].reshape(-1,2400)**2,axis=1))//10
add(24.,32.,horse,-35,max(0,int(k)-6),.54)
save('air',dst*duck.repeat(240))
dst*=0
for t in [1.32,17.92,50.89,158.68,306.2,438.1,670.7,753.26,922.5,1028.6]:
 i=int(t*rate);s=v[i:i+10080]
 dst[i:i+len(s)]=(np.round(s[::5].repeat(5)*96)/96)*np.hanning(len(s))*.235
save('bits',dst)
dst*=0
arp=raw('Arpeggio_Dreamer.ogg');piano=raw('Gymnopedie_No._1..ogg');last=raw('8-bit_Music_for_GameDev_-_05._Last_Mission.opus')
for a,b,src,i in [(17.7,49,last,8),(51,77,arp,32),(88,147,piano,4),(148,184,arp,90),(187,294,piano,66),(298,355,last,61),(359,430,arp,138),(433,545,piano,18),(583,626,arp,227),(642,676,last,0),(684,736,arp,20),(741,783,piano,98),(784,826,arp,190),(836,889,piano,146),(891,955,arp,65),(966,1033,piano,23)]:
 add(a,b,src,-37 if src is piano else -39,i,1.7)
save('score',dst*duck.repeat(240))
