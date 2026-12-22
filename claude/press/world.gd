extends Node3D
const SURFACES_914=preload("res://art/surface914/surfaces.gd")
const W="fff3d4"
const B="2243aa"
const D="20203c"
const R="ef4937"
const G="ffb72b"
const A="30cbd4"
var batch={}
var env=Environment.new()
var sky_mat=ProceduralSkyMaterial.new()
var sun=DirectionalLight3D.new()
var clockwork_body:Node3D
var pivot
var doors=[]
var day=true
var town=[]
var garden=[]
func obj(p,s,c,k=0,b=Basis.IDENTITY):
 var key=str(k)+c
 if not batch.has(key):batch[key]=[]
 batch[key].append(Transform3D(b.scaled_local(s),p))
func box(x,y,z,w,h,d,c):obj(Vector3(x,y,z),Vector3(w,h,d),c)
func ball(x,y,z,w,h,c):obj(Vector3(x,y,z),Vector3(w,h,w),c,1)
func pole(x,y,z,w,h,c,k=2):obj(Vector3(x,y,z),Vector3(w,h,w),c,k)
func beam(a,b,w,c):
 var v=b-a
 obj((a+b)/2,Vector3(w,v.length(),w),c,0,Basis(Quaternion(Vector3.UP,v.normalized())))
func flush():
 for key in batch:
  var m=MultiMeshInstance3D.new()
  var mesh
  match int(key[0]):
   0:mesh=BoxMesh.new()
   1:
    mesh=SphereMesh.new()
    mesh.radial_segments=7
    mesh.rings=3
   _:
    mesh=CylinderMesh.new()
    mesh.height=1
    mesh.radial_segments=7
    if key[0]=="3":mesh.top_radius=0
  var mat=StandardMaterial3D.new()
  mat.albedo_color=Color(key.substr(1))
  if key.substr(1) in ["ffe490","ff945c","77ffff","fffce5","cea681","efcba1"]:mat.shading_mode=0
  mat.roughness=1
  if level in [13,14,16]:
   if key[0]=="0" and mat.shading_mode!=BaseMaterial3D.SHADING_MODE_UNSHADED:
    var c=key.substr(1)
    var tex=null
    if c in [wood,"65332f","b88551","654450","ab5133","59435a","483a52","746456","523645","562b38","502d37","cc975f"]:tex=preload("res://press/plank_flooring_04.png")
    elif c in ["75b635","85c942","539341"]:tex=preload("res://press/grass_path_2.png")
    elif c in ["e3dec8","bfbfae","ac927b","bfaa8b","ae9f89","483b38","504341","352f30","392f32"]:tex=preload("res://press/stone_floor.png")
    elif c in ["582d2b","352d31","342734","635049","554644","826e57","635358"]:tex=preload("res://press/mossy_brick.png")
    elif c in [stone,"715f51","493c3c","635354","998065","aaa99c"]:tex=preload("res://press/rock_wall_02.png")
    elif c=="664331":tex=preload("res://press/old_wood_floor.png")
    if c in ["dfac95","d99980","f6c6a0","a77780","424261","d4b481","bda280","523645","514154","741732","b02231","e3dec8","fff3d4"]:tex=preload("res://art/paving.jpg")
    if c=="303741":tex=preload("res://art/asphalt.jpg")
    if not tex:tex=preload("res://press/patina.png")
    if tex:
     if tex!=preload("res://press/patina.png"):mat.albedo_color=mat.albedo_color.lerp(Color.WHITE,.54)
     if level==16 and tex==preload("res://press/mossy_brick.png"):
      tex=preload("res://press/rock_wall_02.png")
      mat.albedo_color=Color(c).lerp(Color("b7c3ca"),.31)
     if c=="654450":mat.albedo_color=Color("8587ac")
     mat.albedo_texture=tex
     mat.uv1_triplanar=true
     mat.uv1_world_triplanar=true
     mat.uv1_scale=Vector3.ONE*.37
     mat.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
  else:
   var c=key.substr(1)
   var kind=int(key[0])
   if mat.shading_mode!=BaseMaterial3D.SHADING_MODE_UNSHADED and c!="77ffff":
    var role=SURFACES_914.category(c,kind,level)
    if level==12 and c in ["424261","525070","514565","363454","524469"]:role="roof"
    # Existing hand-placed natural surface maps retain their own colors and scale.
    if level==9 and kind==0 and c=="664331":
     mat.albedo_color=Color("877369")
     mat.albedo_texture=preload("res://art/surface914/wood.jpg")
     mat.uv1_triplanar=true
     mat.uv1_world_triplanar=true
     mat.uv1_scale=Vector3(.51,.42,.71)
     mat.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
    elif level in [6,7] and kind==0 and c in ["837970","8d8276","918373","7c7268","a29888","70675d","615751","504c48","b5a68e","353239","665b4f","62594e","6b6154"]:
     var material_tex:Texture2D=preload("res://art/paving.jpg")
     if c in ["615751","504c48","353239"]:material_tex=preload("res://press/patina.png")
     if c in ["665b4f","62594e","6b6154"]:material_tex=preload("res://press/grass_path_2.png")
     mat.albedo_texture=material_tex
     mat.uv1_triplanar=true
     mat.uv1_world_triplanar=true
     mat.uv1_scale=Vector3.ONE*(.93 if c not in ["353239","615751","504c48"] else 1.52)
     mat.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
    elif level in [6,7] and kind==0 and c=="303741":
     mat.albedo_texture=preload("res://art/asphalt.jpg")
     mat.albedo_color=Color("92908f")
     mat.uv1_triplanar=true
     mat.uv1_world_triplanar=true
     mat.uv1_scale=Vector3.ONE*.78
     mat.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
    elif level==8 and kind==0 and c in ["8d8174","94877d","877d70"]:
     mat.albedo_texture=preload("res://art/paving.jpg")
     mat.uv1_triplanar=true
     mat.uv1_world_triplanar=true
     mat.uv1_scale=Vector3.ONE*.59
     mat.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
    elif level in [23,24] and kind==0 and c in ["75b635","85c942","539341","e3dec8","bfbfae","ac927b","bfaa8b","ae9f89","483b38","504341","352f30","392f32"]:
     # The last walk is a real park: leaf litter, moss and worn setts.
     var paved:bool=c not in ["75b635","85c942","539341"]
     mat.albedo_texture=load("res://art/claude/pond/cobbles.jpg" if paved else ("res://art/claude/pond/leaves_ground.jpg" if c!="85c942" else "res://art/claude/pond/moss_ground.jpg"))
     mat.albedo_color=(Color("e8d6d2") if c in ["e3dec8","bfbfae"] else Color(c).lerp(Color.WHITE,.62)) if paved else (Color("f0dccb") if c!="85c942" else Color("cfc8b4"))
     mat.uv1_triplanar=true
     mat.uv1_world_triplanar=true
     mat.uv1_scale=Vector3.ONE*(.42 if paved else .34)
     mat.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
    elif kind==0 and c in ["75b635","85c942","539341","664331","303741"]:
     if c=="664331":mat.albedo_texture=preload("res://press/old_wood_floor.png")
     elif c=="303741":mat.albedo_texture=preload("res://art/asphalt.jpg")
     else:mat.albedo_texture=preload("res://press/grass_path_2.png")
     mat.albedo_color=mat.albedo_color.lerp(Color.WHITE,.54)
     mat.uv1_triplanar=true
     mat.uv1_world_triplanar=true
     mat.uv1_scale=Vector3.ONE*.37
     mat.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
    elif kind==0 and c in ["e3dec8","bfbfae","ac927b","bfaa8b","ae9f89","483b38","504341","352f30","392f32"]:
     mat.albedo_texture=preload("res://press/stone_floor.png")
     mat.albedo_color=mat.albedo_color.lerp(Color.WHITE,.40)
     mat.uv1_triplanar=true
     mat.uv1_world_triplanar=true
     mat.uv1_scale=Vector3.ONE*.65
     mat.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
    else:
     var density:float={"foliage":.48,"bark":.45,"roof":.43,"wood":.47,"metal":.63,"plaster":.54,"ground":.72,"stone":.61,"brick":.70,"tile":.82}.get(role,.72)
     SURFACES_914.apply(mat,role,density,true)
  if int(key[0])>0:
   var st=SurfaceTool.new()
   st.create_from(mesh,0)
   st.deindex()
   var arr=st.commit_to_arrays()
   st.clear()
   st.begin(Mesh.PRIMITIVE_TRIANGLES)
   st.set_smooth_group(-1)
   for pt in arr[0]:st.add_vertex(pt)
   st.generate_normals()
   st.set_material(mat)
   mesh=st.commit()
  else:mesh.material=mat
  var mm=MultiMesh.new()
  mm.transform_format=MultiMesh.TRANSFORM_3D
  mm.mesh=mesh
  mm.instance_count=batch[key].size()
  for i in mm.instance_count:mm.set_instance_transform(i,batch[key][i])
  m.multimesh=mm
  add_child(m)
 batch.clear()
func paris(aerial=false):
 var skins:=city_skin()
 for i in range(-13,14):
  for j in range(-10,15):
   var x=i*10+randf_range(-1,1)
   var z=-15-j*10
   if j in [5,6] or (j<3 and abs(x)<8):continue
   var h=randf_range(3,10) if j<5 else randf_range(4,14)
   if j>=9:h+=maxf(0.,j-9.)*(1.9+1.25*sin(i*.36))
   var v:=absi(i*97+j*61+i*j*37+31)
   var district:=absi(floori((i+13)/3.)+floori((j+10)/2.)*2)
   var width:float=7.6+float((v/5)%17)*.085
   var depth:float=6.9+float((v/7)%11)*.151
   var wall:String=[["dfac95","d99980","f6c6a0"],["a77780","b2968e","c79d8d"],["d2ab90","c0a3a0","b1827f"]][district%3][v%3]
   var slate:String=["424261","525070","514565","363454","524469"][(v+district)%5]
   var variant:int=[2,2,1,0,4,2,3,1][(v+district)%8]
   var detail:=j<6 and absi(i)<7
   var p:=Vector3(x,h,z)
   city_facade(p,width,depth,-8.,wall,(v/7)%5,v,detail)
   city_roof(p,width,depth,skins,variant,slate,wall,detail,v)
   # Elevation changes by district; the original Paris domes and tower keep
   # their original positions and skyline significance.
   if j>8 and (v%13==0 or (i in [-8,6] and j==10)):
    pole(x,h+3,z,5,6,"9a7684")
    ball(x,h+6,z,5,6,"514565")
    pole(x,h+10,z,.45,3,G)
 aerial_skin(skins[0],"roof",.47)
 aerial_skin(skins[1],"plaster",.53)
 box(0,.1,-70,320,.1,22,"826090")
 for i in 120:box(randf_range(-60,60),.2,randf_range(-80,-60),randf_range(.4,4),.02,.16,"ff945c")
 for x in [-42,15,62]:
  box(x,2,-70,5,1,25,"bc8792")
  for s in [-1,1]:
   for k in 6:ball(x+s*2,3,-60-k*4,.35,.35,"ffe490")
 for i in 33:
  var x=-192.+i*12.
  var h=20.+6.*sin(i*.46)+4.*cos(i*1.65)
  box(x,h-22.,-171.,12.5,44.,15.,"79536b")
  if i%4==1:
   pole(x,h+3.,-171.,7.,9.,"524469")
   pole(x,h+13.,-171.,7.4,12.,"363454",3)
 if aerial:return
 preload("res://press/eiffel_landmark.gd").mount(self,false)
var start=Vector3(0,0,9)
var exit=Vector3(5,0,-8)
var focus=Vector3(0,1.4,0)
var body=StaticBody3D.new()
var movers=[]
const STORY_PHYSICS=preload("res://press/physical14.gd")
var body_tracks={}
var level
var wood="844239"
var ice="77ffff"
var glow="ffe490"
var stone="70625d"
func solid(x,y,z,w,h,d,c,rot=0.0):
 var a=CollisionShape3D.new()
 a.shape=BoxShape3D.new()
 a.shape.size=Vector3(w,h,d)
 a.position=Vector3(x,y,z)
 a.rotation.x=rot
 body.add_child(a)
 if c!="":obj(a.position,a.shape.size,c,0,a.basis)
 return a
func text3(p,txt,size=.006,col=W,angle=0.0,role=""):
 var l=Label3D.new()
 l.text=txt
 l.font_size=56
 l.pixel_size=size
 l.position=p
 l.modulate=Color(col)
 l.outline_size=0
 l.rotation.y=angle
 l.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR
 l.double_sided=false
 if not role.is_empty():preload("res://press/type_roles.gd").set_text(l,role)
 add_child(l)
 return l
func light(p,c,energy=2.0,r=6):
 var l=OmniLight3D.new()
 l.position=p
 l.light_color=Color(c)
 l.light_energy=energy
 l.omni_range=r
 add_child(l)
 return l
func mobile(p,s,c,kind):
 var n=MeshInstance3D.new()
 n.mesh=BoxMesh.new()
 n.mesh.size=s
 n.material_override=StandardMaterial3D.new()
 n.material_override.albedo_color=Color(c)
 # Marker/portal light, water glints and dust are not solid props.
 if level not in [13,14,16] and kind not in ["dust","screen","drop"] and c not in SURFACES_914.LIGHT:
  var role: String={"door":"wood","clock":"metal","wall":"stone","note":"plaster","paper":"plaster","post":"plaster","barge":"wood","leaf":"foliage","chip":"stone","food":"leather"}.get(kind,SURFACES_914.category(c,0,level))
  SURFACES_914.apply(n.material_override,role,1.35)
 n.position=p
 add_child(n)
 movers.append([n,p,kind])
 return n
