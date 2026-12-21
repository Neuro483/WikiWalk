extends Node3D
## Drop-octagon wall regulator, adapting the period form to the film's larger stage scale.
## Everything is sampled by absolute scene time. This node owns the only clock transforms.
const START_PENDULUM:=783.75
const START_ESCAPEMENT:=784.06
const WOOD=preload("res://press/old_wood_floor.png")
const DARK_WOOD=preload("res://art/surface914/wood.jpg")
const METAL=preload("res://art/surface914/metal.jpg")
const FACE=preload("res://press/clock_octagon_dial.png")
var minute:Node3D
var hour:Node3D
var pendulum:Node3D
var escape:Node3D
var shell:Node3D
var latch:AudioStreamPlayer3D
var sound_time:=-1.
var sounding:=-1

func look(tex:Texture2D,c:String,rough:float,metallic:float,tri:=true)->StandardMaterial3D:
 var m:=StandardMaterial3D.new()
 m.albedo_texture=tex
 m.albedo_color=Color(c)
 m.roughness=rough
 m.metallic=metallic
 m.cull_mode=BaseMaterial3D.CULL_DISABLED
 m.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
 if tri:
  m.uv1_triplanar=true
  m.uv1_scale=Vector3(.51,.43,.68)
 return m

func item(parent:Node3D,m:Mesh,at:Vector3,mat:Material)->MeshInstance3D:
 var n:=MeshInstance3D.new()
 n.mesh=m
 n.material_override=mat
 parent.add_child(n)
 n.position=at
 return n

func group(parent:Node3D,label:String,at:Vector3)->Node3D:
 var n:=Node3D.new()
 n.name=label
 parent.add_child(n)
 n.position=at
 return n

func block(parent:Node3D,at:Vector3,sz:Vector3,mat:Material)->MeshInstance3D:
 var box:=BoxMesh.new()
 box.size=sz
 return item(parent,box,at,mat)

func tube(parent:Node3D,at:Vector3,r:float,h:float,mat:Material,segments:=24)->MeshInstance3D:
 var m:=CylinderMesh.new()
 m.top_radius=r
 m.bottom_radius=r
 m.radial_segments=segments
 m.height=h
 var n:=item(parent,m,at,mat)
 n.rotation.x=PI/2.
 return n

func join(st:SurfaceTool,a:Vector3,b:Vector3,c:Vector3,d:Vector3)->void:
 st.add_vertex(a);st.add_vertex(b);st.add_vertex(c)
 st.add_vertex(a);st.add_vertex(c);st.add_vertex(d)

func hoop(parent:Node3D,at:Vector3,profile:Array[Vector2],sides:int,offset:float,m:Material)->void:
 var surf:=SurfaceTool.new()
 surf.begin(Mesh.PRIMITIVE_TRIANGLES)
 for j in profile.size()-1:
  var left:Vector2=profile[j]
  var right:Vector2=profile[j+1]
  for i in sides:
   var a:=offset+TAU*float(i)/sides
   var b:=offset+TAU*float(i+1)/sides
   var u:=Vector2(cos(a),sin(a))
   var v:=Vector2(cos(b),sin(b))
   join(surf,Vector3(u.x*left.x,u.y*left.x,left.y),Vector3(v.x*left.x,v.y*left.x,left.y),
        Vector3(v.x*right.x,v.y*right.x,right.y),Vector3(u.x*right.x,u.y*right.x,right.y))
 surf.generate_normals()
 item(parent,surf.commit(),at,m)

func disc(parent:Node3D,at:Vector3,r:float,m:Material)->void:
 var st:=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 for i in 64:
  var a:=float(i)*TAU/64.
  var b:=float(i+1)*TAU/64.
  var points:=[Vector2.ZERO,Vector2(cos(b),sin(b)),Vector2(cos(a),sin(a))]
  for p in points:
   st.set_normal(Vector3.BACK)
   st.set_uv(Vector2(.5+p.x*.5,.5-p.y*.5))
   st.add_vertex(Vector3(p.x*r,p.y*r,0.))
 item(parent,st.commit(),at,m)

func forged(parent:Node3D,p:PackedVector2Array,z:float,mat:Material)->void:
 var s:=SurfaceTool.new()
 s.begin(Mesh.PRIMITIVE_TRIANGLES)
 var indices:=Geometry2D.triangulate_polygon(p)
 for i in range(0,indices.size(),3):
  for j in [2,1,0]:
   var v:=p[indices[i+j]]
   s.add_vertex(Vector3(v.x,v.y,z))
  for j in 3:
   var v:=p[indices[i+j]]
   s.add_vertex(Vector3(v.x,v.y,-z))
 for i in p.size():
  var a:=p[i]
  var b:=p[(i+1)%p.size()]
  join(s,Vector3(a.x,a.y,-z),Vector3(b.x,b.y,-z),Vector3(b.x,b.y,z),Vector3(a.x,a.y,z))
 s.generate_normals()
 item(parent,s.commit(),Vector3.ZERO,mat)

