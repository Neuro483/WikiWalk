extends Node3D
## Give the original paving a planted hinterland and keep the bank continuous behind the arch.
const SOIL=preload("res://art/surface914/ground.jpg")
const SKY=preload("res://press/sky.jpg")
const WATER=preload("res://press/claude/pond_water.gdshader")
const DUSK=preload("res://art/claude/pond/pond_dusk.jpg")
const LEAVES=preload("res://art/claude/pond/leaves_ground.jpg")
const MOSS=preload("res://art/claude/pond/moss_ground.jpg")
const TURN:=-.07 # which part of the real park stands to the north

static var waters:Array=[]
static func water()->ShaderMaterial:
 var m:=ShaderMaterial.new()
 m.shader=WATER
 m.set_shader_parameter("pano",DUSK)
 m.set_shader_parameter("turn",TURN)
 m.set_shader_parameter("swan_white",load("res://art/claude/yard/swan_white.webp"))
 m.set_shader_parameter("swan_black",load("res://art/claude/yard/swan_black.webp"))
 waters=waters.filter(func(o):return is_instance_valid(o))
 waters.append(m)
 return m

static func dusk_dome(section:Node3D,at:Vector3)->void:
 preload("res://press/claude/panorama.gd").build(section,DUSK,at,260.,{lens=Vector3(0,1.55,0),turn=TURN},false)

static func playable(section:Node3D,land:ShaderMaterial,sky:ShaderMaterial)->void:
 var fill:=new()
 fill.name="GroundBeyondPondArcade"
 section.add_child(fill)
 fill.landscape(Vector3(7.,-4.92,-1.),119.,8.,.54)
 fill.copse(Vector3(7.,-4.92,-1.),true)
 fill.legacy_water()
 dusk_dome(section,Vector3(7.,0.,-1.))
 land.set_shader_parameter("mist",Vector3(.43,.39,.51))
 land.set_shader_parameter("story_dusk",.54)
 sky.set_shader_parameter("low",Vector3(.67,.58,.64))
 sky.set_shader_parameter("dusk_photo",SKY)
 sky.set_shader_parameter("high",Vector3(.32,.33,.51))
 sky.set_shader_parameter("dusk_mix",.44)
 sky.set_shader_parameter("sun_gain",.40)

static func authored(world:Node3D,id:int)->void:
 var fill:=new()
 fill.name="GroundBeyondPondArcade"
 world.add_child(fill)
 fill.landscape(Vector3(0.,-.12,0.),104.,9.2,0.)
 fill.copse(Vector3.ZERO,false)
 world.env.fog_density= .017 if id==24 else .0185
 world.env.fog_light_color=Color("8a7b91")
 world.env.fog_sky_affect=.075
 world.env.ambient_light_color=Color("b1b8cf")
 world.env.ambient_light_energy=.325 if id==24 else .38
 world.sun.light_color=Color("ffd1a7")
 world.sun.light_energy=.40 if id==24 else .45
 world.sun.rotation_degrees=Vector3(-23,-132,0)
 if world.env.sky.sky_material is PanoramaSkyMaterial:
  # PanoramaSky puts the middle of the picture to the south, the water shader to the north.
  world.env.sky.sky_material.panorama=DUSK
  world.env.sky.sky_material.energy_multiplier=1.
  world.env.sky_rotation.y=PI-TURN*TAU

func legacy_water()->void:
 # Exact radius and centre of the decorative lathe in build.py. Replace only
 # its tiled top: the support, bridge, paving and collision data are untouched.
 var st:=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 st.set_material(water())
 for i in 36:
  var a:=TAU*i/36.
  var b:=TAU*(i+1)/36.
  st.add_vertex(Vector3.ZERO)
  st.add_vertex(Vector3(10.49*cos(a),0,10.49*sin(a)))
  st.add_vertex(Vector3(10.49*cos(b),0,10.49*sin(b)))
 st.generate_normals()
 var surface:=MeshInstance3D.new()
 surface.name="WaterAboveBakedLathe"
 surface.mesh=st.commit()
 surface.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 add_child(surface)
 surface.position=Vector3(7.,-.442,-1.)

