extends Node3D
## The drawings, monitor and notice are all handled objects in the same room.
var screen:MeshInstance3D
var normal_relay1444:Texture2D
var normal_relay_filter1458:int
var relay_word1458:Label3D
const XP_SETUP1444=preload("res://art/clock1444/xp-39.png")
var power:MeshInstance3D
var paper:MeshInstance3D
var stand:Node3D
var wash:OmniLight3D
var signal_light:OmniLight3D
var copper:StandardMaterial3D
var stock_light:OmniLight3D
var work_lamp:OmniLight3D
var lamp_glass:StandardMaterial3D
var time_left1414:Label3D

func setup(room:Node3D, studio:Node3D, direction:Node3D):
 name="WorkshopDress642"
 room.add_child(self)
 var frame=surface("51423e",preload("res://press/plank_flooring_04.png"))
 var backing=surface("887c63",preload("res://press/old_wood_floor.png"))
 var clamp_m=surface("857966",preload("res://press/patina.png"))
 for item in studio.get_children():
  if not item is MeshInstance3D:continue
  match item.get_meta("caption",""):
   "Dome":
    item.position=Vector3(-4.81,16.91,-8.25)
    mount(item,.83,Color("c4b38e"),frame,backing,clamp_m)
   "Pantheon":
    mount(item,.87,Color("bdad8e"),frame,backing,clamp_m)
 if direction!=null:
  var detail:MeshInstance3D=direction.state.picture
  detail.position=Vector3(-4.81,16.47,-9.76)
  mount(detail,.77,Color("b8a892"),frame,backing,clamp_m)
 screen=room.get_node("Relay")
 relay_word1458=room.page as Label3D
 screen.material_override=screen.material_override.duplicate()
 normal_relay1444=screen.material_override.albedo_texture
 normal_relay_filter1458=screen.material_override.texture_filter
 screen.position.y-=.03
 var body=surface("615c4c",preload("res://press/bakelite.png"))
 var bezel=surface("302f2e",preload("res://press/patina.png"))
 var base=screen.position
 block(self,base+Vector3(0.,-.02,-.25),Vector3(1.24,.90,.48),body)
 block(self,base+Vector3(0.,-.45,-.18),Vector3(.68,.06,.36),bezel)
 block(self,base+Vector3(0.,.383,-.012),Vector3(1.24,.05,.058),bezel)
 block(self,base+Vector3(0.,-.39,-.012),Vector3(1.24,.062,.058),bezel)
 for s in [-1,1]:
  block(self,base+Vector3(.575*s,0.,-.013),Vector3(.069,.81,.062),bezel)
 for j in 8:
  block(self,base+Vector3(-.278+.039*j,-.394,.021),Vector3(.019,.011,.003),body)
 copper=surface("767453")
 copper.emission_enabled=true
 copper.emission=Color("dfab64")
 power=block(self,base+Vector3(.511,-.388,.023),Vector3(.019,.012,.007),copper)
 signal_light=room.light(base+Vector3(0.,.035,.25),"a7c7af",0.,1.24)
 signal_light.omni_attenuation=1.62
 # Prepared offcuts rest on a low rack beside the working area.
 var pile=Node3D.new()
 add_child(pile)
 pile.position=Vector3(-3.52,14.04,-8.22)
 pile.rotation.y=-.19
 for side in [-1,1]:
  block(pile,Vector3(0,.162,side*.54),Vector3(.66,.32,.11),frame)
  block(pile,Vector3(side*.27,.134,0),Vector3(.085,.17,1.34),frame)
 for i in 5:
  var stock=block(pile,Vector3((i%3-1)*.178,.355+.069*float(i/3),-.032*sin(i*3)),Vector3(.146+.015*(i%3),.062,1.07+.154*(i%3)),backing if i%2 else frame)
  stock.rotation.y=.041*sin(i*1.41)
 stock_light=room.light(pile.position+Vector3(.22,.68,.21),"f0c58e",0.,1.45)
 stock_light.omni_attenuation=1.45
 # The switch and the following pool of light have a visible practical source.
 var source=Vector3(-3.99,16.21,-10.51)
 for i in [0,1]:
  var arm=block(self,source+Vector3(.012+i*.10,-.29+i*.11,-.155),Vector3(.050,.29,.052),clamp_m)
  arm.rotation.x=-.62
 block(self,source+Vector3(.061,.07,0),Vector3(.39,.091,.31),frame)
 lamp_glass=surface("8d7863")
 lamp_glass.emission_enabled=true
 lamp_glass.emission=Color("f9d398")
 block(self,source+Vector3(.061,.011,0),Vector3(.31,.028,.23),lamp_glass)
 work_lamp=room.light(source+Vector3(.061,-.075,.045),"f9d398",0.,2.8)
 work_lamp.omni_attenuation=1.5
 paper=room.get_node("Notice")
 paper.material_override.albedo_color=Color("ebdbb3")
 stand=Node3D.new()
 add_child(stand)
 stand.transform=paper.transform
 # The notice is pegged to a clipboard resting on the chair, with a folded corner.
 block(stand,Vector3(0.,0.,-.024),Vector3(.764,.943,.035),frame)
 block(stand,Vector3(0.,.426,.008),Vector3(.26,.061,.025),clamp_m)
 var crease=block(stand,Vector3(.314,-.391,.005),Vector3(.071,.011,.006),clamp_m)
 crease.rotation.z=.78
 wash=room.light(Vector3(-2.44,15.92,-8.57),"ffdfb8",0.,2.15)
 wash.omni_attenuation=1.52

 # MoMA reproduction and small keeper's timing marks on the same wall.
 var at:=Vector3(-3.78,17.31,-11.55)
 var painting:=MeshInstance3D.new()
 var canvas:=QuadMesh.new()
 canvas.size=Vector2(.66,.468)
 painting.mesh=canvas
 var canvas_mat:=surface("cbb99d",preload("res://art/clock1414/dali.jpg"))
 canvas_mat.emission_enabled=true
 canvas_mat.emission_texture=canvas_mat.albedo_texture
 canvas_mat.emission_energy_multiplier=.24
 painting.material_override=canvas_mat
 block(self,at-Vector3(0,0,.028),Vector3(.73,.522,.039),frame)
 add_child(painting)
 painting.position=at
 timing_tag1414(Vector3(1.25,15.23,-11.57),"04:20",frame)
 timing_tag1414(Vector3(4.62,15.23,-11.57),"13:37",frame)
 timing_tag1414(Vector3(-3.40,15.16,-10.60),"11:11",bezel)
 var box1600:Node3D=preload("res://art/storm1414/police-box.glb").instantiate()
 box1600.name="PoliceBoxReturned"
 add_child(box1600)
 box1600.position=Vector3(.41,14.01,-10.83)
 box1600.rotation.y=-.20
 box1600.scale=Vector3.ONE*.65
 time_left1414=timing_tag1414(Vector3(-2.87,15.16,-10.60),"00:00",bezel)
 rabbit_repair_card(base,frame,clamp_m)