func build(parent:Node3D, in_workshop:=true)->void:
 name="HistoricClock"
 parent.add_child(self)
 position=Vector3(2.94,16.55,-11.57)
 shell=group(self,"OakDropOctagon",Vector3.ZERO)
 var walnut:=look(WOOD,"755341",.72,.0)
 var side:=look(DARK_WOOD,"583c35",.79,.0)
 var trim:=look(DARK_WOOD,"9b6550",.64,.0)
 var brass:=look(METAL,"c29a52",.43,.57)
 var brass_dark:=look(METAL,"806248",.49,.62)
 var steel:=look(null,"202529",.46,.53,false)
 var hand_rim:=look(null,"60483b",.48,.46,false)
 var enamel:=look(FACE,"fff5df",.76,.0,false)
 enamel.emission_enabled=true
 enamel.emission=Color("f1e0bb")
 enamel.emission_energy_multiplier=.045
 var patina_glass:=look(null,"937a5f",.24,.0,false)
 patina_glass.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
 patina_glass.albedo_color.a=.12
 # Wall-facing case is octagonal all the way through, not a circular badge on a flat wall.
 hoop(shell,Vector3.ZERO,[Vector2(1.48,-.17),Vector2(1.73,-.17),Vector2(1.86,-.04),Vector2(1.85,.29),Vector2(1.79,.42),Vector2(1.72,.47)],8,PI/8.,side)
 hoop(shell,Vector3.ZERO,[Vector2(1.80,.36),Vector2(1.78,.44),Vector2(1.72,.49),Vector2(1.70,.47)],8,PI/8.,walnut)
 hoop(shell,Vector3.ZERO,[Vector2(1.76,.463),Vector2(1.742,.495),Vector2(1.72,.48)],8,PI/8.,trim)
 hoop(shell,Vector3.ZERO,[Vector2(1.745,.314),Vector2(1.44,.292)],8,PI/8.,walnut)
 hoop(shell,Vector3.ZERO,[Vector2(1.625,.366),Vector2(1.57,.412),Vector2(1.50,.403),Vector2(1.438,.342)],48,0.,brass_dark)
 hoop(shell,Vector3.ZERO,[Vector2(1.59,.414),Vector2(1.54,.454),Vector2(1.48,.439),Vector2(1.438,.373)],48,0.,brass)
 disc(shell,Vector3(0.,0.,.367),1.455,enamel)
 # Cabinet mortised into the case; the window has rear lining, sides, a sill and a front grille.
 var tail:=group(shell,"GlazedPendulumCabinet",Vector3(0.,-1.97,0.))
 block(tail,Vector3(0.,-.11,-.05),Vector3(1.91,1.40,.18),side)
 for side_sign in [-1,1]:
  var x:float=float(side_sign)*.852
  block(tail,Vector3(x,-.13,.13),Vector3(.25,1.42,.47),walnut)
  block(tail,Vector3(.665*side_sign,-.13,.301),Vector3(.13,1.27,.164),trim)
  for yy in [-.45,.36]:
   tube(tail,Vector3(.791*side_sign,yy,.397),.049,.030,brass_dark,12)
 for y in [-.765,.36]:
  block(tail,Vector3(0.,float(y),.16),Vector3(1.87,.203,.49),walnut)
  var cap:=block(tail,Vector3(0.,float(y)+.026,.321),Vector3(1.70,.117,.18),trim)
  cap.rotation.x=.11
 var glass:=block(tail,Vector3(0.,-.165,.339),Vector3(1.22,1.16,.012),patina_glass)
 glass.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 # Twin holes and ferrules are fasteners in the dial, not labels sitting on the rim.
 for x in [-.47,.47]:
  tube(shell,Vector3(x,-.46,.376),.065,.017,brass_dark,18)
  tube(shell,Vector3(x,-.46,.388),.035,.015,steel,16)
 var axle:=group(self,"CentralCoaxialSpindle",Vector3(0.,0.,.392))
 tube(axle,Vector3(0.,0.,.048),.083,.115,brass_dark,20)
 hour=group(axle,"HourHand",Vector3(0.,0.,.064))
 forged(hour,PackedVector2Array([Vector2(-.042,-.13),Vector2(-.058,.42),Vector2(-.117,.60),Vector2(-.086,.735),Vector2(0.,.874),Vector2(.086,.735),Vector2(.117,.60),Vector2(.058,.42),Vector2(.042,-.13)]),.024,steel)
 minute=group(axle,"MinuteHand",Vector3(0.,0.,.134))
 forged(minute,PackedVector2Array([Vector2(-.031,-.23),Vector2(-.044,-.08),Vector2(-.035,.79),Vector2(-.072,.98),Vector2(0.,1.263),Vector2(.072,.98),Vector2(.035,.79),Vector2(.044,-.08),Vector2(.031,-.23)]),.018,steel)
 tube(minute,Vector3(0.,-.19,.005),.023,.053,hand_rim,10)
 tube(axle,Vector3(0.,0.,.179),.058,.060,brass,12)
 # Behind the door: a short ratchet and pendulum suspended from an actual steel arbor.
 var anchor:=Vector3(0.,-1.43,.14)
 tube(self,anchor,.087,.07,brass_dark,12)
 escape=group(self,"VisibleEscapement",anchor+Vector3(.30,-.10,.01))
 tube(escape,Vector3.ZERO,.111,.038,brass_dark,16)
 for i in 12:
  var a:=TAU*float(i)/12.
  var tooth:=block(escape,Vector3(.113*sin(a),.113*cos(a),.006),Vector3(.025,.055,.04),brass)
  tooth.rotation.z=-a
 pendulum=group(self,"SuspendedPendulum",anchor)
 block(pendulum,Vector3(0.,-.45,0.),Vector3(.028,.90,.027),steel)
 tube(pendulum,Vector3(0.,-.72,.025),.196,.064,brass_dark,28)
 tube(pendulum,Vector3(0.,-.72,.065),.179,.042,brass,28)
 tube(pendulum,Vector3(0.,-.72,.091),.031,.020,brass_dark,14)
 # Mount/door collision uses the existing workshop body's layer and does not occupy the camera aisle.
 if in_workshop:
  parent.solid(2.94,16.55,-11.38,3.54,3.48,.40,"")
  parent.solid(2.94,14.58,-11.42,1.81,1.36,.40,"")
  var reading:OmniLight3D=parent.light(Vector3(2.91,16.89,-9.43),"e6c399",.49,4.14)
  reading.omni_attenuation=1.36
 latch=AudioStreamPlayer3D.new()
 latch.name="RecordedEscapement"
 latch.stream=preload("res://press/clock_octagon_ratchet.ogg")
 latch.bus="Actions"
 latch.volume_db=-2.5
 latch.unit_size=2.7
 latch.max_distance=5.8
 add_child(latch)
 latch.position=anchor+Vector3(.29,-.10,.15)
 sample(0.)

