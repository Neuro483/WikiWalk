extends Node3D
const HIT:=547.49
const START:=Vector3(-6.19,1.334,-6.85)
const MID:=Vector2(.546,.44)
const OUT:=[Vector2(0,0),Vector2(.546,0),Vector2(1,0),Vector2(1,.44),Vector2(1,1),Vector2(.546,1),Vector2(0,1),Vector2(0,.44)]
const CUT:=[Vector2(.422,.256),Vector2(.547,.184),Vector2(.672,.286),Vector2(.706,.446),Vector2(.644,.683),Vector2(.520,.752),Vector2(.402,.647),Vector2(.374,.423)]
const DUST:=preload("res://press/patina.png")
const SLATE:=preload("res://press/paris1627/slate.jpg")
var surface:PackedVector3Array
var point:=Vector3.ZERO
var normal:=Vector3.UP
var cover:MeshInstance3D
var reveal:Node3D
var fragments:Node3D
var shards:Array[MeshInstance3D]=[]
var rays:Array[Vector3]=[]
var puffs:Array[MeshInstance3D]=[]
var flash:OmniLight3D
const FX=r"""
shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_never,shadows_disabled;
uniform sampler2D grain:source_color,repeat_enable,filter_nearest;
uniform float opacity;
uniform float drift;
void vertex(){MODELVIEW_MATRIX=VIEW_MATRIX*mat4(vec4(INV_VIEW_MATRIX[0].xyz*length(MODEL_MATRIX[0].xyz),0.0),vec4(INV_VIEW_MATRIX[1].xyz*length(MODEL_MATRIX[1].xyz),0.0),INV_VIEW_MATRIX[2],MODEL_MATRIX[3]);}
void fragment(){
 vec2 uv=floor(UV*44.0)/44.0;
 float n=texture(grain,uv*.84+vec2(drift,.11)).r;
 vec2 p=(uv-.5)*vec2(2.0,2.1);
 float l=length(p)+.31*(n-.5)+.07*sin(atan(p.y,p.x)*7.0+drift*12.0);
 ALBEDO=mix(vec3(.49,.36,.30),vec3(.90,.73,.60),n);
 ALPHA=opacity*(1.0-smoothstep(.35,.91,l))*(.5+.5*n);
}"""
func at(uv:Vector2)->Vector3:
 return surface[0].lerp(surface[1],uv.x).lerp(surface[3].lerp(surface[2],uv.x),uv.y)
func segment(city:Node3D,a:Vector3,b:Vector3,c:Vector3,d:Vector3,tint:Color)->void:
 surface=PackedVector3Array([a,b,c,d])
 point=at(MID)
 normal=(b-a).cross(d-a).normalized()
 if normal.y<0.:normal=-normal
 for i in CUT.size():
  var j:=(i+1)%CUT.size()
  city.quad("tiles",at(OUT[i]),at(OUT[j]),at(CUT[j]),at(CUT[i]),tint)
  city.face("tiles_bat_plug",at(CUT[i]),at(CUT[j]),point,tint)
func box3(parent:Node3D,p:Vector3,size:Vector3,m:Material)->MeshInstance3D:
 var mesh:=BoxMesh.new()
 mesh.size=size
 var node:=MeshInstance3D.new()
 node.mesh=mesh
 node.material_override=m
 parent.add_child(node)
 node.position=p
 return node
func cut_material(t:Texture2D,c:String)->StandardMaterial3D:
 var m:=StandardMaterial3D.new()
 m.albedo_texture=t
 m.albedo_color=Color(c)
 m.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
 m.roughness=.92
 return m
func timber(a:Vector3,b:Vector3,m:Material)->void:
 var bar:=box3(reveal,(a+b)*.5,Vector3(.09,a.distance_to(b),.10),m)
 bar.basis=Basis(Quaternion(Vector3.UP,(b-a).normalized()))