func terrain_y(c:Vector3,r:float,a:float)->float:
 return c.y+smoothstep(15.,29.,r)*(.21+.90*sin(a*5.+.6)+.46*cos(r*.33+a*3.1))*1.95

func landscape(center:Vector3,end:float,start:float,outer_raise:float)->void:
 var m:=ShaderMaterial.new()
 var shader:=Shader.new()
 shader.code="""shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;
uniform sampler2D soil : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D moss : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform vec3 near_ground : source_color;
uniform vec3 far_ground : source_color;
varying vec3 local_pt;
void vertex(){local_pt=VERTEX;}
void fragment(){
 float d=length(VERTEX);
 vec2 p=local_pt.xz;
 float turf=smoothstep(.35,.72,.5+.30*sin(p.x*.27+1.6*sin(p.y*.19))+.20*sin(p.y*.41-p.x*.13));
 vec3 c=mix(texture(soil,p*.30).rgb,texture(moss,p*.19+.31).rgb,turf);
 c*=mix(vec3(1.0),texture(soil,p*.037+.17).rgb*2.1,.35);
 ALBEDO=mix(c*near_ground,far_ground,smoothstep(20.,96.,d));
}"""
 m.shader=shader
 m.set_shader_parameter("soil",LEAVES)
 m.set_shader_parameter("moss",MOSS)
 m.set_shader_parameter("near_ground",Color("c0a9b8"))
 m.set_shader_parameter("far_ground",Color("4a4058"))
 var st:=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 st.set_material(m)
 for ring in 24:
  var r0:=lerpf(start,end,pow(float(ring)/24.,1.4))
  var r1:=lerpf(start,end,pow(float(ring+1)/24.,1.4))
  for i in 64:
   var a:=TAU*i/64.
   var b:=TAU*(i+1)/64.
   for r_a in [Vector2(r0,a),Vector2(r1,a),Vector2(r1,b),Vector2(r0,a),Vector2(r1,b),Vector2(r0,b)]:
    var r:float=r_a.x
    var an:float=r_a.y
    st.add_vertex(Vector3(center.x+cos(an)*r,terrain_y(center,r,an)+outer_raise*smoothstep(start,end,r),center.z+sin(an)*r))
 var mesh:=MeshInstance3D.new()
 mesh.name="ContinuousLowBank"
 mesh.mesh=st.commit()
 mesh.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 add_child(mesh)

func copse(center:Vector3,baked:bool)->void:
 if not is_inside_tree():
  tree_entered.connect(func():copse.call_deferred(center,baked),CONNECT_ONE_SHOT)
  return
 var sites:Array=[
  [-17.,-16.,5.8],[-22.,-10.,5.4],[-20.,1.,7.1],[-10.,-23.,6.9],[-6.,-17.,4.7],
  [1.,-20.,6.9],[8.,-16.,4.5],[14.,-16.5,6.6],[18.2,-11.,5.5],[23.,-2.,8.3],
  [21.,4.8,5.9],[16.4,10.,5.7],[10.,15.4,5.1],[-12.,15.,6.4],[-17.,9.,5.2],
  [26.,-23.,6.9],[-21.,-26.,8.5],[1.,-28.,7.1],[12.,-25.,5.9],[27.,5.1,7.3],
 ]
 for i in sites.size():
  if baked and i in [3,6,9,10,12,13]:continue
  var s:Array=sites[i]
  var dx:float=s[0]*(1.37 if baked else 1.)
  var dz:float=s[1]*(1.32 if baked else 1.)
  var v:=Vector2(dx,dz)
  var y:=terrain_y(center,v.length(),v.angle())
  var height:float=s[2]*(1.37 if baked else 1.)
  preload("res://press/claude/photo_tree.gd").plant(self,Vector3(center.x+dx,y-.16,center.z+dz),height*(1.62 if baked else 1.72),i*3+1,Color("dcd2d6"),i%2==0)