func rabbit_repair_card(base:Vector3,frame:StandardMaterial3D,clip:StandardMaterial3D) -> void:
 var stand1514:=Node3D.new()
 stand1514.name="WhiteRabbitRepairCard"
 add_child(stand1514)
 stand1514.position=base+Vector3(.91,-.28,.135)
 stand1514.rotation=Vector3(-.25,-.16,-.026)
 block(stand1514,Vector3(0,-.235,-.085),Vector3(.44,.037,.27),frame)
 var plate:=block(stand1514,Vector3(0,-.01,-.02),Vector3(.48,.425,.039),frame)
 plate.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 var order_material:=surface("cbb893",preload("res://art/clock1514/white_rabbit_repair.jpg"))
 order_material.emission_enabled=true
 order_material.emission_texture=order_material.albedo_texture
 order_material.emission_energy_multiplier=.29
 var order:=MeshInstance3D.new()
 var q:=QuadMesh.new()
 q.size=Vector2(.446,.331)
 order.mesh=q
 order.material_override=order_material
 stand1514.add_child(order)
 order.position=Vector3(0,-.003,.009)
 block(stand1514,Vector3(0,.167,.017),Vector3(.154,.022,.018),clip)


func timing_tag1414(pos:Vector3,value:String,backing:StandardMaterial3D)->Label3D:
 block(self,pos-Vector3(0,0,.007),Vector3(.26,.091,.029),backing)
 var text:=Label3D.new()
 text.text=value
 text.font_size=28
 text.outline_size=0
 text.pixel_size=.0022
 text.shaded=true
 text.modulate=Color("f3d9a1")
 add_child(text)
 text.position=pos+Vector3(0,0,.014)
 return text

