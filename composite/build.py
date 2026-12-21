"""Rebuild the untextured terrain from centre lines. Python 3 + numpy."""
from pathlib import Path
import numpy as np, math, json, random
from math import sin,cos,pi
random.seed(9)
R=random.uniform
V=lambda *args:np.array(args,float)
Y=V(0,1,0)
geo=[[],[]]
routes={}
def face(a,b,c,k=0,solid=True):
 normal=np.cross(c-a,b-a)
 if normal[1]<0 and abs(normal[1])>.55*np.linalg.norm(normal): b,c=c,b
 if np.linalg.norm(normal)>.00001:
  geo[int(solid)].append([k,*np.round(np.concatenate([a,b,c]),4).tolist()])
def quad(a,b,c,d,k=0,s=True):
 face(a,b,c,k,s);face(c,d,a,k,s)
def join(a,b,k=0,s=True):
 for i in range(len(a)-1):quad(a[i],a[i+1],b[i+1],b[i],k,s)
def ring(p,r,n=16,offset=0):
 return [p+V(cos(t),0,sin(t))*r for t in (2*pi*i/n+offset for i in range(n+1))]
def lathe(p,profile,k=0,n=16,s=True):
 rows=[ring(p+Y*y,r,n) for y,r in profile]
 for a,b in zip(rows,rows[1:]):join(a,b,k,s)
def rock(x,z,h,r,base=-15,k=2,n=9,s=True):
 a=R(0,6);f=[R(.77,1.21) for i in range(n)];f.append(f[0])
 rows=[]
 distant=x*x+z*z>1400
 tilt=sin(a)*r*.64 if distant else 0
 for y,m in ([(base,1.5),(h-r*1.6,1.13),(h-r*.43,.87),(h,.54),(h+r*.18,0)] if distant else [(base,1.5),(h-3,1.04),(h-.43,.94),(h,.7),(h+.12,0)]):
  rows.append([V(x+tilt*m,y+v[0]*tilt/r,z)+v*f[i] for i,v in enumerate(ring(V(0,0,0),r*m,n,a))])
 for a,b in zip(rows,rows[1:]):join(a,b,k,s)
def axis(d):
 d=d.copy();d[1]=0;return d/np.linalg.norm(d)
def cross(d):return V(-d[2],0,d[0])
def slab(a,b,w,h,k=1,s=True):
 r=cross(axis(b-a))*w/2
 def section(p):return [p-r,p+r,p+r-h*Y,p-r-h*Y,p-r]
 u,v=section(a),section(b);join(u,v,k,s);quad(*u[:4],k,s);quad(*v[:4],k,s)
def gate(a,b,r,high,k=1):
 d=axis(b-a);u=cross(d)
 def loop(p,rad):
  return [p-u*rad-Y*.45]+[p+u*rad*cos(t)+Y*(high+rad*sin(t)) for t in np.linspace(pi,0,13)]+[p+u*rad-Y*.45]
 A,B,C,D=loop(a,r),loop(b,r),loop(a,r+.68),loop(b,r+.68)
 join(A,B,k);join(C,D,k);join(A,C,k);join(B,D,k)
 for p,sg in [(a,-1),(b,1)]:
  for i in range(12):
   t=pi*(i+.5)/12
   def brick(angle,rad):return p+u*rad*cos(angle)+Y*(high+rad*sin(angle))+sg*d*.16
   q=[brick(t+e*pi/12,m) for e,m in [(-.48,r),(.48,r),(.48,r+.68),(-.48,r+.68)]]
   quad(*q,0,False)
def path(name,pts,k=0,bridge=False):
 P=[V(*p[:3]) for p in pts];routes[name]=[list(p) for p in P]
 prev=None
 for i,p in enumerate(P):
  l=axis(p-P[i-1]) if i else axis(P[1]-p)
  d=axis(P[i+1]-p) if i<len(P)-1 else l
  u=cross(axis(l+d));w=pts[i][3]/(u@cross(d))
  row=[p-u*w,p+u*w]
  if prev:
   join(prev,row,k)
   if name in ('west','return') and not (name=='west' and i>=4):
    for edge in (0,1):
     v,t=prev[edge],row[edge]
     slab(v+Y*1.04,t+Y*1.04,.21,1.42,2)
     slab(v+Y*1.12,t+Y*1.12,.29,.12,14)
     lathe(v,[(-.52,.23),(1.2,.23),(1.32,.16),(1.32,0)],1,8)
   for j,sg in [(0,-1),(1,1)]:
    def wall(pt,U,W):
     x=pt+sg*U*W
     if bridge:return [x,x-.32*Y,x-.36*Y-.22*sg*U,x-1.05*Y-.38*sg*U,pt-Y*1.05]
     return [x,x-.34*Y+sg*U*.12,x-.68*Y-sg*U*.21,x-2.2*Y+sg*U*R(-.4,.4),V(x[0],-14,x[2])+sg*U*1.6]
    join(wall(P[i-1],prevu,prevw),wall(p,u,w),1 if bridge else 2)
  prev,prevu,prevw=row,u,w
def steps(name,a,b,w,n,keys=False):
 path(name,[(*a,w),(*b,w)],1,True)
 d=axis(b-a);u=cross(d)
 for i in range(n):
  l=a+(b-a)*i/n;r=a+(b-a)*(i+1)/n
  top=max(l[1],r[1]);l[1]=r[1]=top
  slab(l+d*.012,r-d*.012,w*2,.34,0,False)
  if keys and i%7 in (0,1,3,4,5):
   slab(r-u*w+Y*.26,r-u*.99+Y*.26,.4,.35,3,False)
 for sg in (-1,1):
  off=u*sg*(w+.13)
  slab(a+off+Y*.36,b+off+Y*.36,.32,.88,1)
  for t in np.linspace(.05,.95,4):
   p=a+(b-a)*t+off
   lathe(p,[(-14,.65),(-1,.52),(-.55,.65),(.58,.42),(.58,0)],1,8)
