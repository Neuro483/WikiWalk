extends RefCounted
## Positioned in the scene, never parented to the view or HUD.
const WRAD=preload("res://art/arms1240/arms.glb")
const HIT_A := Vector3(-.31,.021,-2.52)
const HIT_B := Vector3(.69,.021,-2.58)
const STRIKE := Vector3(1.8,0.,-80.)
var palms:Node3D
var bones:Skeleton3D
var fingers:Array[int]=[]
var wrist_indices:Array[int]=[]
var shoulders:Array[int]=[]
var shoulder_home:Dictionary={}
var finger_rest:= {}
var wrists:= {}
var drops:Array[MeshInstance3D]=[]
var bubbles:Array[MeshInstance3D]=[]
var circles:Array[MeshInstance3D]=[]
var sea_drops:Array[MeshInstance3D]=[]
var sea_rain:Array[MeshInstance3D]=[]
var boat:Node3D
var red:Array[OmniLight3D]=[]
var mat:StandardMaterial3D
var contact_audio:AudioStreamPlayer
var contact_last:=-1.
const PUDDLE_HIT:=9.146
const CONTACT_POINT:=Vector3(.14,.02,-2.46)

func stop_contact_audio()->void:
 contact_last=-1.
 if is_instance_valid(contact_audio) and contact_audio.playing:contact_audio.stop()

func contact_sound(t:float,audible:bool)->void:
 if not is_instance_valid(contact_audio):return
 var age:=t-PUDDLE_HIT
 var active:=age>=0. and age<contact_audio.stream.get_length()
 if active and audible:
  if not contact_audio.playing or t<contact_last or t-contact_last>.17:
   contact_audio.stream_paused=false
   contact_audio.play(age)
 elif not active and contact_audio.playing:contact_audio.stop()
 contact_last=t

func _wet(parent:Node3D,mesh:Mesh,reflection:StandardMaterial3D)->MeshInstance3D:
 var item:=MeshInstance3D.new()
 item.mesh=mesh
 item.material_override=reflection
 item.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 parent.add_child(item)
 item.hide()
 return item

func install_street(set:Node3D)->void:
 contact_audio=AudioStreamPlayer.new()
 contact_audio.name="PuddleBodyImpact"
 contact_audio.stream=preload("res://sound/puddle_contact/Puddled-Fall.wav")
 contact_audio.bus="Actions"
 contact_audio.volume_db=-3.0
 set.add_child(contact_audio)
 palms=WRAD.instantiate() as Node3D
 palms.name="HandsAtTheWater"
 set.add_child(palms)
 palms.scale=Vector3.ONE*.121
 palms.hide()
 for skeleton in palms.find_children("*","Skeleton3D",true,false):
  bones=skeleton as Skeleton3D
  break
 if bones:
  for i in bones.get_bone_count():
   var identifier:=bones.get_bone_name(i).to_lower()
   if identifier.begins_with("finger"):
    fingers.append(i)
    finger_rest[i]=bones.get_bone_pose_rotation(i)
   if identifier.begins_with("shoulder"):
    shoulders.append(i)
    shoulder_home[i]=bones.get_bone_global_pose(i)
   if identifier.begins_with("wrist") and not "ik" in identifier:
    wrist_indices.append(i)
    wrists[i]=bones.get_bone_pose_rotation(i)
 for ob in palms.find_children("*","MeshInstance3D",true,false):
  var source:Material=ob.get_active_material(0)
  if source is StandardMaterial3D:
   var worn:=ShaderMaterial.new()
   worn.shader=preload("res://press/coat1330.gdshader")
   worn.set_shader_parameter("skin_map",source.albedo_texture)
   worn.set_shader_parameter("wool",preload("res://art/surface914/fabric.jpg"))
   ob.material_override=worn
 _coat()
 var sphere:=SphereMesh.new()
 sphere.radius=.5
 sphere.height=1.0
 sphere.radial_segments=5
 sphere.rings=3
 var water:=StandardMaterial3D.new()
 water.albedo_color=Color("94b8c2")
 water.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 for i in 48:drops.append(_wet(set,sphere,water))
 var s:=Shader.new()
 s.code="""shader_type spatial;
 render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
 uniform float ink=0.;
 void fragment(){
  float r=length(UV-.5);
  float foam=exp(-abs(r-.433)*80.)+.28*exp(-abs(r-.375)*59.);
  ALBEDO=vec3(.50,.73,.77);
  ALPHA=clamp(foam*ink,0.,.66);
 }"""
 var disc:=PlaneMesh.new()
 for i in 4:
  var ring:=_wet(set,disc,water)
  var line:=ShaderMaterial.new()
  line.shader=s
  ring.material_override=line
  circles.append(ring)

