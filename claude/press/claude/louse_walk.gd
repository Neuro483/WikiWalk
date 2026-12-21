extends RefCounted
## Дорожка вши по улице: разбег из тумана, взгляд в объектив, обход, укус.
## Всё считается от времени фильма, поэтому перемотка всегда даёт ту же позу.
const KEYS=[ # t, x, z, yaw (0 = мордой к зрителю)
 [27.15,1.46,-62.0,.06],[29.6,.95,-46.4,-.10],[31.35,.16,-33.3,.04],[32.3,.0,-32.05,.10],[33.6,-.02,-32.0,.34],
 [34.9,.10,-32.15,1.02],[36.1,.62,-32.95,2.30],[37.5,.34,-34.35,3.30],[38.9,-.42,-35.75,3.62],[40.2,-.66,-37.0,4.10],
 [41.4,-.38,-37.72,5.20],[42.5,.02,-37.62,6.05],[43.7,.10,-37.42,6.30],[46.4,.06,-37.36,6.24],
 [47.15,.02,-37.40,7.25],[47.95,.10,-37.50,9.25],[48.5,.11,-37.52,9.40],[49.6,.11,-37.52,9.42]]
const DT:=.04
static var track:PackedFloat32Array=[]

static func _hermite(a:float,b:float,c:float,d:float,ta:float,tb:float,tc:float,td:float,t:float)->float:
 var h:=tc-tb
 var u:=clampf((t-tb)/h,0.,1.)
 var m0:=(c-a)/(tc-ta)*h
 var m1:=(d-b)/(td-tb)*h
 return (2.*u*u*u-3.*u*u+1.)*b+(u*u*u-2.*u*u+u)*m0+(-2.*u*u*u+3.*u*u)*c+(u*u*u-u*u)*m1

static func at(t:float)->Vector3: # x, z, yaw
 var n:=KEYS.size()
 var i:=0
 while i<n-2 and t>=float(KEYS[i+1][0]):i+=1
 var a:Array=KEYS[maxi(0,i-1)]
 var b:Array=KEYS[i]
 var c:Array=KEYS[i+1]
 var d:Array=KEYS[mini(n-1,i+2)]
 var out:=Vector3()
 for k in 3:out[k]=_hermite(a[k+1],b[k+1],c[k+1],d[k+1],a[0]-(.001 if i==0 else 0.),b[0],c[0],d[0]+(.001 if i==n-2 else 0.),t)
 return out

static func walked(t:float)->float: # пройдено, м; поворот на месте тоже требует шагов
 if track.is_empty():
  var sum:=0.
  var last:=at(KEYS[0][0])
  track.append(0.)
  var steps:=int((float(KEYS[-1][0])-float(KEYS[0][0]))/DT)+2
  for i in range(1,steps):
   var now:=at(float(KEYS[0][0])+i*DT)
   var d:=Vector2(now.x-last.x,now.y-last.y).length()+absf(now.z-last.z)*.62
   sum+=minf(d,1.72*DT) # на разбеге лапы не успевают чаще
   track.append(sum)
   last=now
 var f:=clampf((t-float(KEYS[0][0]))/DT,0.,float(track.size()-1))
 var i:=mini(int(f),track.size()-2)
 return lerpf(track[i],track[i+1],f-i)

static func feeding(t:float)->float:
 return smoothstep(43.9,44.5,t)*(1.-smoothstep(46.5,46.8,t))+smoothstep(47.9,48.15,t)*(1.-smoothstep(48.95,49.2,t))

static func place(bug:Node3D,scan:MeshInstance3D,t:float)->void:
 var p:=at(t)
 var eat:=feeding(t)
 var trot:=1.-smoothstep(31.6,32.3,t)
 bug.position=Vector3(p.x,.004+.012*absf(sin(t*13.))*trot,p.y)
 bug.rotation=Vector3(.022*sin(t*2.2)+.045*eat*sin(t*5.7),p.z,.016*sin(t*3.1))
 # Любопытство: сначала изучает объектив, потом мостовую.
 var look:=smoothstep(32.0,32.8,t)*(1.-smoothstep(34.2,35.0,t))
 var nod:=-.20*look*(.6+.4*sin(t*2.6))+.07*sin(t*2.3)*(1.-look)
 nod+=eat*(.16+.15*sin(t*11.4)*smoothstep(-.4,.5,sin(t*2.05)))
 var twist:=.22*look*sin(t*1.9)+.20*eat*sin(t*1.35)+.10*sin(t*.9)*(1.-look)
 scan.pose(t,walked(t)/2.45,nod,twist,maxf(eat,.35*look))

static func mouth_at(t:float)->Vector3:
 var p:=at(t)
 return Vector3(p.x,0.,p.y)+Vector3(sin(p.z),0.,cos(p.z))*1.30
