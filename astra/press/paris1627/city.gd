extends Node3D
## 1860s geographic study: terraces / two banks / Pont-Neuf silhouette /
## an articulated upper city, then an archival theatrical distance matte.
const SURF=preload("res://art/surface914/surfaces.gd")
const TREE=preload("res://art/CommonTree_1.gltf")
const DORMER=preload("res://art/roof_red_dormer_window.glb")
const SET="res://press/paris1627/"
const BAKED=SET+"city_meshes.res"
var fixed_meshes:=false
static var city_bank:PackedScene

static func request_bake()->void:
 if "--live-paris" in OS.get_cmdline_user_args() or city_bank or not ResourceLoader.exists(BAKED):return
 if ResourceLoader.load_threaded_get_status(BAKED)==ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
  ResourceLoader.load_threaded_request(BAKED,"PackedScene")

static func warm_bake_ready()->bool:
 return not "--live-paris" in OS.get_cmdline_user_args() and (city_bank!=null or ResourceLoader.load_threaded_get_status(BAKED)==ResourceLoader.THREAD_LOAD_LOADED)

var w
# Collect each attribute directly; SurfaceTool's per-vertex calls allocate
# temporary state and then copy it a second time on commit.
class CitySurface:
 var positions:=PackedVector3Array()
 var normals:=PackedVector3Array()
 var colors:=PackedColorArray()
 func append(a:Vector3,b:Vector3,c:Vector3,n:Vector3,tint:Color)->void:
  positions.append(a)
  positions.append(b)
  positions.append(c)
  normals.append(n)
  normals.append(n)
  normals.append(n)
  colors.append(tint)
  colors.append(tint)
  colors.append(tint)
 func build(material:Material)->ArrayMesh:
  var arrays:Array=[]
  arrays.resize(Mesh.ARRAY_MAX)
  arrays[Mesh.ARRAY_VERTEX]=positions
  arrays[Mesh.ARRAY_NORMAL]=normals
  arrays[Mesh.ARRAY_COLOR]=colors
  var mesh:=ArrayMesh.new()
  mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
  mesh.surface_set_material(0,material)
  return mesh

var surfaces={}
const CITY_SHADE=Color("66768a")
var ships:Array[Node3D]=[]
var wisps:Array[MeshInstance3D]=[]
var wisp_homes:Array[Vector3]=[]
var paris_front:StandardMaterial3D
var rear_stage1045:Node3D
var roof_break:Node3D
var normal_sign:=Vector3(-.69,.67,-.27)
var rng:=RandomNumberGenerator.new()
var roof=[Color("53657b"),Color("7e6964"),Color("626373"),Color("806b63"),Color("48586e"),Color("75716d")]
var wall=[Color("d4ad8e"),Color("bdab9c"),Color("e1bf9c"),Color("c39378"),Color("aaa7a1"),Color("d4b8a0")]
const WATER=-7.26
var local_life:Node3D
func _setup(world:Node3D):
 w=world
 w.add_child(self)
 name="ParisCity1627"
 rng.seed=1868
 if not city_bank and ResourceLoader.load_threaded_get_status(BAKED)==ResourceLoader.THREAD_LOAD_LOADED:
  city_bank=ResourceLoader.load_threaded_get(BAKED) as PackedScene
 fixed_meshes=city_bank!=null

 w.env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
 w.env.ambient_light_color=Color("a7bddc")
 w.env.ambient_light_energy=.47
 w.env.fog_light_color=Color("a8959d")
 w.env.fog_density=.00378
 w.env.fog_sky_affect=.055
 w.sun.light_color=Color("ffbd85")
 w.sun.light_energy=1.04
 w.sun.rotation_degrees=Vector3(-14.,-64.,0.)
 w.sun.shadow_enabled=true
 w.sun.directional_shadow_max_distance=111.
 w.sun.directional_shadow_split_1=.13
 w.sun.directional_shadow_split_2=.32
 w.sun.directional_shadow_split_3=.58
 w.sun.directional_shadow_blend_splits=true
 w.sun.shadow_bias=.075
 w.sun.shadow_normal_bias=.63
 if w.env.sky.sky_material is PanoramaSkyMaterial:
  w.env.sky.sky_material.panorama=preload("res://press/paris1627/sky-graded.jpg")
  w.env.sky.sky_material.energy_multiplier=.90
 local_life=preload("res://press/paris1627/life.gd").new()
 local_life.mount(self)
 water_and_quays()
 # water_and_quays owns the stone bridges. A second identical set
 # competes at exactly the same depth and doubles draw submissions.
 layout()
 depth_boroughs()
 dome(Vector3(-35.,-7.12,-67.))
 cathedral(Vector3(38.,-7.12,-102.))
 dome(Vector3(-63.,-7.12,-156.),.73)
 street_life()
 terrace_dress()
 basin_fill()
 horizon_matte()
 preload("res://press/paris1627/rear_haze1041.gd").attach(self)
 preload("res://press/paris1627/rear1019.gd").connect_rear(self)
 rear_stage1045=preload("res://press/paris1627/sphere1045.gd").new()
 rear_stage1045.setup(self)
 local_life.ready_city()
 if fixed_meshes:
  var prepared:=city_bank.instantiate()
  for mesh in prepared.get_children():
   mesh.owner=null
   prepared.remove_child(mesh)
   add_child(mesh)
   if mesh.name=="Tiles Bat Plug" and is_instance_valid(roof_break):roof_break.install(mesh)
  prepared.free()
  return
 for role in surfaces:
  var s:CitySurface=surfaces[role]
  var mat:=StandardMaterial3D.new()
  mat.vertex_color_use_as_albedo=true
  mat.cull_mode=BaseMaterial3D.CULL_DISABLED
  mat.roughness=.94
  if role=="glass":
   mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
  else:
   var name_:String={"quay":"stone","facade":"plaster","tiles":"roof","terrace":"ground","road":"stone","brick":"brick","metal":"metal","wood":"wood"}.get(role,"plaster")
   SURF.apply(mat,"roof" if role.begins_with("tiles") else name_,.58,true)
   if role=="facade" and ResourceLoader.exists(SET+"limestone.jpg"):
    mat.albedo_texture=load(SET+"limestone.jpg")
   if role.begins_with("tiles") and ResourceLoader.exists(SET+"slate.jpg"):
    mat.albedo_texture=load(SET+"slate.jpg")
  var mesh=MeshInstance3D.new()
  mesh.mesh=s.build(mat)
  mesh.name=role.capitalize()
  add_child(mesh)
  if role=="tiles_bat_plug" and is_instance_valid(roof_break):roof_break.install(mesh)
 surfaces.clear()