func _coat()->void:
 # The authentic WRAD mesh ends at the upper arms. A coat physically
 # connects their shoulder line to the viewer's trunk in rear views.
 var form:=[Vector4(.38,.46,.44,.49),Vector4(.18,1.85,.73,.32),Vector4(-.18,2.69,.99,.14),Vector4(-.61,2.64,1.09,.22),Vector4(-1.36,2.28,1.17,.23),Vector4(-3.28,1.76,1.02,.24)]
 var shell:=SurfaceTool.new()
 shell.begin(Mesh.PRIMITIVE_TRIANGLES)
 var sides:=14
 for j in range(form.size()-1):
  for i in sides:
   for item in [Vector2i(j,i),Vector2i(j+1,i),Vector2i(j,i+1),Vector2i(j,i+1),Vector2i(j+1,i),Vector2i(j+1,i+1)]:
    var row:Vector4=form[item.x]
    var theta:=TAU*float(item.y)/float(sides)
    shell.set_uv(Vector2(float(item.y)/4.3,float(item.x)/2.8))
    shell.add_vertex(Vector3(cos(theta)*row.y,row.x,row.w+sin(theta)*row.z))
 shell.generate_normals()
 var frame:=MeshInstance3D.new()
 frame.mesh=shell.commit()
 frame.name="CanvasCoatUnderTheShoulders"
 var cloth:=StandardMaterial3D.new()
 cloth.albedo_texture=preload("res://art/surface914/fabric.jpg")
 cloth.albedo_color=Color("4e656a")
 cloth.cull_mode=BaseMaterial3D.CULL_DISABLED
 cloth.roughness=.92
 frame.material_override=cloth
 palms.add_child(frame)

static func fall_shot(t:float,comfort:bool)->Array:
 var u:=clampf((t-.67)/8.57,0.,1.)
 var run:=Vector3(-.57+.66*u,1.58+.029*sin(t*8.4)-.08*u,5.1-7.5*u)
 # The torso comes to a near stop over the edge. For the last 0.53 s
 # the dominant displacement is gravity downwards, not a forward glide.
 var roll_in:=smoothstep(8.31,8.69,t)
 var lost:=maxf(0.,t-8.67)
 var speed:float=1. if not comfort else .57
 var skid:=smoothstep(7.43,7.77,t)*(1.-smoothstep(7.87,8.52,t))
 var x:=lerpf(run.x+.42*skid*speed,.14-.032*lost,roll_in)
 var z:=lerpf(run.z-.19*speed,-2.17-.22*smoothstep(8.67,9.24,t),roll_in)
 var y:=maxf(.049,lerpf(run.y,1.53,roll_in)-(4.62*lost*lost+.040*lost)*speed)
 var position:=Vector3(x,y,z)
 var tilt:=smoothstep(8.55,9.13,t)
 var horizon:=Vector3(.34+.68*u,1.17-.38*u,-5.7+2.32*u)
 var down:=position+Vector3(.038,-.88,-.28)*3.
 var aim:=horizon.lerp(down,tilt*(.94 if not comfort else .52))
 var old_walk:=Vector3(-.57+.66*u,1.58+.035*sin(t*8.4)-.43*u,maxf(-1.06,5.1-7.5*u))
 var prep:=smoothstep(6.0,6.45,t)
 var roll:=.013*sin(t*3.)+(.22*skid-.27*tilt+.094*smoothstep(9.15,9.24,t))*(1. if not comfort else .15)
 return [old_walk.lerp(position,prep),aim,lerpf(69.-10.*u,68.-5.*u,prep),lerpf(.017*sin(t*3.),roll,prep)]