func link(txt):
 # The dispensaries already have a physical stone doorway to the trees.
 # Their old fluorescent placeholder did not implement the chapter trigger.
 if level in [9,10]:return
 var x=exit.x
 var z=exit.z
 var roof_gate=level==12
 # Under Paris a doorway is stone and lamplight; the neon belonged to nobody down there.
 var stone_gate:bool=level in [13,14,15,16]
 var structure="594e58" if roof_gate else ("473e45" if stone_gate else B)
 var line="8c9996" if roof_gate else ("a28673" if stone_gate else ice)
 for s in [-1,1]:
  solid(x+s*1.52,1.85,z,.18,3.7,.3,structure)
  box(x+s*1.52,1.85,z+.16,.058,3.7,.05,line)
  if roof_gate:box(x+s*1.52,.23,z+.02,.29,.45,.43,"8d7875")
 box(x,3.85,z,3.25,.19,.3,structure)
 box(x,3.57,z+.17,2.95,.05,.04,structure)
 for i in (4 if roof_gate or stone_gate else 12):
  box(x,.02,z+float(i)/5,2.8,.025,.095,"776c71" if roof_gate or stone_gate else A)
 var marker_size:=.17 if roof_gate or stone_gate else .32
 mobile(Vector3(x,3.54 if stone_gate else 2.25,z),Vector3.ONE*marker_size,"e7baa0" if roof_gate or stone_gate else ice,"spin")
 if roof_gate:light(Vector3(x,2.48,z+.9),"dab58b",.45,3.2)
var inside
func build(z,names):
 level=z
 seed(z+703)
 add_child(body)
 var dark=z in [13,14,15,16]
 var roof=z in [17,18,19,20]
 var sunset=roof or z>=23
 env.background_mode=Environment.BG_SKY
 if not env.sky:env.sky=Sky.new()
 env.sky.sky_material=sky_mat
 sky_mat.sky_top_color=Color("2e1755" if sunset else "0844cc")
 sky_mat.sky_horizon_color=Color("ffb668" if sunset else "95ecff")
 sky_mat.ground_horizon_color=sky_mat.sky_horizon_color
 sky_mat.ground_bottom_color=Color("26367d")
 sky_mat.sky_curve=.51 if sunset else .33
 env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
 env.ambient_light_color=Color("a1b3e4")
 env.ambient_light_energy=.18 if dark else (.56 if roof else .37)
 env.fog_enabled=true
 env.fog_light_color=Color("211624" if dark else ("ed927c" if sunset else "95d8ff"))
 env.fog_density=.064 if dark else (.006 if roof else .019)
 env.fog_sky_affect=.1
 var we=WorldEnvironment.new()
 we.environment=env
 we.free()
 add_child(sun)
 sun.rotation_degrees=Vector3(-42,-33,0)
 sun.shadow_enabled=false
 sun.directional_shadow_max_distance=36
 sun.light_energy=0 if dark else (.61 if roof else .39)
 if sunset:sun.light_color=Color("ffc190")
 if not dark and z not in [0,2,3,21]:
  var panorama=PanoramaSkyMaterial.new()
  panorama.panorama=preload("res://press/sky.jpg") if sunset or z in [11,12] else preload("res://press/day.jpg")
  panorama.energy_multiplier=.82
  env.sky.sky_material=panorama
  env.sky_rotation.y=-1.05
 if z<5:
  inside=preload("res://press/inside.gd").new()
  add_child(inside)
  inside.build(self,z)
 if z in [0,25]:study()
 elif z<5:pass
 elif roof:tower()
 else:
  if dark:caves()
  elif z==11:lab()
  elif z==12:flight()
  else:island()
  if z<25 and z not in [5,17,18,19,20,22,24]:link(names[z+1])


 if dark or roof or z in [0,11]:
  for i in 65:
   var p=Vector3(randf_range(-3,3),randf_range(.4,4.3),randf_range(-7,9))
   if roof:p+=Vector3(0,14,-10)
   mobile(p,Vector3.ONE*randf_range(.006,.019),"ffe490" if i%4==0 else "aa8979","dust")
 if z in [0,24,25] or roof:
  var guest=Node3D.new()
  add_child(guest)
  guest.position={0:Vector3(1.69,2.27,-.11),24:Vector3(-2,.82,6.42),25:Vector3(1.69,2.27,-.11)}.get(z,Vector3(-4.85,15.225,-22))
  guest.scale=Vector3.ONE*(.36 if z in [0,25] else .63)
  build_bird(guest,false)
 if z>=5:props()
 flush()
func tower():
 start=Vector3(0,0,13)
 exit=Vector3(0,14,-32)
 if level==20:paris()
 machinery()
 box(0,-3,0,440,1,360,"593e53")
 solid(0,-.4,13,9,.8,4,"514154")
 solid(0,6.84,3,7,.32,21.26,"",atan(14.0/16))
 for i in 40:
  var y=(i+1)*.35
  var z=10.8-i*.4
  box(0,y-.2,z,7,.4,.405,"59435a" if i%2 else "483a52")
  box(0,y,z+.18,7,.03,.04,"d88e50")
  if i%5==1:
   for s in [-1,1]:
    box(s*3,y+1,z,.16,2,.16,wood)
    box(s*3,y+2,z,.36,.48,.36,glow)
   light(Vector3(0,y+2,z),"ff8539",1.3,5)
 for s in [-1,1]:
  beam(Vector3(s*3,1.6,11),Vector3(s*3,15.6,-5),.18,G)
  solid(s*3.65,10,5,.3,25,20,wood)
  solid(s*5.15,17,-10,.3,9,10,"502d37")
  solid(s*3.65,17,-15,4.35,8,.35,"562b38")
  solid(s*4.3,17,-5,1.6,8,.4,wood)
 solid(0,10,15,8,24,.35,D)
 box(0,21,0,11,.6,31,"321c31")
 solid(0,13.55,-18.5,10,.9,27,"654450")
 for j in 54:box(0,14.01,-5-j*.5,10,.02,.025,"322135")
 for j in 5:box(-4+j*2,20,-10,.22,.33,10,wood)
 solid(0,18.75,-15,3.2,2.5,.4,wood)
 for s in [-1,1]:
  doors.append(mobile(Vector3(.76*s,15.75,-15),Vector3(1.52,3.5,.18),"ab5133","door"))
  for j in 9:
   box(4.85*s,14.51,-16-j*2,.1,1.02,.1,D)
   if j%4==0 and (s==1 or j==0):
    pole(s*4.85,15.5,-16-j*2,.12,3,D)
    pole(s*4.85,17,-16-j*2,.44,.62,glow)
    pole(s*4.85,17.48,-16-j*2,.72,.4,D,3)
  solid(4.85*s,14.97,-24,.16,.12,16,D)
  solid(4.85*s,14.45,-24,.15,.25,16,D)
  for j in 3:
   if s<0 and j>0:continue
   box(5.72*s,13,-17-j*6,1.4,4,1.1,wood)
   for k in [-1,1]:pole(5.72*s+.31*k,15.58,-17-j*6,.39,1.3,"ab523b")
  # In the script this is a look out over Paris, not a jumpscare/drop.
  # Low plinth and thin ironwork leave the skyline visible above the terrace.
  solid(2.5*s,14.17,-31.84,5.,.34,.34,"ac8b78")
  solid(2.5*s,14.79,-31.84,5.,.097,.17,"422e3e")
  for i in 12:
   var x: float=(.17+.403*i)*s
   box(x,14.54,-31.84,.045,.51,.061,"422e3e")
  for i in 4:
   var x: float=(.23+1.53*i)*s
   box(x,14.57,-31.84,.082,.57,.10,"765c66")
   box(x,14.86,-31.84,.115,.06,.12,"a38477")
 solid(2.94,16.75,-12,4,5.5,.68,"523645")
 clockwork_body=preload("res://press/clock_octagon.gd").new()
 clockwork_body.build(self)
 light(Vector3(1,17,-8),"ffbe72",2,7)
 solid(-2,14.5,-9,1,1,1,"")
 solid(-3,14.94,-11,3.5,.18,1.4,"")
 # The skyline and the clock itself locate this section.
func chair(x,z):
 solid(x,14.5,z,1,1,1,"")
 box(x,14.96,z,1.1,.14,1.06,wood)
 for dx in [-.4,.4]:
  for dz in [-.39,.39]:model(self,preload("res://press/leg.obj"),preload("res://press/patina.png"),Vector3(x+dx,14,z+dz))
  box(x+dx,14.32,z,.05,.058,.8,wood)
 for j in 5:box(x-.29+j*.145,15.48,z-.464,.045,.85,.047,G)
 for s in [-1,1]:box(x+.4*s,15.55,z-.46,.1,1.3,.1,wood)
 box(x,16,z-.46,1,.29,.12,"c16b38")
func caves():
 start=Vector3(0,0,10)
 exit=Vector3(0,0,-10)
 var hall=level==15
 var w=6 if hall else 3.6
 solid(0,-.3,0,w*2,.6,25,"392f32")
 for s in [-1,1]:
  solid(s*w,2,0,.4,6,25,"352d31")
  if level in [13,14] and s==1:
   for flank in [-1,1]:solid(flank*2.45,2.,12.35,2.29,8.,.35,"")
   solid(0.,4.51,12.35,2.58,2.62,.35,"")
  elif level==14 and s==-1:
   # The last bay actually continues behind the door, with no masonry filling its opening.
   for edge in [-1,1]:solid(edge*2.50,2,-12.35,2.2,8.,.35,"342734")
   solid(0,4.25,-12.35,2.8,2.36,.35,"342734")
  else:solid(0,2,s*12.35,w*2,8,.35,"342734")
 box(0,5.9,0,w*2,1,25,D)
 for i in 25:
  var z=i-12
  for j in 9:box((j-4)*w*.22,.012,z,w*.217,.024,.98,["483b38","504341","352f30"].pick_random())
  for s in [-1,1]:
   for k in 6:
    box(s*(w-.24),.32+k*.56,z+(k%2)*.34,.4+randf()*.16,.54,.97,["635049","554644","826e57","635358"].pick_random())
   if i%4==0:
    solid(s*(w-.69),1.25,z,.86,2.5,.72,stone)
    box(s*(w-.69),2.53,z,1.22,.31,.98,"998065")
   elif not hall:
    # Shelf bay next to the transverse Nadar display ends before
    # the wooden back of the frame. The route and aisle stay unchanged.
    var archive_bay:bool=level==13 and i==9
    var shelf_z:float=-2.84 if archive_bay else float(z)
    var shelf_len:float=.68 if archive_bay else 1.0
    for k in 2:
     box(s*(w-.75),.861+k*.915,shelf_z,.62,.088,shelf_len,stone)
    for k in 6:pole(s*(w-.64),.25+k*.11,z,.17,.1,"d9b677")
  for k in 15:
   var a=(k+.5)*PI/15
   obj(Vector3(cos(a)*(w-.51),2.46+sin(a)*2.65,z),Vector3((w-.25)*.21,.43 if i%4 else .9,.98),["715f51","493c3c","635354"].pick_random(),0,Basis(Vector3.BACK,PI/2+a))
  if i%5==1:
   var x=(w-1.08)*(1 if i%2 else -1)
   pole(x,1.81,z,.21,.6,glow)
   pole(x,1.44,z,.32,.14,D)
   if level==16:
    light(Vector3(x*.84,1.96,z),"efbe93",1.20 if i%10==1 else .77,3.8)
   else:light(Vector3(x*.85,1.92,z),"ff8539",3.3,6)
 if level in [13,14]:preload("res://press/ossuary_return1045.gd").mount(self)
 if level==13:
  preload("res://press/nadar914.gd").archive_room(self)
 if level==14:
  preload("res://press/ossuary_light1638.gd").mount(self)
 if hall:
  cinema()
  solid(-1,2.54,-6,6.6,4.7,.3,"851934")
  box(-1,2.65,-5.82,5.85,3.54,.12,"86756b")
  page=text3(Vector3(-1,2.7,-5.72),"La séance\n[ 2004 ]",.013,D)
  light(Vector3(-1,2,-4),"7fbfff",2.4,8)
  for j in 4:
   for x in [-3.6,-2.5,1.8,2.9]:
    solid(x,.57,1.7*j,1,1,1,"")
  solid(-3.8,.7,9,3,1.4,1.6,"")
 elif level==16:
  env.ambient_light_color=Color("99afd1")
  env.ambient_light_energy=.23
  env.fog_density=.032
  light(Vector3(-1.3,3.0,6.6),"a4bced",1.2,8.4)
  light(Vector3(1.,2.8,-1.5),"ffc482",.92,6.0)
  # Cable traces lead between the work bays; the limestone, not a row
  # of suspended cyan markers, gets the light.
  for i in 3:
   var z:float=-4.5+i*2.15
   box(2.62,2.31,z,.14,.29,.26,"5f5e54")
   box(2.542,2.30,z,.022,.18,.17,"93836c")
   box(2.527,2.335,z-.038,.02,.025,.048,"b5a283")
   var end:=z+2.10
   if i<2:
    beam(Vector3(2.60,2.28,z+.13),Vector3(2.60,2.19,z+1.02),.027,"504c45")
    beam(Vector3(2.60,2.19,z+1.02),Vector3(2.60,2.28,end),.027,"504c45")
  light(Vector3(2.21,2.64,-2.85),"dac3a1",.64,2.36)