func sample(t:float)->void:
 var beat:=maxf(0.,t-START_ESCAPEMENT)
 var steps:=floorf(beat)+smoothstep(.0,.11,fposmod(beat,1.))
 # One screen-second advances the repaired dial by one nominal minute, matching the prior beat.
 var angle:=deg_to_rad(6.)*steps
 minute.rotation.z=deg_to_rad(-48.)-angle
 hour.rotation.z=deg_to_rad(-304.)-angle/12.
 escape.rotation.z=deg_to_rad(15.)*steps
 var movement:=maxf(0.,t-START_PENDULUM)
 # The first click is the moment the moving rod crosses its neutral point.
 # Subsequent crossings, the escapement and the hands share one stroke clock.
 pendulum.rotation.z=.229*sin((t-START_ESCAPEMENT)*PI)*smoothstep(0.,.49,movement)

func silence()->void:
 if is_instance_valid(latch) and latch.playing:latch.stop()
 sound_time=-1.
 sounding=-1

func sync_audio(t:float,hold:bool)->void:
 var elapsed:=t-START_ESCAPEMENT
 var index:=floori(elapsed)
 var pitch:=1.12 if posmod(index,2)==1 else 1.0
 var age:=elapsed-float(index)
 var in_click:=index>=0 and index<4 and age*pitch<latch.stream.get_length()
 if not in_click:
  silence()
  return
 # A cut or seek can land inside a stroke. Start only its remaining
 # samples, never replay the attack from zero or carry an earlier stroke.
 var seeked:=sound_time>=0. and (t<sound_time-.002 or t-sound_time>.165)
 if index!=sounding or seeked:
  latch.pitch_scale=pitch
  latch.play(age*pitch)
  sounding=index
 latch.stream_paused=hold
 sound_time=t