func face(role:String,a:Vector3,b:Vector3,c:Vector3,co:Color)->void:
 if fixed_meshes:return
 var surface:CitySurface=surfaces.get(role)
 if surface==null:
  surface=CitySurface.new()
  surfaces[role]=surface
 var n:Vector3=(b-a).cross(c-a).normalized()
 var lit:=clampf(n.dot(normal_sign),-.68,1.)
 var clr:=co.lerp(CITY_SHADE,.095+.085*maxf(0.,-lit))
 if role!="glass":clr=clr.lightened(.11*maxf(0.,lit))
 surface.append(a,c,b,n,clr)
func quad(role:String,a:Vector3,b:Vector3,c:Vector3,d:Vector3,t:Color):
 if fixed_meshes:return
 face(role,a,b,c,t)
 face(role,a,c,d,t)
func box3(p:Vector3,s:Vector3,role:String,c:Color,yaw:=0.):
 if fixed_meshes:return
 var q:Array[Vector3]=[]
 for j in [-1,1]:
  for uv in [Vector2(-1,1),Vector2(1,1),Vector2(1,-1),Vector2(-1,-1)]:
   q.append(p+Vector3(uv.x*s.x*.5,j*s.y*.5,uv.y*s.z*.5).rotated(Vector3.UP,yaw))
 for i in range(4):
  var j:=(i+1)%4
  quad(role,q[i],q[j],q[j+4],q[i+4],c)
 quad(role,q[4],q[5],q[6],q[7],c.lightened(.035))
func bank(z:float)->float:
 return 5.3+.32*(z+37.)+5.0*sin((z+37.)*.035)
func water_and_quays():
 bridges()
 var bed:=PlaneMesh.new()
 bed.size=Vector2(530,339)
 var floor_m:=MeshInstance3D.new()
 floor_m.mesh=bed
 floor_m.position=Vector3(0.,WATER-.38,-140.)
 var clay:=StandardMaterial3D.new()
 clay.albedo_color=Color("6d6269")
 SURF.apply(clay,"ground",.24,true)
 floor_m.material_override=clay
 add_child(floor_m)
 var st:=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 for j in range(35):
  var z:=31.-j*9.
  var next:=z-9.
  var a:=bank(z)
  var b:=bank(next)
  for p in [Vector3(a-10.,WATER,z),Vector3(b+10.,WATER,next),Vector3(a+10.,WATER,z),Vector3(a-10.,WATER,z),Vector3(b-10.,WATER,next),Vector3(b+10.,WATER,next)]:
   st.set_normal(Vector3.UP)
   st.set_uv(Vector2(p.x,p.z)*.056)
   st.add_vertex(p)
  for k in [-1.,1.]:
   var p:=Vector3(a+k*10.,WATER+.77,z)
   var q:=Vector3(b+k*10.,WATER+.77,next)
   var off:=Vector3(k*2.35,0,0)
   quad("quay",p+Vector3.DOWN*.99,q+Vector3.DOWN*.99,q,p,Color("be9b82"))
   quad("quay",p,q,q+off,p+off,Color("c5ab95"))
   quad("road",p+off,q+off,q+2.6*off,p+2.6*off,Color("9b8575"))
   if j%2==0 and z< -22. and z> -146.:
    for m in [2.,6.]:
     var f:=p.lerp(q,m/9.)+off*1.72
     if rng.randf()>.26:place_tree(f,rng.randf_range(.60,1.02))
 var sm:=ShaderMaterial.new()
 var shader:=Shader.new()
 shader.code="""shader_type spatial;
global uniform bool ww360_exporting;
global uniform float ww360_time;
#define WW360_CLOCK (ww360_exporting ? ww360_time : TIME)

 render_mode cull_disabled, unshaded;
 varying vec3 place;
 void vertex(){place=VERTEX;}
 void fragment(){
 vec2 uv=UV;
 float s=sin(uv.y*63.+sin(uv.x*38.+WW360_CLOCK*.49)*1.3+WW360_CLOCK*.49);
 float wave=.5+.5*sin(uv.y*104.+uv.x*21.+WW360_CLOCK*.4);
 float gold=exp(-abs(place.x-(place.z*.30+12.))*.18);
 float riff=pow(max(0.,s*wave),5.0);
 ALBEDO=mix(vec3(.13,.291,.35),vec3(.62,.454,.34),gold*.53)+vec3(.74,.50,.30)*riff*gold*.47 + vec3(.10,.16,.20)*wave*.27;
 }
 """
 sm.shader=shader
 st.set_material(sm)
 var river:=MeshInstance3D.new()
 river.mesh=st.commit()
 river.name="Seine"
 river.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 add_child(river)