func island():
 var z=level
 var lib=z in [2,3,21]
 var home=z in [0,22]
 var lake=z>=23
 exit=Vector3(-5 if z%2 else 5,0,-8)
 if z==21:
  # Raised working deck. The open service bays are real holes in both
  # its skin and collider, but the reader lane and restored bridge stay put.
  for deck in [
   [-9.,0.,8.,26.],[-3.,6.,4.,14.],[-3.,-8.,4.,10.],
   [2.,0.,6.,26.],[7.,7.,4.,12.],[7.,-9.,4.,8.],[11.,0.,4.,26.]
  ]:
   solid(deck[0],-.39,deck[1],deck[2],.78,deck[3],"71685e")
 else:solid(0,-1,0,26,2,26,"71685e" if lib else "539341")
 for i in range(-6,7):
  for j in range(-6,7):
   var c= ["e3dec8","bfbfae"] if lib or abs(i-round(sin(j*.7)*1.5))<2 else ["75b635","85c942"]
   var material_color:String=c[0]
   if z in [9,10] and abs(i)<=2 and abs(j)<=3:material_color="664331"
   if z==21:
    if (i in [-2,-1] and j==-1) or (i in [3,4] and j in [-2,-1,0]):continue
    material_color=["493b46","4d404b","50404a"][posmod(i*7+j*5,3)]
   if z in [6,7]:
    var street_edge:float=-3.48 if z==6 else -6.
    var tile_x:float=i*2.
    var paved:bool=(tile_x>street_edge-1.6 and tile_x<5.6) or abs(i)>=4 or j<=-4
    material_color=(["837970","8d8276","918373","7c7268","a29888","70675d"] if paved else ["665b4f","62594e","6b6154"])[posmod(i*11+j*5,6 if paved else 3)]
   if z==8 and abs(i-round(sin(j*.7)*1.5))<2:material_color=["8d8174","94877d","877d70"][posmod(i*7+j*5,3)]
   box(i*2,.008,j*2,2,.016,2,material_color)
 if z in [2,3,21]:
  sky_mat.sky_top_color=Color("120642")
  sky_mat.sky_horizon_color=Color("563893")
  env.fog_light_color=Color("6847a2")
  for i in 150:
   var mote:=Vector3(randf_range(-35,35),randf_range(3,25),randf_range(-35,35))
   # Outdoors it is a spark over the city; under the archive roof it hung as a cyan blob before the lens.
   if level!=21:ball(mote.x,mote.y,mote.z,.12,.12,ice)
  for s in [-1,1]:
   for i in 6:
    box(s*8,6,i*4-10,1,13,1,D)
    box(0,12,i*4-10,17,.6,.7,G)
 elif z in [6,7]:
  var road_x=-3.48 if z==6 else -6
  for i in 12:
   var extent:float=i*2-11.
   box(road_x,.07,extent,3.6,.09,2,"303741")
   # Road and sorting-yard now share a continuous stone curb and an old
   # grated drainage channel; restore separation without changing the route.
   box(road_x-1.62,.121,extent,.071,.010,.79,"b5a68e")
   for k in 3:
    var curb_z:float=extent+(k-1)*.663
    box(road_x+1.91,.068,curb_z,.203,.185,.644,["837970","8d8276","918373"][posmod(i+k,3)])
   box(road_x+1.69,.116,extent,.165,.010,1.994,"504c48")
   if i in [3,6,9]:
    box(road_x+1.69,.123,extent,.151,.012,.51,"353239")
    for rail in range(-4,5):
     box(road_x+1.69,.132,extent+rail*.052,.142,.009,.012,"b5a68e")
  # Carry the road into the fog so the car can approach and leave without
  # clipping at the edge of the original island.
  box(road_x,.07,33.5,3.6,.09,43.,"303741")
  post_car()
 elif z in [9,10]:
  for s in [-1,1]:
   for j in 5:
    box(s*5,2.64,j*2.8-5.6,.3,5.28,2.8,wood)
   solid(s*4.36,2,0,.48,4,14,"")
  box(0,5.5,0,10,.5,14,wood)
  for j in 5:
   box(0,5,j*3-6,9,.35,.3,"bd7b42")
   if j in [0,4]:pole(0,4.6,j*3-6,1,.3,glow)
  light(Vector3(0,3.75,2),"ffad54",1.3,6)
 elif z in [4,5,23]:
  for s in [-1,1]:
   for i in 5:
    solid(s*7,2.6,i*4-8,.64,5.2,.64,W)
    pole(s*7,5,i*4-8,1.2,.42,W)
    box(s*7,5.46,i*4-8,1,.55,4.02,wood)
    if z==5:
     box(s*7,2.7,i*4-6,.3,2.8,3,G)
     box(s*6.79,2.7,i*4-6,.13,2.5,2.7,D)
     var idx=i+(5 if s>0 else 0)
     var photo=prints6[idx]
     var dim=Vector2(photo.get_size())
     var frame=picture(photo,Vector3(s*6.69,2.81,i*4-6),dim*min(2.53/dim.x,1.87/dim.y))
     frame.set_meta("caption",captions99[idx]+"   /   Wikimedia Commons")
     frame.rotation.y=-s*PI/2
     # Captions stay as metadata so they are read only when a viewer inspects a print.
 elif z in [0,22]:
  for s in [-1,1]:
   for i in 4:
    var d=i*5-9
    solid(s*8,3,d,.75,6,.75,B)
    box(s*8,6,d,1,.65,5,W)
    box(s*8,6.42,d,.32,.2,5,ice)
  if z==0:
   for i in 5:
    text3(Vector3(-5,4.65+i*.62,-3),["Заглавная страница","Содержание","Случайная статья","Свежие правки","Справка"][i],.007,B)
    box(-5,4.65+i*.62,-3.09,5.4,.61,.12,"cdd9e5")
 for i in (0 if z in [6,7,8,9,10,21,23,24] else 12):
  var a=i*TAU/12
  var x=sin(a)*randf_range(24,60)
  var y=randf_range(1,16)
  var d=cos(a)*randf_range(24,60)
  pole(x,y-15,d,10,30,"9a633a")
  pole(x,y,d,10.5,1.5,"68c72e")
  pole(x,y+3,d,6,7,"238245",3)

 for s in [-1,1]:
  for i in range(-10,11,4):
   if lib or z in [6,7,8,9,10,23,24]:
    pass
   else:
    solid(s*11,1.7,i,.55,3.5,.55,wood)
    for k in 3:
     if z==24:ball(s*11,2.5+k,i,3.8-.5*k,3.4,["a74424","db7328","b9361e"][k])
     else:pole(s*11,2.8+k,i,4-k,3,"187854",3)
    for k in 14:
     var x=s*randf_range(8.5,12)
     var d=i+randf()*3
     pole(x,.22,d,.05,.44,"24833a")
     ball(x,.49,d,.32,.3,[W,R,G].pick_random())
 if home:
  solid(0,.38,0,4,.76,4,"aaa99c")
  ball(0,3.28,0,4.85,4.85,"dfddd4")
  for i in 5:
   var a=i*.56-1.12
   for k in 12:
    var b=k*PI/6
    text3(Vector3(sin(b)*cos(a)*2.46,3.28+sin(a)*2.35,cos(b)*cos(a)*2.46),"WЖΩДあλ字éאवИπ"[(i+k)%12],.013,D,b)
  if z==0:
   for i in 8:mobile(Vector3(sin(i)*3.2,2+sin(i*4),cos(i)*3.2),Vector3(.38,.38,.38),B,"spin")
   panel(Vector3(-5,2,-3),"Википедия","Свободная энциклопедия")
 elif lib:

  panel(Vector3(0,2,0),["Африка","Zzxjoanw","История правок"][[2,3,21].find(z)],["Фиктивная статья","[ ʃɔː ]","обсуждение   •   править"][[2,3,21].find(z)])
  for i in 6:
   mobile(Vector3(-6+i*.52,1.1+i*.36,3),Vector3(.8,.055,1),W,"paper")
 elif lake:
  pond()
  pond_ripples()
  if z==25:panel(Vector3(0,2,0),"Сегодня","вчерашним    •    завтрашним")
 elif z==1:
  for i in 7:
   for j in 3:mobile(Vector3(-5+i,.51+j,-4),Vector3(.98,.98,1),stone,"wall")
  wallshape=solid(-2,1.5,-4,7,3,1,"")
 elif z in [4,5]:
  basin()
  solid(0,.38,0,3.9,.76,3.9,"")
  for i in 16:mobile(Vector3(cos(i),2.44,sin(i)),Vector3(.09,.17,.09),ice,"drop")
  # The empty explanatory board was not an exhibit; actual photos stay on the gallery walls.
 elif z in [6,7]:
  for i in 8:
   var x=sin(i*.67)*3 if i<6 else 3.5+(i-6)*1.8
   var d=5-i*1.54
   solid(x,.64,d,.19,1.28,.2,wood)
   mailbox(x,d,i)
 else:
  for s in [-1,1]:
   if z in [8,9,10] or (s<0 and z==11):continue
   solid(s*7,2,-3,4,4,6,W)
   pole(s*7,5.45,-3,8,3.4,wood,3)
   for k in 3:box(s*7+k-1,2,.05,.8,1.6,.1,B)

  if z==12:
   ball(0,5.6,0,5.3,6,R)
   solid(0,.68,0,2,1.36,2,wood)
   for s in [-1,1]:pole(s*.9,2,0,.06,2.6,D)
  else:
   solid(0,.61,0,3,1.22,2,"" if z in [8,9,10] else wood)
   messenger=Node3D.new()
   add_child(messenger)
   messenger.position=Vector3(0,2,0)
   messenger.scale=Vector3.ONE*1.35
   if z in [8,9]:
    tabletop_pigeon=preload("res://press/table_pigeon.gd").new()
    messenger.add_child(tabletop_pigeon)
   else:build_bird(messenger,z==10)
   lens=part(messenger,Vector3(0,.02,.72),Vector3(.2,.2,.1),A,true)
func panel(p,title,sub):
 solid(p.x,p.y,p.z,5.4,3,.2,"f4f4ef")
 box(p.x,p.y+.13,p.z+.12,4.9,.028,.018,"8a97a3")
 page=text3(p+Vector3(0,.67,.13),title,.010,D)
 if level not in [22,25]:page.layers=0
 subpage=text3(p+Vector3(0,-.53,.14),sub,.0074 if level==22 else .0055,"19264d" if level==22 else B)
 if level not in [22,25]:subpage.layers=0
 if level==22:
  page.outline_size=4
  page.outline_modulate=Color("d9e3ed")
  subpage.outline_size=4
  subpage.outline_modulate=Color("d9e3ed")
func shelf(x,z):
 solid(x,2,z,2.98,4,1,wood)
 for j in 5:
  for k in 10:box(x-1.28+k*.28,j*.76+.51,z+.52,.24,randf_range(.43,.69),.23,[R,B,D,G,A].pick_random())
func exit_note():
 pass # the recurring doorway is the instruction
