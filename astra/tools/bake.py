"""Offline compilation. Run after build.py. Only generated .bin streams are used by Godot."""
import numpy as np, json,subprocess,ctypes as ct,os,struct,tempfile
from pathlib import Path
from math import *
src=Path(__file__).resolve().parent
os.chdir(src.parent)
tmp=tempfile.TemporaryDirectory()
lib=tmp.name+'/bake.so'
subprocess.check_call(['g++','-std=c++17','-O3','-ffast-math','-fPIC','-shared','-fopenmp','-I'+os.getenv('EMBREE_INCLUDE','/usr/include'),str(src/'light.cpp'),'-l:libembree4.so.4','-o',lib])
paint=ct.CDLL(lib).paint
paint.restype=None
paint.argtypes=[ct.c_void_p,ct.c_int,ct.c_void_p,ct.c_int,ct.c_void_p,ct.c_void_p,ct.c_int,ct.c_void_p]
# Direction to sun, key, skylight, ground bounce, surface swatches (sRGB).
schemes=[
 ((.32,1,-.28),(1.24,.94,.6),(.37,.45,.75),(.26,.12,.17),'f9e3bb c2a293 747196 252140 498cff f06737 357b96 4cccc0 ffe6ac'),
 ((.82,.48,-.32),(1.3,.92,.6),(.56,.50,.73),(.36,.15,.13),'fce4b5 cc9272 806886 38223b 4676ee ce3829 427887 37b497 fbe6a2'),
 ((.84,.41,.36),(.31,.41,.88),(.21,.29,.61),(.105,.075,.21),'d7ccae a3999f 58627e 282339 4195ff db4024 32717c 3ec892 fbe798'),
 ((0,1,0),(0,0,0),(.29,.36,.53),(.12,.06,.12),'cececb ac907a 656383 252237 4877eb 9e273a 257087 43b6a4 ffe4a9'),
 ((.96,.29,-.29),(1.55,.86,.46),(.57,.48,.79),(.36,.13,.24),'ffdcab cc9f89 78668d 352b51 5863ed e68433 235073 5bc0ac f4cd98'),
 ((-.3,.64,-.9),(1.33,.79,.45),(.4,.58,.77),(.23,.18,.17),'f5cf95 b48259 476670 242644 5478fb d47742 438895 56b6b0 fde2a2')]
# Each cup of light has a physical luminous inlay or lantern in the model.
lamps=[
 [(-27,10.8,1,8),(-20,8,-11,7),(-14,6,-6,6),(-4,14,-26,11),(18,11,-16,11),(25,5,8,8),(-4,1.4,15,7),(-13,.4,24,7),(-30.7,11.76,16,4),(-25.6,12.3,16,5)],
 [(0,9,6,8),(0,9,-4,8),(16,5,11,8)],
 [(6,3.6,13,8),(6,2.92,8.55,5),(-4,6,-3,6),(3,11,4,7),(6,3.1,1,5)],
 [(0,5.94,10,6),(-1,4.52,3.8,6),(-4,3.32,-3,6),(-3,2.4,-10,5.5),(4,1.55,-15,6),(12,1.5,-14,6),(17,1.58,-9,5),(11,.4,2,5),(23,.4,2,5)],
 [(-3,4,3,7),(2,9,-4,7),(3,14,3,8),(-4,18,0,9),(9,19.5,0,5)],
 [(0,6.6,15,6),(-3,5,5,7),(-4,3,-3,7),(9,5,-.5,6),(18,3,5,6)]]
fill=[
 [(0,8.5,0,1.6,.81,.26,20),(0,2,0,.2,1.22,1.45,12),(-22,12,10,.44,.55,.93,10),(-1,17,-22,.32,.6,1.1,14),(-29,10.8,15.79,.31,1.0,1.75,4),(-29,10.55,11.5,.18,.51,1.78,5),(-29,11,18,.44,.28,.13,7)],
 [(6,9,0,1,.6,.4,15),(12,5,13,.4,.58,1.05,9)],
 [(0,13,0,.17,.72,1.6,19),(10,15,-6,.56,.64,1.15,11),(6,1.5,5,.08,1.2,1.95,9),(4.3,2.3,10,1.9,.77,.21,4),(7.7,2.3,15.4,2.3,.92,.22,4),(25,14,-4,2.4,.88,.32,12),(28,15,-3,2.45,1.27,.46,16),(23,23,-7,1.41,.66,.25,10)],
 [(17,1,9,.48,1.1,2.25,18),(17,3,-6,.35,.4,.8,10),(10,1,6,.22,1,1.25,10)],
 [(0,18,0,1.15,.5,.24,16),(0,6,0,.3,.6,1,13),(22,22,0,1,.5,.16,18)],
 [(7,1,-1,.21,.94,1.25,15),(14,6,-10,1.2,.72,.44,12)]]