func place_tree(at:Vector3,h:float):
 var n:=TREE.instantiate() as Node3D
 n.scale=Vector3.ONE*h
 n.rotation.y=rng.randf_range(-PI,PI)
 n.position=at
 add_child(n)
func street_center(x:float,z:float)->bool:
 if absf(x-bank(z))<14.:return true
 if z>-13. and absf(x)<10.3:return true
 if x>0 and x<11. and z>-19.:return true
 if z< -53. and z> -83. and x> -48. and x< -25.:return true
 if z< -86. and z> -118. and x> 27. and x< 50.:return true
 if absf(z+22.+.19*x)<3.1 or absf(z+47.+.35*x)<2.6:return true
 if absf(x+13.-.22*z)<1.9 or absf(x-18.+.32*z)<1.9:return true
 return false
func layout():
 # Designed wedges; fine subdivisions are allowed inside the street block, not across the whole city.
 var districts=[
  [-12.,-28.,20.,17.,-.31,4,0],[-35.,-23.,26.,20.,.22,5,1],
  [-51.,-40.,28.,21.,-.18,5,2],[-15.,-56.,18.,18.,-.29,3,1],
  [-62.,-65.,25.,23.,.26,4,0],[-79.,-89.,24.,29.,-.11,4,3],
  [-67.,-107.,32.,26.,.36,5,2],[-47.,-102.,20.,30.,.22,4,1],
  [17.,-66.,19.,21.,-.37,4,0],[44.,-55.,29.,18.,.17,5,2],
  [33.,-42.,22.,14.,-.23,4,3],[59.,-25.,26.,20.,.42,5,1],
  [26.,-31.,21.,13.,-.27,4,2],[60.,-75.,22.,25.,.49,4,1],
  [64.,-110.,33.,34.,-.26,5,3],[17.,-117.,20.,26.,.38,4,2],
  [4.,-151.,26.,19.,.23,4,0],[30.,-151.,22.,22.,-.11,4,1],
  [-34.,-142.,25.,23.,.25,4,3],[-71.,-145.,26.,20.,.20,4,1],
  [-91.,-124.,28.,25.,-.32,5,2],[88.,-103.,23.,31.,.33,4,2],
  [-96.,-58.,27.,21.,-.25,5,0],[86.,-58.,20.,24.,-.16,4,1],
  [-18.,-178.,35.,31.,-.28,5,1],[32.,-185.,26.,25.,.32,4,3],
  [-88.,-173.,28.,25.,.17,4,0],[96.,-149.,24.,34.,.21,4,2]
 ]
 # Near terraces are hand-positioned independently of the district pattern.
 for lot in [[-13.,-11.,5.6,8.0,1.35,-.21],[-16.,-18.,7.1,6.2,2.04,-.24],[-20.,-13.,6.7,6.65,-.62,.12],
  [-24.,-16.,6.8,7.3,1.7,-.12],[13.,-12.,7.,6.7,.64,.18],[16.7,-19.5,7.05,7.,1.62,.34],
  [13.,-23.,6.4,6.1,-.38,.13],[-12.,-3.1,6.2,6.1,.23,-.09],[13.,-4.1,6.3,7.9,-.26,.14],
  [19.,-8.5,7.1,5.7,-1.7,.12],[-21.7,-4.5,6.7,5.1,-.93,-.16]]:
  building(Vector3(lot[0],lot[4],lot[1]),lot[2],lot[3],lot[5],true,rng.randi_range(0,39))
 var idx=0
 for d in districts:
  idx+=1
  var pivot:=Vector3(d[0],0.,d[1])
  var b_w:float=d[2]
  var b_d:float=d[3]
  var yaw:float=d[4]
  var n:int=d[5]
  for side in [-1,1]:
   for i in range(n):
    var rel:=(i+.5)/n-.5
    var p:=pivot+Vector3(rel*b_w,0,side*(b_d*.5-2.8)).rotated(Vector3.UP,yaw)
    if street_center(p.x,p.z):continue
    p.y=-1.05+(.7+float(d[6])*.6)*sin(float(i+idx)*.81)+rng.randf_range(-.65,.85)
    if p.z< -104.:p.y+=.024*absf(p.z+95.)
    building(p,b_w/n*rng.randf_range(.85,1.00),rng.randf_range(5.2,6.6),yaw+(.0 if side>0 else PI),p.distance_to(Vector3.ZERO)<49.,i+idx*7+side)
  if idx%3==0:
   for side in [-1,1]:
    var p:=pivot+Vector3(side*b_w*.44,0,0).rotated(Vector3.UP,yaw)
    if not street_center(p.x,p.z):building(p,5.5,b_d*.43,yaw+PI*.5,.0>p.z+62.,idx+51)
  for z in [-.9,1.5]:
   var pt:=pivot+Vector3(float(d[6])-.9,0,z)
   if not street_center(pt.x,pt.z) and idx%4==0:place_tree(pt+Vector3.DOWN*7.09,.70)