var elapsed=0.
func tick(t,p):
 if is_instance_valid(clockwork_body):clockwork_body.sample(t)
 for k in flags.size():
  var beat=t-308.94-k*.48
  flags[k].rotation.x=-1.52*(1.-smoothstep(0.,.27,beat))+.13*sin(beat*21.)*smoothstep(.17,.33,beat)*(1.-smoothstep(.34,.8,beat))
 var live=elapsed
 if is_instance_valid(wing_cartons):wing_cartons.sample(live)
 if inside:inside.animate(t,p)
 if sprite and level not in [8,9,10,11]:flap(live,false)
 for item in bird:item.visible=t<404.2 or t>=410.6

 if wallshape:wallshape.disabled=t>81.95
 if level==10 and t>=472.15:
  var k=clampi(int((t-472.15)/2.05),0,4)
  subpage.text=["Два объектива","Стереоскопическая","Серийная","С мехом","Панорамная"][k]
  lens.scale=Vector3(.2+k*.015,.2+k*.015,.1+k*.018)
 if level==11:expose(t)
 if level==0:desktop(t)
 if level==25:
  pointer.position=Vector3(.51,1.97,.38).lerp(Vector3(.19,1.79,.38),smoothstep(1028.6,1032.2,t))
  pointer.visible=t<1035.16
  display.visible=t<1035.16
  display.material_override.albedo_texture=articles[6 if t<1028.58 else 7]
  end_card.visible=t>=1035.16
  end_line.visible=t>=1035.16
  if t<1035.16:
   end_card.text="Прогулка по Википедии"
   end_line.text="TheMtanh"
  else:
   end_card.text="Поиск по Википедии"
   end_line.text="> "+"Кускус".left(clampi(int((t-1035.16)*13),0,6))+("_" if int(t*3)%2==0 else "")
 if level==21:
  display.material_override.albedo_texture=articles[int(t>=902.52)+int(t>=911.76)+int(t>=922.04)+int(t>=931.03)+int(t>=944.77)]
 if level==15:
  projection.visible=t<659.44
  projection.material_override.albedo_texture=archive[int(maxf(t-635,0)/3.45)%5]
  page.visible=t>=659.44
 if level>=17 and level<=20:
  for gear in gears:gear.rotation.z=gear.get_meta("rate")*maxf(0,t-784)+float(gear.get_meta("phase",0.))
 if level in [8,9,10]:
  messenger.visible=level!=9 or t<404.2 or t>=410.6
  messenger.rotation.y=.56+.25*sin(live*1.6)
  messenger.position.y=1.69+.025*sin(live*4)
  lens.visible=messenger.visible and level==10
  var flight_phase=sin(PI*smoothstep(446.5,458.,t)) if level==10 else 0.
  messenger.position.y+=1.52*flight_phase
  messenger.position.z=-2.73*flight_phase
  lens.visible=false
  messenger.position.y-=.03
  if tabletop_pigeon:
   # Workbench top is at 1.22. The feet remain on it when the bird turns.
   messenger.position=Vector3(-.09,1.224,.035)
   messenger.rotation.y=0.
   messenger.scale=Vector3.ONE
   tabletop_pigeon.sample(t if level==9 else minf(t,410.))
   tabletop_pigeon.shadow.visible=true
   if level==9 and t>=410.60:
    # Let the returning profile land on the board, then find its balance.
    var land:=smoothstep(410.60,411.18,t)
    var settle:=smoothstep(411.18,411.62,t)
    var drop:=1.-land
    messenger.position+=Vector3(-.77*drop,.54*drop+.042*sin(PI*settle),-.49*drop)
    messenger.rotation=Vector3(-.08*sin(PI*settle),-.25*drop+.09*sin(PI*settle),-.17*drop)
    tabletop_pigeon.shadow.visible=land>.87
  else:
   var airborne=flight_phase>.06
   var departure=t<452.25
   flap(live,airborne,Vector3(0,0,-1. if departure else 1.))
 if level==1:
  var chew=smoothstep(44.2,45.27,t)*(1-smoothstep(46.32,47.6,t))
  bug.position=Vector3(0,-.63*chew+.05*sin(4*t),.31*chew)
  bug.rotation.x=.22*chew+.035*sin(11*t)
  for i in joints.size():
   joints[i].rotation.y=.17*sin(4.5*t+2*i)
  for i in 2:teeth[i].rotation.y=(2*i-1)*(.46+.39*sin(t*(16 if chew>.1 else 4)))
 if level==12:
  get_node("ParisCity1627").sample(t)
  period_rig.sample(t)
 if level==15:env.ambient_light_energy=.04 if t>673 and t<680 else .18
 for m in movers:
  var n=m[0]
  var a=m[1]
  match m[2]:
   "dust":
    n.position=a+Vector3(.25*sin(live+a.z),.43*cos(live*.44+a.x),.24*sin(live*.38+a.y))
   "barge":
    # Continuous lane around the west reach, clear of the bridge piers.
    var phase: float=live*.072+a.x*.12
    n.position=Vector3(-14.+20.*sin(phase),.40+.019*sin(live*1.4+a.x),-70.+3.7*cos(phase))
    n.rotation.y=atan2(3.7*sin(phase),20.*cos(phase))
   "wall":
    var f=smoothstep(79.4+a.x*.18,80.6+a.x*.18,t)
    n.position=a+Vector3(.25*sin(a.x),.25-a.y,-.32*a.y)*f
    n.rotation.x=f*1.52
   "hit":
    if not body_tracks.has(n):
     body_tracks[n]=STORY_PHYSICS.trajectory(a,Vector3(2.85,7.15,-1.03),Vector3(.34,-.53,4.2),Vector3(.48,.422,.54),-3.48,false)
    n.transform=STORY_PHYSICS.at(body_tracks[n],maxf(0.,t-331.),Vector3(.48,.422,.54),-3.48)
   "food":n.visible=true
   "bat":
    n.visible=t>=327.65 and t<333
    n.rotation.z=-1.52+smoothstep(330.6,331.22,t)*PI
    n.position.z=a.z+clampf(331-t,-2,2)
   "chip":n.scale=Vector3.ONE*(1-.96*smoothstep(44.97,46.24,t))
   "map":n.position.x=a.x+1.23*(1-smoothstep(125,132,t))
   "note":
    # One suspended throw in the tube chapter, then the capsule rests.
    var f: float=smoothstep(371.8,374.5,t)
    n.position=a+Vector3(1.34*f,.21*sin(PI*f),-.22*f)
    n.rotation.z=-.37*sin(PI*f)
   "spin":n.rotation=Vector3(live,live*1.3,0);n.position.y=a.y+.2*sin(live*2+a.x)
   "door":n.position.x=a.x+sign(a.x)*1.52*(1-smoothstep(2,5,abs(p.z+15)))
   "paper":
    n.position.x=a.x+.31*sin(live+a.y+a.z)
   "ripple":
    var phase: float=live*.83+n.get_meta("phase")
    n.position=a+Vector3(.14*sin(phase),.002*sin(phase),.066*cos(phase))
    n.scale.x=.58+.38*sin(phase*.83)
    n.material_override.albedo_color.a=.12+.19*pow(.5+.5*sin(phase),2.)
   "leaf":
    # Surface drift: y stays on the lake, and the ripple never leaves its edge.
    var v: float=live*(.32+.045*sin(a.z*4.))+a.z+a.x
    n.position=a+Vector3(.19*sin(v),.008*sin(v*1.7),.12*cos(v))
    n.rotation=Vector3(.047*sin(v*1.83),a.x+.49*sin(v),.05*cos(v))
   "vanish":n.visible=t<404.2 or t>=410.6
   "wing":n.visible=level!=9 or t<404.2 or t>=410.6;n.rotation.z=sign(a.x)*(.35+.38*sin(live*4))
   "transport":
    # Keep the bat contact on the original timeline. Elsewhere this is one
    # pass of the same kind of vehicle, not a periodic teleport.
    var distance: float=-3.+(t-331.)*2.85 if level==6 else (t-350.)*3.2
    # The back of the street is closed by a row of houses at z=-12.67.
    # Roll away from a visible parking point rather than arriving through it.
    var offset: float=distance+9.37
    var u: float=clampf(offset/2.6,0.,1.)
    n.position.z=minf(45.,-9.37+(2.6*u*u*(2.-u) if offset<2.6 else offset))
    n.visible=distance<=45.
    for wheel in n.get_children():
     if wheel.get_meta("story_wheel",false):
      wheel.basis=Basis(Vector3.RIGHT,n.position.z/.32)*Basis(Vector3.BACK,PI/2.)
   "swing":n.rotation.y=.72-1.4*smoothstep(330.72,331.26,t)
   "post":
    var v=maxf(t-331.,0.)
    var drift: Vector3=n.get_meta("drift")
    n.visible=v>0.
    if n.visible:
     if not body_tracks.has(n):
      body_tracks[n]=STORY_PHYSICS.trajectory(a,drift,Vector3(drift.x*1.14,drift.y*.92,4.52+drift.z),Vector3(.23,.145,.012),-3.48,true)
     n.transform=STORY_PHYSICS.at(body_tracks[n],v,Vector3(.23,.145,.012),-3.48)

   "flag":n.rotation.x=1.5*smoothstep(312,314,t)*(1-smoothstep(316,318,t))
   "drop":
    var f: float=fposmod(live*.87+atan2(a.z,a.x)/TAU,1.)
    n.position=Vector3(a.x*(1.+.87*f),2.33+f*1.62-3.28*f*f,a.z*(1.+.87*f))
    var size: float=smoothstep(0.,.16,f)*(1.-smoothstep(.76,1.,f))
    n.scale=Vector3.ONE*size
    n.visible=size>.015
var bird=[]
var page
var subpage
var lens
var wallshape

var lamp
func props():
 match level:
  1:
   mobile(Vector3(0,.32,1.55),Vector3(.87,.64,.85),stone,"chip")
   panel(Vector3(5,1.8,-3),"Pschyrembel","257")
   solid(4,.59,2,1.6,1.18,1.3,W)
   ball(4,1.48,2,.56,.67,stone)
   for i in 7:ball(3.54+i*.15,1.8,2,.13,.14,R)
  2:
   for i in 7:
    for s in [-1,1]:
     var p=Vector3(-.69+.22*sin(i),2.73-i*.16,.23)
     mobile(p+Vector3(.02*s,.02*s,.03*s),Vector3(1.05-.12*i,.16,.03),B if s<0 else R,"map" if s>0 else "static")
  5:
   pass
  6:pass
  7,8:
   # In the dovecote yard the capsule had no tube to fly in and hung in the open sky.
   mobile(Vector3(-1.3,3.98,0),Vector3(.38,.24,.63),W,"note").visible=level==7
   for s in [-1,1]:text3(Vector3(7*s,3.45,.12),"A" if s<0 else "Б",.014,B)
  9:
   # A lit mortar and pestle identify the shop without a hovering sign.
   pole(0,4.27,4.10,.79,.24,"684f3f")
   pole(0,4.41,4.10,.99,.14,"b89268")
   beam(Vector3(-.14,4.42,4.11),Vector3(.37,4.87,4.11),.11,"c79e64")
   light(Vector3(0,4.6,4.50),"ffd48c",.83,2.5)
   for i in 4:box(-4.06,1.28+i*.035,1,.56,.03,.46,W)
   # The dispensing counter and glass bottles carry the reveal.
  10:
   subpage=text3(Vector3(0,1,1.1),"",.004,W)
   subpage.layers=0
  15:
   box(2,3.54,6,.06,1.08,.06,D)
  16:
   # Physical traces of four occupations: light, reels, files, tools.
   for j in 4:
    var shelf_z:float=-j*1.43
    box(2.42,2.24,shelf_z,.44,.10,.95,"694d40")
    for offset in [-.28,.28]:
     box(2.86,2.04,shelf_z+offset,.12,.31,.095,"534c45")
     beam(Vector3(2.87,1.99,shelf_z+offset),Vector3(2.34,2.17,shelf_z+offset),.055,"6a5e54")
   var spool=part(self,Vector3(2.23,2.535,-1.43),Vector3(.49,.49,.18),"ad956f",true)
   spool.rotation.x=PI*.5
   pole(2.27,2.52,.03,.24,.46,"c5a26c")
   for k in 4:
    var height: float=.32+.04*(k%2)
    box(2.28,2.29+height*.5,-2.86+(k-1.5)*.11,.28,height,.08,["9b6449","5d7379","b79869","9c7261"][k])
   for k in 3:beam(Vector3(2.18,2.34,-4.60+k*.20),Vector3(2.16,2.62,-4.67+k*.20),.053,"9d7e65")
  17,18,19,20:
   for i in 5:
    var p=Vector3(2.84,5.83+i*.67,6.7-i*.78)
    box(p.x+.14,p.y-.16,p.z,.47,.21,.56,"b09380")
    ball(p.x,p.y+.13,p.z,.26,.40,"a68874")
   box(-3,15.66,-11,1.3,1,.44,D)
   lamp=mobile(Vector3(-3,15.68,-10.75),Vector3(1.1,.76,.07),ice,"screen")
   page=text3(Vector3(-3,15.68,-10.69),"",.0026,D)
  23:
   solid(0,-.55,17,14,1.1,10,"746456")
   for j in 17:
    var d=5.6+j*.94
    var x=2.2*sin(j*.32)
    for k in 4:box(x+k-.9,.049,d,.98,.08,.91,["ac927b","bfaa8b","ae9f89"].pick_random())
    for side in [-1,1]:
     var f=x+side*2.7
     box(f,.65,d,.12,1.3,.12,wood)
     box(f,.83,d,.08,.12,1.4,wood)
     if j%4==1:
      pole(f,1.4,d,.14,2.8,D)
      pole(f,2.8,d,.38,.54,glow)
      pole(f,3.22,d,.69,.34,D,3)
      light(Vector3(f,2.6,d),"ffab49",1.3,4)
     for k in 4:
      ball(f+side*.65,.35,d+k*.22,.8,randf_range(.8,1.9),"345440")
   start=Vector3(-2,0,20)
  21:
   display=picture(articles[0],Vector3(0,2,.19),Vector2(5.42,3.98))
   page.hide()
   subpage.hide()
  25:
   preload("res://press/end_room1054.gd").new().dress(self)
   var plate=mobile(Vector3(1.39,1.076,.79),Vector3.ONE,"e3d3b0","food")
   var crock:=CylinderMesh.new()
   crock.radial_segments=24
   crock.top_radius=.359
   crock.bottom_radius=.245
   crock.height=.058
   plate.mesh=crock
   var heap=mobile(Vector3(1.39,1.124,.79),Vector3.ONE,"b99355","food")
   var grains:=SphereMesh.new()
   grains.radial_segments=9
   grains.rings=3
   heap.mesh=grains
   heap.scale=Vector3(.51,.103,.46)
   var single:=SphereMesh.new()
   single.radial_segments=5
   single.rings=2
   for i in 46:
    var r:=sqrt((i+.5)/46.)
    var angle:=i*2.39996323
    var g=mobile(Vector3(1.39+r*.237*cos(angle),1.126+.041*sqrt(1.-r*r),.79+r*.208*sin(angle)),Vector3.ONE,["d5b674","c2a062","ac8248"][i%3],"food")
    g.mesh=single
    g.scale=Vector3(.038,.021,.033)

  24:pass
