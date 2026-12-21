extends Node3D
const BANK_ARCH:=preload("res://art/surface914/surfaces.gd")
const LINE:=[Vector3(-2.10,.10,-9.87),Vector3(.80,-.08,-12.52),Vector3(4.0,-.08,-13.51),Vector3(7.5,-.06,-14.38),Vector3(10.3,-.03,-14.69),Vector3(13.45,.17,-12.72),Vector3(16.55,.29,-10.56)]
const PERCH:=Vector3(10.98,.68,-14.33)
var wind_items:Array[Node3D]=[]
var on_ground:Node3D

func install()->void:
 name="QuietPondApproach"
 var outer:=SurfaceTool.new()
 outer.begin(Mesh.PRIMITIVE_TRIANGLES)
 var bank:=StandardMaterial3D.new()
 bank.albedo_color=Color("908979")
 bank.roughness=.91
 bank.cull_mode=BaseMaterial3D.CULL_DISABLED
 BANK_ARCH.apply(bank,"ground",1.24,true)
 if not bank.albedo_texture:
  bank.albedo_texture=preload("res://art/surface914/ground.jpg")
 outer.set_material(bank)
 for j in LINE.size()-1:
  var left:Vector3=LINE[j]
  var right:Vector3=LINE[j+1]
  for tier in 3:
   var a:=edge_point(left,tier)
   var b:=edge_point(right,tier)
   var c:=edge_point(right,tier+1)
   var d:=edge_point(left,tier+1)
   for p in [a,b,c,a,c,d]:
    outer.set_uv(Vector2(p.x,p.z)*.35)
    outer.add_vertex(p)
 outer.generate_normals()
 var mesh:=MeshInstance3D.new()
 mesh.name="ContinuousPlantedShoulder"
 mesh.mesh=outer.commit()
 add_child(mesh)
 var kit:=preload("res://scenery.gd").new()
 add_child(kit)
 kit.keep_original_materials=true
 var bench:Node3D=kit.fit("Bench",Vector3(11.02,.054,-14.39),Vector3(1.81,.86,.54),PI)
 bench.name="SouthBankBench"
 restore_baked_light(bench,Color("c5ab95"),.42)
 add_collision(bench,Vector3(11.02,.297,-14.39),Vector3(1.81,.47,.54))
 for at:Vector3 in [Vector3(1.62,-.13,-13.04),Vector3(4.62,-.15,-14.02),Vector3(7.14,-.143,-14.61),Vector3(9.46,-.08,-14.90),Vector3(12.37,-.07,-14.22),Vector3(14.55,.10,-12.35)]:
  var eligible:int=wind_items.size()
  at.z-=.78
  at.y-=.20
  var rock:Node3D=kit.fit("Rock_Medium_1",at,Vector3(.52+.20*cos(eligible*2.7),.30,.42),eligible*1.35)
  restore_baked_light(rock,Color("a7a08a"),.29)
  var fern:Node3D=kit.fit("Fern_1",at+Vector3(.29,.030,-.32),Vector3(.50,.45,.43),eligible*2.08)
  restore_baked_light(fern,Color("a4aa82"),.51)
  wind_items.append(fern)
  var grass:Node3D=kit.fit("Grass_Wispy_Tall",at+Vector3(-.25,.04,-.26),Vector3(.44,.49,.33),eligible*1.7)
  restore_baked_light(grass,Color("b1aa7f"),.45)
  wind_items.append(grass)
 for i in 5:
  var r:=6.34+.44*i
  var grass:Node3D=kit.fit("Grass_Wispy_Tall",Vector3(r,-.43,-11.08+.07*cos(i*3.1)),Vector3(.252,.49+.09*sin(i*3.3),.275),i*2.4)
  restore_baked_light(grass,Color("b1aa7f"),.45)
  wind_items.append(grass)

func restore_baked_light(root:Node3D,palette:Color,amount:float)->void:
 for mi in root.find_children("*","MeshInstance3D",true,false):
  for j in mi.mesh.get_surface_count():
   var mat:=mi.get_active_material(j) as StandardMaterial3D
   if not mat:continue
   var copy:=mat.duplicate() as StandardMaterial3D
   copy.emission_enabled=true
   copy.emission_texture=mat.albedo_texture
   copy.emission=palette
   copy.emission_energy_multiplier=amount
   mi.set_surface_override_material(j,copy)

func edge_point(v:Vector3,tier:int)->Vector3:
 return v+[Vector3.ZERO,Vector3(0,-.34,-.83),Vector3(0,-2.16,-3.08),Vector3(0,-4.89,-4.48)][tier]

func add_collision(_anchor:Node3D,at:Vector3,extent:Vector3)->void:
 var body:=StaticBody3D.new()
 body.position=at
 body.collision_layer=0 # Film walk uses the same legacy layer as the pond path.
 body.collision_mask=0
 var c:=CollisionShape3D.new()
 var shape:=BoxShape3D.new()
 shape.size=extent
 c.shape=shape
 body.add_child(c)
 add_child(body)
 body.set_meta("solid_bench",true)
 on_ground=body

func sample(t:float)->void:
 var lit:=t>=944.77
 visible=lit
 if is_instance_valid(on_ground):on_ground.collision_layer=(1<<15) if lit else 0
 if not lit:return
 for i in wind_items.size():
  if not wind_items[i]:continue
  var phase:float=t*2.7+wind_items[i].position.x*.57+i*.45
  wind_items[i].rotation.z=.115*sin(phase)+.035*sin(phase*1.9)
  wind_items[i].rotation.x=.066*sin(phase+.72)