func street(t:float)->void:
 var route:=fall_shot(t,false)
 var p:Vector3=route[0]
 palms.visible=(t>=7.48 and t<9.24)
 if palms.visible:
  var reach:=smoothstep(7.49,8.31,t)
  var hold:=smoothstep(8.42,8.782,t)
  var drown:=smoothstep(9.02,9.237,t)
  var lift:=sin(PI*smoothstep(7.86,8.75,t))*.11
  # The world-space fall ends on real pavement, not the current HMD pose.
  palms.position=(p+Vector3(-.014,-.89+.43*reach+lift,.26-.04*reach)).lerp(Vector3(.18,.455,-1.87),hold)
  palms.position.y-=.67*drown
  palms.rotation=Vector3(.29*(1.-hold)+.15*drown,.045+.05*sin(t*5.)*(1.-hold),.09*(1.-hold)-.014)
  var fan:=smoothstep(7.84,8.37,t)*(1.-.65*drown)
  if bones:
   for idx in shoulders:
    var at:Transform3D=shoulder_home[idx]
    var hand_sign:=signf(at.basis.y.x)
    at.basis=Basis(Vector3.UP,hand_sign*(.31+.14*reach))*at.basis
    bones.set_bone_global_pose(idx,at)
   for idx in fingers:
    var rest:Quaternion=finger_rest[idx]
    var bone_name:=bones.get_bone_name(idx).to_lower()
    var sign_y:=1.0 if bone_name.ends_with(".r") or bone_name.ends_with("_r") else -1.
    var curl:=.25*(1.-fan)
    var splay:=.11*fan*(1.0 if "pinky" in bone_name or "index" in bone_name else .35)
    bones.set_bone_pose_rotation(idx,rest*Quaternion(Vector3.RIGHT,curl)*Quaternion(Vector3.FORWARD,splay*sign_y))
   for idx in wrist_indices:
    var rest:Quaternion=wrists[idx]
    bones.set_bone_pose_rotation(idx,rest*Quaternion(Vector3.RIGHT,.29*hold*(1.-drown)-.20*(1.-reach)))
 for i in circles.size():
  var age:=t-(8.77+.065*float(i) if i<2 else 9.174+.019*float(i-2))
  circles[i].visible=age>=0. and age<.46
  if circles[i].visible:
   var at:=CONTACT_POINT if i>=2 else (HIT_A if i%2==0 else HIT_B)
   circles[i].position=at+Vector3(0,.002*float(i),0)
   circles[i].scale=Vector3.ONE*(.030+age*1.1)
   circles[i].material_override.set_shader_parameter("ink",(1.-age/.46)*.74)
 for i in drops.size():
  var age:=t-(6.45 if i<9 else (7.55 if i<17 else (8.76+.06*float(i%2) if i<31 else 9.172+.007*float(i%3))))
  var lifetime:=.27+.18*absf(sin(i*12.3))
  var ob:=drops[i]
  ob.visible=age>=0. and age<lifetime
  if not ob.visible:continue
  var base:=Vector3(-.07,.024,-.47) if i<9 else (Vector3(.21,.024,-1.35) if i<17 else (HIT_A if i%2==0 else HIT_B))
  var spread:=Vector3(cos(i*2.39),0.,sin(i*2.39))*(.65+.54*absf(sin(i*1.9)))
  if i>=31:
   base=CONTACT_POINT+Vector3(.04*sin(i*1.14),0.,.04*cos(i*2.7))
   spread*=2.6
  var vel:=(2.65 if i>=31 else 1.08)+1.6*absf(cos(i*4.05))
  ob.position=base+spread*age+Vector3.UP*(vel*age-4.9*age*age)
  ob.visible=ob.position.y>.028
  if i>=31:ob.visible=ob.visible and ob.position.distance_squared_to(p)>.024
  ob.scale=Vector3(.030,.066,.030)*maxf(.18,1.-age/lifetime)*(.64 if i>=31 else 1.)

