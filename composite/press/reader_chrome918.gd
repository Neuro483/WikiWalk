extends Control
## Canvas ornament only. The reader keeps its existing input handling.
const SHELL:=Color("13191e")
const RULE:=Color("506967")
const INSET:=Color("202b33")
const PAPER:=Color("d7ddd0")
const LINK:=Color("a7c6bd")
const GOLD:=Color("d9b777")
var bounds:=Rect2()
var title:=""
var expanded:=false
func setup():
 mouse_filter=Control.MOUSE_FILTER_IGNORE
 set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 hide()
func present(open:bool,full:bool,rect:Rect2,heading:String):
 if not open:
  hide()
  return
 var changed:=not visible or bounds!=rect or expanded!=full or title!=heading
 visible=true
 expanded=full
 bounds=rect
 title=heading
 if changed:queue_redraw()
func _draw():
 if bounds.size.x<1:return
 var window_size:=Vector2(get_window().size)
 var enlarge:=clampf((960.-minf(window_size.x,window_size.y*16./9.))/480.,0.,1.) if DisplayServer.get_name()!="headless" else 0.
 var size0:=roundi((16. if expanded else 14.)+10.*enlarge)
 var header:=float(size0+13)
 var frame:=Rect2(bounds.position-Vector2(7.,header+5.),bounds.size+Vector2(14.,header+12.+(40. if expanded else 0.)))
 draw_rect(Rect2(frame.position+Vector2(2,3),frame.size),Color(0,0,0,.33))
 draw_rect(frame,SHELL)
 draw_rect(frame,RULE,false,1.)
 if expanded:
  var rail=Rect2(Vector2(frame.position.x+1,bounds.end.y+8),Vector2(frame.size.x-2,37.))
  draw_rect(rail,INSET)
  draw_line(rail.position,rail.position+Vector2(rail.size.x,0),RULE,1.)
 draw_rect(Rect2(frame.position+Vector2.ONE,Vector2(frame.size.x-2,header-2)),INSET)
 var atlas:=Rect2(frame.position+Vector2(9,header*.5-5.),Vector2(8,8))
 draw_rect(atlas,LINK,false,1.)
 draw_line(atlas.position+Vector2(0,4),atlas.position+Vector2(8,4),LINK,1.)
 draw_line(atlas.position+Vector2(4,0),atlas.position+Vector2(4,8),LINK,1.)
 var f:=ThemeDB.fallback_font
 var label0:=title.strip_edges().split(" / ")[0]
 if label0.is_empty():label0="Архив"
 var shortcut:="" if expanded else "ПКМ"
 var shortcut_width:=f.get_string_size(shortcut,HORIZONTAL_ALIGNMENT_LEFT,-1,size0-2).x
 var max_label:=frame.size.x-44.-shortcut_width
 if f.get_string_size(label0,HORIZONTAL_ALIGNMENT_LEFT,-1,size0).x>max_label:
  while not label0.is_empty() and f.get_string_size(label0+"…",HORIZONTAL_ALIGNMENT_LEFT,-1,size0).x>max_label:
   label0=label0.left(label0.length()-1)
  label0+="…"
 var baseline:=frame.position.y+(header+f.get_ascent(size0)-f.get_descent(size0))*.5
 draw_string(f,Vector2(frame.position.x+25,baseline),label0,HORIZONTAL_ALIGNMENT_LEFT,-1,size0,PAPER)
 if not expanded:
  draw_string(f,Vector2(frame.end.x-shortcut_width-10,baseline),shortcut,HORIZONTAL_ALIGNMENT_LEFT,-1,size0-2,GOLD)
