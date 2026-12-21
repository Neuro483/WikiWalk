extends CanvasLayer

signal mode_requested(which: String)
signal resume_requested
signal walk_requested
signal atlas_requested
signal cue_requested(at: float)

const PAPER=Color("#D7DDD0")
const INK=Color("#13191E")
const LINE=Color("#4E6868")
const TAB=Color("#27363D")
const DIM=Color("#AEBDB4")
const LINK=Color("#A7C6BD")
const AMBER=Color("#D9B777")

var sphere_button: Button
var main_buttons: Array[Button]=[]
var notice: Label
var chapters_panel: VBoxContainer
var overlay: ColorRect
var resume_button: Button
var scroll: ScrollContainer
var list: VBoxContainer
var entries: Array[Button]=[]
var times: Array[float]=[]
var root: Control
var panel: PanelContainer
var columns: BoxContainer
var actions: VBoxContainer
var hints: Label
var heading: Label
var status: Label
var open_page: int=-1
var selected_row: StyleBoxFlat
var mono: SystemFont

func flat(fill:Color,edge:Color,margin:Vector2=Vector2.ZERO,width:int=1)->StyleBoxFlat:
 var s:=StyleBoxFlat.new()
 s.bg_color=fill
 s.border_color=edge
 s.set_border_width_all(width)
 s.content_margin_left=margin.x
 s.content_margin_right=margin.x
 s.content_margin_top=margin.y
 s.content_margin_bottom=margin.y
 return s

func nav_theme()->Theme:
 var t:=Theme.new()
 t.default_font_size=17
 t.set_color("font_color","Label",PAPER)
 t.set_color("font_color","Button",PAPER)
 t.set_color("font_hover_color","Button",Color("#E8ECDD"))
 t.set_color("font_focus_color","Button",PAPER)
 t.set_color("font_pressed_color","Button",Color("#F2DEAE"))
 t.set_stylebox("normal","Button",flat(TAB,LINE,Vector2(12,5)))
 t.set_stylebox("hover","Button",flat(Color("#374746"),LINK,Vector2(12,5)))
 t.set_stylebox("pressed","Button",flat(Color("#3D4339"),AMBER,Vector2(12,5)))
 var focus:=flat(Color.TRANSPARENT,AMBER,Vector2.ZERO,2)
 focus.draw_center=false
 t.set_stylebox("focus","Button",focus)
 t.set_stylebox("scroll","VScrollBar",flat(Color("#202B33"),LINE,Vector2(6,1)))
 t.set_stylebox("grabber","VScrollBar",flat(Color("#58706C"),Color("#7B9992"),Vector2(6,2)))
 t.set_stylebox("grabber_highlight","VScrollBar",flat(Color("#718984"),LINK,Vector2(6,2)))
 t.set_stylebox("grabber_pressed","VScrollBar",flat(Color("#718984"),AMBER,Vector2(6,2)))
 return t

func text_label(parent:Node,text:String,color:Color,size:int)->Label:
 var label:=Label.new()
 label.text=text
 label.add_theme_color_override("font_color",color)
 label.add_theme_font_size_override("font_size",size)
 parent.add_child(label)
 return label

func stamp(at:float)->String:
 var sec:=floori(maxf(0.,at))
 @warning_ignore("integer_division")
 return "%02d:%02d" % [sec/60,sec%60]

func action_button(parent:Node,callback:Callable)->Button:
 var b:=Button.new()
 b.alignment=HORIZONTAL_ALIGNMENT_LEFT
 b.clip_text=true
 b.custom_minimum_size.y=34
 parent.add_child(b)
 b.pressed.connect(callback)
 return b