# Balcony, west escarpment, bifurcation
path('west',[(-29,9,8,3.8),(-29,8,5,3.8),(-28,7,0,3.2),(-25,6.4,-6,3),(-20,6,-12,4),(-16,8,-21,3.6),(-10,11.16,-25,3.6),(-4,11,-26,4),(0,11,-26,4.2)])
for _ in range(4):R(-.4,.4)
path('burrow',[(-20,6,-12,2.6),(-16.8,6,-8.8,2.25),(-13,2.45,-5,1.9),(-11.5,2,-4,1.85),(-9.6,2.1,-4.7,1.85),(-8,4,-10,2.25),(-9.4,8,-16,2.2),(-6,11.46,-19.45,2.2),(-4,11,-26,2.2)],1)
gate(V(-16.65,5.875,-8.65),V(-13,2.833,-5),1.88,1.25,2)
for x,z,h,r in [(-20.6,-6.8,6,1.46),(-15,-12,5.1,1.41),(-19,-5,7,1.8),(-12,-10,7,1.28),(-14.5,-16,6.6,1.7),(-22,0,7,2.4),(-23,5,4,1.35),(-6,-15,6,1.9),(-4,-19,8,1.65)]:rock(x,z,h,r)
gate(V(-19,6.5,-14),V(-18.5,6.75,-15.1),2.6,2.6)
# Great book, ridged page edges, splayed covers
path('atlas',[(0,11,-26,4.2),(5,11,-26,4),(10,11,-24,3.6)])
for sg in (-1,1):
 for j in range(6):
  row=[]
  for x,h in [(0,0),(2,.75),(5,1.1),(8,.7),(10,.03)]:
   p=V(x*sg,11+.34*h-j*.18+.035,-26)
   new=[p+V(0,0,-6-j*.09),p+V(0,0,6+j*.09)]
   if row:
    join(row,new,0 if j<5 else 3,j==0)
    for t in (0,1):quad(row[t],new[t],new[t]-Y*.18,row[t]-Y*.18,1 if j<5 else 3,False)
   row=new
  slab(*row,.18,.18,1 if j<5 else 3,False)
steps('organ',V(10,11,-24),V(26,5,-8),2.85,33,True)
for i in range(23):
 p=V(10,11,-24)+V(16,-6,16)*i/22+V(3.2,0,-3.2)
 h=3+6*(.5+.5*cos(i*.72))+3*sin(i*.27)
 lathe(p,[(-23,.47),(.3,.48),(.45,.55),(.78,.55),(.85,.45),(h,.45),(h+.12,.55),(h+.37,.55),(h+.37,.34),(h-.3,.34),(h-.3,0)],1,10)
path('east',[(26,5,-8,2.85),(29,4,-2,3.4),(28,3,4,4),(23,1.75,11,3.3),(17,1,13,3.3),(12,.6,10,3),(6,0,4,2.6),(4,0,3,2.7)])
# Court and cistern
O=V(0,0,0)
lathe(O,[(-14,10),(-1,7.8),(-.25,8.35),(0,8.25),(0,0)],0,24)
lathe(O,[(0,2.9),(.26,2.9),(.36,2.54),(.75,2.68),(.84,2.86),(.98,2.86),(.98,2.4),(.35,2.4),(.35,0)],1,20)
lathe(O,[(.35,.96),(1,1),(1.6,.47),(2.2,1.8),(2.4,1.82),(2.4,.45),(3.3,.28),(3.6,.96),(3.76,1),(3.76,.3),(4.25,.25),(4.6,0)],0,14)
for i in range(10):
 a=(i+.5)*pi/5;p=V(cos(a),0,sin(a))*7.7
 if i in (0,2,4):continue
 lathe(p,[(0,.55),(.25,.55),(.52,.38),(2.9,.28),(3.14,.46),(3.33,.46),(3.33,0)],1,8)
steps('return',V(-6,0,3),V(-18,9,10.36),1.65,46)
path('spillway',[(-1,0,5,2.35),(-1.8,0,9,2.45),(-4,-1.45,16,2.45),(-8,-2,21,2.4),(-13,-2,24,3.2),(-18,-2,24,4)])
gate(V(-4,-1.45,16),V(-8,-2,21),2.14,1.2)
for x,z,h,r in [(-2,19,4,2),(-9,16,3,1.85),(-9,13,2,2),(-18,19.5,5,1.8),(3,12,2,2.3),(6,16,4,3.8),(15,5,2.5,3),(20,4,3,4),(18,-5,5,4),(9,-14,5,3.8),(5,-16,8,3),(0,-15,6,2.6)]:rock(x,z,h,r)
for z in [21.95,26.05]:slab(V(-15,2.9,z),V(-15.55,2.9,z),.46,5,3)
slab(V(-15,3.25,24),V(-15.55,3.25,24),4.6,.48,3)
# recesses in the basin, buttresses below the western road
for i in range(14):
 t=i*pi/7
 rock(11.9*cos(t),11.9*sin(t),R(-6,-3.6),R(2,3.8),-17,2,7,False)
lathe(O,[(-10,54),(-10,0)],3,40,False)
# Each chapter has local coordinates, its own sight lines and thresholds.
worlds=[]
from contextlib import contextmanager
recent=[[],[]]
@contextmanager
def stage(dest):
 global geo
 before=geo;geo=dest
 try:yield
 finally:geo=before