func building(p:Vector3,bw:float,bd:float,yaw:float,near_:bool,v:int):
 var f:=Vector3(cos(yaw),0.,-sin(yaw))
 var g:=Vector3(sin(yaw),0.,cos(yaw))
 var h:=maxf(2.8,p.y-WATER)
 var hero:=near_ and posmod(v,5) in [0,2] and p.z>-42.
 var b:Color=wall[posmod(v,wall.size())]
 var r:Color=roof[posmod(v*3+floori(p.z),roof.size())]
 var c:=p-Vector3.UP*h*.5
 box3(c,Vector3(bw,h,bd),"facade",b,yaw)
 box3(p-Vector3.UP*.13,Vector3(bw+.22,.15,bd+.22),"facade",b.lightened(.11),yaw)
 if h>4.8:box3(p-Vector3.UP*2.35,Vector3(bw+.11,.12,bd+.12),"facade",b.darkened(.055),yaw)
 var rise:=minf(bw,bd)*(.21+.025*posmod(v,5))
 var k:=posmod(v,6)
 var upper:=rise*(1.15 if k==1 else 1.)
 var base:Array[Vector3]=[]
 var fold:Array[Vector3]=[]
 var peak:Array[Vector3]=[]
 for uv in [Vector2(-1,1),Vector2(1,1),Vector2(1,-1),Vector2(-1,-1)]:
  var q:Vector3=f*uv.x*(bw*.5+.11)+g*uv.y*(bd*.5+.14)
  base.append(p+q)
  fold.append(p+f*uv.x*bw*.445+g*uv.y*bd*.36+Vector3.UP*rise*.65)
  peak.append(p+f*uv.x*bw*(.34 if k!=4 else .055)+g*uv.y*bd*(.065 if k!=4 else .32)+Vector3.UP*upper)
 if is_instance_valid(local_life):local_life.roof(p,bw,bd,yaw,upper,v,base,fold,peak)
 for i in range(4):
  var j:=(i+1)%4
  if k < 3:
   quad("tiles",base[i],base[j],fold[j],fold[i],r.darkened(.11))
   quad("tiles",fold[i],fold[j],peak[j],peak[i],r.lightened(.10))
  else:
   if i==1 and p.is_equal_approx(Vector3(-13.,1.35,-11.)):
    roof_break=preload("res://press/paris1627/roof_break1120.gd").new()
    roof_break.name="ArrondissementRoofBreak"
    add_child(roof_break)
    roof_break.segment(self,base[i],base[j],peak[j],peak[i],r)
   else:quad("tiles",base[i],base[j],peak[j],peak[i],r)
 quad("tiles",peak[0],peak[1],peak[2],peak[3],r.darkened(.08))
 if near_ and k<3:
  var dormer:=DORMER.instantiate() as Node3D
  dormer.position=p+g*bd*.34+f*(.67 if k==1 else -.52)+Vector3.UP*.42
  dormer.rotation.y=yaw
  dormer.scale=Vector3.ONE*.66
  add_child(dormer)
 for side in ([-1,1] if near_ else [1]):
  var chimney:Vector3=p+f*side*bw*.27+g*bd*.20+Vector3.UP*(rise*.68+.21)
  box3(chimney,Vector3(.55,.93,.49),"brick",Color("966b5d"),yaw)
  box3(chimney+Vector3.UP*.50,Vector3(.68,.13,.61),"brick",Color("a68468"),yaw)
  if near_ and posmod(v,4)==1:
   box3(chimney+Vector3.UP*.67,Vector3(.22,.26,.23),"brick",Color("ac7660"),yaw)
   smoke(chimney+Vector3.UP*.86)
 if hero:
  facade_panel(p,g,f,bw,bd,h)
 # The facade apertures and balcony rails below are mesh-only. In the baked
 # path they already exist; the live roofs, smoke and photo panes above do not.
 if fixed_meshes:return
 for i in range(4):
  if i==0 and hero:continue
  if i%2==1 and not near_:continue
  var dir:=g if i==0 else (-g if i==2 else (f if i==1 else -f))
  var along:=f if i%2==0 else g
  var depth:=bd if i%2==0 else bw
  var width:=bw if i%2==0 else bd
  var angle:=yaw if i%2==0 else yaw+PI*.5
  var units:=maxi(2,roundi(width/1.49))
  var floors:=clampi(floori((h-.7)/1.62),1,5)
  for floor_ in range(floors):
   var yy:=p.y-1.10-1.58*floor_
   for floor_col in range(units):
    var at:=Vector3(p.x,yy,p.z)+dir*(depth*.5+.035)+along*width*((floor_col+.5)/units-.5)*.84
    var white:=b.lerp(Color("ebccb0"),.45)
    var aperture:=minf(.70,width/float(units)*.52)
    var infill:=Color("344555")
    if posmod(v*7+floor_col*2+i*11+floor_*13,21)<4:infill=Color("c99359")
    box3(at,Vector3(aperture+.15,1.08,.065),"facade",white,angle)
    box3(at+dir*.045,Vector3(aperture,.86,.036),"glass",infill,angle)
    if near_:
     box3(at+along*aperture*.48+dir*.058,Vector3(.05,.87,.043),"wood",Color("716b5d"),angle)
     box3(at+dir*.067,Vector3(.033,.86,.036),"wood",Color("766b64"),angle)
     box3(at+Vector3.DOWN*.49+dir*.063,Vector3(aperture+.21,.06,.15),"facade",white,angle)
     if floor_==1 and i==0 and k%2==0:
      var balcony:=at+Vector3.DOWN*.59+dir*.21
      box3(balcony,Vector3(aperture+.44,.095,.47),"facade",white,angle)
      box3(balcony+Vector3.UP*.34+dir*.225,Vector3(aperture+.44,.045,.04),"metal",Color("51494a"),angle)
      for j in range(4):
       var rail:=balcony+dir*.222+along*(float(j)/3.-.5)*(aperture+.39)+Vector3.UP*.18
       box3(rail,Vector3(.034,.32,.034),"metal",Color("51494a"),angle)