def color(s):return np.array(list(bytes.fromhex(s)),float)/255
def block(q,k):
 return [[k,*np.ravel([q[i] for i in t])] for t in [(0,1,2),(2,3,0)]]
def ornate(i):
 out=[]
 for x,y,z,r in lamps[i]:
  # Cable, crown, and six metal ribs. In open streets a transverse wire ties into the facades.
  ceiling=[[14,13,7.5,23,19,14,4,7,14.32,14.32],[14,14,13],[5.4,4.34,17,18,17],[8,7,5,4,3,4,5,6,6],[23,23,23,23,21],[9,9,5,6,10]][i][lamps[i].index((x,y,z,r))]
  ceiling=max(y+.62,ceiling)
  for axis in (0,2):
   def a(t,h):
    v=[x,h,z];v[axis]+=t;return v
   out+=block([a(-.018,y+.28),a(.018,y+.28),a(.018,ceiling),a(-.018,ceiling)],3)
   if (i==5 and z!=-.5 or i==1 and x!=0 or i==0 and z in [24,-26,-11]) and axis==0:
    out+=block([a(-10,ceiling),a(10,ceiling),a(10,ceiling+.038),a(-10,ceiling+.038)],3)
  for j in range(6):
   out+=block([(x+.14*cos(u),y+v,z+.14*sin(u)) for u,v in [(j*pi/3-.08,-.2),(j*pi/3+.08,-.2),(j*pi/3+.08,.16),(j*pi/3-.08,.16)]],3)
  rows=[(-.34,0),(-.19,.135),(.16,.135),(.24,.22),(.39,0)]
  for j,((h,a),(H,b)) in enumerate(zip(rows,rows[1:])):
   for t in range(6):
    out+=block([(x+m*cos(u*pi/3),y+v,z+m*sin(u*pi/3)) for u,m,v in [(t,a,h),(t+1,a,h),(t+1,b,H),(t,b,H)]],9 if j==1 else 3)
 if i==4:
  for row in range(-6,13):
   for j in range(-8,9):
    x,z=row*7,j*7
    if abs(x)<10 and abs(z)<10:continue
    for s in (-1,1):
     for k in [-2,0,2]:
      for y in [0,1.94]:
       if (row*17+j*31+k+int(y)*5+s)%5<2:
        out+=block([(x+s*3.265,y+dy,z+k+dz) for dy,dz in [(0,-.36),(0,.36),(1.25,.36),(1.25,-.36)]],9)
 return np.array(out,'f')
def subdivide(g,id):
 # Repeated longest edge bisection. No real-time tessellation.
 chunks=[]
 for i in range(11):
  p=g[:,1:].reshape(-1,3,3);mid=p.mean(axis=1)
  dist=np.linalg.norm(mid[:,[0,2]],axis=1)
  cap=np.where(dist>35,10.,np.where(mid[:,1]<-4,6.,np.where(mid[:,1]>24,6.,[2.25,2.1,2,1.02,2.25,1.85][id])))
  length=((p-np.roll(p,-1,1))**2).sum(axis=2)
  area=np.linalg.norm(np.cross(p[:,1]-p[:,0],p[:,2]-p[:,0]),axis=1)*.5
  floor=(np.ptp(p[:,:,1],axis=1)<1.25)
  cap=np.where(floor,cap,np.maximum(cap*1.35,2.5))
  # Narrow faces and the unseen undersides use the source triangles.
  f=(length.max(axis=1)>cap**2)&((g[:,0]<9)|(g[:,0]==15)|(g[:,0]==16))&(area>.19*cap**2)&(mid[:,1]>-4)
  chunks.append(g[~f])
  if not f.any():break
  q=p[f];idx=(length[f].argmax(axis=1)[:,None]+np.arange(3))%3
  a,b,c=q[np.arange(len(q))[:,None],idx].transpose(1,0,2)
  h=(a+b)*.5;k=g[f,:1]
  g=np.vstack((np.hstack((k,a,h,c)),np.hstack((k,h,b,c))))
 else:chunks.append(g)
 return np.ascontiguousarray(np.vstack(chunks),'f')