def revision(i):
 old=[[],[]]
 if i==0: pts=[(7.7,11.69,-15),(10.1,11.6,-14),(13,10,-13),(16,8.94,-14),(18,8.1,-16)]
 if i==1: pts=[(1,6.06,4),(4.45,6.07,4),(7,5.2,7.8),(9,4.2,11),(13.7,3.01,12)]
 if i==3: pts=[(-4,.61,-4.7),(-1,.61,-4.7),(3,-.25,-2.4),(6,-1.7,3),(8.2,-2.94,6.35),(12,-2.94,6.35),(16,-2.94,6.35)]
 if i==5: pts=[(-2.2,.73,-6.5),(.9,.76,-5.85),(3.2,.52,-3.6),(6.1,2.27,-1.4),(9,2.27,-.6)]
 if i in (2,4):
  road=routes['loft' if i==2 else 'tower']
  a,b=(12,28) if i==2 else (12,29)
  A,B=V(*road[a]),V(*road[b])
  pts=[A+.12*Y,A*.69*V(1,0,1)+Y*(A[1]+.14),B*.69*V(1,0,1)+Y*(B[1]+.14),B+.12*Y]
 if i==4:
  pts.insert(2,V(.25,5.91,-.22))
 q=[V(*v) for v in pts]
 w=[1.28,1.34,1.04,1.54,1.1,1.22][i]
 with stage(old):
  if i==3:
   # The vault stays in place. Only the east jamb opens at the junction.
   a,b=V(-4,1,-1),V(-4,0,-10)
   def vault(p,r):
    return [p-X*r-Y*.45]+[p+X*r*cos(t)+Y*(1.24+r*sin(t)) for t in np.linspace(pi,pi/3,9)]
   for r in (1.95,2.63):join(vault(a,r),vault(b,r),2)
   for lo,hi in [(0,.18),(.66,1)]:
    gate(a+(b-a)*lo,a+(b-a)*hi,1.95,1.24,2)
  path('revision',[(*p,w) for p in q],7,True)
  for j,(a,b) in enumerate(zip(q,q[1:])):
   n=cross(axis(b-a));size=np.linalg.norm(b-a)
   if i==3 and j in [1,2,3]:
    gate(a,b,1.58,1.23,7)
   for sign in (-1,1):
    v=n*sign*(w-.08)
    slab(a+v+Y*.045,b+v+Y*.045,.115,.05,8,False)
    if j>0 and j<len(q)-2 and i!=3:
     post(a+v,.89,.075,8,False)
     post(b+v,.89,.075,8,False)
     slab(a+v+Y*.83,b+v+Y*.83,.066,.086,8,False)
   if i in (0,1,4,5):
    for t in np.arange(.18,size,.62):
     p=a+(b-a)*t/size+Y*.022
     slab(p-n*w,p+n*w,.043,.036,8,False)
   if i==4 and j in [1,2]:
    for t in [.3,.7]:
     p=a+(b-a)*t
     post(p+Y*.03+n*w,10,.045,5,False)
 return old

def finish(name,spawn,exit,light,fog,tests):
 global geo,routes,recent
 old=revision(len(worlds))
 worlds.append([geo,routes,name,spawn,exit,light,fog,tests,recent,old])
 recent=[[],[]]
 print(name,[len(g) for g in geo])
 geo=[[],[]];routes={}
def post(p,h,r=.45,k=1,s=True):
 lathe(p,[(0,r*1.35),(.22,r*1.35),(.39,r),(.5,r*.86),(h-.52,r*.77),(h-.35,r*1.16),(h,r*1.16),(h,0)],k,10,s)
def ribbon(p,u,w,h,k=4):
 a=p-Y*h
 quad(p-u*w,p+u*w,a+u*w,a-u*w,k,False)
 for sg in (-1,1):
  face(a,a+u*w*sg,a+u*w*sg-Y*w,k,False)
  q=p+u*sg*w*.7
  quad(q-u*.045,q+u*.045,q+u*.045-Y*h,q-u*.045-Y*h,0,False)
def arch(a,b,h,w=.45,k=1,solid=False):
 d=b-a;u=axis(d);n=cross(u)*w;mid=(a+b)/2;r=np.linalg.norm(d)/2
 for j in range(10):
  def pt(i):return mid+u*cos(pi*i/10)*r+Y*(h-r-.25+r*sin(pi*i/10))
  x=pt(j);y=pt(j+1)
  X=x+Y*(h-x[1]+a[1]);Z=y+Y*(h-y[1]+a[1])
  quad(x-n,x+n,y+n,y-n,2,solid)
  for s in (-1,1):quad(x+n*s,y+n*s,Z+n*s,X+n*s,k,solid)
 slab(a+h*Y,b+h*Y,w*2+.44,.23,0,solid)
def drum(p,r,n,base,h,k=1,gaps=(),solid=False):
 pts=ring(p+Y*base,r,n)
 for i,(a,b) in enumerate(zip(pts,pts[1:])):
  if i in gaps:continue
  post(a,h,.39,k,solid);arch(a,b,h,.43,k,solid)
  if (i+1)%n in gaps:post(b,h,.39,k,solid)
def wall(a,b,h,k=1,w=.48,s=True):
 slab(a+Y*h,b+Y*h,w,h,k,s)
def frame(p,u,w,h,k=4):
 n=cross(u)
 for sg in (-1,1):
  v=p+u*w*sg
  wall(v-n*.24,v+n*.24,h,k,.3)
 slab(p-u*w+Y*h,p+u*w+Y*h,.52,.32,k)
def link(p,u):
 frame(p,u,1.66,3.8)
 frame(p+cross(u)*.46,u,1.85,4.1,3)
def aisle(a,b,r,h,parts=4,k=1):
 u=cross(axis(b-a))
 for i in range(parts+1):
  p=a+(b-a)*i/parts
  for s in [-1,1]:post(p+u*r*s-Y*.4,h+.4,.39,k)
  arch(p-u*r,p+u*r,h,.3,k)
 slab(a+Y*(h+.22),b+Y*(h+.22),2*r+1,.32,2)
X=V(1,0,0);Z=V(0,0,1)
for j in range(5):drum(O,37,32,-4+j*9,9,2 if j%2 else 1,[2,3,14,22,23,24] if j>1 else [])
for i in range(32):
 a=i*pi/16
 p=V(cos(a),0,sin(a));u=cross(p)
 if i%4==0:ribbon(p*35+Y*29,u,1.55,14)
 if i%5:
  wall(p*41-u*4,p*41+u*4,32+i%4*5,3,1,False)
 for j in range(3):
  q=p*39+Y*(6+j*9)
  for m in range(7):
   v=q+u*(m-3)*.95
   wall(v-u*.42,v+u*.42,3+(m+i)%3,2 if m%3 else 1,.8,False)
# An open meridian globe crowns the fountain. The empty centre frames the stairs.
def hoop(p,u,v,r,width,k):
 def at(t,d):return p+(u*cos(t)+v*sin(t))*d
 for a,b in zip(np.linspace(0,2*pi,41),np.linspace(0,2*pi,41)[1:]):
  quad(at(a,r),at(b,r),at(b,r-width),at(a,r-width),k,False)