func ring(origin:Vector3,low:Vector2,high:Vector2,num:int,m:String,cl:Color):
 for k in range(num):
  var a:=TAU*k/num
  var b:=TAU*(k+1)/num
  var a1:=origin+Vector3(cos(a)*low.x,low.y,sin(a)*low.x)
  var a2:=origin+Vector3(cos(b)*low.x,low.y,sin(b)*low.x)
  var b1:=origin+Vector3(cos(a)*high.x,high.y,sin(a)*high.x)
  var b2:=origin+Vector3(cos(b)*high.x,high.y,sin(b)*high.x)
  quad(m,a1,b1,b2,a2,cl.lightened(.065 if k%3==0 else .015))
func dome(p:Vector3,scale_:float=1.):
 var q:=scale_
 var limestone:=Color("cfad89")
 var zinc:=Color("657e81")
 box3(p+Vector3.UP*2.1*q,Vector3(23.,4.2,15.)*q,"facade",limestone,.11)
 box3(p+Vector3.UP*4.06*q,Vector3(24.,.62,16.)*q,"facade",limestone.lightened(.10),.11)
 box3(p+Vector3.UP*4.55*q,Vector3(23.,.47,15.)*q,"tiles",zinc,.11)
 for i in range(11):
  var x:=(i-5)*1.84*q
  box3(p+Vector3(x,2.4*q,7.77*q-x*.11),Vector3(.47,3.54,.48)*q,"facade",limestone.lightened(.08))
  if i<10:box3(p+Vector3(x+.88*q,2.7*q,7.62*q-x*.11),Vector3(.72,1.66,.08)*q,"glass",Color("816b64"))
 var rings:=[Vector2(5.5,4.6),Vector2(5.5,5.25),Vector2(4.45,5.32),Vector2(4.45,8.05),Vector2(4.7,8.15),Vector2(4.7,8.49),Vector2(4.06,8.8),Vector2(3.66,10.03),Vector2(2.98,11.38),Vector2(1.95,12.58),Vector2(.86,13.50),Vector2(.46,13.86),Vector2(.46,14.79),Vector2(.33,15.10),Vector2(.08,15.54)]
 for i in range(rings.size()-1):
  ring(p,rings[i]*q,rings[i+1]*q,24,"tiles" if i>=6 and i<11 else "facade",zinc if i>=6 and i<11 else limestone)
 for i in range(18):
  var a:=i*TAU/18.
  var dir:=Vector3(cos(a),0,sin(a))
  var v:=p+dir*4.49*q+Vector3.UP*6.66*q
  box3(v,Vector3(.28,2.46,.34)*q,"facade",limestone.lightened(.10),-a)
  var u:=Vector3(cos(a+.17),0,sin(a+.17))
  box3(p+u*4.48*q+Vector3.UP*6.70*q,Vector3(.058,1.39,.59)*q,"glass",Color("63564c"),-a-.17)