func attach_cues(route:Array)->void:
 layer=12
 root=Control.new()
 add_child(root)
 root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 root.mouse_filter=Control.MOUSE_FILTER_IGNORE
 root.theme=nav_theme()
 mono=SystemFont.new()
 mono.font_names=PackedStringArray(["DejaVu Sans Mono","Cascadia Mono","Consolas","Liberation Mono"])
 overlay=ColorRect.new()
 overlay.color=Color(0.026,0.041,0.052,0.79)
 root.add_child(overlay)
 overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 panel=PanelContainer.new()
 panel.add_theme_stylebox_override("panel",flat(INK,LINE,Vector2(12,10)))
 overlay.add_child(panel)
 var window:=VBoxContainer.new()
 window.add_theme_constant_override("separation",10)
 panel.add_child(window)
 var cap:=PanelContainer.new()
 cap.add_theme_stylebox_override("panel",flat(Color("#202B33"),LINE,Vector2(10,4)))
 window.add_child(cap)
 var bar:=HBoxContainer.new()
 bar.add_theme_constant_override("separation",12)
 cap.add_child(bar)
 var name_label:=text_label(bar,"ПРОГУЛКА ПО ВИКИПЕДИИ",LINK,14)
 name_label.clip_text=true
 name_label.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 status=text_label(bar,"00:00",AMBER,14)
 status.add_theme_font_override("font",mono)

 columns=BoxContainer.new()
 columns.add_theme_constant_override("separation",14)
 columns.size_flags_vertical=Control.SIZE_EXPAND_FILL
 window.add_child(columns)
 actions=VBoxContainer.new()
 actions.add_theme_constant_override("separation",7)
 columns.add_child(actions)
 heading=text_label(actions,"Главное меню",PAPER,27)
 resume_button=action_button(actions,func():resume_requested.emit())
 resume_button.name="Resume"
 for choice in [
  ["author","Смотреть фильм"],
  ["panorama","Смотреть 360° — мышкой"],
  ["walk","Свободная прогулка"],
  ["xr","VR-шлем"],
  ["export","Записать видео"],
  ["settings","Настройки"],
  ["exit","Выход"],
 ]:
  var id:String=choice[0]
  var b:=action_button(actions,func():mode_requested.emit(id))
  b.name="Mode_"+id
  b.text=choice[1]
  main_buttons.append(b)
  if id=="panorama":sphere_button=b
 notice=text_label(actions,"",AMBER,14)
 notice.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 notice.hide()
 hints=text_label(actions,"Мышь: обзор в 360°   R: центр   V: режиссёрский взгляд\nПробел: пауза   ← →: ±10 с   Esc: меню",DIM,14)
 hints.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 var chapters:=VBoxContainer.new()
 chapters_panel=chapters
 chapters.add_theme_constant_override("separation",5)
 chapters.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 chapters.size_flags_vertical=Control.SIZE_EXPAND_FILL
 columns.add_child(chapters)
 text_label(chapters,"СЦЕНЫ",LINK,14)
 scroll=ScrollContainer.new()
 scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
 scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL
 scroll.follow_focus=false
 scroll.custom_minimum_size.y=82
 chapters.add_child(scroll)
 list=VBoxContainer.new()
 list.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 list.add_theme_constant_override("separation",3)
 scroll.add_child(list)
 selected_row=flat(Color("#33413D"),LINE,Vector2(12,5))
 selected_row.border_width_left=3
 selected_row.border_color=AMBER
 for row in route:
  if not row.trigger:continue
  var seconds:=float(row.start_ms)*.001
  var b:=action_button(list,func():cue_requested.emit(seconds))
  b.add_theme_font_override("font",mono)
  b.add_theme_font_size_override("font_size",15)
  b.text=stamp(seconds)+"   "+str(row.zone)
  b.tooltip_text=str(row.zone)+" · "+str(row.title)
  b.focus_entered.connect(func():show_entry.call_deferred(b))
  entries.append(b)
  times.append(seconds)
 overlay.hide()
 root.resized.connect(layout)
 get_window().size_changed.connect(layout)
 layout.call_deferred()