lathe(O,[(4,.26),(5,.29),(5.4,.74),(5.56,.74),(5.56,0)],4,12,False)
for i in range(5):hoop(Y*8.6,X*cos(i*pi/5)+Z*sin(i*pi/5),Y,3.2,.108,4)
for h in [-1.6,0,1.6]:hoop(Y*(8.6+h),X,Z,(3.2**2-h*h)**.5,.15,4)
hoop(Y*8.6,axis(V(1,0,1)),V(-.5,.707,.5),3.7,.3,5)
lathe(Y*8.6,[(-1,0),(-.54,.6),(0,.75),(.54,.6),(1,0)],5,10,False)
# skyline above the well
for y in [12,19,26]:drum(O,12.6,14,y,7,1,[3,4,8,9,10] if y>12 else [])
for i in range(14):
 p=ring(O,12.6,14)[i]
 if i in (0,1,2,3,7,8,12,13):
  post(p-Y*12,24,.82,2)
  if i%2==0:ribbon(p*.92+Y*18,cross(axis(p)),.91,10)
for i in (1,5,11,13):
 p=ring(O,1,14)[i]
 aisle(p*12.6+Y*19,p*37+Y*19,1.7,4.6,4)
 slab(p*12.6+Y*19,p*37+Y*19,4.4,.85,1)
# The outer arcade covers only sections of the walk.
aisle(V(-28.5,7.8,3.4),V(-25,6.4,-6),2.95,5.7,3)
aisle(V(28,3,4),V(23,1.75,11),2.55,5,2)
aisle(V(23,1.75,11),V(17,1,13),2.35,5,2)
for i in [3,12,20]:
 p=V(10,11,-24)+V(16,-6,16)*i/22
 u=axis(V(1,0,-1))
 post(p-u*3-Y*14,22,.55)
 arch(p-u*3,p+u*4.5,8,.35)
 ribbon(p-u*2.7+Y*7.9,u,.65,4)
# Mezzanine over the atrium
path('loggia',[(0,11.1,-22,1.55),(0,11.45,-16,1.55),(3.5,12,-12.1,1.5),(7.7,11.6,-15,1.6),(8,11.27,-22,1.5)],0,True)
for x in [-1.52,1.52,6.4,9.3]:
 slab(V(x,12.1,-20),V(x,12.4,-15.6),.16,.94,1)
# The study and landing share a continuous foundation.
slab(V(-26,9,8),V(-26,9,20.5),14,1.6,0)
wall(V(-33,9,20.3),V(-19,9,20.3),5.6,16)
wall(V(-32.8,9,8),V(-32.8,9,20.45),5.6,16)
wall(V(-32.8,9,11.8),V(-31,9,11.8),5.6,16)
wall(V(-27,9,11.8),V(-23.2,9,11.8),5.6,16)
arch(V(-31,9,11.8),V(-27,9,11.8),5.6,.31,13,True)
for x in [-31,-27]:post(V(x,9,12.12),3.7,.26,14)
slab(V(-28.2,14.86,11.35),V(-28.2,14.86,20.45),9.75,.4,16)
for z in [12,16,20]:slab(V(-32.9,14.6,z),V(-23.45,14.6,z),.4,.51,13)
wall(V(-23.55,9,11.8),V(-23.55,9,20.35),1.09,13)
for z in [12,16,20]:post(V(-23.55,9,z),5.6,.36,13)
for z in [14,18]:arch(V(-23.55,9,z-2),V(-23.55,9,z+2),5.6,.32,13,True)
for a,b in [((-25.2,8),(-19,8)),((-19,8),(-19,8.8)),((-19,13.3),(-19,20.4))]:
 v=V(a[0],9,a[1]);t=V(b[0],9,b[1])
 slab(v+Y*1.05,t+Y*1.05,.27,1.12,2)
 slab(v+Y*1.14,t+Y*1.14,.37,.11,14)
D=axis(V(-12,0,7.36));U=cross(D);B=V(-18,9,10.36)
A=B+D*2.7
slab(A,B,3.30,.42,0)
for sig in [-1,1]:
 a=B+U*sig*1.76
 b=a+D*2.7
 slab(a+Y*1.12,b+Y*1.12,.28,1.52,2)
 slab(b+Y*1.12,V(-19,10.12,11.04-sig*2.19),.28,1.24,2)
# Bookshelves and drawer unit
for bay in range(3):
 z=12.38+bay*2.52
 wall(V(-32.27,9,z),V(-32.27,9,z+2.52),.92,13,.83)
 for t in (z,z+2.52):wall(V(-32.31,9,t-.065),V(-32.31,9,t+.065),4.7,13,.8)
 for j in range(6):
  y=9.96+.77*j
  slab(V(-32.22,y,z),V(-32.22,y,z+2.52),.92,.1,13)
  if j==5:continue
  for i in range(12):
   h=.35+.26*abs(sin(i*47+bay+j*3))
   t=z+.1+i*.192
   wall(V(-32.22,y,t),V(-32.22,y,t+.176),h,[14,15,4,13,18,19,3][(i+j+3*bay)%7],.51,False)
   slab(V(-31.953,y+h-.09,t),V(-31.953,y+h-.09,t+.176),.028,.027,14,False)
for j in range(2):
 for x in [-30.22,-27.78]:
  post(V(x,9,14.64+j*.98),.88,.123,13)
slab(V(-30.54,9.91,15.12),V(-27.46,9.91,15.12),1.46,.17,13)
slab(V(-30.52,9.78,15.12),V(-27.48,9.78,15.12),1.48,.06,14)
slab(V(-29,9.013,19.7),V(-29,9.013,8.1),2,.024,15,False)
# Beige CRT shell assembled from bevelled rectangular sections.
def crt_ring(z,x,y,b):
 return [V(-29+u,10.715+v,z) for u,v in [(-x+b,-y),(x-b,-y),(x,-y+b),(x,y-b),(x-b,y),(-x+b,y),(-x,y-b),(-x,-y+b),(-x+b,-y)]]
