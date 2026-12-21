"""Six looping 64 by 64 luminance patterns. Each has a 16-entry ramp."""
from pathlib import Path
import numpy as np
rng=np.random.default_rng(1999)
y,x=np.indices((64,64))
grain=rng.normal(0,.026,x.shape)
def stone(w,h,stagger,seam):
 u=(x+y//h*stagger)%w;v=y%h
 b=rng.uniform(.91,1.05,(64//h,64//w))[y//h,(x+y//h*stagger)//w%(64//w)]
 b+=np.where((u==1)|(v==1),.072,0)
 b-=np.where((u==0)|(v==0),seam,0)
 return b+grain
paver=stone(32,32,0,.26)
u=np.abs((x+16)%32-16);v=np.abs((y+16)%32-16)
paver[u+v<=4]=.57
paver[u+v==5]=1.06
paver[u+v<=2]=.87
brick=stone(32,16,16,.21)
ashlar=stone(16,8,8,.27)
metal=stone(32,64,0,.18)
metal[(x%32==3)|(x%32==28)]-=.09
metal[((x%32-5)**2+(y%32-6)**2)<3]=.71
slate=stone(16,16,8,.24)
slate+=y%16*.007-.064
tiles=np.stack([paver,brick,ashlar,metal,1+x*0,slate])
Path(__file__).resolve().parents[1].joinpath('light/tiles.bin').write_bytes(np.clip(np.round((tiles-.35)*20),0,15).astype('u1').tobytes())
# Woodcut grain and a woven runner. Perimeter and diamonds use the same thread.
wood=.74+.07*np.sin(3*x+np.cos((y+x*.4)*.098)*1.6)+grain*1.7+.08*np.sin(x*.5)
wood[:,::16]=.44
rug=.73+.065*np.cos(y*np.pi)+grain
f=np.minimum(x,63-x)
rug[f<1]=.39
rug[(f==2)|(f==6)|(f==9)]=1.08
rug[(f==4)&(y%4<2)]=.99
a=np.abs(x-31.5);b=np.abs(y-31.5)
rug[(abs(a+b*.67-18)<.9)|(abs(a+b*.67-13)<.8)]=1.1
rug[(a+b*.45<7)]=.46
rug[(a<1.5)&(b<9)]=1.05
rug[(a+b<4)]=1.1
with open(Path(__file__).resolve().parents[1]/'light/tiles.bin','ab') as out:
 out.write(np.clip(np.round((np.stack([wood,rug])-.35)*20),0,15).astype('u1').tobytes())
# Periodic cloud map, calculated once, not per frame.
n=256
a=np.fft.fftfreq(n)
freq=np.hypot(a[:,None],a[None,:])
cloud=np.fft.ifft2(np.fft.fft2(rng.normal(size=(n,n)))/np.maximum(freq,.014)**1.46).real
cloud=(cloud-cloud.mean())/cloud.std()
Path(__file__).resolve().parents[1].joinpath('light/clouds.bin').write_bytes(np.clip(125+cloud*51,0,255).astype('u1').tobytes())