func cathedral(p:Vector3):
 var t:=Color("b8a188")
 var z:=Color("69798b")
 box3(p+Vector3.UP*3.0,Vector3(13.3,6.,19.0),"facade",t,-.08)
 box3(p+Vector3.UP*3.14,Vector3(18.9,6.1,5.3),"facade",t.lightened(.04),-.08)
 var l:=p+Vector3(-6.60,6.01,9.52)
 var r:=p+Vector3(6.60,6.01,10.53)
 var l2:=l+Vector3(.0,0.,-19.)
 var r2:=r+Vector3(0.,0.,-19.)
 var a:=(l+r)*.5+Vector3.UP*3.28
 var b:=(l2+r2)*.5+Vector3.UP*3.28
 quad("tiles",l,l2,b,a,z)
 quad("tiles",a,b,r2,r,z.darkened(.18))
 for side in [-1,1]:
  var at:=p+Vector3(side*4.67,0,9.5+side*.37)
  box3(at+Vector3.UP*6.48,Vector3(4.15,12.96,4.),"facade",t,-.08)
  for h in [4.70,7.90,12.55,13.02]:
   box3(at+Vector3.UP*h,Vector3(4.32,.19,4.16),"facade",t.lightened(.12),-.08)
  for i in [-1,1]:
   for k in [-1,1]:
    box3(at+Vector3(1.91*i,12.75,1.94*k),Vector3(.35,.91,.35),"facade",t.lightened(.14))
   box3(at+Vector3(i*.87,10.49,2.03),Vector3(.61,2.37,.102),"glass",Color("555260"))
   box3(at+Vector3(i*.87,10.49,-2.03),Vector3(.61,2.37,.102),"glass",Color("555260"))
  for i in range(5):
   box3(p+Vector3(side*7.26,2.50,-7.0+i*2.95),Vector3(1.3,5.,.53),"facade",t.lightened(.065),-.08)
   box3(p+Vector3(side*6.66,3.1,-7.0+i*2.95),Vector3(.085,1.9,.85),"glass",Color("645b62"))
 ring(p,Vector2(.87,8.25),Vector2(.55,11.17),8,"tiles",z)
 ring(p,Vector2(.55,11.12),Vector2(.04,15.71),8,"tiles",z)
func street_life():
 var material:=StandardMaterial3D.new()
 material.albedo_color=Color("72605b")
 SURF.apply(material,"wood",1.3,true)
 for i in range(3):
  var boat:=Node3D.new()
  boat.name="SeineBateau"+str(i)
  add_child(boat)
  ships.append(boat)
  var body:=CylinderMesh.new()
  body.radial_segments=7
  body.height=.25
  body.top_radius=1.
  body.bottom_radius=.68
  var hull:=MeshInstance3D.new()
  hull.mesh=body
  hull.scale=Vector3(.70,1.18,2.2+i*.28)
  hull.material_override=material
  boat.add_child(hull)
  var load_:=BoxMesh.new()
  load_.size=Vector3(.81,.43,1.20)
  var cargo:=MeshInstance3D.new()
  cargo.mesh=load_
  cargo.position=Vector3(0,.27,.15)
  cargo.material_override=material
  boat.add_child(cargo)
  var wake:=MeshInstance3D.new()
  var m:=QuadMesh.new()
  m.size=Vector2(1.65,7.)
  var mat:=ShaderMaterial.new()
  var sh:=Shader.new()
  sh.code="""shader_type spatial;
global uniform bool ww360_exporting;
global uniform float ww360_time;
#define WW360_CLOCK (ww360_exporting ? ww360_time : TIME)
render_mode unshaded, cull_disabled, shadows_disabled;
  void fragment(){float width=mix(.078,.34,UV.y); float s=smoothstep(.04,.016,abs(abs(UV.x-.5)-width)); ALPHA=s*.24*(1.-UV.y)*(.8+.2*sin(UV.y*80.+WW360_CLOCK)); ALBEDO=vec3(.69,.61,.52);}"""
  mat.shader=sh
  wake.mesh=m
  wake.material_override=mat
  wake.rotation.x=-PI*.5
  wake.position=Vector3(0,.004,4.7)
  boat.add_child(wake)
 sample(530.)
func smoke(at:Vector3):
 for i in range(3):
  var fog:=MeshInstance3D.new()
  var mesh:=QuadMesh.new()
  mesh.size=Vector2(.92,.66)
  fog.mesh=mesh
  var mat:=ShaderMaterial.new()
  var sh:=Shader.new()
  sh.code="""shader_type spatial;
global uniform bool ww360_exporting;
global uniform float ww360_time;
#define WW360_CLOCK (ww360_exporting ? ww360_time : TIME)
render_mode unshaded,cull_disabled,shadows_disabled;
  void vertex(){MODELVIEW_MATRIX=VIEW_MATRIX*mat4(INV_VIEW_MATRIX[0],INV_VIEW_MATRIX[1],INV_VIEW_MATRIX[2],MODEL_MATRIX[3]);}
  void fragment(){vec2 p=(UV-.5)*2.;float s=dot(p,p);float e=smoothstep(.95,.06,s); ALPHA=.20*e*(.71+.29*sin(UV.x*18.+UV.y*26.+WW360_CLOCK*.9)); ALBEDO=vec3(.67,.62,.56);}"""
  mat.shader=sh
  fog.material_override=mat
  add_child(fog)
  wisps.append(fog)
  wisp_homes.append(at)
func sample(t:float):
 if is_instance_valid(roof_break):roof_break.sample(t)
 if is_instance_valid(rear_stage1045):rear_stage1045.beat(t)
 if is_instance_valid(local_life):local_life.tick(t)
 for i in range(ships.size()):
  var z:float=-16.-i*24.-(t-530.)*(.46+i*.11)
  ships[i].position=Vector3(bank(z)+float(i-1)*3.2,WATER+.055,z)
  ships[i].rotation.y=-atan((bank(z+2.)-bank(z-2.))/4.)
 for i in range(wisps.size()):
  var p:=fposmod((t-530.)*.43+(i%3)*.33+float(i/3)*.173,1.)
  var fog:=wisps[i]
  fog.position=wisp_homes[i]+Vector3(p*1.7,.22+1.68*p,-p*.46)
  var s:=.47+p*.77
  fog.scale=Vector3.ONE*s