func install_ocean(set:Node3D,kit:Node3D)->void:
 boat=kit.cast("Ship_Small",Vector3(7.,0.,-27.4),3.12,-.77)
 if boat:
  boat.name="ScaleShipOnTheWind"
  for a in range(2):
   var nav:=OmniLight3D.new()
   nav.light_color=Color("b26b58") if a==0 else Color("dbc490")
   nav.light_energy=.24
   nav.omni_range=1.45
   boat.add_child(nav)
   nav.position=Vector3(-.38+.76*float(a),1.01,.07)
   red.append(nav)
 var d:=SphereMesh.new()
 d.radius=.5
 d.height=1.
 d.radial_segments=5
 d.rings=3
 var mint:=StandardMaterial3D.new()
 mint.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 mint.albedo_color=Color("85aeb7")
 for i in 70:sea_drops.append(_wet(set,d,mint))
 var under:=mint.duplicate() as StandardMaterial3D
 under.albedo_color=Color("769fb0")
 for i in 22:bubbles.append(_wet(set,d,under))
 var rod:=BoxMesh.new()
 rod.size=Vector3(.009,.34,.009)
 var rain:=mint.duplicate() as StandardMaterial3D
 rain.albedo_color=Color("637d89")
 for i in 115:
  var line:=_wet(set,rod,rain)
  line.rotation.z=-.42
  line.rotation.x=.12
  sea_rain.append(line)

func storm(t:float,viewer:Vector3,surface:float,skull:Vector3,wrist:Vector3)->void:
 if is_instance_valid(boat):
  var overload:=smoothstep(11.45,13.07,t)
  boat.position=Vector3(6.6+(t-9.24)*.36,surface-.12,-26.0+.19*(t-9.24))
  var lift:=smoothstep(15.01,15.32,t)
  var jolt:=lift*(1.-smoothstep(15.37,16.06,t))
  boat.position.x+=lift*.94
  boat.position.z+=lift*1.92
  boat.position.y+=jolt*.38
  boat.rotation=Vector3(.14*sin(t*2.1)-jolt*.57,-.88+.14*sin(t*.71)+.31*lift,(.12+.11*overload)*sin(t*1.94+.5)+jolt*.47)
 for i in sea_rain.size():
  var age:=fposmod(i*.163-t*1.91,1.)
  var x:=sin(i*3.07)*15.+(age-.5)*3.
  var z:=cos(i*4.73)*17.-5.0
  var ob:=sea_rain[i]
  ob.position=Vector3(x,age*9.,z)
  ob.visible=t<16.45 and ob.position.distance_squared_to(viewer)>.66
 for i in bubbles.size():
  var age:float=t-9.24-.017*i
  var ob:=bubbles[i]
  var from:=Vector3(.0,-1.03,1.56)
  if t>15.72:
   age=t-15.88-.039*float(i)
   from=Vector3(.67,-1.34,.27)
  ob.visible=age>=0. and age<.76
  if ob.visible:
   ob.position=from+Vector3(.81*cos(i*2.4)+.24*age,1.9*age-.018*i,.91*sin(i*2.4)-.26*age)
   ob.scale=Vector3.ONE*(.022+.046*absf(sin(i*4.2)))*(1.-age*.64)
 for i in sea_drops.size():
  var at:=sea_drops[i]
  # Sheet of water drains from the distant figure, then a separate fan
  # travels from the grounded giant to the boat and then the viewer.
  if i<31:
   var a:=fposmod(i*.137+(t-11.0)*.62,1.)
   at.visible=t>=11.20 and t<15.62
   var source:=skull.lerp(wrist,.14*(i%4))
   at.position=source+Vector3((i%7-3)*3.6+.32*sin(t+i),-9.0-(i%6)*4.1-41.0*a*a,(i%4)*1.92)
   at.visible=at.visible and at.position.y>.24
   at.scale=Vector3(.085,.67,.085)*(1.-.50*a)
  else:
   var run:float=fposmod(i*.163,1.)
   var born:=14.23+run*(.17 if i<40 else 1.62)
   var age:=t-born
   at.visible=age>=0. and age<.61
   if at.visible:
    var origin:=STRIKE+Vector3(sin(i*5.81)*9.1,1.29+run*1.2,50.*(born-14.20))
    var dir:=Vector3(cos(i*2.39)*5.5,3.91+4.*absf(cos(i*4.)),6.7+sin(i*2.39)*4.90)
    at.position=origin+dir*age-Vector3.UP*7.9*age*age
    at.visible=at.position.y>.035
    at.scale=Vector3(.094,.253,.094)*(1.-age)
