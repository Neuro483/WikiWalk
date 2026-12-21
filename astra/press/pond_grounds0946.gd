extends Node3D
## Give the original paving a planted hinterland and keep the bank continuous behind the arch.
const SOIL=preload("res://art/surface914/ground.jpg")
const SKY=preload("res://press/sky.jpg")
const WATER=preload("res://press/pond_water0946.gdshader")

static func water()->ShaderMaterial:
 var m:=ShaderMaterial.new()
 m.shader=WATER
 return m

static func playable(section:Node3D,land:ShaderMaterial,sky:ShaderMaterial)->void:
 var fill:=new()
 fill.name="GroundBeyondPondArcade"
 section.add_child(fill)
 fill.landscape(Vector3(7.,-4.92,-1.),119.,8.,.54)
 fill.copse(Vector3(7.,-4.92,-1.),true)
 fill.legacy_water()
 land.set_shader_parameter("mist",Vector3(.66,.62,.65))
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
  world.env.sky.sky_material.energy_multiplier=.69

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
 shader.code="shader_type spatial; render_mode unshaded, cull_disabled, fog_disabled; uniform sampler2D soil : source_color, repeat_enable, filter_nearest_mipmap; uniform vec3 near_ground : source_color; uniform vec3 far_ground : source_color; varying vec3 local_pt; void vertex(){local_pt=VERTEX;} void fragment(){ float d=length(VERTEX); float z=smoothstep(16.,61.,d); float grit=dot(texture(soil,local_pt.xz*.31).rgb,vec3(.27,.58,.15)); ALBEDO=mix(near_ground*(.67+.55*grit),far_ground,z); }"
 m.shader=shader
 m.set_shader_parameter("soil",SOIL)
 m.set_shader_parameter("near_ground",Color("54544b"))
 m.set_shader_parameter("far_ground",Color("514a5e"))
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
 var kit=preload("res://studio.gd").new()
 add_child(kit)
 kit.keep_original_materials=true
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
  var tree=kit.cast("TwistedTree_3" if i%3==0 else "CommonTree_1",Vector3(center.x+dx,y-.08,center.z+dz),height,i*2.39)
  tree.scale.x*=.86+.25*sin(i*1.52)
  for mi in tree.find_children("*","MeshInstance3D",true,false):
   for j in mi.mesh.get_surface_count():
    var original=mi.get_active_material(j)
    if original is StandardMaterial3D:
     var tint=original.duplicate() as StandardMaterial3D
     tint.albedo_color=Color("70756e") if str(original.resource_name).begins_with("Bark") else Color(["8d8670","717873","838a6b"][i%3])
     tint.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
     if baked:
      tint.emission_enabled=true
      tint.emission_texture=tint.albedo_texture
      tint.emission=Color("8d828b")
      tint.emission_energy_multiplier=.59
     mi.set_surface_override_material(j,tint)