func react(id,total):
 if lamp:
  lamp.visible=id>=438
  page.text="www." if id>=438 else ""
  if id==472:page.text="2007"
 if not page:return
 match level:
  1:subpage.text="258   ·   Petrophaga lorioti" if id>=50 else "257   ·   —"
  2:
   page.text=""
   subpage.text="Совпадение?" if id>=70 else "Два атласа"
  3:
   page.text="Словарь" if id<87 else ("Zzxjoanw" if id<100 else "esquivalience")
   subpage.text={73:"1903",87:"…",88:"[ ʃɔː ]",98:"Z   X   J   ?",100:"уклонение от обязанностей"}.get(id,"")
  4:
   page.pixel_size=.007
   page.text="Лиллиан" if id<131 else "Статья вымышлена"
   subpage.text={116:"Flags Up!",127:"1942 — 1973",130:"1975   ·   с. 1850",131:"[ нет фотографии ]"}.get(id,"1942 — 1973")
  15:
   page.text={395:"…",397:"Не пытайтесь нас найти",398:"Кускус   [ ▮▮▮   ]",400:"Отменено"}.get(id,"La séance   •   2004")
   page.pixel_size=.007
  21:
   page.text="Голубиная фотография" if id<525 else "История правок"
   page.pixel_size=.005
   subpage.text={515:"Посадочная площадка",518:"Pigeon photography",525:"править   ·   отменить",528:"Юлиус Нойброннер",532:"Висбаден → Кронберг"}.get(id,"[ статья ]")
  25:
   page.text="Кускус" if id==578 else "Сегодня"
   subpage.text="Открыто ссылок   %d"%total if id==571 and total else ("[ вчерашним ]" if id<578 else "Манная крупа")

var inspect_print=0
var prints=[]
var pigeon
var wings=[]
var aerostat
const PERIOD_RIG=preload("res://press/aerostat_0926.gd")
var period_rig:Node3D
func part(parent,pos,size,c,roundish=false):
 var m=MeshInstance3D.new()
 if roundish:
  m.mesh=SphereMesh.new()
  m.mesh.radial_segments=7
  m.mesh.rings=3
  m.scale=size
 else:
  m.mesh=BoxMesh.new()
  m.mesh.size=size
 m.material_override=StandardMaterial3D.new()
 m.material_override.albedo_color=Color(c)
 if level in [13,14,16]:
  m.material_override.albedo_texture=preload("res://press/patina.png")
  m.material_override.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
 elif c not in SURFACES_914.LIGHT:
  SURFACES_914.apply(m.material_override,SURFACES_914.category(c,1 if roundish else 0,level),.83 if roundish else 1.4)
 m.position=pos
 parent.add_child(m)
 return m

var lab_lamps:Array[OmniLight3D]=[]
func lab():
 start=Vector3(-4,0,6)
 exit=Vector3(6,0,4)
 sun.light_color=Color("ffb277")
 env.ambient_light_color=Color("adb9d1")
 env.ambient_light_energy=.33
 env.fog_light_color=Color("634760")
 env.fog_density=.007
 env.fog_sky_affect=.0
 sun.light_energy=.34
 sky_mat.sky_horizon_color=Color("ffcb94")
 sky_mat.sky_top_color=Color("453584")
 solid(0,-.25,1,16,.5,18,"392438")
 for i in 32:box(i*.5-7.75,.026,1,.48,.05,18,"65332f")
 solid(-5,2.7,-3.3,6,5.4,.4,"582d2b")
 solid(-7.9,2.7,1,.2,5.4,18,"582d2b")
 box(-4,5.4,2,8,.28,13,D)
 for i in 6:
  box(-4,5,8-i*2.35,8,.55,.3,wood)
  box(-7.6,2.5,8-i*2.35,.3,5,.3,wood)
 for j in 3:
  var z=j*3-1.6
  pole(-4,4.55,z,.05,1,D)
  pole(-4,4,z,.9,.55,"bd242e",3)
  ball(-4,3.8,z,.38,.31,glow)
  light(Vector3(-4,3.48,z),"ff924a",1.58,4.2)
 solid(-4.3,.51,-2.46,4.45,1.02,1.13,"")
 box(-4.3,1.06,-2.46,4.65,.12,1.2,D)
 box(-4,1.15,-2.47,2.55,.08,.91,W)
 box(-4,1.2,-2.47,2.4,.04,.84,"602120")
 # Test plates and the developing tray are viewed in the same piece of furniture.
 for side in [-1,1]:
  var x:float=-4.+side*1.95
  box(x,2.74,-2.84,.075,1.90,.12,"493945")
  box(x,1.21,-2.54,.18,.055,.26,"8a6555")
  for dy in [2.78,4.35]:box(x,dy,-2.77,.16,.09,.16,"ac7752")
 var frame_tex:=preload("res://art/surface914/wood.jpg")
 for j in 3:
  var rail=part(self,Vector3(-4,2.73+j*.76,-2.67),Vector3(4.05,.05,.06),"8f6c52")
  rail.material_override.albedo_texture=frame_tex
 for sx in [-1.17,1.34]:
  lab_lamps.append(light(Vector3(-4+sx,3.54,-1.27),"ffdda2",.32,3.55))
 box(-4.8,2.71,-2.78,5.6,.03,.03,G)
 for i in 2:
  var pic=MeshInstance3D.new()
  pic.mesh=QuadMesh.new()
  pic.mesh.size=Vector2(3.88,1.45)
  pic.material_override=ShaderMaterial.new()
  pic.material_override.shader=preload("res://press/print.gdshader")
  pic.material_override.set_shader_parameter("photo",preload("res://press/kron.png") if i==0 else preload("res://press/mainriver.png"))
  add_child(pic)
  prints.append(pic)
  var backing=part(pic,Vector3(0,0,-.031),Vector3(3.96,1.51,.053),"7c6449")
  backing.material_override.albedo_texture=frame_tex
  for s in [-1,1]:
   part(pic,Vector3(s*1.35,.72,.014),Vector3(.09,.24,.055),"b78652")
   part(pic,Vector3(s*1.35,.849,.005),Vector3(.027,.10,.045),"554151")
  var tag=text3(Vector3(0,-.86,.09),["Kronberg","Frankfurt"][i],.0035,W)
  tag.layers=0
  tag.reparent(pic,false)
  tag.position=Vector3(0,-.86,.09)
 var group=Sprite3D.new()
 group.texture=preload("res://press/flock.png")
 group.pixel_size=.003
 group.position=Vector3(-6.96,2.09,-2.91)
 add_child(group)
 solid(0,.66,-1.62,1.7,1.32,1.15,"")
 box(0,1.37,-1.62,1.87,.11,1.3,"cc975f")
 # The workbench reveals its author through apparatus and photographs.
 pigeon=Node3D.new()
 add_child(pigeon)
 build_bird(pigeon,true)
 light(Vector3(.5,3.6,.45),"ffdfa8",1.9,5)
 light(Vector3(2.8,3.4,-2.5),"a9c5ff",1.15,7)
 for j in 70:
  var x=randf_range(-32,32)
  var z=randf_range(-43,-12)
  var y=randf_range(-4,3)
  box(x,y-6,z,3.4,12,3,["bd7561","806271","d39472"].pick_random())
  pole(x,y+1,z,5,2.5,D,3)
  for k in 3:box(x+k-1,y-.8,z+1.53,.39,.72,.07,glow)
 aerostat=build_aerostat()
 for i in range(1,aerostat.get_child_count()):aerostat.get_child(i).hide()
 period_rig=PERIOD_RIG.new()
 period_rig.install(aerostat,self)

func expose(t):
 var lift=smoothstep(484.4,489.5,t)
 var second=smoothstep(493.28,493.84,t)*(1-smoothstep(495.30,496.38,t))
 if inspect_print:second=float(inspect_print==2)
 prints[0].position=Vector3(-4,1.45+.53*lift,-2.41-.34*lift)
 prints[0].rotation.x=-1.24*(1-lift)
 prints[0].material_override.set_shader_parameter("reveal",smoothstep(484.,490.,t))
 prints[0].material_override.set_shader_parameter("crop",0. if inspect_print else 1-smoothstep(496.35,498.4,t))
 prints[1].position=Vector3(-4,4.65-2.67*second,-2.63)
 prints[1].rotation.z=.014+.018*sin(PI*second)
 for j in lab_lamps.size():
  lab_lamps[j].light_energy=.32+.38*smoothstep(484.15,488.86,t)+.25*second
 # New light on the paper rail is reflected from the existing safelight, not a screen flash.
 pigeon.position=pigeon_route(t)
 pigeon.rotation.y=.61+.25*sin(t*1.8)+2.53*smoothstep(516.,518.,t)
 var velocity=pigeon_route(t+.02)-pigeon_route(t-.02)
 flap(t,t>516.5,velocity)
 aerostat.position=Vector3(6-(t-520)*.48,7+(t-525)*.19,-22)

func pigeon_route(t:float)->Vector3:
 var f=smoothstep(516.65,524.6,t)
 # Clear the corner of the actual workbench, then pass the open side of
 # the lab roof before gaining altitude and banking toward the balloon.
 var x: float=.96*sin(PI*clampf(f*.85,0.,1.))-6.86*smoothstep(523.,530.,t)
 var climb: float=4.*smoothstep(.09,.96,f)
 return Vector3(x,1.76+climb+3*smoothstep(524.,530.,t)+.016*sin(t*5)*f,-1.62-9*f)

func shot(t):
 var keys=[
 [482.74,Vector3(.32,2.12,1.36),Vector3(0,1.99,-1.55)],
 [484.30,Vector3(-1.43,2.02,2.89),Vector3(-2.50,1.42,-2.35)],
 [487.,Vector3(-4.6,1.86,.52),Vector3(-4,1.63,-2.4)],
 [491.54,Vector3(-4.36,2.04,-.67),Vector3(-4,1.96,-2.71)],
 [493.55,Vector3(-4.17,2.04,-.73),Vector3(-4,2.21,-2.69)],
 [494.12,Vector3(-4.17,2.04,-.89),Vector3(-4,1.96,-2.65)],
 [495.18,Vector3(-4.06,2.01,-.83),Vector3(-4,1.95,-2.66)],
 [496.30,Vector3(-4,2,-.68),Vector3(-4,1.99,-2.7)],
 [499.,Vector3(-4,2,-.89),Vector3(-4,2,-2.7)],
 [504.,Vector3(-4.66,1.98,-1.18),Vector3(-4.79,2.09,-2.7)],
 [507.8,Vector3(-3.48,1.93,-.7),Vector3(-3.43,2,-2.7)],
 [510.,Vector3(-1.4,1.8,.68),Vector3(0,2.22,-1.6)],
 [514.,Vector3(.2,2.1,.37),Vector3(0,2.12,-1.25)],
 [516.5,Vector3(.42,2.0,.56),Vector3(0,2.24,-1.55)],
 [518.02,Vector3(.52,2.13,.91),Vector3(.33,2.36,-2.61)],
 [520.,Vector3(.65,2.55,1.15),Vector3(-.65,3.75,-5)],
 [524.6,Vector3(.26,3.36,-1),Vector3(-.62,5.84,-10)],
 [527.88,Vector3(.16,4.42,-4.33),Vector3(1.45,7.17,-19.67)],
 [530.36,Vector3(0,4.7,-6),Vector3(1,7,-22)]]
 for i in range(1,keys.size()):
  var a=keys[i-1]
  var b=keys[i]
  if t<=b[0]:
   var u=smoothstep(a[0],b[0],t)
   return [a[1].lerp(b[1],u),a[2].lerp(b[2],u)]
 return [keys[-1][1],keys[-1][2]]

var archive=[preload("res://press/nad0.jpg"),preload("res://press/nad1.jpg"),preload("res://press/nad2.jpg"),preload("res://press/nad3.jpg"),preload("res://press/nad4.jpg")]
var projection
var messenger
var tabletop_pigeon: Node3D
var gears=[]
var display
var end_card
var end_line
var pointer
var pages=[preload("res://press/page0.png"),preload("res://press/page1.png"),preload("res://press/page2.png")]
func picture(texture,p,sz):
 var n=MeshInstance3D.new()
 n.mesh=QuadMesh.new()
 n.mesh.size=sz
 n.material_override=StandardMaterial3D.new()
 n.material_override.albedo_texture=texture
 n.material_override.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
 n.material_override.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 n.position=p
 add_child(n)
 return n

var sprite
func build_bird(root,apparatus):
 sprite=Sprite3D.new()
 root.add_child(sprite)
 sprite.texture=preload("res://art/carrier.png") if apparatus else preload("res://art/bird.png")
 sprite.hframes=1
 sprite.billboard=BaseMaterial3D.BILLBOARD_ENABLED
 sprite.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
 sprite.pixel_size=1.28/sprite.texture.get_height()
 sprite.position.y=.51 if level==24 else .32 # pond courier feet contact the .73 m bench
 sprite.alpha_cut=SpriteBase3D.ALPHA_CUT_DISCARD
func flap(t,flying,velocity:=Vector3.ZERO):
 if not is_instance_valid(sprite):return
 sprite.rotation.z=.09*sin(t*12) if flying else .024*sin(t*3.)
 sprite.flip_h=false
 if flying and Vector2(velocity.x,velocity.z).length_squared()>.000001:
  # Source birds face screen left; billboarding ignores the 3D root's yaw.
  var camera=get_viewport().get_camera_3d()
  if camera and not camera.is_position_behind(sprite.global_position):
   var at=sprite.global_position
   var travel=Vector3(velocity.x,0.,velocity.z).normalized()*.2
   sprite.flip_h=camera.unproject_position(at+travel).x>camera.unproject_position(at).x