func horizon_matte():
 if not ResourceLoader.exists(SET+"martens-matte.png"):return
 var tex:=load(SET+"martens-matte.png") as Texture2D
 var st:=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 var radius:=285.
 for i in range(32):
  var last:=float(i)/32.
  var next:=float(i+1)/32.
  var a:=lerpf(-1.43,1.43,last)
  var b:=lerpf(-1.43,1.43,next)
  var pa:=Vector3(radius*sin(a),-4.,-radius*cos(a))
  var pb:=Vector3(radius*sin(b),-4.,-radius*cos(b))
  var y:=Vector3.UP*36.
  for v in [[pa,Vector2(last,1.)],[pb,Vector2(next,1.)],[pb+y,Vector2(next,0.)],[pa,Vector2(last,1.)],[pb+y,Vector2(next,0.)],[pa+y,Vector2(last,0.)]]:
   st.set_uv(v[1])
   st.add_vertex(v[0])
 var mat:=StandardMaterial3D.new()
 mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 mat.disable_fog=true
 mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
 mat.cull_mode=BaseMaterial3D.CULL_DISABLED
 mat.albedo_texture=tex
 mat.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
 st.set_material(mat)
 var matte:=MeshInstance3D.new()
 matte.name="Matte_Paris_1845–58"
 matte.mesh=st.commit()
 matte.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 add_child(matte)
func bridges():
 var bridge=preload("res://press/paris_river1627.gd")
 for q in [[-30.,.48,33.,4.7],[-72.,.34,32.,4.3],[-118.,.40,32.,4.6]]:
  var z:float=q[0]
  bridge.build(self,Vector3(bank(z),WATER,z),q[1],q[2],q[3])
func terrace_dress():
 var crates=preload("res://art/Crate_Wooden.gltf")
 var chimney=preload("res://art/Prop_Chimney.gltf")
 var barrel=preload("res://art/barrel_open.glb")
 for q in [[crates,Vector3(-3.55,.0,-3.53),.73,.27],[crates,Vector3(-4.37,.0,-3.57),.48,-.17],[barrel,Vector3(3.84,.0,-3.42),.72,.38],[chimney,Vector3(6.32,.0,-4.87),.63,-.12],[chimney,Vector3(-7.12,.0,-4.64),.71,.04]]:
  var n=q[0].instantiate() as Node3D
  n.rotation.y=q[3]
  n.scale=Vector3.ONE*float(q[2])
  n.position=q[1]
  add_child(n)