def load(g):return np.array(g[0]+g[1],'f').reshape(-1,10)
world=json.loads(Path('terrain.json').read_text())
(Path('light')).mkdir(exist_ok=True)
for id,w in enumerate(world):
 if os.getenv("QUICK") and id!=0:continue
 base=load(w[0]);extra=ornate(id)
 # The face of the clock and the cinema screen are self-lit.
 p=base[:,1:].reshape(-1,3,3).mean(1)
 if id==3:base[(abs(p[:,2]-9.7)<.13)&(base[:,0]==0)&(p[:,0]>10),0]=10
 if id==4:base[(abs(p[:,0]+6.8)<.015)&(base[:,0]==0)&(abs(p[:,2])<4),0]=9
 if id==0:base[(abs(p[:,0])<4)&(abs(p[:,2])<4)&(p[:,1]>4.9)&(base[:,0]==5),0]=9
 geom=[np.vstack((base,extra)),load(w[8]),load(w[9])]
 spans=[subdivide(g,id) if len(g) else g for g in geom]
 mesh=np.ascontiguousarray(np.vstack(spans),'f')
 batches=[]
 for old in [0,1]:
  ray=np.ascontiguousarray(np.vstack([base,geom[1+old]]),'f')
  direct,key,amb,bnc,palette=schemes[id]
  if old:
   key=np.array(key)*[.56,.84,1.18];amb=np.array(amb)*[.82,.92,1.28];direct=(-direct[0],direct[1],-direct[2])
  params=np.array([direct,key,amb,bnc]+[color(c) for c in (palette+' ffda74 94afdc 98fcff 446a65 8c4a2c d79446 b12e2d 3c2526 f6cc8c 155150 77330f 243375 b08447 fc4221 ffd18a').split()],'f')
  lights=[(x,y,z,1.78,.93,.32,r) for x,y,z,r in lamps[id]]+fill[id]
  if old:lights+=[(*a,.04,.56,.67,6) for a in w[1]['revision']]
  lights=np.array(lights,'f')
  pixels=np.empty((len(mesh),3,8),'u1')
  paint(ray.ctypes.data,len(ray),mesh.ctypes.data,len(mesh),params.ctypes.data,lights.ctypes.data,len(lights),pixels.ctypes.data)
  batches.append(pixels)
 print(id,[len(x) for x in spans],flush=True)
 with open('light/%s.bin'%id,'wb') as out:
  at=0
  for s in spans:
   # Spatial cells are submitted independently for frustum rejection.
   cells=np.floor(s[:,1:].reshape(-1,3,3).mean(1)/[18,22,18]).astype(int)
   keys=cells@np.array([10000,100,1])
   if len(s)<4500:keys[:]=0
   groups=np.unique(keys)
   out.write(struct.pack('<I',len(groups)))
   for key in groups:
    sel=np.where(keys==key)[0]+at
    out.write(struct.pack('<I',3*len(sel)))
    out.write(mesh[sel,1:].tobytes())
    p=mesh[sel,1:].reshape(-1,3,3)
    normal=np.abs(np.cross(p[:,1]-p[:,0],p[:,2]-p[:,0]))
    axis=normal.argmax(1)
    k=mesh[sel,0].astype(int)
    tile=np.where(axis==1,0,1)
    tile=np.where(k==2,2,tile)
    tile=np.where((k==3)|(k==4)|(k==7)|(k==8),3,tile)
    tile=np.where(k>=9,4,tile)
    tile=np.where((k==13)|(k==16),6,tile)
    tile=np.where(k==15,7,tile)
    tile=np.where(k==14,3,tile)
    if id==3:tile=np.where((axis!=1)&(k<=2),2,tile)
    if id==4:tile=np.where((k==3)&(axis==1),5,tile)
    # Tile ID and projection axis only. Coordinates come from the local vertex.
    out.write(np.repeat(np.stack([axis,tile,np.where((k==9)|(k==10),255,0),np.full_like(k,255)],1).astype('u1'),3,axis=0).tobytes())
    for data in batches:
     for start in [0,4]:out.write(data[sel,:,start:start+4].tobytes())
   at+=len(s)

Path('light/lamps.json').write_text(json.dumps(lamps))

# Ship each active collision group as an independent stream, separate from the visual partitions.
for i,w in enumerate(world):
 with open('light/%s.colbin'%i,'wb') as out:
  for key in (0,8,9):
   col=np.array(w[key][1],'f').reshape(-1,10)[:,1:]
   out.write(struct.pack('<I',len(col)*3))
   out.write(col.tobytes())
   w[key]=None
Path('light/routes.json').write_text(json.dumps(world,separators=(',',':')))
