extends Control
# Material inserts share the soundtrack clock and can be entered in mid-shot.
var schedule=[
 [35.8,39.7,"Zoo.jpg","Zoo Dortmund",1],
 [42.13,45.1,"Steinlaus.png","Petrophaga lorioti",0],
 [353.98,357.21,"Neubronner.jpg","Agence Rol   /   1914",3],
 [420.11,425.5,"Camera.jpg","Taubenkamera",0],
 [434.34,438.2,"Camera.jpg","Taubenkamera",1],
 [811.3,815.22,"Clock.jpg","Paris   /   Panthéon",0],
]
const NADAR_DESCENT=preload("res://press/nad0.jpg")
var active=[]
var t=0.
var tx
func update_time(now):
 t=now
 if t>=548.14 and t<550.68:
  visible=true
  queue_redraw()
  return
 if (450.94<t and t<463.43):
  visible=true
  queue_redraw()
  return
 for item in schedule:
  if t>=item[0] and t<item[1]:
   if item!=active:
    active=item
    tx=load("res://art/"+item[2])
   visible=true
   queue_redraw()
   return
 hide()
func _draw():
 if t>=548.14 and t<550.68:
  draw_nadar_descent()
  return
 if (450.94<t and t<463.43):
  exposure()
  return
 if active.is_empty():return
 var k=active[2]
 var kind=active[4]
 var u=(t-active[0])/(active[1]-active[0])
 var a=smoothstep(0.,.14,u)*(1.-smoothstep(.80,1.,u))
 var cells=8 if k in ["rue.jpg","cohl.jpg","lift.jpg","surf.jpg"] else (4 if k=="Sidewalk.png" else 1)
 var wh=tx.get_size()/float(cells)
 var f=int((t-active[0])*8.)%(cells*cells)
 var source=Rect2(Vector2(f%cells,f/cells)*wh,wh)
 var big=kind>=2
 var zoom=1.+.085*u if big else 1.
 var h=minf(558.,900.*wh.y/wh.x) if big else minf(426.,543.*wh.y/wh.x)
 var size99=Vector2(h*wh.x/wh.y,h)
 var pos=Vector2(640,353) if big else Vector2(964 if kind else 324,376)
 var side=1 if kind else -1
 if big:draw_rect(Rect2(0,0,1280,720),Color(.014,.011,.036,a*.91))
 if kind==3:zoom*=.74+smoothstep(.3,1.,u)*.88
 if not big:pos+=Vector2(side*(1-a)*640,23*sin(PI*u))
 draw_set_transform(pos,0. if big else side*(.066-.104*u),Vector2.ONE*zoom)
 var rect=Rect2(-size99*.5,size99)
 var border=rect.grow(10)
 draw_rect(Rect2(border.position+Vector2(13,16),border.size),Color(.015,.01,.03,.62*a))
 draw_rect(border,Color(.965,.943,.862,a))
 draw_texture_rect_region(tx,rect,source,Color(1,1,1,a))

func exposure():
 var dims=get_viewport_rect().size
 var x=t-451.14
 # The existing viewfinder retires as the floor replaces it. No graphic
 # masks the real landing or carries the cut itself.
 var remaining:=1.-smoothstep(462.42,463.29,t)
 var mask=Color(.038,.019,.016,remaining)
 var iris=maxf(0.,1.-abs(x)*6.)
 iris=maxf(iris,1.-abs(t-455.29)*8.)
 iris=maxf(iris,1.-abs(t-459.68)*8.)
 var band=(.08+.43*iris)*dims.y*remaining
 draw_rect(Rect2(0,0,dims.x,band),mask)
 draw_rect(Rect2(0,dims.y-band,dims.x,band),mask)
 if x>.18:
  for s in [-1,1]:
   for j in [-1,1]:
    var a=dims*.5+Vector2(dims.x*.38*s,dims.y*.32*j)
    draw_polyline(PackedVector2Array([a-Vector2(0,22*j),a,a-Vector2(22*s,0)]),Color(1,.93,.74,.72*remaining),2.)

# The photograph has its own grain and warm paper tones; it is not presented
# as a nineteenth-century view from the balloon. We enter its dark passage.
func draw_nadar_descent():
 var dims:=get_viewport_rect().size
 var time: float=t-548.14
 var open:=smoothstep(.0,.24,time)
 var into:=smoothstep(.70,1.86,time)
 var out:=smoothstep(1.60,2.25,time)
 var paper_height:=lerpf(dims.y*.78,dims.y*2.15,into)
 var paper_size:=Vector2(float(NADAR_DESCENT.get_width())/NADAR_DESCENT.get_height()*paper_height,paper_height)
 var center:=dims*Vector2(.5,.46).lerp(Vector2(.33,.31),into)
 var rect:=Rect2(center-paper_size*.5,paper_size)
 var alpha:=open*(1.-out)
 draw_rect(Rect2(Vector2.ZERO,dims),Color(.036,.024,.021,alpha*.82))
 if into<.68:draw_rect(rect.grow(6.0),Color(.91,.84,.69,alpha*(1.-smoothstep(.35,.68,into))))
 draw_texture_rect(NADAR_DESCENT,rect,false,Color(1.,.945,.84,alpha))
 if t>549.62:
  var cover:=smoothstep(549.62,549.99,t)*(1.-smoothstep(549.99,550.52,t))
  draw_rect(Rect2(Vector2.ZERO,dims),Color(.018,.011,.014,cover*.57))