func layout()->void:
 var size:=root.size
 var screen_size:=Vector2(get_window().size)
 # Canvas-items display stretching shrinks the 1280 reference canvas in a
 # smaller physical window. Counter-scale this menu only, never the film/HUD.
 var native_scale:=minf(screen_size.x/maxf(1.,size.x),screen_size.y/maxf(1.,size.y))
 var boost:=1. if DisplayServer.get_name()=="headless" else clampf(1./maxf(native_scale,.001),1.,1.9)
 var space:=size/boost
 var narrow:=space.x<680.
 var compact:=space.y<515.
 columns.vertical=false
 chapters_panel.visible=not narrow
 actions.custom_minimum_size.x=0. if narrow else 306.
 heading.visible=not narrow
 hints.visible=not compact and not narrow
 panel.custom_minimum_size=Vector2.ZERO
 var inset:=10. if compact or narrow else 24.
 var target:=Vector2(minf(space.x-2.*inset,866.),minf(space.y-2.*inset,552.))
 panel.scale=Vector2.ONE*boost
 panel.size=target.max(Vector2(50.,50.))
 panel.position=(size-panel.size*boost)*.5
 if overlay.visible and not entries.is_empty() and open_page>=0:
  show_focused_or_open_page.call_deferred()

func show_focused_or_open_page()->void:
 if not overlay.visible:return
 var focus:=root.get_viewport().gui_get_focus_owner()
 show_entry(focus if focus in entries else entries[open_page])

func show_entry(btn:Control)->void:
 if not overlay.visible:return
 var low:=btn.position.y
 var high:=low+btn.size.y+3.
 var height:=scroll.size.y
 if low<float(scroll.scroll_vertical):
  scroll.scroll_vertical=floori(low)
 elif high>float(scroll.scroll_vertical)+height:
  scroll.scroll_vertical=ceili(high-height)

func set_notice(message:String)->void:
 notice.text=message
 notice.visible=not message.is_empty()
 layout()

func set_open(on:bool,at:float,market:bool,started:bool,ended:bool,atlas:bool=false)->void:
 if not on:
  var focused:=root.get_viewport().gui_get_focus_owner()
  if focused and overlay.is_ancestor_of(focused):focused.release_focus()
  overlay.hide()
  return
 overlay.show()
 set_notice("")
 resume_button.visible=started or atlas
 resume_button.text="Начать заново" if ended else ("Продолжить прогулку" if market or atlas else "Продолжить просмотр")
 status.text=stamp(at)
 open_page=0
 for i in times.size():
  if times[i]<=at+.0001:open_page=i
 for i in entries.size():
  var b:=entries[i]
  if i==open_page:
   b.add_theme_stylebox_override("normal",selected_row)
   b.add_theme_color_override("font_color",AMBER)
  else:
   b.remove_theme_stylebox_override("normal")
   b.remove_theme_color_override("font_color")
 focus_links()
 layout()
 if resume_button.visible:resume_button.grab_focus()
 else:main_buttons[0].grab_focus()

func focus_links()->void:
 var controls:Array[Button]=[]
 if resume_button.visible:controls.append(resume_button)
 controls.append_array(main_buttons)
 if chapters_panel.visible:controls.append_array(entries)
 for i in controls.size():
  var at:=controls[i]
  var before:=at.get_path_to(controls[posmod(i-1,controls.size())])
  var after:=at.get_path_to(controls[posmod(i+1,controls.size())])
  at.focus_previous=before
  at.focus_next=after
  at.focus_neighbor_top=before
  at.focus_neighbor_bottom=after
  if chapters_panel.visible and not entries.is_empty():
   if i<controls.size()-entries.size():
    at.focus_neighbor_right=at.get_path_to(entries[open_page])
   else:
    at.focus_neighbor_left=at.get_path_to(controls[0])

func _unhandled_key_input(event:InputEvent)->void:
 if not is_instance_valid(overlay) or not overlay.visible or not event is InputEventKey or not event.pressed:return
 if not event.is_action_pressed("ui_page_up") and not event.is_action_pressed("ui_page_down") and event.keycode not in [KEY_HOME,KEY_END,KEY_PAGEUP,KEY_PAGEDOWN]:return
 var idx:=entries.find(root.get_viewport().gui_get_focus_owner())
 if idx<0:return
 var step:=maxi(1,floori(scroll.size.y/37.)-1)
 match event.keycode:
  KEY_HOME:idx=0
  KEY_END:idx=entries.size()-1
  KEY_PAGEUP:idx=maxi(0,idx-step)
  KEY_PAGEDOWN:idx=mini(entries.size()-1,idx+step)
 entries[idx].grab_focus()
 root.get_viewport().set_input_as_handled()