func study():
 start=Vector3(0,0,4)
 exit=Vector3(0,0,-1)
 sun.light_energy=0
 env.ambient_light_color=Color("6574bf")
 env.ambient_light_energy=.25
 env.fog_density=.009
 env.fog_light_color=Color("1c1b46")
 solid(0,-.11,2,10,.22,10,"664331")
 solid(0,2.5,-2,10,5,.25,"2b344d")
 solid(0,2.5,6.8,10,5,.25,"2b344d")
 for side in [-1,1]:solid(side*4.85,2.5,2,.25,5,10,"292b49")
 box(0,5,2,10,.22,10,D)
 solid(0,.85,.1,5.6,.15,1.9,"664331")
 for s in [-1,1]:
  box(s*2.52,.41,.1,.23,.82,1.75,wood)
  box(s*2.62,1.51,-.39,.31,1.18,.62,"918e86")
  for k in 2:obj(Vector3(s*2.62,1.28+.47*k,-.05),Vector3(.25,.05,.25),D,2,Basis(Vector3.RIGHT,PI/2))
 box(0,1.03,-.21,1.55,.18,1.1,"91877e")
 var monitor=model(self,preload("res://press/crt.obj"),preload("res://press/bakelite.png"),Vector3(0,1.79,-.105))
 monitor.rotation.x=PI/2
 for i in 7:box(.57+i*.054,1.145,.416,.028,.02,.025,"595047")
 box(0,1.79,.335,1.79,1.27,.04,"3d4349")
 end_card=text3(Vector3(0,1.88,.364),"",.00192,"edf3ff")
 end_line=text3(Vector3(0,1.68,.364),"",.0021,"81ccff")
 display=picture(pages[0],Vector3(0,1.79,.363),Vector2(1.59,1.19))
 pointer=picture(preload("res://press/arrow.png"),Vector3(0,1.79,.38),Vector2(.065,.085))
 pointer.material_override.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
 box(.84,1.106,.425,.06,.021,.015,ice)
 box(-.1,.974,.78,1.72,.085,.48,"998d83")
 for j in 5:
  for i in 17:box(-.89+i*.098,1.027,.61+j*.082,.089,.036,.073,"d4c8ad" if i<14 else "887e7a")
 ball(1.13,1.006,.77,.24,.14,"b6aa89")
 box(1.72,1.54,-.22,.72,1.21,1.2,"999282")
 for j in 3:box(1.72,1.94-j*.135,.397,.61,.095,.044,D)
 for i in 9:box(1.49+i*.056,1.22,.4,.022,.28,.018,D)
 model(self,preload("res://press/cup.obj"),preload("res://press/stoneware.png"),Vector3(-1.61,.934,.42))
 for k in 9:
  var a=PI*k/8
  beam(Vector3(-1.77-.117*sin(a),1.14+.131*cos(a),.42),Vector3(-1.77-.117*sin(a+.38),1.14+.131*cos(a+.38),.42),.034,"d3b39c")
 pole(-1.61,1.33,.42,.305,.012,"301512")
 for i in 6:box(-1.7,.986+i*.105,-.43,.93,.098,.69,[D,"83412a","ba8441"].pick_random())
 pole(-2,1.85,-.54,.06,1.85,G)
 model(self,preload("res://press/shade.obj"),preload("res://press/stoneware.png"),Vector3(-2,2.55,-.54))
 light(Vector3(-2,2.52,-.04),"ff973b",3.9,4)
 light(Vector3(.22,1.91,.92),"7dbfff",1.48,3.6)
 for i in 9:
  var x=-4+i*.99
  box(x,2.7,-1.7,.9,3.6,.09,"11152b")
  for k in 10:
   if randf()<.35:box(x+randf_range(-.34,.34),1.2+k*.19,-1.62,.091,.09,.04,glow)
  box(x-.49,2.7,-1.56,.075,3.7,.24,D)
 for h in [1,3.2,4.5]:box(0,h,-1.56,9,.09,.24,D)
 for i in 10:
  box(3.76,.23+i*.41,.6,1.38,.064,3.8,wood)
  for j in 16:box(3.51,.44+i*.41,-1+j*.2,.51,randf_range(.23,.36),.17,["786053","923927","295558","ac9359"].pick_random())

func desktop(t):
 display.material_override.albedo_texture=pages[2 if t>31.8 else (1 if t>26 else 0)]
 pointer.position=Vector3(.49,2.15,.38).lerp(Vector3(-.25,1.43,.38),smoothstep(19,26,t))
 pointer.visible=t<31.8
 pointer.rotation.z=0

func cinema():
 projection=picture(archive[0],Vector3(-1,2.65,-5.7),Vector2(2.62,3.46))
 box(-1,3.76,6.6,1,.75,1.4,D)
 box(-1,4.75,6.6,.1,1.55,.1,D)
 ball(-1,3.73,5.83,.38,.38,ice)
 for s in [-1,1]:
  for i in 9:pole(-1+s*(3+i*.16),2.33,-5.88,.27,4.6,"741732" if i%2 else "ac2540")
 for j in 12:
  var z=-5+j*.92
  var x=1.-j/12.
  for side in [-1,1]:
   var p=Vector3(-1+side*x*1.84,3.72-x*1.34,z)
   light(p,"9bbced",.16,2.4)

var wing_cartons:Node3D
func machinery():
 var dress:bool=level in [18,19]
 if dress:
  # Transfer the axle loads to a wall-mounted timber bearing beam.
  box(-2.39,16.38,-11.91,3.54,.242,.16,"625349")
  for end in [-4.064,-.716]:
   beam(Vector3(end,16.32,-11.86),Vector3(end,15.77,-11.97),.082,"514846")
 for i in 3:
  var gear=Node3D.new()
  add_child(gear)
  gear.position=Vector3(-3.55+i*1.16,16.38,-11.6)
  gears.append(gear)
  gear.set_meta("rate",.53 if i%2==0 else -.53)
  if dress:
   gear.set_meta("phase",0. if i%2==0 else TAU/32.)
   var x:float=gear.position.x
   box(x,16.38,-11.80,.34,.315,.21,"49434a")
   beam(Vector3(x,16.38,-11.79),Vector3(x,16.38,-11.12),.12,"76695b")
   for k in [-1,1]:
    box(x+k*.109,16.50,-11.677,.035,.038,.020,"b2926d")
    box(x+k*.109,16.26,-11.677,.035,.038,.020,"b2926d")
  for j in 16:
   var a=j*TAU/16
   part(gear,Vector3(.53*sin(a),.53*cos(a),0),Vector3(.118 if dress else .146,.2,.17),"8c633e" if dress else "b47735").rotation.z=-a
   part(gear,Vector3(.45*sin(a),.45*cos(a),0),Vector3(.2,.15,.17),"765740" if dress else G).rotation.z=-a
   if j%4==0:part(gear,Vector3(.24*sin(a),.24*cos(a),0),Vector3(.08,.51,.12),"806449" if dress else G).rotation.z=-a
  part(gear,Vector3.ZERO,Vector3(.2,.2,.3),G,true)
  box(gear.position.x,15.75,-11.79,.15,1.42,.15,D)
 var carton_origins:=PackedVector3Array()
 for i in 22:carton_origins.append(Vector3(randf_range(-9,9),randf_range(17,26),randf_range(-58,-38)))
 wing_cartons=preload("res://press/wingcarton/flock.gd").new()
 wing_cartons.install(self,carton_origins)
 for i in (3 if level==20 else 0):mobile(Vector3(i*12,1,-69),Vector3(3.7,.52,1.5),"ffe490","barge")
var bug
var joints=[]
var teeth=[]
func pond():
 pond_banks()
 for i in 21:
  var a=PI*i/21+.25
  for j in 3:
   var radius: float=2.20+.96*j+.21*sin(i*2.17+j)
   mobile(Vector3(radius*cos(a),.128,-radius*sin(a)),Vector3(.14,.02,.08),"b87035" if j==0 else G,"leaf")
 for i in 68:
  var a=randf_range(.15,PI-.15)
  var x=4.75*cos(a)
  var z=-4.75*sin(a)
  pole(x,.41,z,.04,randf_range(.48,1.2),"827641")
  if i%3==0:ball(x,.91,z,.12,.4,"633821")
func pond_ripples():
 # Fine attenuated reflection strokes, laid almost on the surface instead
 # of opaque blocks visibly floating above the water.
 var m:=SurfaceTool.new()
 m.begin(Mesh.PRIMITIVE_TRIANGLES)
 var c:=Color.WHITE
 for i in 5:
  var begin: float=i*.2
  var end: float=(i+1)*.2
  var r0: float=.037*sin(begin*PI)
  var r1: float=.037*sin(end*PI)
  var p0:=Vector3(begin-.5,0,.13*begin*begin)
  var p1:=Vector3(end-.5,0,.13*end*end)
  aerial_face(m,p0-Vector3.BACK*r0,p0+Vector3.BACK*r0,p1+Vector3.BACK*r1,c)
  aerial_face(m,p0-Vector3.BACK*r0,p1+Vector3.BACK*r1,p1-Vector3.BACK*r1,c)
 var mesh:=m.commit()
 for i in 43:
  var phase: float=i*2.39996323
  var radius: float=4.5*sqrt((i+.5)/43.)
  var o=mobile(Vector3(radius*cos(phase),.113,radius*sin(phase)),Vector3.ONE,ice,"ripple")
  o.mesh=mesh
  o.rotation.y=.27*sin(i*3.14)+.13
  o.scale=Vector3(.67+.34*sin(i*.27),1.,.51)
  o.material_override.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
  o.material_override.cull_mode=BaseMaterial3D.CULL_DISABLED
  o.material_override.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
  o.material_override.albedo_color=Color(.63,.77,.82,.22)
  o.set_meta("phase",phase)

# Closed shoreline mesh; dry ground overlaps the water's rim so no blue
# cylinder side, flat grass underneath, or razor-straight bank shows.
func pond_point(angle:float,band:float,depth:float)->Vector3:
 var coast:float=4.94+.16*sin(angle*3.1)+.27*sin(angle*4.)+.18*cos(angle*7.)
 return Vector3(cos(angle)*(coast+band),depth,sin(angle)*(coast+band))

func pond_banks():
 var water:=SurfaceTool.new()
 var gravel:=SurfaceTool.new()
 water.begin(Mesh.PRIMITIVE_TRIANGLES)
 gravel.begin(Mesh.PRIMITIVE_TRIANGLES)
 var blue:=Color("2d5a78")
 var shallow:=Color("417079")
 for i in 52:
  var a: float=i*TAU/52.
  var b: float=posmod(i+1,52)*TAU/52.
  var v1:=pond_point(a,-1.35,.105)
  var v2:=pond_point(b,-1.35,.105)
  var r1:=pond_point(a,.045,.105)
  var r2:=pond_point(b,.045,.105)
  var e1:=pond_point(a,.40,.158+.033*cos(a*8.))
  var e2:=pond_point(b,.40,.158+.033*cos(b*8.))
  var d1:=pond_point(a,.93,.018)
  var d2:=pond_point(b,.93,.018)
  var along:=.85+.15*sin(a*2.7+.61)
  aerial_face(water,Vector3(0,.105,0),v2,v1,blue.lightened(.057*along))
  aerial_face(water,v1,v2,r2,blue.lerp(shallow,along*.39))
  aerial_face(water,v1,r2,r1,blue.lerp(shallow,along*.39))
  var wet:=Color("686154").lightened(.10*along)
  var bank:=Color("726b53").lerp(Color("87946d"),along*.65)
  aerial_face(gravel,r1,r2,e2,wet)
  aerial_face(gravel,r1,e2,e1,wet)
  aerial_face(gravel,e1,e2,d2,bank)
  aerial_face(gravel,e1,d2,d1,bank)
 water.set_material(preload("res://press/pond_grounds0946.gd").water())
 var node:=MeshInstance3D.new()
 node.mesh=water.commit()
 add_child(node)
 aerial_skin(gravel,"ground",.83)

# Handbuilt low-poly envelope. Alternating sewn gores share a continuous silhouette.
func build_aerostat() -> Node3D:
 var craft=Node3D.new()
 add_child(craft)
 var shape=[Vector2(.44,-2.62),Vector2(.76,-2.24),Vector2(1.46,-1.62),Vector2(2.08,-.83),Vector2(2.41,.03),Vector2(2.47,.84),Vector2(2.29,1.63),Vector2(1.86,2.25),Vector2(1.29,2.72),Vector2(.60,2.99),Vector2(.012,3.10)]
 var canvas=StandardMaterial3D.new()
 canvas.albedo_texture=preload("res://art/surface914/fabric.jpg")
 canvas.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
 canvas.vertex_color_use_as_albedo=true
 canvas.cull_mode=BaseMaterial3D.CULL_DISABLED
 canvas.roughness=1.
 var surf=SurfaceTool.new()
 surf.begin(Mesh.PRIMITIVE_TRIANGLES)
 surf.set_material(canvas)
 for i in 48:
  # Extra facet down the middle of each panel, not disconnected elliptical lobes.
  var tint=Color("dfbd83") if int(i/2)%3==0 else (Color("a44f39") if int(i/2)%3==1 else Color("b88658"))
  for j in range(shape.size()-1):
   for xy in [Vector2i(i,j),Vector2i(i+1,j),Vector2i(i+1,j+1),Vector2i(i,j),Vector2i(i+1,j+1),Vector2i(i,j+1)]:
    var angle=xy.x*TAU/48.
    var radius=shape[xy.y].x*(1.025 if xy.x%2 else .988)
    var pos=Vector3(sin(angle)*radius,shape[xy.y].y,cos(angle)*radius)
    surf.set_smooth_group(-1)
    surf.set_uv(Vector2(xy.x*.18,xy.y*.25))
    surf.set_color(tint.darkened(.11 if j<2 else (.10 if i%2 else 0.)))
    surf.add_vertex(pos)
 surf.generate_normals()
 var envelope=MeshInstance3D.new()
 envelope.mesh=surf.commit()
 craft.add_child(envelope)
 var basket=part(craft,Vector3(0,-3.69,0),Vector3(1.65,.89,1.40),"9b6640")
 SURFACES_914.apply(basket.material_override,"fabric",1.9)
 for y in [-4.16,-3.27]:
  part(craft,Vector3(0,y,0),Vector3(1.74,.095,1.49),"c6965d")
 for side in [-1,1]:
  for end in [-1,1]:
   var top=Vector3(.34*side,-2.43,.34*end)
   var bottom=Vector3(.77*side,-3.25,.65*end)
   var cable=part(craft,(top+bottom)*.5,Vector3(.039,top.distance_to(bottom),.039),"c9a876")
   cable.basis=Basis(Quaternion(Vector3.UP,(top-bottom).normalized()))
   part(craft,Vector3(.74*side,-3.72,.714*end),Vector3(.105,.86,.036),"563e3b")
  var sack=part(craft,Vector3(.42*side,-3.66,.768),Vector3(.31,.43,.20),"ae8260",true)
  SURFACES_914.apply(sack.material_override,"fabric",2.0)
 return craft

