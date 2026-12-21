extends RefCounted
## Analytic rain impacts and suspended wet particles on the actual world path.
## All positions are reconstructed from playback time; no VIEW/SCREEN UVs.
var drops:Array[MeshInstance3D]=[]
var splashes:Array[MeshInstance3D]=[]
var handoff:Array[MeshInstance3D]=[]
var arch_bounds:=AABB(Vector3(-2.2,0.,-11.18),Vector3(4.4,4.2,.89))
var rng:=RandomNumberGenerator.new()

func _ring_material()->ShaderMaterial:
 var ripple:=Shader.new()
 ripple.code="""shader_type spatial;
 render_mode unshaded,cull_disabled,depth_draw_never,shadows_disabled;
 uniform float stamp=0.0;
 void fragment(){
   float d=length(UV-.5);
   float rr=mix(.02,.42,stamp);
   float ring=exp(-abs(d-rr)*86.);
   float ring2=exp(-abs(d-rr*.61)*95.)*.3;
   ALBEDO=vec3(.49,.65,.76);
   ALPHA=(ring+ring2)*.32*(1.-stamp)*(1.-stamp);
 }"""
 var m:=ShaderMaterial.new()
 m.shader=ripple
 return m

func make_rain(parent:Node3D)->void:
 rng.seed=81337
 var plane:=PlaneMesh.new()
 plane.size=Vector2(.44,.44)
 for i in 34:
  # More impacts around the existing walk and only outside the arch throat.
  var p:=Vector3(rng.randf_range(-2.62,2.62),.006,rng.randf_range(-11.25,6.1))
  if absf(p.x-.19)<1.70 and absf(p.z+2.58)<1.71:p.y=.016
  var x:=MeshInstance3D.new()
  x.name="RainPaverImpact_%02d"%i
  x.mesh=plane
  x.position=p
  x.material_override=_ring_material()
  x.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  x.set_meta("cycle",rng.randf_range(.55,1.26))
  x.set_meta("offset",rng.randf())
  parent.add_child(x)
  splashes.append(x)

func sample_rain(t:float,source:Array,viewer:Vector3)->void:
 for pair in source:
  var y:=fposmod(pair[2]-t*12.,10.)
  var pos:=Vector3(pair[1]+(y-5.)*.29,y,pair[0].position.z)
  pair[0].position=pos
  # The central opening of the stone arch remains dry below its lintel.
  var under_cover:=absf(pos.x)<1.50 and pos.z>arch_bounds.position.z and pos.z<arch_bounds.end.z and y<3.12
  var distance:=viewer.distance_to(pos)
  pair[0].scale=Vector3(.66,.62,.66)*lerpf(.72,1.,smoothstep(.42,1.22,distance))
  pair[0].visible=y>.15 and distance>.42 and not under_cover
 for item in splashes:
  var phase:=fposmod(t/float(item.get_meta("cycle"))+float(item.get_meta("offset")),1.)
  var p:=item.position
  var under_cover:=absf(p.x)<1.50 and p.z>arch_bounds.position.z and p.z<arch_bounds.end.z
  item.visible=phase<.62 and not under_cover
  item.material_override.set_shader_parameter("stamp",minf(phase/.62,1.))

func install_carry(city:Node3D)->void:
 rng.seed=713
 var sphere:=SphereMesh.new()
 sphere.radius=1.
 sphere.height=2.
 sphere.radial_segments=7
 sphere.rings=3
 var sm:=StandardMaterial3D.new()
 sm.albedo_color=Color(.42,.66,.72,.68)
 sm.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 sm.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
 sm.rim_enabled=true
 sm.rim=.24
 for i in 22:
  var n:=MeshInstance3D.new()
  n.name="CarryDroplet_%02d"%i
  n.mesh=sphere
  n.material_override=sm.duplicate()
  n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  var p:=Vector3(rng.randf_range(-1.85,1.85),rng.randf_range(.56,7.40),rng.randf_range(-.42,3.98))
  n.set_meta("world",p)
  n.set_meta("scale",rng.randf_range(.012,.036))
  n.hide()
  city.add_child(n)
  handoff.append(n)

func sample_carry(t:float)->void:
 for n in handoff:
  var age:=t-17.8
  var origin:Vector3=n.get_meta("world")
  var life:=.30+.54*(origin.y/7.40)
  n.visible=age>=0. and age<life
  if not n.visible:continue
  var q:=age/life
  n.position=origin+Vector3((origin.x/2.)*.26*q,(-.87-.8*origin.y)*q,-.46*q)
  var k:=float(n.get_meta("scale"))*(1.-.75*q)
  n.scale=Vector3(k,k*lerpf(1.,1.72,q),k)
  var m:StandardMaterial3D=n.material_override
  m.albedo_color.a=.62*(1.-smoothstep(.2,1.,q))

func submersion(e:Environment,key:DirectionalLight3D,t:float,set:int)->void:
 if t<15.67 or t>=19.42:
  if set==2:sample_carry(t)
  e.fog_density=.92
  e.fog_depth_begin=3.
  return
 var water:=smoothstep(15.80,17.26,t)
 var clear:=smoothstep(17.79,18.79,t)
 var wet:=water*(1.-clear)
 var tint:=Color("0c2330").lerp(Color("08090f"),smoothstep(16.56,17.68,t))
 e.background_color=e.background_color.lerp(tint,wet)
 e.fog_light_color=e.fog_light_color.lerp(tint,wet)
 # Do not bury the recognizable creature/television when the surface
 # has just passed. Near the join the near horizon closes in both sets.
 var depth:=smoothstep(16.55,17.73,t)*(1.-clear)
 if set==2:depth*=1.-.56*smoothstep(17.91,18.70,t)
 e.fog_enabled=e.fog_enabled or depth>.015
 e.fog_density=lerpf(.92,1.,depth)
 e.fog_depth_begin=lerpf(3.,.20,depth)
 e.fog_depth_end=lerpf(e.fog_depth_end,1.25,depth)
 e.ambient_light_energy*=lerpf(1.,.10,wet)
 key.light_energy*=lerpf(1.,.13,wet)
 if set==2:
  sample_carry(t)