last=None
for z,x,y,b,k in [(14.29,.49,.38,.07,1),(14.79,.925,.683,.072,0),(15.39,.925,.683,.072,0),(15.44,.876,.648,.073,0),(15.44,.798,.576,.035,0),(15.405,.78,.56,.035,3)]:
 row=crt_ring(z,x,y,b)
 if last is not None:join(last,row,k)
 else:quad(row[0],row[1],row[4],row[5],1)
 last=row
slab(V(-29.73,10.05,14.95),V(-28.27,10.05,14.95),.89,.14,1)
slab(V(-29.86,9.97,15.63),V(-28.34,9.97,15.63),.36,.06,0)
for i in range(14):
 for j in range(4):
  x=-29.79+i*.103
  slab(V(x,10.007,15.51+j*.079),V(x+.09,10.007,15.51+j*.079),.068,.038,1,False)
for i in range(1):lathe(V(-28.05,9.91,15.66),[(0,.111),(.062,.103),(.096,.05),(.096,0)],0,8,False)
for z in [14.2,17.7]:
 wall(V(-23.7,9,z),V(-23.7,9,z+.13),5.56,13,.18)
for i in range(5):slab(V(-26,9.99+i*.09,19.34),V(-25.22,9.99+i*.09,19.34),.6,.085,[15,14,4][i%3],False)
wall(V(-26.1,9,19.33),V(-25.11,9,19.33),.91,13,.79)
# Showcase on the inside of the west walk
slab(V(-26.38,8.04,-.42),V(-26.23,8.04,-1.69),1.05,1.65,13)
# Old route starts here, at the room threshold
routes['foyer']=[[-29,9,18.55],[-26.53,9,17],[-26.4,9,13.43],[-29,9,12.86],[-29,9,10],[-29,9,8]]
routes['stairs']=[[-29,9,10],[-22,9,11],[-19.8,9,11.46],[-18,9,10.36],[-6,0,3]]
routes['start']=[[-29,9,10],[-29,9,8],[-29,8,5],[-28,7,0],[-25,6.4,-6],[-20,6,-12]]
routes['court']=[[4,0,3],[0,0,5],[-6,0,3]]
link(V(-16,-2,24),Z)
frame(V(-2,0,9),X,2.1,4,4)
for s in [-1,1]:
 post(V(-2+s*2.35,-4,9),8.6,.24,1)
 ribbon(V(-2+s*2.35,4.55,9),X,.38,1.7)
# fins recalling turned leaves on the north edge of the atlas
for i in range(5):
 x=-6+i*2.7
 a=V(x,11,-31.8)
 b=a+X*.75+Y*(5+sin(i*1.3)*2)
 q=a+X*2.55
 quad(a,q,b+X*1.6,b,0,True)
 face(b,b+X*1.6,b+X*1.58+Y*1.62,1,True)
finish('Архив',[-29,9.06,18.55,0,.025],[-16,-2,24],'d5deed',.013,[['foyer'],['stairs'],['start','burrow'],['court'],['west','atlas','organ','east'],['loggia'],['return'],['spillway']])
# Contact sheet : a high gallery opens onto a descending country mail road.
path('gallery',[(0,6,10,4),(0,6,0,4),(0,6,-10,4),(4,5,-16,4),(13,3,-18,3),(20,1,-14,3),(24,0,-7,3),(24,0,3,4),(19,1,10,3),(11,3,13,3)])
aisle(V(0,6,10),V(0,6,-10),3.7,8,5)
for s in [-1,1]:
 for i in range(5):
  p=V(3.47*s,6,8-4*i)
  if i%2==0 or s<0:
   wall(p-Z*2,p+Z*2,8,2,.22)
   frame(p-X*.2*s+Y*.68,Z,1.18,3,0)
   wall(p-X*.21*s-Z,p-X*.21*s+Z,3.42,3,.1,False)
for i in range(8):
 t=i/8;p=V(19,1,-13)*(1-t)+V(22,0,3)*t
 p[0]=16.9+5*sin(t*pi/2)
 lathe(p,[(-10,.12),(1.2,.12)],1,8)
 gate(p+Y*1.13,p+Y*1.13+X*.91,.31,.32,3)
 slab(p+Y*1.14,p+Y*1.14+X*.91,.7,.09,3)
 wall(p+Z*.38+Y*1.4,p+Z*.38+X*.07+Y*1.4,.66,5,.06,False)
 slab(p+Z*.38+Y*2.06,p+Z*.38+X*.39+Y*2.06,.08,.23,5,False)
for i in range(4):drum(V(11,0,1),5.4,10,-8+6*i,6,2)
lathe(V(11,16,1),[(0,6),(5,1.3),(6,0)],3,10,False)
lathe(V(-6,10,-16),[(4,1),(7,4.8),(10,5.5),(13,4.65),(15,2.6),(15.6,0)],5,16,False)
for i in range(42):
 t=i*2*pi/42
 rock(11+cos(t)*R(23,32),sin(t)*R(32,43),R(1,14),R(3.6,7),-16,2,7,False)
for x,z in [(6,-9),(13,-11),(17,-6),(12.5,6.6),(30,6),(26,14),(7,19),(28,-17)]:
 p=V(x,-8,z);post(p,15,.45,3)
 lathe(p,[(11,0),(12,2.4),(17,1.9),(22,0)],12,7)
lathe(V(11,-2,0),[(0,52),(0,0)],2,48,False)
link(V(12,2.9,12.65),Z)
# A landing mast has the same outline as the mooring on the next roof.
for t in [-1,1]:
 slab(V(-6,14,-16)+X*t*1.1,V(-5.4,6,-15)+X*t,.11,.13,3,False)
