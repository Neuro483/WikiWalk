extends Node3D
## Ground the return in the actual stone louse from the opening, not another fake page.
const Surface=preload("res://art/surface914/surfaces.gd")
const TILE=Vector3(6.11,.029,-10.98)
var actor:Node3D
var scan_body:MeshInstance3D
var meal:Node3D
var head:Node3D
var lamp:OmniLight3D
var legs:Array[Node3D]=[]
var leg_pose:Array[Vector3]=[]
var chip:MeshInstance3D
var blue:StandardMaterial3D
var stone:StandardMaterial3D
var edge:StandardMaterial3D

func mat(tint:String,kind:String)->StandardMaterial3D:
 var m=StandardMaterial3D.new()
 m.albedo_color=Color(tint)
 m.roughness=.92
 Surface.apply(m,kind,.92,true)
 return m

func slab(p:Vector3,s:Vector3,m:Material,kind:String="")->MeshInstance3D:
 var shape=BoxMesh.new()
 shape.size=s
 var n=MeshInstance3D.new()
 n.name=kind if not kind.is_empty() else "Paver"
 n.mesh=shape
 n.material_override=m
 add_child(n)
 n.position=p
 return n

func fragment(points:PackedVector2Array,y0:float,y1:float,m:Material)->MeshInstance3D:
 var poly=Geometry2D.triangulate_polygon(points)
 var st=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 for j in range(0,poly.size(),3):
  for k in [0,1,2]:
   var p:=points[poly[j+k]]
   st.set_uv(p)
   st.add_vertex(Vector3(p.x,y1,p.y))
 for j in points.size():
  var a:=points[j]
  var b:=points[(j+1)%points.size()]
  for p in [Vector3(a.x,y1,a.y),Vector3(b.x,y1,b.y),Vector3(a.x,y0,a.y),Vector3(b.x,y1,b.y),Vector3(b.x,y0,b.y),Vector3(a.x,y0,a.y)]:
   st.set_uv(Vector2(p.x+p.z,p.y*2.))
   st.add_vertex(p)
 st.generate_normals()
 var n=MeshInstance3D.new()
 var slab_material=m.duplicate() as StandardMaterial3D
 slab_material.cull_mode=BaseMaterial3D.CULL_DISABLED
 n.mesh=st.commit()
 n.material_override=slab_material
 add_child(n)
 n.position=TILE
 return n

func prepare(w:Node3D,opening_louse:Node3D,opening_head:Node3D,opening_stone:Node3D,connected:bool=false):
 name="Return915"
 w.add_child(self)
 stone=mat("879593" if connected else "998192","stone")
 blue=mat("516482","stone")
 edge=mat("6f5c69","stone")
 var mortar=mat("555757" if connected else "50404a","stone")
 # Continue the pond path's direction and cadence. Real paving, no stage markers.
 for x in (range(3,10) if not connected else []):
  for j in [-1,0,1]:
   if x==6 and j==0:continue
   slab(Vector3(x,.027,-10.98+.66*j+(0.10 if x%2==0 else .0)),Vector3(.96,.051,.62),[stone,blue,edge][(x+3*j)%3]).rotation.y=.023*sin(x*3+j)
 if not connected:slab(TILE+Vector3.ZERO,Vector3(.97,.046,.64),mortar)
 fragment(PackedVector2Array([Vector2(-.49,-.31),Vector2(.44,-.31),Vector2(.43,-.058),Vector2(.24,-.084),Vector2(.284,.035),Vector2(.117,.168),Vector2(.158,.31),Vector2(-.49,.31)]),.003 if connected else .024,.044 if connected else .084,stone)
 chip=fragment(PackedVector2Array([Vector2(.45,-.04),Vector2(.495,.313),Vector2(.185,.313),Vector2(.14,.17),Vector2(.309,.046),Vector2(.272,-.064)]),.002 if connected else .022,.036 if connected else .066,stone)
 for i in (4 if connected else 6):
  var grit=slab(TILE+Vector3(.16+i*.042,.035 if connected else .07,.092+i*.018),Vector3(.028+i*.004,.024,.021+i*.004),blue,"Grit")
  grit.rotation.y=.4*i
 if not connected:
  # A mossy arch and the same rough masonry as the first alley point out of the scene.
  var decor=w.get_node("Decor")
  decor.cast("stone_archway",Vector3(9.30,.02,-10.97),2.72,-PI/2)
  decor.cast("vine_corner",Vector3(9.21,1.19,-12.20),1.46,-PI/2)
  for i in 4:
   slab(Vector3(7.85-i*.67,.084,-11.99),Vector3(.58,.14,.49),edge).rotation.y=.12*sin(i*7)
   slab(Vector3(8.00-i*.66,.077,-9.98),Vector3(.62,.13,.43),edge).rotation.y=.18*cos(i*3)
  for j in 3:
   var p=Vector3(9.59,.18+j*.31,-12.68+(j%2)*.10)
   slab(p,Vector3(.46,.29,1.13),edge).rotation.y=-.09*j
  for j in 2:
   slab(Vector3(9.58,.18+j*.31,-9.41+(j%2)*.10),Vector3(.46,.29,.88),edge).rotation.y=.05*j
  w.env.ambient_light_color=Color("aaa7c3")
  w.env.ambient_light_energy=.42
  w.env.fog_light_color=Color("afa0ac")
  w.env.fog_density=.028
  w.sun.light_color=Color("ffc697")
 var glint:=pool(TILE+Vector3(-.44,1.02,.52),"ffbd7d",.59 if connected else 1.58,2.1 if connected else 3.8)
 lamp=pool(TILE+Vector3(.106,.48,-.64),"a5c5ce",.36 if connected else .55,1.56 if connected else 2.1)
 actor=opening_louse.duplicate()
 add_child(actor)
 actor.name="RecognizableStoneLouse"
 actor.scale=Vector3.ONE*.80
 actor.get_child(opening_stone.get_index()).hide()
 head=actor.get_child(opening_head.get_index())
 for i in range(head.get_index()+1,actor.get_child_count()):
  actor.get_child(i).hide()
 for j in 7:
  for k in [3,4,5,6]:
   var leg=actor.get_child(j*7+k) as Node3D
   legs.append(leg)
   leg_pose.append(leg.rotation)
 scan_body=load("res://press/claude/stone_louse.gd").dress(actor,"path",opening_head.get_index())
 # The loose board read as wood. The animal now eats the paving it stands on.
 for n in get_children():
  if n is MeshInstance3D:n.hide()
 meal=load("res://press/claude/bite.gd").new()
 add_child(meal)
 meal.setup(.34,Color("93a7a4"),Color("7f8f98"),30,4.)
 meal.position=Vector3(6.66,.047 if connected else .056,-10.86)

