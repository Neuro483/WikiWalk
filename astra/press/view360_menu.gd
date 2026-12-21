extends CanvasLayer
signal action(which:String)
signal sensitivity_changed(value:float)
signal follow_changed(on:bool)
signal height_changed(value:float)
signal comfort_changed(enabled:bool)
var background:ColorRect
var feedback:Label
var focus_start:Button
var sensitivity:HSlider
var follow:CheckButton
var height:HSlider
var comfort:CheckButton
func build(theme:Theme)->void:
 layer=14
 var root:=Control.new()
 root.mouse_filter=Control.MOUSE_FILTER_IGNORE
 add_child(root)
 root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 root.theme=theme
 background=ColorRect.new()
 root.add_child(background)
 background.color=Color(.037,.052,.061,.98)
 background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 var shell:=MarginContainer.new()
 background.add_child(shell)
 shell.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 for side in ["top","bottom","left","right"]:shell.add_theme_constant_override("margin_"+side,16)
 var center:=CenterContainer.new()
 shell.add_child(center)
 var frame:=VBoxContainer.new()
 center.add_child(frame)
 frame.add_theme_constant_override("separation",5)
 var scroll:=ScrollContainer.new()
 frame.add_child(scroll)
 scroll.custom_minimum_size=Vector2(530.,546.)
 scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
 var content:=VBoxContainer.new()
 scroll.add_child(content)
 content.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 content.add_theme_constant_override("separation",5)
 label(content,"Настройки просмотра",29,Color("eae8d9"))
 label(content,"Панорама на мониторе и VR-шлем",15,Color("a7c6bd"))
 feedback=label(content,"",15,Color("d9b777"))
 feedback.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 feedback.hide()
 sensitivity=slider(content,"Чувствительность мыши и стика",.25,2.50,1.)
 sensitivity.value_changed.connect(func(value):sensitivity_changed.emit(value))
 follow=check(content,"Следовать за режиссёрским взглядом",false)
 follow.toggled.connect(func(on):follow_changed.emit(on))
 focus_start=btn(content,"Вернуть взгляд к действию  [R]","reset")
 height=slider(content,"Высота в VR · метры",1.10,2.05,1.68)
 height.value_changed.connect(func(value):height_changed.emit(value))
 comfort=check(content,"VR: смягчить вертикальную качку",true)
 comfort.toggled.connect(func(on):comfort_changed.emit(on))
 label(content,"Мышь или правый стик · R: центр · V: авторский взгляд\n← →: ±10 с · Пробел: пауза · Esc: меню",14,Color("afbdba"))
 btn(frame,"Назад в меню  [Esc]","back")
 root.resized.connect(func():
  scroll.custom_minimum_size=Vector2(clampf(root.size.x-32.,180.,530.),clampf(root.size.y-80.,130.,546.)))
 background.hide()
func label(parent:Node,value:String,size:int,ink:Color)->Label:
 var n:=Label.new()
 n.text=value
 n.add_theme_font_size_override("font_size",size)
 n.add_theme_color_override("font_color",ink)
 parent.add_child(n)
 return n
func btn(p:Node,value:String,id:String)->Button:
 var b:=Button.new()
 b.name="Mode_"+id
 p.add_child(b)
 b.text=value
 b.alignment=HORIZONTAL_ALIGNMENT_LEFT
 b.custom_minimum_size.y=34.
 b.pressed.connect(func():action.emit(id))
 return b
func check(p:Node,title:String,value:bool)->CheckButton:
 var n:=CheckButton.new()
 n.text=title
 n.button_pressed=value
 p.add_child(n)
 return n
func slider(p:Node,title:String,low:float,high:float,val:float)->HSlider:
 var row:=HBoxContainer.new()
 p.add_child(row)
 var txt:=label(row,title,15,Color("ced4c6"))
 txt.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 var n:=HSlider.new()
 row.add_child(n)
 n.custom_minimum_size=Vector2(132,22)
 n.min_value=low
 n.max_value=high
 n.step=.01
 n.value=val
 var value:=label(row,"%.2f"%val,13,Color("d9b777"))
 n.value_changed.connect(func(v):value.text="%.2f"%v)
 return n
func show_panel(note: String="")->void:
 set_feedback(note)
 background.show()
 focus_start.grab_focus()
func set_feedback(note:String)->void:
 feedback.text=note
 feedback.visible=not note.is_empty()
func hide_panel()->void:
 var focused:=get_viewport().gui_get_focus_owner()
 if focused and background.is_ancestor_of(focused):focused.release_focus()
 background.hide()
func is_open()->bool:
 return is_instance_valid(background) and background.visible
