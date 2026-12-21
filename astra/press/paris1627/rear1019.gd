extends RefCounted
## Only the previously unbuilt side behind the start terrace (+Z).
## Use the existing period masonry, roof palette and verified bridge mesh,
## without replacing city bedding, water, sky, lighting, or shot timings.
const BRIDGE=preload("res://press/paris_river1627.gd")

static func connect_rear(city:Node3D)->void:
 var rng:=RandomNumberGenerator.new()
 rng.seed=1934
 var lots:Array=[
  [-19.,10.,14.,11.,.16,3],[-13.,22.,14.,13.,-.19,3],[2.,21.,13.,13.,.11,3],
  [-31.,24.,16.,15.,-.08,3],[-42.,17.,15.,15.,.26,3],[14.,22.,13.,12.,.11,3],
  [-7.,39.,23.,16.,-.18,4],[-28.,42.,17.,14.,.24,3],[-48.,36.,17.,19.,.17,3],
  [16.,44.,21.,16.,.23,4],[44.,21.,14.,16.,-.13,3],[51.,39.,18.,15.,-.23,3],
  [61.,53.,19.,19.,.29,3],[-40.,63.,24.,17.,-.14,4],[-16.,62.,22.,21.,.12,4],
  [3.,68.,19.,18.,.21,3],[27.,72.,23.,20.,-.18,4],[76.,71.,24.,20.,.25,4],
  [54.,90.,24.,18.,.15,4],[5.,94.,26.,24.,-.15,4],[-20.,93.,24.,17.,.19,4],
  [-69.,61.,25.,19.,-.21,4],[-57.,89.,25.,22.,.19,4],[-93.,83.,26.,24.,.25,4],
  [89.,97.,32.,26.,.18,5],[25.,112.,29.,24.,-.12,4],[-30.,116.,31.,24.,.13,5]]
 for j in lots.size():
  var lot:Array=lots[j]
  var pivot:=Vector3(lot[0],0.,lot[1])
  var w:float=lot[2]
  var d:float=lot[3]
  var zrot:float=lot[4]
  var n:int=lot[5]
  for side in [-1,1]:
   for i in n:
    var rel:float=(i+.5)/n-.5
    var p:=pivot+Vector3(w*rel,0,side*(d*.5-2.8)).rotated(Vector3.UP,zrot)
    if p.z<8.5 or (absf(p.x)<9.7 and p.z<14.2):continue
    if absf(p.x-city.bank(p.z))<13.7:continue
    p.y=-1.60+1.12*sin(j*2.7+i*.89)+rng.randf_range(-.55,.65)
    var close:=p.z<34. and absf(p.x)<38.
    city.building(p,w/n*rng.randf_range(.85,.96),rng.randf_range(4.7,5.8),zrot+(PI if side<0 else 0.),close,81+5*j+i+side)
 # Quiet roofs sit on actual continuation of two bank lanes, not a terrace-sized sheet.
 for q in [[-11.,14.,5.8,5.3],[-17.,16.8,5.8,6.2],[11.,13.4,5.2,5.6],[16.4,15.2,5.2,5.2]]:
  city.building(Vector3(q[0],-1.42,q[1]),q[2],q[3],.09,true,int(q[0])+115)
 for q in [[-8.8,15.9],[8.8,15.7],[-12.6,22.07],[10.9,22.3],[-20.8,34.4],[8.3,36.7],[44.8,32.2],[50.7,60.9],[-6.3,62.2]]:
  city.place_tree(Vector3(q[0],-7.58,q[1]),rng.randf_range(.60,.82))
 # At z=31 the built water ends. A single bridge and its far embankment
 # hide that boundary from the trailing and downward sightlines.
 var end_z:=30.45
 var end_x:float=city.bank(end_z)
 BRIDGE.build(city,Vector3(end_x,-7.26,end_z-.88),.17,29.3,6.35).name="RetourSurLaSeine"
 for direction in [-1,1]:
  city.box3(Vector3(end_x+direction*15.3,-6.72,31.9),Vector3(8.5,1.26,8.5),"quay",Color("aa9b90"),.10)