func sample(t:float):
 var remain:=maxi(0,ceili(1040.65-t))
 time_left1414.text="%02d:%02d"%[int(remain/60.),remain%60]
 var awake:=smoothstep(752.97,753.28,t)
 var switched:=smoothstep(751.72,752.26,t)
 lamp_glass.emission_energy_multiplier=1.23*switched
 work_lamp.light_energy=.78*switched
 stock_light.light_energy=.68*smoothstep(755.88,758.27,t)*(1.-smoothstep(762.7,765.45,t))
 var busy:=smoothstep(765.70,768.20,t)*(1.-smoothstep(775.35,777.1,t))
 var setup_visible:=t>=753.19 and t<754.59
 if relay_word1458:relay_word1458.visible=not setup_visible
 screen.material_override.albedo_texture=XP_SETUP1444 if setup_visible else normal_relay1444
 screen.material_override.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS if setup_visible else normal_relay_filter1458
 screen.material_override.albedo_color=Color("e1e3df") if setup_visible else Color("a8a99d").lerp(Color("87928b"),busy)
 copper.emission_energy_multiplier=.09+awake*(.48-.21*busy)
 signal_light.light_energy=.24*awake*(1.-.53*busy)
 # This is the same empty chair seen before the verdict. The clipboard
 # stays on the seat; the approach and its pool of light reveal the paper.
 stand.show()
 paper.show()
 wash.light_energy=.58*smoothstep(795.71,797.80,t)*(1.-smoothstep(803.4,808.4,t))

func mount(pic:MeshInstance3D,scale_factor:float,tone:Color,frame:StandardMaterial3D,backing:StandardMaterial3D,clamp_m:StandardMaterial3D):
 var mount_node=Node3D.new()
 add_child(mount_node)
 mount_node.transform=pic.transform
 var size:Vector2=pic.mesh.size*scale_factor
 pic.mesh.size=size
 pic.material_override.albedo_color=tone
 pic.position+=pic.basis.z*.021
 block(mount_node,Vector3(0.,0.,-.036),Vector3(size.x+.112,size.y+.11,.070),frame)
 block(mount_node,Vector3(0.,0.,.005),Vector3(size.x+.042,size.y+.047,.02),backing)
 for s in [-1,1]:
  block(mount_node,Vector3(s*(size.x*.5-.045),size.y*.5-.043,.03),Vector3(.026,.023,.014),clamp_m)
func surface(color_code:String,tex:Texture2D=null)->StandardMaterial3D:
 var m=StandardMaterial3D.new()
 m.albedo_color=Color(color_code)
 m.roughness=.86
 m.albedo_texture=tex
 m.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
 return m
func block(parent:Node3D,at:Vector3,size:Vector3,mat:StandardMaterial3D)->MeshInstance3D:
 var inst=MeshInstance3D.new()
 var shape=BoxMesh.new()
 shape.size=size
 inst.mesh=shape
 inst.material_override=mat
 parent.add_child(inst)
 inst.position=at
 return inst