func pool(p:Vector3,color:String,energy:float,radius:float)->OmniLight3D:
 var l:=OmniLight3D.new()
 add_child(l)
 l.position=p
 l.light_color=Color(color)
 l.light_energy=energy
 l.omni_range=radius
 return l

func sample(film:Node,t:float,connected:bool=false,place_camera:bool=true):
 var approach=smoothstep(957.60,959.87,t)
 var kneel=smoothstep(958.24,960.03,t)
 var depart=smoothstep(965.05,966.97,t)
 var rise=smoothstep(966.07,968.86,t)
 var run=smoothstep(965.03,968.33,t)
 var pause=smoothstep(959.56,960.31,t)*(1.-smoothstep(964.55,965.13,t))
 var scan=Vector3(5.88+.39*smoothstep(958.61,960.01,t)+2.19*run,.17,-11.02-.27*sin(run*PI))
 actor.visible=not connected or (t>=955.82 and t<971.58)
 actor.position=scan+Vector3(0,-.055+.004*absf(sin(t*22.)),0)
 if connected:
  var ingress:=smoothstep(955.82,957.75,t)
  actor.position.x+=1.17*(1.-ingress)
  actor.position.z+=.34*(1.-ingress)-2.46*smoothstep(967.71,971.62,t)
  actor.position.x+=1.02*smoothstep(968.33,971.62,t)
  actor.position.y-=.068
 actor.position.z+=.15*(1.-smoothstep(958.68,960.12,t))
 actor.rotation=Vector3(0,PI/2-.44*pause+.14*sin(run*PI),.053*pause)
 head.rotation.x=.21*pause-.072*sin(t*12.)*(1.-pause)
 for i in legs.size():
  var phase:=t*16. if not connected else (actor.position.x*36. + actor.position.z*18.)
  var f=sin(phase+i*.72)*(1.-pause)
  legs[i].rotation=leg_pose[i]+Vector3(.14*f,.025*f,.11*f)
 if scan_body!=null:
  var walked:float=(actor.position.x+.55*actor.position.z)/actor.scale.x
  scan_body.pose(t,walked,.16*pause+.12*pause*sin(t*11.)*smoothstep(961.,961.6,t)-.03*sin(t*3.),.10*sin(t*1.3),maxf(.3,pause))
 if meal!=null:meal.sample(t,smoothstep(960.1,964.7,t),.34,960.2,964.7)
 chip.position=TILE+Vector3(.027,.007+.009*pause,.096+.062*smoothstep(964.44,964.82,t))
 chip.rotation.y=-.075-.19*smoothstep(964.44,964.82,t)
 lamp.position.x=scan.x
 if not place_camera:return
 var start=Vector3(3.12,1.628,-11.38)
 var near=Vector3(4.76,.81,-10.23)
 var from=start.lerp(Vector3(3.82,1.47,-11.31),approach).lerp(near,kneel)
 from=from.lerp(Vector3(5.03,1.20,-10.77),depart).lerp(Vector3(3.139,1.628,-11.5818),rise)
 if connected:from=from.lerp(Vector3(5.045,1.616,-12.015),rise)
 var aim=Vector3(6.04,1.73,-10.92).lerp(TILE+Vector3(.18,.161,.05),kneel)
 aim=aim.lerp(scan+Vector3(.52,.06,0),depart).lerp(Vector3(6.10,1.73,-11.05),rise)
 if connected:aim=aim.lerp(Vector3(9.876,1.891,-10.51),rise)
 film.frame(from,aim,lerpf(68.,47.,kneel*(1.-rise)),-.009*sin(PI*kneel))