wall(V(-7,4.6,-16),V(-5,4.6,-16),1.5,1,1.7,False)
finish('Выставка и почта',[0,6.1,8,0,0],[12,3,12.65],'ffe4c1',.023,[['gallery']])
# pharmacy, pigeon loft and panorama
def helix(name,c,r,y,h,turns,start,w,n):
 pts=[]
 for i in range(n+1):
  a=start+turns*2*pi*i/n
  pts.append((c[0]+r*cos(a),y+h*min(i/(n-(7 if name=="loft" else 3)),1),c[2]+r*sin(a),w))
 path(name,pts,0,True)
 for j in range(n):
  a,b=[V(*q[:3]) for q in pts[j:j+2]]
  if j>=n-(8 if name=="loft" else 4) or j<2:continue
  for rr in (r-w,r+w):
   def rail(v):return c+(v-c)*V(rr/r,1,rr/r)+Y*.8
   shift=(rr<r and ((name=="loft" and (9<=j<15 or 25<=j<31)) or (name=="tower" and (9<=j<15 or 26<=j<32))))
   with stage(recent if shift else geo):
    slab(rail(a),rail(b),.12,.15,1)
    if j%2==0:post(rail(a)-Y*.91,.96,.092,1)
# Fitted dispensary. Inner edges x=3.46 and 8.54, continuous plinth to crown.
path('pharmacy',[(6,0,18.28,4),(6,0,9,4),(6,0,0,2)])
routes["pharmacy"][0]=[6,0,16]
wall(V(2,0,18.25),V(10,0,18.25),5.85,16,.4)
slab(V(6,5.84,18.45),V(6,5.84,7.84),8,.32,16)
slab(V(6,.014,18.05),V(6,.014,6.7),2,.02,15,False)
for z in [8,10.5,13,15.5,18]:
 slab(V(2.3,5.6,z),V(9.7,5.6,z),.31,.4,13)
 slab(V(2.3,5.21,z),V(9.7,5.21,z),.35,.058,14,False)
labels=[]
for s in [-1,1]:
 x=6+3.6*s
 def board(d,a,b,y,h,width,k=13,coll=True):
  slab(V(x-d*s,y,a),V(x-d*s,y,b),width,h,k,coll)
 wall(V(x,0,7.85),V(x,0,18.27),5.63,16,.42)
 board(.52,7.9,18.12,.93,.94,.82)
 board(.61,7.86,18.16,.18,.18,.96,16)
 board(.68,7.89,18.14,1.02,.14,.94)
 board(.68,7.9,18.14,1.045,.035,1.01,14,False)
 board(.6,7.86,18.14,4.71,.24,1.07)
 board(.64,7.86,18.14,4.78,.082,1.16,14,False)
 board(.56,7.86,18.14,5.2,.43,.88,16)
 for z in [8,10.5,13,15.5,18]:
  board(.6,z-.103,z+.103,4.65,3.62,.94)
  board(1.07,z-.055,z+.055,4.5,3.38,.04,14,False)
 for j in range(4):
  y=1.045+j*.882
  if j:
   board(.6,7.93,18.06,y,.116,.87)
   board(1.039,7.93,18.06,y-.025,.035,.024,14,False)
  for bay in range(4):
   for i in range(4):
    n=(i+bay*7+j*3+int(s))%6
    r=[.173,.135,.184,.154,.205,.146][n]
    h=[.61,.7,.54,.68,.56,.52][n]
    v=V(x-s*(.658+.055*cos(i*4+j)),y,8.43+bay*2.5+i*.545)
    lathe(v,[(0,r*.84),(.045,r),(h*.63,r),(h*.72,r*.9),(h*.8,r*.44),(h*.93,r*.44),(h*.93,r*.54),(h,r*.54),(h,0)],18+n%3,8,True)
    lathe(v,[(h,r*.38),(h+.065,r*.42),(h+.065,0)],14,8,False)
    lathe(v,[(h*.2,r+.003),(h*.53,r+.003)],21,8,False)
    labels.append([*v,r,h,s,(i+j*2+bay)%8])
 for i in range(16):
  z=8.314+i*.625
  for y in [.35,.675]:
   board(.955,z-.294,z+.294,y+.15,.288,.06)
   board(.999,z-.107,z+.107,y+.064,.112,.044,14,False)
   board(1.025,z-.075,z+.075,y+.037,.058,.014,21,False)
# Side doors have jambs, a transom, and no collision in the opening.
for z in [8.15,17.85]:
 for s in [-1,1]:
  x=6+2.22*s
  wall(V(x,0,z-.18),V(x,0,z+.18),5.45,13,1.32)
  post(V(6+1.68*s,0,z+.22),3.34,.15,14)
 arch(V(4.32,0,z),V(7.68,0,z),4.27,.19,13,True)
 wall(V(3,4.25,z),V(9,4.25,z),1.24,16,.4)
# Balustrades before the helical stair
for s in [-1,1]:
 for a,b in [(7.88,5),(5,2)]:
  def edge(z):return V(6+s*(1.9+z*.215),0,z)
  slab(edge(a)+Y*.85,edge(b)+Y*.85,.13,.85,2)
  slab(edge(a)+Y*.93,edge(b)+Y*.93,.2,.12,14)
helix('loft',O,6,0,12,-1.25,0,1.7,45)
for j in range(3):
 drum(O,9,16,j*5,5,1,[1,2,3,4]+([13,14] if j==2 else []),True)
 with stage(recent):drum(O,3.5,12,j*5,5,2,(),True)
for i in range(16):
 a=i*pi/8;v=V(cos(a),0,sin(a))
 slab(v*9+Y*15,v*2+Y*19,3.6,.28,2,False)
# Brick arches around a shaft under the elevated photograph walk.
for i in range(3):drum(V(21,0,-7),5.5,12,-6+i*5.7,5.7,2)
lathe(V(21,10.8,-7),[(0,5.6),(.6,5.9),(.6,0)],1,12)
path('photos' ,[(0,12,-6,1.7),(6,12,-6,1.7),(13,12,-8,3),(21,12,-7,3.5),(29,12,-3,3)],0,True)
for x in (13,19):
 frame(V(x,12,-8+(x-13)*.24),Z,2.4,4.6,3)
for i in range(36):
 a=pi*i/18;x=R(18,34)*cos(a);z=R(19,31)*sin(a)
 p=V(x,-8,z);h=R(5,14)
 wall(p-X*2,p+X*2,h,1,5,False)
 for s in [-1,1]:
  quad(p-X*2+Y*h+Z*2.5*s,p+X*2+Y*h+Z*2.5*s,p+X*2+Y*(h+2),p-X*2+Y*(h+2),3,False)
