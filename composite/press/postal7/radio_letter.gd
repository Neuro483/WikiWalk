extends Node3D
var bird:Node3D
var beacon:OmniLight3D
var whip:Node3D
var land:=Vector3(-.62,1.874,-2.70)
func install(w:Node3D):
 name="PostalRadioBird"
 w.add_child(self)
 var kit:Node3D=w.get_node("Decor")
 bird=kit.cast("Pigeon",Vector3.ZERO,.45,.0,"CharacterArmature|Idle")
 bird.reparent(self,false)
 var receiver:=Node3D.new()
 bird.add_child(receiver)
 # World-sized prop despite the original tiny, mesh-scaled bird anchor.
 receiver.scale=Vector3.ONE/bird.scale
 receiver.position=Vector3(-.11,.22,.077)/bird.scale
 var base:MeshInstance3D=w.part(receiver,Vector3.ZERO,Vector3(.171,.109,.075),"495558")
 base.material_override.albedo_texture=preload("res://press/bakelite.png")
 w.part(receiver,Vector3(0.,-.017,.040),Vector3(.142,.075,.009),"67624e")
 var text:Label3D=w.text3(Vector3.ZERO,"Wi-Fi",.00128,"f9e3b2")
 text.reparent(receiver,false)
 text.position=Vector3(0.,-.014,.047)
 text.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
 text.font_size=36
 whip=Node3D.new()
 receiver.add_child(whip)
 whip.position=Vector3(-.063,.055,0.)
 w.part(whip,Vector3(0.,.079,.0),Vector3(.014,.157,.015),"766b55")
 w.part(whip,Vector3(0.,.155,.0),Vector3(.025,.025,.025),"d7bf81",true)
 beacon=w.light(Vector3.ZERO,"9ed6c4",0.,.71)
 beacon.reparent(receiver,false)
 beacon.position=Vector3(.06,.046,.09)
 w.part(receiver,Vector3(.056,.026,.047),Vector3(.022,.014,.006),"aad4b5")
 sample(0.)
func sample(t:float):
 var in_hop:=smoothstep(327.86,329.22,t)
 var out_hop:=smoothstep(330.71,331.42,t)
 # The transmitter is already in flight before the original reaction.
 # It touches its actual perch and leaves upward instead of being deleted
 # at a point level with the shelves.
 var runway:=smoothstep(325.3,327.86,t)
 var start:=Vector3(-8.2-10.*maxf(0.,325.3-t),5.25+3.*maxf(0.,325.3-t),-8.7).lerp(Vector3(-1.06,2.24,-3.22),runway)
 var climb:=smoothstep(331.32,334.12,t)
 var finish:=Vector3(.08,2.38,-3.04).lerp(Vector3(5.5+10.*maxf(0.,t-334.12),6.65+3.*maxf(0.,t-334.12),-7.12),climb)
 var p:=start.lerp(land,in_hop).lerp(finish,out_hop)
 p.y+=.36*sin(PI*in_hop)+.28*sin(PI*out_hop)
 bird.position=p
 bird.rotation.y=.27-.47*(1.-in_hop)+.46*out_hop
 bird.rotation.z=.14*sin(PI*in_hop)-.16*sin(PI*out_hop)
 bird.visible=true
 whip.rotation.z=-.20*(sin(PI*in_hop)-sin(PI*out_hop))+.10*sin(t*9.)
 var recording:=smoothstep(328.7,329.22,t)*(1.-smoothstep(330.71,331.1,t))
 beacon.light_energy=.24*recording*(.6+.4*sin((t-327.)*6.))