func flight():
 exit=Vector3(5,0,-8)
 start=Vector3(0,0,9)
 # The launch platform is a usable roof terrace, not a plank above the city.
 solid(0,-.24,1,16,.48,22,"786d72")
 box(0,-3.84,1,15.46,7.15,21.35,"765968")
 box(0,-.64,1,16.12,.25,22.08,"b79883")
 box(0,-.91,1,15.79,.16,21.78,"8c6b71")
 for side in [-1,1]:
  solid(side*7.78,.31,1,.28,.62,22.,"998181")
  box(side*7.78,.66,1,.40,.10,22.,"c1a291")
  for j in 7:
   box(side*7.735,-2.16,-7.4+j*2.83,.08,1.52,.83,"554755")
 for s in [[-2.37,10.92],[6.98,1.43]]:
  solid(s[0],.31,-9.76,s[1],.62,.28,"998181")
  box(s[0],.66,-9.76,s[1],.10,.40,"c1a291")
 solid(0,.31,11.77,15.4,.62,.28,"998181")
 box(0,.66,11.77,15.4,.10,.40,"c1a291")
 for side in [-1,1]:
  box(6.7*side,.019,1,.085,.038,21.3,"8c6b71")
  for j in 13:
   box(side*7.1,.023,-8.70+j*1.52,.92,.043,.073,"b79883")
 # Roof access and drainage give the launch site a use at human scale.
 # Two cheeks and two returns of the same terrace service trunk, with
 # a real shaft under Batman's hinged hatch and no hidden solid lid.
 for sx in [-1,1]:
  box(-6.19+float(sx)*.82,.61,-6.85,.46,1.22,2.6,"88767d")
  box(-6.19+float(sx)*.86,1.26,-6.85,.55,.14,2.78,"9b8788")
 box(-6.19,.61,-6.25,1.18,1.22,1.40,"88767d")
 box(-6.19,1.26,-6.25,1.17,.14,1.58,"9b8788")
 box(-6.19,.61,-7.98,1.18,1.22,.35,"88767d")
 box(-6.19,1.26,-8.07,1.17,.14,.34,"9b8788")
 box(-6.19,.62,-5.535,1.40,1.18,.12,"514855")
 for j in 4:
  box(-6.70+j*.34,.62,-5.46,.045,1.08,.054,"71606a")
 for direction in [-1,1]:
  var x:float=direction*7.37
  for j in 9:
   box(x,.081,-8.7+j*2.35,.17,.08,.23,"483f4b")
   for k in 3:
    box(x,.128,-8.77+j*2.35+k*.07,.134,.023,.02,"938185")
 # Cool open-sky fill and a low warm key; no pink opaque depth wash.
 env.ambient_light_color=Color("a5b1d2")
 env.ambient_light_energy=.41
 env.fog_density=.0072
 env.fog_light_color=Color("6d6177")
 env.fog_sky_affect=.27
 sun.light_color=Color("ffcca0")
 sun.light_energy=.94
 sun.rotation_degrees=Vector3(-19,-127,0)
 aerostat=build_aerostat()
 for i in range(1,aerostat.get_child_count()):aerostat.get_child(i).hide()
 period_rig=PERIOD_RIG.new()
 period_rig.install(aerostat,self)
 var fill=light(Vector3(4,1.8,5),"b6ccff",.45,13.)
 fill.reparent(aerostat,false)
 preload("res://press/paris1627/city.gd").new()._setup(self)

func flight_sidefront(p:Vector3,w:float,d:float,v:int):
 # True return elevations, visible as the camera tilts away from the balloon.
 var side:=1. if p.x<0. else -1.
 var face:=p.x+side*w*.5
 box(face,p.y-.40,p.z,.12,.08,d+.08,"a88c87")
 for row in 2:
  var y:=p.y-1.21-row*1.63
  if y< -6.55:continue
  for col in 2:
   var z:=p.z+(col-.5)*d*.50
   var height:=.96 if v%4!=0 else 1.16
   box(face+side*.019,y,z,.076,height+.15,.68,"a38b87")
   var occupied:=(v+col*13+row*7)%29 in [0,5,12,24]
   box(face+side*.068,y,z,.034,height,.49,"d5a176" if occupied else "413747")
   box(face+side*.093,y+.08,z,.030,.049,.46,"78616c")
   box(face+side*.102,y-height*.58,z,.22,.07,.81,"bca49a")
 if v%4==0:
  var z:=p.z+d*.45
  box(face+side*.082,p.y-2.18,z,.13,3.8,.14,"645061")

func aerial_face(s:SurfaceTool,a:Vector3,b:Vector3,c:Vector3,colour:Color):
 var normal: Vector3=(b-a).cross(c-a).normalized()
 for pt in [a,c,b]:
  s.set_color(colour)
  s.set_normal(normal)
  s.add_vertex(pt)

func aerial_skin(s:SurfaceTool,role:String,density:float):
 var material:=StandardMaterial3D.new()
 material.vertex_color_use_as_albedo=true
 material.cull_mode=BaseMaterial3D.CULL_DISABLED
 SURFACES_914.apply(material,role,density)
 s.set_material(material)
 var node:=MeshInstance3D.new()
 node.mesh=s.commit()
 add_child(node)

const captions99=["Джэксонвилл", "Луизиана, 2005", "Сельская почта", "Сельская почта, ок. 1910", "После ледяной бури", "Пер-Лашез, гравюра", "Париж, Пер-Лашез", "Сигнальный флажок", "Ящик в тени", "Почтовый ящик"]
var prints6=[preload("res://press/photo0.jpg"),preload("res://press/photo1.jpg"),preload("res://press/photo2.jpg"),preload("res://press/photo3.jpg"),preload("res://press/photo4.jpg"),preload("res://press/photo5.jpg"),preload("res://press/photo6.jpg"),preload("res://press/photo7.jpg"),preload("res://press/photo8.jpg"),preload("res://press/photo9.jpg")]
var articles=[preload("res://press/article0.png"),preload("res://press/article1.png"),preload("res://press/article2.png"),preload("res://press/article3.png"),preload("res://press/article4.png"),preload("res://press/article5.png"),preload("res://press/article6.png"),preload("res://press/article7.png")]

func insect():
  bug=Node3D.new()
  add_child(bug)
  for i in 5:
   var shell=model(bug,preload("res://press/shell.obj"),preload("res://press/chitin.png"),Vector3(0,1.32,-i*.61))
   shell.scale=Vector3(1.95-i*.18,1.58-i*.13,1.36)
   shell.rotation.x=-.19+i*.07
   for side in [-1,1]:
    part(bug,Vector3(side*(.76-.067*i),1.58,-i*.61),Vector3(.113,.14,.12),G,true)
  for side in [-1,1]:
   var feeler=part(bug,Vector3(.35*side,2.11,.24),Vector3(.047,.73,.047),D)
   feeler.rotation.z=-side*.49
   part(feeler,Vector3(0,.4,0),Vector3.ONE*.138,G,true)
  for s in [-1,1]:
   for i in 4:
    var hip=Node3D.new()
    bug.add_child(hip)
    joints.append(hip)
    hip.position=Vector3(s*.58,1.13,-i*.54)
    part(hip,Vector3(.4*s,.06,0),Vector3(.94,.16,.18),D).rotation.z=s*.28
    part(hip,Vector3(.96*s,-.41,.03),Vector3(.12,1.37,.14),"3c1a21").rotation.z=.34*s
   part(bug,Vector3(s*.4,1.56,.64),Vector3(.49,.54,.42),W,true)
   part(bug,Vector3(s*.38,1.53,.81),Vector3(.23,.27,.15),D,true)
   var jaw=part(bug,Vector3(s*.27,1,.92),Vector3(.17,.21,.78),"dfba7c")
   teeth.append(jaw)
   part(jaw,Vector3(-s*.076,0,.37),Vector3(.24,.18,.13),W)
  solid(0,.49,-1,2,1,3,"")

func model(parent,geo,tex,pos):
 var n=MeshInstance3D.new()
 n.mesh=geo
 parent.add_child(n)
 n.position=pos
 var material=StandardMaterial3D.new()
 material.albedo_texture=tex
 material.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
 material.cull_mode=BaseMaterial3D.CULL_DISABLED
 material.roughness=.74
 n.material_override=material
 return n
func basin():
 var assembly:=Node3D.new()
 assembly.name="BasinAssembly"
 add_child(assembly)
 model(assembly,preload("res://press/fountain.obj"),preload("res://press/patina.png"),Vector3.ZERO)
 var water:=ShaderMaterial.new()
 water.shader=preload("res://press/fountain1142.gdshader")
 for stage in [Vector2(4.48,.64),Vector2(2.42,2.24)]:
  var disk:=CylinderMesh.new()
  disk.top_radius=stage.x*.5
  disk.bottom_radius=stage.x*.5
  disk.height=.037
  disk.radial_segments=7
  var surface:=MeshInstance3D.new()
  surface.mesh=disk
  surface.position.y=stage.y+.011
  surface.material_override=water
  assembly.add_child(surface)
 for j in 18:
  var a=j*TAU/18
  part(assembly,Vector3(2.36*cos(a),.34,2.36*sin(a)),Vector3(.12,.12,.12),"b08249",true)
var flags=[]
func mailbox(x,d,i):
 var unit=Node3D.new()
 add_child(unit)
 unit.position=Vector3(x,1.52,d)
 if level==6 and i==0:unit.name="LeadMailbox037"
 var n=model(unit,preload("res://press/mail.obj"),preload("res://press/cobalt.png"),Vector3.ZERO)
 n.rotation.x=-PI/2
 part(unit,Vector3(0,.03,.515),Vector3(.58,.1,.036),D)
 part(unit,Vector3(0,.096,.53),Vector3(.63,.04,.063),W)
 var hinge=Node3D.new()
 unit.add_child(hinge)
 hinge.position=Vector3(.48,-.17,.1)
 part(hinge,Vector3(0,.34,0),Vector3(.05,.71,.06),R)
 part(hinge,Vector3(0,.63,.11),Vector3(.065,.19,.28),R)
 if level in [6,7]:flags.append(hinge)
 var number=text3(Vector3(0,-.17,.515),"%03d"%(37+i*6),.0025,W)
 number.reparent(unit,false)
 if level in [6,7] and i>0:
  _mailbox_recipient(unit,i)
 if level==6 and i==5:movers.append([unit,unit.position,"hit"])
 else:solid(x,1.52,d,.93,.71,1,"")
 return unit

func _mailbox_recipient(unit:Node3D,i:int) -> void:
 # Names belong to physical mail slots, not a subtitle or an interactive HUD.
 # Box 037 already has a large physical address; never add a duplicate.
 var ids:PackedStringArray=["H. POTTER","MR. FREEMAN","JANE DOE","ALAN SMITHEE","JOHN DOE","WALTER WHITE","ПЕЧКИН И. И.","ДЕДУ МОРОЗУ"]
 var strip:=part(unit,Vector3(0,-.321,.505),Vector3(.635,.133,.026),"978b68") as MeshInstance3D
 strip.material_override.albedo_texture=preload("res://press/patina.png")
 strip.material_override.albedo_color=Color("314866")
 strip.material_override.roughness=.38
 for side in [-1,1]:
  var rivet:=part(unit,Vector3(.286*side,-.326,.526),Vector3(.031,.029,.012),"baa277",true) as MeshInstance3D
  rivet.material_override.metallic=.55
 var note:=text3(Vector3(0,-.315,.523),ids[i],.00116,"fff0c8",0.0,"sign") as Label3D
 note.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
 note.reparent(unit,false)

