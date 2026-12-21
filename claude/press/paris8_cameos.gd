extends Node3D
var dancers:Array[Sprite3D]=[]
var bat:Sprite3D
var hatch:Node3D
var swinger:Sprite3D
var laputa:Sprite3D
const LAPUTA=preload("res://press/paris8_assets/laputa_036.png")

func actor(tex:Texture2D, frames:int, px:float, ink:Color)->Sprite3D:
 var s:=Sprite3D.new()
 s.texture=tex
 s.hframes=frames
 s.pixel_size=px
 s.centered=false
 s.offset=Vector2(-tex.get_width()/(2.*frames),0.)
 s.billboard=BaseMaterial3D.BILLBOARD_FIXED_Y
 s.alpha_cut=SpriteBase3D.ALPHA_CUT_DISCARD
 s.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
 s.modulate=ink
 add_child(s)
 return s

func setup():
 for j in 7:
  var s=actor(preload("res://press/paris8_assets/banana.png"),8,.033,Color("d8b27f"))
  dancers.append(s)
 swinger=actor(preload("res://press/paris8_assets/spider_arcade.png"),5,.018,Color("d4b8aa"))
 swinger.name="SegaSpiderArcade"
 swinger.hide()
 bat=actor(preload("res://press/paris8_assets/batman.png"),5,.034,Color("b8aebc"))
 _build_hatch()
 laputa=Sprite3D.new()
 laputa.name="LaputaThroughClouds"
 laputa.texture=LAPUTA
 laputa.billboard=BaseMaterial3D.BILLBOARD_ENABLED
 laputa.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
 laputa.pixel_size=.0094
 laputa.modulate=Color(.875,.816,.796,.83)
 add_child(laputa)
 laputa.hide()

func _hardware(parent:Node3D,at:Vector3,extent:Vector3,tint:String,kind:String)->void:
 var item:=MeshInstance3D.new()
 var solid:=BoxMesh.new()
 solid.size=extent
 item.mesh=solid
 var m:=StandardMaterial3D.new()
 m.albedo_color=Color(tint)
 preload("res://art/surface914/surfaces.gd").apply(m,kind,1.22,true)
 item.material_override=m
 parent.add_child(item)
 item.position=at

func _build_hatch()->void:
 hatch=Node3D.new()
 hatch.name="TerraceServiceHatch"
 add_child(hatch)
 hatch.position=Vector3(-6.19,1.325,-7.905)
 _hardware(hatch,Vector3(0,.022,.423),Vector3(1.165,.046,.846),"a1938d","wood")
 for x in [-.48,.48]:
  _hardware(hatch,Vector3(x,.049,.424),Vector3(.058,.041,.88),"826e58","metal")
  _hardware(self,Vector3(-6.19+x,1.317,-7.893),Vector3(.185,.146,.094),"695c60","metal")
 _hardware(hatch,Vector3(0,.073,.683),Vector3(.27,.056,.075),"aa957d","metal")
 for x in [-.38,.38]:
  _hardware(self,Vector3(-6.19+x,.57,-7.50),Vector3(.044,1.13,.052),"665d61","metal")
 for i in 5:
  _hardware(self,Vector3(-6.19,.14+float(i)*.22,-7.50),Vector3(.80,.044,.052),"625557","metal")


func sample(t:float):
 # The island exists in the depth buffer from the start. The opaque
 # envelope of the main balloon masks it until their parallax opens up.
 # As the unmodified shot tilts down, the island leaves above the frame.
 var drift:=smoothstep(535.30,541.90,t)
 var lead:=.59*clampf(t-530.,0.,6.)
 laputa.visible=t>=530.36 and t<549.99
 laputa.position=Vector3(3.+27.5*drift+lead,23.1+.17*sin((t-539.)*.39),-33.5-(t-539.)*.28)

 # The original captions/sprites stay intact. An uncropped trajectory is
 # used at both ends; there is no timer that spawns a silhouette mid-air.
 var arc:float=(t-543.54)/1.52
 swinger.visible=true
 swinger.position=Vector3(10.5+17.*arc,maxf(8.9,8.9+3.1*pow(2.*clampf(arc,-.9,1.9)-1.,2.)),-17.5-6.*maxf(0.,absf(arc-.5)-.65))
 swinger.frame=clampi(floori(arc*5.),0,4)

 # The band comes around the service hatch in twos and leaves as people,
 # with separate marks. All of these positions are on the terrace deck.
 for j in dancers.size():
  var s=dancers[j]
  s.visible=true
  var phase:float=.105*j
  var entry:=smoothstep(539.24+phase,540.94+phase,t)
  var exit:=smoothstep(544.82+phase,547.56+phase,t)
  var a:float=j*TAU/dancers.size()+clampf(t-540.62,0.,5.)*.68
  var wave:=.12*sin(a*2.+t*3.)
  var mark:=Vector3(-.84+cos(a)*(1.26+wave),.036,-6.33+sin(a)*(1.22+wave))
  var standby:=Vector3(-4.81+.50*(j%3),.036,-8.67+.55*floori(j/3.))
  var finish:=Vector3(3.21+.53*(j%3),.036,-8.41+.51*floori(j/3.))
  s.position=standby.lerp(mark,entry).lerp(finish,exit)
  s.flip_h=(j%3)==1
  s.frame=posmod(floori((t-540.62)*10.)+j*2,8) if maxf(entry*(1.-exit),exit*(1.-exit))>.04 and exit<.97 else (j*2)%8
 var hatch_open:=smoothstep(544.91,545.42,t)*(1.-smoothstep(546.11,546.70,t))
 hatch.rotation.x=-1.87*hatch_open
 bat.visible=t>=544.98 and t<548.09
 if not bat.visible:return
 var leap=smoothstep(546.80,548.09,t)
 var paris:=get_parent().get_node_or_null("ParisCity1627")
 var contact=paris.get("roof_break") if paris else null
 if t<546.80:
  var vertical:=smoothstep(544.99,545.57,t)
  var step:=smoothstep(545.49,546.03,t)
  bat.position=Vector3(-6.19+sin(step*PI)*.085,lerpf(-1.06,1.334,vertical),lerpf(-7.48,-6.85,step))
 else:
  bat.position=contact.target(t) if contact else Vector3(-6.19-3.68*leap,1.334+1.00*sin(leap*PI)-1.21*leap,-6.85-4.56*leap)
 bat.flip_h=true
 bat.frame=0 if t<546.39 else (1 if t<546.86 else 2+min(2,int(leap*3.0)))
