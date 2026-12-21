extends Node3D
# A physical upper terrace behind the lane. The original stair and lens
# follow the same route; this only carries the previous lookout's geometry
# into the reverse hemisphere and stops the tile at a real threshold.
const SURF=preload("res://art/surface914/surfaces.gd")
func mat(tint:String,role:String)->StandardMaterial3D:
 var m:=StandardMaterial3D.new()
 m.albedo_color=Color(tint)
 SURF.apply(m,role,.81,true)
 return m
func box(at:Vector3,extent:Vector3,m:Material)->void:
 var shape:=BoxMesh.new()
 shape.size=extent
 var n:=MeshInstance3D.new()
 n.mesh=shape
 n.material_override=m
 add_child(n)
 n.position=at

func install()->void:
 name="RoofLanding1118"
 var terrace:=mat("d3c3a9","tile")
 terrace.albedo_texture=preload("res://art/paving.jpg")
 terrace.uv1_scale=Vector3.ONE*.67
 terrace.emission_enabled=true
 terrace.emission_texture=terrace.albedo_texture
 terrace.emission=Color("d9c6a9")
 terrace.emission_energy_multiplier=.24
 var ashlar:=mat("a18b81","brick")
 var coping:=mat("8f7364","stone")
 var mortar:=mat("635765","stone")
 var oak:=mat("674e47","wood")
 var cast=preload("res://studio.gd").new()
 add_child(cast)
 cast.keep_original_materials=true
 # Paving meets the old edge at z=19, with a matching world-space pattern.
 for z in [19.60,20.80,22.00,23.20,24.40]:
  box(Vector3(0.,3.945,z),Vector3(4.44,.093,1.20),terrace)
 box(Vector3(0.,3.79,22.01),Vector3(4.42,.235,6.01),ashlar)
 for s in [-1,1]:
  var x:float=2.28*s
  box(Vector3(x,4.14,22.),Vector3(.32,.33,6.0),ashlar)
  box(Vector3(x,4.345,22.),Vector3(.39,.085,6.0),coping)
  for z in [20.,21.92,23.82]:
   box(Vector3(x,4.65,z),Vector3(.145,.63,.162),oak)
  box(Vector3(x,4.95,21.98),Vector3(.10,.096,5.92),oak)
 # Timber and coping carry the recognizable horizontal lookout line.
 box(Vector3(0,4.385,24.83),Vector3(4.88,.75,.22),ashlar)
 box(Vector3(0,4.795,24.81),Vector3(4.91,.083,.32),coping)
 for i in 12:
  box(Vector3(-2.28+.414*i,5.12,24.81),Vector3(.08,.55,.09),oak)
 box(Vector3(0,5.43,24.82),Vector3(4.93,.105,.15),oak)
 # Asymmetric Parisian party walls hold the skyline without a flat card.
 for b in [[-5.15,21.95,8.35,1.],[5.16,25.24,10.05,-1.],[.69,29.4,8.77,1.]]:
  var x:float=b[0]
  var z:float=b[1]
  var h:float=b[2]
  var s:float=b[3]
  box(Vector3(x,h*.5-1.42,z+1.31),Vector3(4.66,h,3.54),ashlar)
  for level in [4.24,6.62]:
   for slot in [-1,1]:
    var q=cast.cast("Window_Wide_Round1",Vector3(x+.99*slot,level,z-.48),1.22,PI)
    q.scale.z*=.54
   box(Vector3(x,level-.087,z-.49),Vector3(4.73,.107,.223),coping)
  box(Vector3(x,h-1.45,z+1.31),Vector3(4.91,.155,3.6),mortar)
  cast.cast("Roof_RoundTiles_6x6",Vector3(x,h-1.49,z+1.26),1.49,PI)

 for position:Vector3 in [Vector3(-1.28,6.38,20.72),Vector3(1.72,6.34,25.08)]:
  var lamp=OmniLight3D.new()
  add_child(lamp)
  lamp.position=position
  lamp.light_color=Color("f7c596")
  lamp.light_energy=1.36
  lamp.omni_range=6.1
  lamp.shadow_enabled=false