func install(plug:MeshInstance3D)->void:
 cover=plug
 reveal=Node3D.new()
 add_child(reveal)
 fragments=Node3D.new()
 add_child(fragments)
 var wood:=cut_material(preload("res://press/old_wood_floor.png"),"78534b")
 var roof:=cut_material(SLATE,"697687")
 var interior:=cut_material(DUST,"3b3038")
 for i in CUT.size():
  timber(at(CUT[i])-Vector3.UP*.067,at(CUT[(i+1)%CUT.size()])-Vector3.UP*.067,wood)
 for z in [-.043,.044]:
  var a:=at(Vector2(.434,MID.y+z))-Vector3.UP*.14
  var b:=at(Vector2(.658,MID.y+z))-Vector3.UP*.14
  timber(a,a.lerp(b,.25),wood)
  timber(b.lerp(a,.25),b,wood)
 box3(reveal,Vector3(point.x,1.415,point.z),Vector3(1.63,.045,2.01),interior).rotation.y=-.21
 for i in 12:
  var angle:=float(i)*2.39996323
  shards.append(box3(fragments,point,Vector3(.13+.039*(i%4),.065,.16+.03*(i%5)),wood if i%4==3 else roof))
  rays.append(Vector3(cos(angle)*(.9+.28*(i%4)),1.85+.29*(i%5),sin(angle)*(.83+.27*(i%3))))
 var shader:=Shader.new()
 shader.code=FX
 for i in 3:
  var q:=QuadMesh.new()
  q.size=Vector2(1.64,1.29)
  var o:=MeshInstance3D.new()
  o.mesh=q
  o.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  var m:=ShaderMaterial.new()
  m.shader=shader
  m.set_shader_parameter("grain",DUST)
  m.set_shader_parameter("drift",i*.263)
  o.material_override=m
  fragments.add_child(o)
  puffs.append(o)
 flash=OmniLight3D.new()
 flash.light_color=Color("f6c68b")
 flash.omni_range=2.3
 flash.position=point+normal*.42
 add_child(flash)
 sample(0.)
func sample(t:float)->void:
 if not is_instance_valid(cover):return
 var dt:=t-HIT
 cover.visible=dt<0.
 reveal.visible=dt>=0.
 fragments.visible=dt>=0.
 flash.light_energy=.94*(1.-smoothstep(.0,.13,dt)) if dt>=0. else 0.
 if dt<0.:return
 for i in shards.size():
  var o:=shards[i]
  var a:=minf(dt,.54+.026*(i%4))
  var offset:=Vector3(.36*cos(float(i)*4.),.058,.48*sin(float(i)*5.))
  var delta:=rays[i]*a+Vector3.DOWN*5.7*a*a+offset
  var floor_delta:=-(normal.x*delta.x+normal.z*delta.z)/normal.y
  if delta.y<floor_delta and Vector2(delta.x,delta.z).length()>.65:delta.y=floor_delta+.025
  o.position=point+delta
  o.visible=dt<.63 or Vector2(delta.x,delta.z).length()>.63
  o.rotation=Vector3(a*8.+i*.12,a*4.5,a*(-7. if i%2 else 6.))
 for i in puffs.size():
  var o:=puffs[i]
  var q:=maxf(0.,dt-.021*i)
  o.visible=dt>=.021*i and q<.51
  o.position=point+normal*(.42+q*1.04)+Vector3((i-1)*(.36+q),q*.75,(i-1)*.43)
  o.scale=Vector3.ONE*(.58+q*2.48)
  (o.material_override as ShaderMaterial).set_shader_parameter("opacity",(.87-.095*i)*(1.-smoothstep(.072,.51,q)))
func target(t:float)->Vector3:
 if t<=HIT:
  var u:=clampf((t-546.80)/(HIT-546.8),0.,1.)
  return START.lerp(point,u*u*(2.5-1.5*u))+Vector3.UP*(1.44*sin(u*PI))
 return point.lerp(point+Vector3(-.12,-2.36,-.09),smoothstep(HIT,HIT+.33,t))