p=V(28,12,-3)
# Edge guards on the narrowest parts of the photograph walk
for s in [-1,1]:
 for a,b in zip(routes['photos'][1:-1],routes['photos'][2:]):
  def rail(q):
   x,y,z=q
   return V(x,y,z+s*(1.54 if x==6 else 2.63))
  v,w=rail(a),rail(b)
  for t in [0,.333,.666,1]:post(v+(w-v)*t-Y*.15,1.08,.087,14)
  slab(v+Y*.91,w+Y*.91,.12,.14,13)
  slab(v+Y*.19,w+Y*.19,.13,.38,13)
# Individually cut gores, belt, neck, braided suspension lines.
profile=[(5,1),(5.27,1.19),(6.5,2.65),(8,4.27),(9,4.87),(9.25,4.98),(11,5.21),(12.6,5.03),(14,4.32),(15.35,3.11),(16,1.94),(16.48,.75),(16.55,0)]
for i in range(16):
 def gore(y,r,t,d=0):
  a=(i+t)*pi/8
  return p+V((r+d)*cos(a),y,(r+d)*sin(a))
 for j,((h,r),(H,R2)) in enumerate(zip(profile,profile[1:])):
  def patch(t,u,k,d):
   quad(gore(h,r,t,d),gore(h,r,u,d),gore(H,R2,u,d),gore(H,R2,t,d),k,False)
  patch(0,1,14 if j in [0,4,10] else 22+i%2,0)
  patch(0,.025,13,.018)
  if j==5:face(gore(h,r,.1,.03),gore(h,r,.9,.03),gore(H,R2,.5,.036),14,False)
 if i%2==0:
  slab(gore(5.27,1.19,0),gore(9,4.87,0,.06),.04,.053,14,False)

for s in [-1,1]:
 for u in [-1,1]:
  v=p+Z*s*1.85+X*u*1
  post(v,6.4,.063,14)
  slab(v+Y*4.6,p+Y*5.3+Z*s*.64+X*u*.36,.08,.076,14,False)
for x in [13,19]:
 for s in [-1,1]:
  post(V(x,10.66,-8+(x-13)*.24+2.4*s),1.41,.23,13)

link(p,Z)
finish('Аптека, голубятня и шар',[6,.12,16,0,0],[28,12,-3],'d6edff',.018,[['pharmacy','loft','photos']])
# Limestone works and a clandestine theatre
cave=[(0,4,13),(0,3,5),(-4,1,-1),(-4,0,-10),(3,-1,-15),(12,-1,-15),(17,-1,-10)]
path('quarry',[(*p,2.3) for p in cave],2)
for i,(a,b) in enumerate(zip(cave,cave[1:])):
 a=V(*a);b=V(*b);u=cross(axis(b-a))
 with stage(recent if i==2 else geo):gate(a,b,1.95,1.24,2)
 for j in [0,.5]:
  p=a+(b-a)*j;gate(p,p+axis(b-a)*.32,1.73,1.19,1)
  for s in (-1,1):
   with stage(recent if i==2 and s==1 else geo):
    for h in range(3):slab(p+u*1.83*s+Y*(.37+h*.29),p+(b-a)*.5+u*1.83*s+Y*(.37+h*.29),.24,.21,1)
for x,z,h,r in [(-7,1,7,2.7),(1,-9,6,2.9),(11,-10,5,2.6),(0,-19,7,3.8),(-7,-14,6,3),(20,-13,7,3.2),(3,3,7,2.4)]:rock(x,z,h,r)
path('screen',[(17,-1,-10,2.3),(17,-1,-6,7),(17,-3,6,7),(17,-3,10,7)])
for s in (-1,1):
 for lo,hi in [(-10,4.7),(4.7,8),(8,11)]:
  with stage(recent if s==-1 and lo==4.7 else geo):wall(V(17+7*s,-4,lo),V(17+7*s,-4,hi),10,2)
 for i in range(6):
  p=V(17,-1-i*.28,-5+i*1.65)
  for j in range(4):
   a=p+X*(1.7+j*1.07)*s
   slab(a,a+Z*.73,.94,.52,3)
   slab(a+Y*.72,a+Y*.72+Z*.2,.94,.92,5)
slab(V(17,6,-10),V(17,6,11),14,.6,2)
for z in [-6,-1,4,9]:
 arch(V(10,-3,z),V(24,-3,z),8.6,.25,1)
wall(V(10,-3,10),V(24,-3,10),9,3)
wall(V(11,-1.7,9.7),V(23,-1.7,9.7),5,0,.12)
wall(V(10,-3,-9.6),V(14.8,-3,-9.6),9,2)
wall(V(19.2,-3,-9.6),V(24,-3,-9.6),9,2)
routes['screen'][-1]=[17,-3,8]
link(V(17,-3,8),X)
# Projector and recessed screen threshold visible from the quarry bend.
for s in [-1,1]:
 p=V(17+s*2.35,.85,-8.7)
 lathe(p,[(0,.43),(.4,.43),(.5,.27),(.9,.27),(.94,0)],5,10,False)
 post(p-Y*3,3,.18,3,False)
for i in range(5):
 a=V(4+i*1.9,-1,-15)
 slab(a-Z*1.5+Y*.05,a+Z*1.5+Y*.05,.22,.07,5,False)
finish('Катакомбы и кинотеатр',[0,4.1,12,0,-.17],[17,-3,8],'242139',.046,[['quarry','screen']])
# Tower ramps threaded around a pendulum shaft
helix('tower',O,5,0,17,1.75,pi/2,1.62,64)
for j in range(4):
 drum(O,7.23,16,j*5.7,5.7,1,[15,0] if j>=2 else [])
 for i in range(16):
  if i%4!=3 and not (j>=2 and i in (0,15)):
   a,b=ring(O,7.84,16)[i:i+2]
   wall(a+Y*5.7*j,b+Y*5.7*j,5.72,2)