func depth_boroughs():
 # Staggered volumes, not a row on the world edge. Vary roll, districts
 # and silhouettes with distance so no single edge aligns with the matte.
 var routes=[
  [-94.,-119.,52.,.26,.78],[-128.,-101.,50.,.28,.97],[-135.,-149.,50.,-.17,.35],
  [-110.,-172.,44.,.18,1.42],[-154.,-187.,63.,.27,.20],[-66.,-177.,44.,-.31,.58],
  [-54.,-124.,39.,.31,.10],[-28.,-177.,36.,.58,.44],[-115.,-205.,72.,.16,1.10],
  [-219.,-237.,82.,-.24,.51],[-161.,-241.,67.,.24,2.1],[-81.,-231.,55.,-.20,2.66],
  [-47.,-215.,40.,.30,1.06],[-88.,-272.,103.,.03,4.0],[-13.,-238.,38.,.30,1.08],
  [19.,-183.,51.,-.37,1.31],[56.,-183.,43.,-.12,1.29],[83.,-172.,38.,.25,.17],
  [82.,-207.,43.,.17,.92],[102.,-131.,55.,.15,.88],[119.,-156.,49.,-.18,.72],
  [142.,-204.,51.,-.29,3.8],[168.,-184.,52.,.44,.48],[116.,-236.,61.,-.21,1.52],
  [53.,-253.,80.,-.15,1.45],[80.,-274.,65.,.26,4.1],[9.,-275.,50.,-.29,2.2],
  [175.,-244.,99.,.13,3.6],[224.,-274.,70.,.05,3.4],
  [-133.,-56.,53.,.07,.15],[144.,-81.,45.,-.09,.4],[-175.,-84.,38.,.35,1.0],
  [157.,-136.,56.,-.21,1.29],[194.,-158.,57.,.26,.77],[185.,-209.,53.,-.13,2.4],
  [221.,-213.,63.,.18,2.8],[242.,-242.,76.,-.24,4.0],[-183.,-195.,58.,.22,2.7],
  [-151.,-263.,66.,-.22,4.55],[-225.,-198.,63.,.09,2.3],[134.,-269.,72.,.12,2.10]
 ]
 var idx:int=0
 for lane in routes:
  idx+=1
  var cx:float=lane[0]
  var cz:float=lane[1]
  var width:float=lane[2]
  var turn:float=lane[3]
  var lift:float=lane[4]
  var far_:=smoothstep(122.,294.,Vector2(cx,cz).length())
  for j in range(3):
   var n:=maxi(3,roundi(width/6.0))
   for i in range(n):
    if (i==1 and (idx+j)%4==2) or (i==n-2 and (idx+j)%5==2):continue
    var u:=(i+.5)/n-.5
    var pos:=Vector3(cx,0,cz)+Vector3(width*u+(j-1)*1.8,0,(j-1)*7.4+sin(i*.67+idx)*2.1).rotated(Vector3.UP,turn)
    if absf(pos.x-bank(pos.z))<13.:continue
    var h:=lift+sin(i*.52+idx*.7)*1.86+rng.randf_range(-.7,1.4)
    h+=1.24*exp(-absf(u-.09)*8.)*(1. if idx%3==0 else .19)
    var base:=WATER-.28
    var a:Color=wall[(idx+i+j)%wall.size()].lerp(Color("ac919d"),far_*.75)
    var r:Color=roof[posmod(idx-i+j,roof.size())].lerp(Color("a499aa"),far_*.58)
    var rw:=width/n*rng.randf_range(.85,1.10)
    var rd:=rng.randf_range(4.5,6.65)
    box3(Vector3(pos.x,(h+base)*.5,pos.z),Vector3(rw,h-base,rd),"facade",a,turn)
    var eaves:=Vector3(pos.x,h,pos.z)
    var axis:=Vector3(cos(turn),0,-sin(turn))
    var toward:=Vector3(sin(turn),0,cos(turn))
    var q1:=eaves-.5*rw*axis+.5*rd*toward
    var q2:=eaves+.5*rw*axis+.5*rd*toward
    var q3:=eaves+.5*rw*axis-.5*rd*toward
    var q4:=eaves-.5*rw*axis-.5*rd*toward
    var ridge:=eaves+Vector3.UP*(.80+.42*sin(float(i*2+j)))
    var u0:=ridge-rw*.34*axis
    var u1:=ridge+rw*.38*axis
    quad("tiles",q1,q2,u1,u0,r)
    quad("tiles",q3,q4,u0,u1,r.darkened(.13))
    face("tiles",q1,u0,q4,r)
    face("tiles",q2,q3,u1,r)
    if (idx+j+i)%5==1:
     box3(ridge+axis*.86+Vector3.UP*.27,Vector3(.34,.77,.32),"brick",Color("8e7475"),turn)
    if far_<.82:
     for o in [-1,0,1]:
      box3(eaves+toward*(rd*.5+.039)+axis*o*rw*.23+Vector3.DOWN*.98,Vector3(.53,.98,.06),"glass",Color("616170").lerp(Color("b2949e"),far_*.62),turn)
func basin_fill():
 # The actual horizon is a layered haze: no black sky beneath the set
 # and no flat sunlit plane beyond it. This plane only shows behind scenery.
 var terrain:=MeshInstance3D.new()
 var shape:=PlaneMesh.new()
 shape.size=Vector2(1700.,1540.)
 terrain.mesh=shape
 terrain.position=Vector3(0.,WATER-.81,-360.)
 terrain.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 var mat:=ShaderMaterial.new()
 var shade:=Shader.new()
 shade.code="""shader_type spatial;
 render_mode unshaded, fog_disabled, shadows_disabled;
 uniform vec4 near_color : source_color = vec4(.32,.276,.30,1.);
 uniform vec4 far_color : source_color = vec4(.445,.373,.435,1.);
 varying vec3 place;
 void vertex(){place=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
 void fragment(){
 float t=smoothstep(121.,405.,length(place.xz));
 float fleck=.5 + .5*sin(place.x*.48+place.z*.29)*cos(place.z*.46-place.x*.22);
 vec3 outc=mix(near_color.rgb,far_color.rgb,t);
 ALBEDO=outc+vec3(.041,.032,.031)*(fleck-.5)*(1.-t*.90);
 }"""
 mat.shader=shade
 terrain.material_override=mat
 terrain.name="DistanceBasin"
 add_child(terrain)
func facade_panel(top:Vector3,normal:Vector3,along:Vector3,bw:float,bd:float,h:float):
 if not paris_front:
  paris_front=StandardMaterial3D.new()
  paris_front.albedo_texture=preload("res://press/paris1627/haussmann-front.jpg")
  paris_front.albedo_color=Color("dfd0c3")
  paris_front.roughness=.92
  paris_front.cull_mode=BaseMaterial3D.CULL_DISABLED
  paris_front.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
 var at:=top+normal*(bd*.5+.039)
 var span:=along*bw*.486
 var a:=at-span-Vector3.UP*.28
 var b:=at+span-Vector3.UP*.28
 var c:=b-Vector3.UP*minf(4.50,h-.70)
 var d:=a-Vector3.UP*minf(4.50,h-.70)
 var st:=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 for j in [[a,Vector2.ZERO],[b,Vector2.RIGHT],[c,Vector2.ONE],[a,Vector2.ZERO],[c,Vector2.ONE],[d,Vector2.DOWN]]:
  st.set_uv(j[1])
  st.set_normal(normal)
  st.add_vertex(j[0])
 var pane:=MeshInstance3D.new()
 pane.mesh=st.commit()
 pane.material_override=paris_front
 pane.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 add_child(pane)