func post_car():
 var car=Node3D.new()
 add_child(car)
 var x=-3.48 if level==6 else -6.
 car.position=Vector3(x,.12,0)
 movers.append([car,car.position,"transport"])
 var st=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 var profile=[[-1.95,.76,.62],[-1.77,.86,.92],[-1.39,.86,.94],[-.98,.735,1.51],[.44,.735,1.49],[.99,.85,.96],[1.84,.85,.81],[1.99,.76,.66]]
 for j in range(1,profile.size()):
  var v=[]
  for k in [j-1,j]:
   var a=profile[k]
   v.append([Vector3(-.84,.31,a[0]),Vector3(-.86,minf(a[2],.91),a[0]),Vector3(-a[1],a[2],a[0]),Vector3(a[1],a[2],a[0]),Vector3(.86,minf(a[2],.91),a[0]),Vector3(.84,.31,a[0])])
  for f in 5:
   for q in [0,1,2,2,1,3]:
    var col="c63731"
    if (f in [1,3] and j in [3,4,5]) or (f==2 and j in [3,5]):col="274568"
    if j==4 and f==2:col=W
    st.set_color(Color(col))
    st.add_vertex(v[q%2][f+int(q/2)])
 st.generate_normals()
 var mat=StandardMaterial3D.new()
 mat.vertex_color_use_as_albedo=true
 mat.cull_mode=BaseMaterial3D.CULL_DISABLED
 SURFACES_914.apply(mat,"paint",1.3)
 st.set_material(mat)
 var hull=MeshInstance3D.new()
 hull.mesh=st.commit()
 car.add_child(hull)
 for s in [-1,1]:
  part(car,Vector3(0,.52,s*1.94),Vector3(1.59,.41,.13),"ce4032")
  part(car,Vector3(0,.36,s*2.03),Vector3(1.74,.116,.14),"d2c7af")
  part(car,Vector3(.83*s,.76,0),Vector3(.08,.053,3.8),W)
  part(car,Vector3(.8*s,1.2,-.25),Vector3(.075,.6,.063),"b9322d")
  part(car,Vector3(.63*s,.61,2.025),Vector3(.3,.18,.05),glow)
  part(car,Vector3(.94*s,1.02,.68),Vector3(.2,.14,.08),D)
  for side in [-1,1]:
   for i in 2:
    var tire=MeshInstance3D.new()
    tire.mesh=CylinderMesh.new()
    tire.mesh.radial_segments=12
    tire.mesh.top_radius=.32 if not i else .195
    tire.mesh.bottom_radius=tire.mesh.top_radius
    tire.mesh.height=.21 if not i else .06
    tire.rotation.z=PI/2
    tire.set_meta("story_wheel",true)
    tire.position=Vector3(s*(.82+.11*i),.32,side*1.2)
    tire.material_override=StandardMaterial3D.new()
    tire.material_override.albedo_color=Color("222032" if not i else "c3b6a2")
    SURFACES_914.apply(tire.material_override,"leather" if not i else "metal",2.0)
    car.add_child(tire)
 for j in 4:part(car,Vector3(0,.46+.069*j,2.025),Vector3(.76,.035,.05),D)
 if level==6:
  var bat=Node3D.new()
  car.add_child(bat)
  bat.position=Vector3(.78,1.15,.36)
  movers.append([bat,bat.position,"swing"])
  part(bat,Vector3(.88,.16,0),Vector3(1.78,.125,.11),"c27949").rotation.z=.17
  part(bat,Vector3(1.63,.29,0),Vector3(.78,.15,.15),"ffbc62").rotation.z=.17
  for i in 19:
   var paper=mobile(Vector3(-.57,1.49,-2.62),Vector3(.46,.29,.012),W,"post")
   part(paper,Vector3(.14,.07,.009),Vector3(.1,.088,.008),R)
   for j in 3:part(paper,Vector3(-.06,.02-j*.038,.009),Vector3(.19,.012,.008),D)
   paper.set_meta("drift",Vector3(randf_range(-2,3),randf_range(3,8),randf_range(-2,2)))

# Two batched textured skins; individual buildings never add draw calls.
func city_skin()->Array:
 var roofs:=SurfaceTool.new()
 var ends:=SurfaceTool.new()
 roofs.begin(Mesh.PRIMITIVE_TRIANGLES)
 ends.begin(Mesh.PRIMITIVE_TRIANGLES)
 return [roofs,ends]

func city_quad(mesh:SurfaceTool,a:Vector3,b:Vector3,c:Vector3,d:Vector3,tint:Color):
 aerial_face(mesh,a,b,c,tint)
 aerial_face(mesh,a,c,d,tint)

func city_row(p:Vector3,x:float,z:float,y:float)->Array:
 return [p+Vector3(-x,y,z),p+Vector3(x,y,z),p+Vector3(x,y,-z),p+Vector3(-x,y,-z)]

func city_wrap(mesh:SurfaceTool,bottom:Array,top:Array,tint:Color):
 for k in 4:
  var n=(k+1)%4
  city_quad(mesh,bottom[k],bottom[n],top[n],top[k],tint.darkened(.11 if k==2 else .035*(k%2)))

func city_roof(p:Vector3,w:float,d:float,roof_lines:Array,kind:int,tint:String,wall:String,detail:bool,variant:int):
 var roof:SurfaceTool=roof_lines[0]
 var plaster:SurfaceTool=roof_lines[1]
 var sw:=Color(tint)
 if level==20 and detail:
  sw=sw.lerp(Color("8d7883") if kind in [0,2,4] else Color("626d88"),.21)
 var a:=w*.5+.12
 var b:=d*.5+.12
 var cornice:=city_row(p,a,b,0.)
 var rise: float=minf(w,d)*([.25,.25,.32,.115,.22][kind])
 if kind in [0,4]:
  if kind==0:
   var west:=p+Vector3(-a,rise,0.)
   var east:=p+Vector3(a,rise,0.)
   city_quad(roof,cornice[0],cornice[1],east,west,sw)
   city_quad(roof,west,east,cornice[2],cornice[3],sw.darkened(.13))
   aerial_face(plaster,cornice[0]+Vector3.RIGHT*.13,west+Vector3.RIGHT*.13,cornice[3]+Vector3.RIGHT*.13,Color(wall))
   aerial_face(plaster,cornice[1]-Vector3.RIGHT*.13,cornice[2]-Vector3.RIGHT*.13,east-Vector3.RIGHT*.13,Color(wall))
   box(p.x,p.y+rise+.018,p.z,w+.3,.075,.13,"514a5c")
  else:
   var north:=p+Vector3(.17,rise,b)
   var south:=p+Vector3(.17,rise,-b)
   city_quad(roof,cornice[0],north,south,cornice[3],sw.darkened(.12))
   city_quad(roof,north,cornice[1],cornice[2],south,sw)
   aerial_face(plaster,cornice[0]+Vector3.FORWARD*.13,cornice[1]+Vector3.FORWARD*.13,north+Vector3.FORWARD*.13,Color(wall))
   aerial_face(plaster,cornice[3]+Vector3.BACK*.13,south+Vector3.BACK*.13,cornice[2]+Vector3.BACK*.13,Color(wall))
   box(p.x+.17,p.y+rise+.018,p.z,.13,.075,d+.3,"514a5c")
 elif kind==1:
  var ridge:=city_row(p,a*.59,b*.075,rise)
  city_wrap(roof,cornice,ridge,sw)
  city_quad(roof,ridge[0],ridge[1],ridge[2],ridge[3],sw)
 elif kind==2:
  var eave:=city_row(p,a*.85,b*.72,rise*.68)
  var ridge:=city_row(p,a*.66,b*.16,rise)
  city_wrap(roof,cornice,eave,sw.darkened(.10))
  city_wrap(roof,eave,ridge,sw.lightened(.11))
  city_quad(roof,ridge[0],ridge[1],ridge[2],ridge[3],sw)
  if detail:
   for q in ([-1,1] if variant%2==0 else [0]):
    var dw:=w*.15
    var u:float=p.x+q*w*.255
    var v:float=p.z+b*.86
    box(u,p.y+rise*.35,v,dw,rise*.66,.53,"72616f")
    box(u,p.y+rise*.39,v+.28,dw*.52,rise*.34,.057,"ffe490" if (variant+q)%3==0 else "252241")
    var c:=Vector3(u,p.y+rise*.70,v)
    var west:=c+Vector3(-dw*.66,0,.32)
    var east:=c+Vector3(dw*.66,0,.32)
    var ridge_at:=c+Vector3(0.,dw*.37,.32)
    aerial_face(plaster,west,ridge_at,east,Color(wall))
    city_quad(roof,west,ridge_at,ridge_at+Vector3.FORWARD*.55,west+Vector3.FORWARD*.55,sw)
    city_quad(roof,ridge_at,east,east+Vector3.FORWARD*.55,ridge_at+Vector3.FORWARD*.55,sw.darkened(.12))
 else:
  var deck:=city_row(p,a*.89,b*.87,.07)
  city_quad(roof,deck[0],deck[1],deck[2],deck[3],sw.darkened(.18))
  box(p.x,p.y+.13,p.z+b,w+.29,.37,.16,"9f8690")
  box(p.x,p.y+.13,p.z-b,w+.29,.37,.16,"9f8690")
  for s in [-1,1]:box(p.x+s*a,p.y+.12,p.z,.17,.35,d+.14,"a99092")
  box(p.x-w*.24,p.y+rise*.43,p.z-d*.11,w*.29,rise*.86,d*.39,"785f6d")
  box(p.x-w*.24,p.y+rise*.89,p.z-d*.11,w*.32,.15,d*.42,"514a5c")
  if detail and level==20:
   # The terrace is a usable roof, not a featureless dark lid.
   var pane_x:=p.x+w*.18
   var pane_z:=p.z-d*.14
   box(pane_x,p.y+.13,pane_z,w*.27,.21,d*.25,"a18a84")
   obj(Vector3(pane_x,p.y+.29,pane_z),Vector3(w*.23,.09,d*.21),"747b96",0,Basis(Vector3.RIGHT,-.21))
   for j in [-1,0,1]:
    obj(Vector3(pane_x+w*.073*j,p.y+.342,pane_z),Vector3(.048,.038,d*.21),"ae9e9c",0,Basis(Vector3.RIGHT,-.21))
 if variant%5<4:
  for s in ([1,-1] if detail and variant%4==0 else [1]):
   var chimney:float=rise*([.91,.73,.85,.77,.94][kind])+.34+(variant%3)*.10
   var z_shift:float=(.14 if kind!=4 else .06)*d
   var x_shift:float=(.12 if kind!=4 else .076)*w
   var foot:float=maxf(.20,chimney-.78)
   box(p.x+s*x_shift,p.y+(chimney+foot)*.5,p.z+z_shift,.46,chimney-foot,.53,"71586b")
   box(p.x+s*x_shift,p.y+chimney,p.z+z_shift,.58,.12,.66,"514565")
   if detail:box(p.x+s*x_shift,p.y+chimney+.145,p.z+z_shift,.22,.23,.22,"924e52")

func city_facade(p:Vector3,w:float,d:float,base:float,tone:String,style:int,variant:int,near:bool):
 var height:=p.y-base
 box(p.x,base+height*.5,p.z,w,height,d,tone)
 if height<1.6:return
 var face:=p.z+d*.5
 box(p.x,p.y-.15,p.z,w+.16,.17,d+.20,"c3a6a0")
 if style in [0,3]:
  box(p.x,base+.52,p.z,w+.03,1.05,d+.04,"7a6674")
 if style==3:
  var wing:=Vector3(p.x+w*.255,base+height*.50,p.z+d*.35)
  box(wing.x,wing.y,wing.z,w*.43,height*.87,d*.44,"9a7684")
  box(wing.x,base+height*.945,wing.z,w*.48,.18,d*.50,"79536b")
 if near and style in [0,2]:
  # Continuous stringcourses and rustication, distinct from wood storefronts.
  box(p.x,p.y-2.0,face+.024,w+.075,.13,.15,"c3a6a0")
  if style==0:
   for s in [-1,1]:box(p.x+s*w*.462,base+height*.54,face+.065,.15,height*.83,.18,"bd9c93")
 if near and style==4:
  var width:=w*.43
  box(p.x-w*.19,base+.74,face+.058,width,1.37,.17,"694d64")
  box(p.x-w*.19,base+1.50,face+.14,width*1.07,.23,.36,"967b6d")
 var columns:=2+(variant%3 if near else variant%2)
 var floors:=clampi(floori(height/(2.03 if near else 2.64)),1,3 if near else 1)
 for f in floors:
  var cy:=p.y-(1.14+float(f)*(1.90 if near else 2.36))
  if cy<base+.84:continue
  for col in columns:
   var x:=p.x+w*((col+.5)/columns-.5)*.81
   var lit:=(variant*17+f*7+col*13)%19
   var sw:="ffe490" if lit in [0,6] else ("ff945c" if lit==3 else "30283d")
   if level==20:
    # Dusk occupancy varies by floor and house; an occasional brighter room
    # gives the view depth without reinstating the uniform yellow grid.
    var upper=lit in [0,4,6,9,13,16] if near else lit in [0,6,11,16]
    sw="efcba1" if lit in [0,6] else ("cea681" if upper else "30283d")
   var aperture:=minf(1.11,w/(columns+1)*.68)
   var tall:=.92 if near else 1.15
   if style==1:tall*=1.13
   if near:
    box(x,cy,face+.013,aperture+.15,tall+.12,.075,"7f6471")
    if f<2 and style in [1,2]:box(x,cy-tall*.57,face+.074,aperture+.28,.08,.23,"d2bca4")
   box(x,cy,face+.058,aperture,tall,.036,sw)
   if near and lit in [0,3,6]:box(x,cy,face+.084,.038,tall,.018,"675461")
 if near and style==2:
  var y:=p.y-1.74
  box(p.x,y,face+.19,w*.76,.096,.43,"d2bca4")
  box(p.x,y+.43,face+.38,w*.77,.062,.06,"69515f")
  for i in 7:box(p.x+w*(i/6.-.5)*.73,y+.223,face+.38,.042,.38,.05,"69515f")