lathe(O,[(0,7.8),(0,0)],3,16)
for i in [-1,1]:lathe(Z*1.5*i,[(0,.13),(24,.13)],3,8)
lathe(O,[(1,0),(2,1.8),(4,1.8),(5,0)],5,12)
lathe(O,[(22.8,7.9),(27,5),(29,0)],3,16)
# Dial mounted across the masonry drum, axial depth along X
p=V(-6.8,17,0)
def dial(r,t):return p+Y*cos(t)*r+Z*sin(t)*r
for i in range(48):
 a,b=pi*i/24,pi*(i+1)/24
 face(p,dial(4,a),dial(4,b),0,False)
 quad(dial(4,a),dial(4,b),dial(4.44,b),dial(4.44,a),3,False)
 if i%4==0:quad(*[dial(r,a+t)+X*.03 for r,t in [(3,.03),(4,.03),(4,-.03),(3,-.03)]],3,False)
for angle,r in [(-1,2.5),(.92,3.5)]:face(p+Y*.26+X*.05,p-Y*.26+X*.05,dial(r,angle)+X*.05,3,False)
path('roof',[(5,17,0,1.6),(10,17,0,2),(15,17,0,4),(22,18,3,5),(29,18,3,4)],0,True)
gate(V(7,17,0),V(11,17,0),1.52,1.6,2)
for z in [-4,5]:
 for i in range(5):
  x=12+i*3;lathe(V(x,12,z),[(0,.62),(6,.62),(6.2,.73),(6.6,.73),(6.6,0)],2,6)
for i in range(-6,13):
 for j in range(-8,9):
  x=i*7;z=j*7
  if abs(x)<10 and abs(z)<10:continue
  p=V(x,-12,z);h=R(14,24)
  wall(p-X*3.25,p+X*3.25,h,1,6.3,False)
  for s in (-1,1):
   quad(p-X*3.3+Y*h+Z*3.25*s,p+X*3.3+Y*h+Z*3.25*s,p+X*3.3+Y*(h+2.7)+Z*.95*s,p-X*3.3+Y*(h+2.7)+Z*.95*s,3,False)
   quad(p+X*3.25*s+Y*h-Z*3.25,p+X*3.25*s+Y*h+Z*3.25,p+X*3.25*s+Y*(h+2.7)+Z*.95,p+X*3.25*s+Y*(h+2.7)-Z*.95,2,False)
  slab(p-X*3.3+Y*(h+2.7),p+X*3.3+Y*(h+2.7),2,.15,3,False)
  wall(p+Y*(h+2),p+Y*(h+2)+X*.54,1.8,2,.61,False)
p=V(66,0,-19)
for z in [-1,1]:
 for x in [-1,1]:
  slab(p+V(7*x,0,7*z),p+V(1*x,20,1*z),2,3,3,False)
lathe(p,[(10,5),(11,5),(11,2),(20,2.4),(21,2.4),(21,1.2),(36,.22),(39,0)],3,8,False)
link(V(28,18,3),Z)
finish('Часы и крыша',[0,.1,5,1.57,.14],[28,18,3],'fbd7bd',.017,[['tower','roof']])
# Narrow alley to a pond
path('pond',[(0,4,19,2),(0,4,11,2.35),(-4,3,4,2.45),(-4,1,-4,2.5),(1,0,-11,3.7),(9,0,-13,3.1),(16,.4,-9,3.8),(19,1,-2,3.4),(17,1,6,4)])
for s in (-1,1):
 for a,b in zip(routes['pond'][:3],routes['pond'][1:4]):
  a=V(*a);b=V(*b);u=cross(axis(b-a))*s
  for i in range(3):
   p=a+(b-a)*i/3+u*2.7;q=p+(b-a)/3
   h=R(9,17)
   wall(p-Y*3,q-Y*3,h,1 if i%2 else 2,1)
   for j in range(3):
    v=p+(q-p)*.29+Y*(2+j*3)-u*.55
    wall(v,v+(q-p)*.49,1.64,3,.14,False)
    slab(v-Y*.1,v+(q-p)*.49-Y*.1,.49,.15,0,False)
gate(V(-4,2,0),V(-4,1,-4),2.1,2,1)
# Moon bridge to a reading pavilion on the water. Join the path twice.
path('bridge',[(16,.4,-9,1.18),(13.3,.45,-6.9,1.32),(10,2.2,-4,1.63),(9,2.2,-2,1.7),(9,2.2,1,1.7),(10,2.2,3,1.65),(12.8,1.08,4,1.38),(16,1.08,5,1.5)],0,True)
lathe(V(9,2.2,-.5),[(-8,1.82),(-.5,2.82),(-.02,2.95),(-.02,0)],1,12)
for i in range(8):
 t=pi*i/4
 if i in (1,2,6,7):continue
 with stage(recent if i==4 else geo):post(V(9,2.15,-.5)+V(cos(t),0,sin(t))*2.45,3.9,.15,4)
lathe(V(9,6,-.5),[(0,0),(0,3.35),(.29,3.35),(1.6,.6),(2.6,.06)],3,8)
lathe(V(7,-.45,-1),[(-8,12),(0,10.5),(0,0)],6,36,False)
for i in range(28):
 a=2*pi*i/28;p=V(7+cos(a)*R(18,23),-5,-1+sin(a)*R(18,23))
 if p[2]>0 and p[0]<5:continue
 h=R(9,16);post(p,h,.44,3)
 lathe(p,[(h-3,0),(h,3.9),(h+4,2.5),(h+6,0)],12,7)
p=V(20.8,1,3)
for i in [-1,1]:post(p+Z*i,.53,.12,3)
slab(p-Z*1.4+Y*.56,p+Z*1.4+Y*.56,.65,.14,1)
slab(p-Z*1.4+Y*1.12+X*.3,p+Z*1.4+Y*1.12+X*.3,.13,.45,1)
link(V(17,1,6),X)
finish('Переулок и пруд',[0,4.12,18,0,0],[17,1,6],'e1dfdc',.028,[['pond'],['bridge']])
Path(__file__).with_name('light').mkdir(exist_ok=True)
Path(__file__).with_name('light').joinpath('bottles.json').write_text(json.dumps(labels))
Path(__file__).with_name('terrain.json').write_text(json.dumps(worlds,separators=(',',':')))
