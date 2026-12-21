extends Node3D
## Small local pools from visible fixtures, not a global contrast filter.
var key:OmniLight3D
var bounce:OmniLight3D
var room_id:int
func setup(w:Node3D,id:int):
 name="FocalLight918"
 room_id=id
 w.add_child(self)
 if id==9:
  # Lower than the ceiling: light catches the shelf rail under the document.
  key=lamp(Vector3(-2.87,2.56,.31),Color("ffbb7d"),2.6,.64)
  bounce=lamp(Vector3(-1.06,2.03,1.60),Color("9fb5c7"),3.25,.25)
 else:
  key=lamp(Vector3(-2.57,17.42,-9.6),Color("f1bc86"),3.45,.54)
  bounce=lamp(Vector3(2.42,16.75,-9.47),Color("8da8c8"),3.05,.31)
func lamp(p:Vector3,c:Color,r:float,gain:float)->OmniLight3D:
 var o:=OmniLight3D.new()
 add_child(o)
 o.position=p
 o.light_color=c
 o.omni_range=r
 o.omni_attenuation=1.35
 o.light_energy=gain
 o.shadow_enabled=false
 return o
func sample(t:float):
 if room_id==9:
  var read=smoothstep(389.1,391.,t)*(1.-smoothstep(402.3,404.4,t))
  key.light_energy=.31+.55*read
  bounce.light_energy=.24+.21*smoothstep(409.45,411.0,t)
 else:
  var lamp_on=smoothstep(751.72,752.36,t)
  var handoff=smoothstep(765.6,772.25,t)
  key.light_energy=.14+.72*lamp_on-.25*handoff
  bounce.light_energy=.22+.17*handoff
