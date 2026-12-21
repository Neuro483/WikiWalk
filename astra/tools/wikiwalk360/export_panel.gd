extends Window
## Launched only from the main menu. Showing this dialog never records.
const TOOL="res://tools/wikiwalk360/export_job.py"
const PREFS="user://wikiwalk360-export.cfg"
const WIDTHS=[[1280,1920,2560,3840],[1920,3840,5760,7680]]
const PRESET=[[0,1,3],[0,1,3]]
const QUAL=["draft","high","master"]
const JOBS="user://wikiwalk360-jobs"
var duration:=1040.650
var chapters:Array=[]
var format:OptionButton
var width_choice:OptionButton
var fps_choice:OptionButton
var quality_choice:OptionButton
var encoder:OptionButton
var segment:SpinBox
var scope:OptionButton
var chapter:OptionButton
var folder_field:LineEdit
var custom:CheckButton
var dependencies_button:Button
var python_field:LineEdit
var ff_field:LineEdit
var godot_field:LineEdit
var foley:CheckBox
var estimate:Label
var status:Label
var bar:ProgressBar
var record_button:Button
var stop_button:Button
var cancel_button:Button
var open_folder:Button
var output_path:=""
var state_path:=""
var pid:=-1
var next_poll:=0.
var status_seen:=false
var ending:=false

static func open(host:Node)->Window:
 var saved:Node=host.get_node_or_null("WikiWalkExport360")
 if is_instance_valid(saved):
  saved.show()
  saved.grab_focus()
  return saved
 var panel:Window=load("res://tools/wikiwalk360/export_panel.gd").new()
 panel.name="WikiWalkExport360"
 host.add_child(panel)
 panel.popup_centered(Vector2i(700,675))
 return panel

func _ready()->void:
 process_mode=Node.PROCESS_MODE_ALWAYS
 title="Записать видео"
 min_size=Vector2i(565,540)
 close_requested.connect(_closed)
 var route=JSON.parse_string(FileAccess.get_file_as_string("res://timeline.json"))
 if route is Dictionary:
  duration=float(route.get("duration_ms",1040650))/1000.
  var stations:Array=route.get("stations",[])
  for i in stations.size():
   var first:=float(stations[i].get("start_ms",0))/1000.
   var last:=float(stations[i+1].get("start_ms",0))/1000. if i+1<stations.size() else duration
   if last>first:chapters.append({"start":first,"end":last,"title":String(stations[i].get("title","Глава"))})
 if chapters.is_empty():chapters.append({"start":0.,"end":duration,"title":"Начало"})
 var margin:=MarginContainer.new()
 add_child(margin)
 margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 for side in ["top","left","bottom","right"]:margin.add_theme_constant_override("margin_"+side,22)
 var scroll:=ScrollContainer.new()
 scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
 margin.add_child(scroll)
 var root_box:=VBoxContainer.new()
 root_box.add_theme_constant_override("separation",10)
 root_box.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 scroll.add_child(root_box)
 var header:=Label.new()
 header.text="Записать видео"
 header.add_theme_font_size_override("font_size",27)
 header.modulate=Color("f1e7d4")
 root_box.add_child(header)
 format=_options(root_box,"Формат",["Обычное видео","YouTube 360°"])
 quality_choice=_options(root_box,"Качество",["Черновик","Хорошее","Максимальное"])
 quality_choice.select(1)
 scope=_options(root_box,"Продолжительность",["Весь фильм","Выбранная глава","Тестовые 10 секунд"])
 scope.select(2)
 var choices:Array=[]
 for c in chapters:
  var sec:=int(c.start)
  choices.append("%02d:%02d  %s"%[sec/60,sec%60,c.title])
 chapter=_options(root_box,"Глава",choices)
 var one:=HBoxContainer.new()
 root_box.add_child(one)
 record_button=_button(one,"Начать запись",_confirm)
 record_button.custom_minimum_size=Vector2(185,40)
 dependencies_button=_button(one,"Подготовить запись",_confirm_dependencies)
 dependencies_button.hide()
 estimate=Label.new()
 estimate.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 estimate.modulate=Color("bbcdd0")
 root_box.add_child(estimate)
 bar=ProgressBar.new()
 bar.max_value=100.
 root_box.add_child(bar)
 status=Label.new()
 status.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 status.text="Тест сохранит первые 10 секунд. Ничего не публикуется."
 root_box.add_child(status)
 var two:=HBoxContainer.new()
 root_box.add_child(two)
 stop_button=_button(two,"Пауза",func():_stop("pause"))
 cancel_button=_button(two,"Отменить",func():_stop("cancel"))
 open_folder=_button(two,"Открыть папку",_reveal)
 var tweak:=CheckButton.new()
 tweak.text="Расширенные настройки"
 root_box.add_child(tweak)
 var opts:=VBoxContainer.new()
 opts.hide()
 root_box.add_child(opts)
 tweak.toggled.connect(func(on:bool):opts.visible=on)
 folder_field=_path(opts,"Папка сохранения",OS.get_system_dir(OS.SYSTEM_DIR_MOVIES),FileDialog.FILE_MODE_OPEN_DIR)
 if folder_field.text.is_empty() or not DirAccess.dir_exists_absolute(folder_field.text):folder_field.text=OS.get_system_dir(OS.SYSTEM_DIR_DOCUMENTS)
 if folder_field.text.is_empty() or not DirAccess.dir_exists_absolute(folder_field.text):folder_field.text=OS.get_system_dir(OS.SYSTEM_DIR_DESKTOP)
 folder_field.text_changed.connect(func(_t:String):_estimate())
 custom=CheckButton.new()
 custom.text="Задать разрешение и частоту вручную"
 opts.add_child(custom)
 width_choice=_options(opts,"Разрешение",[])
 fps_choice=_options(opts,"Частота",["30 кадров/с","60 кадров/с"])
 encoder=_options(opts,"Кодирование",["Авто · NVIDIA HEVC при наличии","Совместимое · H.264 (ЦП)"])
 segment=_counter(opts,"Сегмент, сек",3.,20.,6.,1.)
 python_field=_path(opts,"Python 3",_detected_python(),FileDialog.FILE_MODE_OPEN_FILE)
 ff_field=_path(opts,"Папка FFmpeg","",FileDialog.FILE_MODE_OPEN_DIR)
 ff_field.placeholder_text="По умолчанию определяется автоматически"
 godot_field=_path(opts,"Редактор Godot",OS.get_executable_path(),FileDialog.FILE_MODE_OPEN_FILE)
 foley=CheckBox.new()
 foley.text="Дополнительный сферический фоли проекта"
 foley.button_pressed=true
 opts.add_child(foley)
 var old:=ConfigFile.new()
 if old.load(PREFS)==OK:
  format.select(clampi(int(old.get_value("entry","format",0)),0,1))
  quality_choice.select(clampi(int(old.get_value("entry","quality",1)),0,2))
  scope.select(clampi(int(old.get_value("entry","scope",2)),0,2))
  chapter.select(clampi(int(old.get_value("entry","chapter",0)),0,chapters.size()-1))
  folder_field.text=String(old.get_value("entry","folder",folder_field.text))
  custom.button_pressed=bool(old.get_value("entry","custom",false))
  fps_choice.select(clampi(int(old.get_value("entry","fps",0)),0,1))
  encoder.select(clampi(int(old.get_value("entry","encoder",0)),0,1))
  segment.value=float(old.get_value("entry","segment",6.))
  python_field.text=String(old.get_value("entry","python",python_field.text))
  ff_field.text=String(old.get_value("entry","ffbin",""))
  godot_field.text=String(old.get_value("entry","godot",godot_field.text))
  foley.button_pressed=bool(old.get_value("entry","foley",true))
 _width_menu()
 width_choice.select(clampi(int(old.get_value("entry","width",1)),0,3))
 format.item_selected.connect(func(_x:int):_width_menu();_estimate())
 for item in [quality_choice,scope,chapter,width_choice,fps_choice,encoder]:
  item.item_selected.connect(func(_x:int):_estimate())
 custom.toggled.connect(func(_x:bool):_estimate())
 segment.value_changed.connect(func(_x:float):_estimate())
 _estimate()
 _busy(false)

func _width_menu()->void:
 var chosen:=maxi(0,width_choice.selected)
 width_choice.clear()
 var i:=format.selected
 for w in WIDTHS[i]:
  var h:int=int(w)*9/16 if i==0 else int(w)/2
  width_choice.add_item("%d × %d"%[w,h])
 width_choice.select(chosen)

func _detected_python()->String:
 if OS.get_name()!="Windows":return "python3"
 var local:=OS.get_environment("LOCALAPPDATA")
 var programs:=OS.get_environment("ProgramFiles")
 for folder in [local.path_join("Programs/Python"),programs]:
  for version in ["Python314","Python313","Python312","Python311","Python310"]:
   var bin:String=String(folder).path_join(version).path_join("python.exe")
   if FileAccess.file_exists(bin):return bin
 return "py"

func _save_form()->void:
 var f:=ConfigFile.new()
 var data:={"format":format.selected,"quality":quality_choice.selected,"scope":scope.selected,"chapter":chapter.selected,
  "folder":folder_field.text,"custom":custom.button_pressed,"fps":fps_choice.selected,"width":width_choice.selected,
  "encoder":encoder.selected,"segment":segment.value,"python":python_field.text,"ffbin":ff_field.text,
  "godot":godot_field.text,"foley":foley.button_pressed}
 for key in data:f.set_value("entry",key,data[key])
 f.save(PREFS)

func _range()->Vector2:
 if scope.selected==2:return Vector2(0.,minf(10.,duration))
 if scope.selected==1:
  var selected:Dictionary=chapters[chapter.selected]
  return Vector2(float(selected.start),float(selected.end))
 return Vector2(0.,duration)

func _params()->Vector2i:
 var i:=format.selected
 if scope.selected==2:return Vector2i(640 if i==0 else 768,30)
 if custom.button_pressed:return Vector2i(WIDTHS[i][width_choice.selected],30 if fps_choice.selected==0 else 60)
 var q:=quality_choice.selected
 return Vector2i(WIDTHS[i][PRESET[i][q]],60 if q==2 else 30)

func _row(host:VBoxContainer,l:String)->HBoxContainer:
 var row:=HBoxContainer.new()
 host.add_child(row)
 var label:=Label.new()
 label.text=l
 label.custom_minimum_size.x=168.
 row.add_child(label)
 return row

func _options(host:VBoxContainer,l:String,items:Array)->OptionButton:
 var row:=_row(host,l)
 var o:=OptionButton.new()
 o.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 for item in items:o.add_item(item)
 row.add_child(o)
 return o

func _counter(host:VBoxContainer,l:String,lo:float,hi:float,v:float,p:float)->SpinBox:
 var row:=_row(host,l)
 var e:=SpinBox.new()
 e.min_value=lo
 e.max_value=hi
 e.step=p
 e.value=v
 e.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 row.add_child(e)
 return e

func _path(host:VBoxContainer,l:String,start:String,mode:FileDialog.FileMode)->LineEdit:
 var row:=_row(host,l)
 var e:=LineEdit.new()
 e.text=start
 e.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 row.add_child(e)
 _button(row,"Выбрать…",func():
  var pick:=FileDialog.new()
  pick.access=FileDialog.ACCESS_FILESYSTEM
  pick.file_mode=mode
  pick.use_native_dialog=true
  add_child(pick)
  if e.text.is_absolute_path():
   pick.current_dir=e.text if DirAccess.dir_exists_absolute(e.text) else e.text.get_base_dir()
  pick.dir_selected.connect(func(p:String):e.text=p;pick.queue_free())
  pick.file_selected.connect(func(p:String):e.text=p;pick.queue_free())
  pick.canceled.connect(pick.queue_free)
  pick.popup_centered_ratio(.7))
 return e

func _button(host:HBoxContainer,l:String,action:Callable)->Button:
 var b:=Button.new()
 b.text=l
 b.pressed.connect(action)
 host.add_child(b)
 return b

func _estimate()->void:
 chapter.get_parent().visible=scope.selected==1
 width_choice.disabled=not custom.button_pressed or scope.selected==2
 fps_choice.disabled=width_choice.disabled
 var span:=_range()
 var pair:=_params()
 var sec:=float(span.y-span.x)
 var height:=roundi(pair.x*(9./16. if format.selected==0 else .5))
 var pixels:=float(pair.x)*height
 var total:=ceili(sec*pair.y)
 var unit:=1073741824.
 var scratch:=pixels*3.04*mini(total,roundi(segment.value)*pair.y)/unit
 var rate:=pixels*pair.y/1000000.
 var video_upper:=sec*rate*.18/8./1024.
 var render_lo:=float(total)*.2*(float(pair.x)/3840.)*(float(pair.x)/3840.)/60.
 var render_hi:=float(total)*2.0*(float(pair.x)/3840.)*(float(pair.x)/3840.)/60.
 var disk:=DirAccess.open(folder_field.text)
 var free_text:="Свободное место: не определено." if not disk else "Свободно %.1f ГиБ."%(float(disk.get_space_left())/unit)
 var need:=maxf(scratch,video_upper*3.)+.15
 var warn:=" Места может не хватить." if disk and float(disk.get_space_left())/unit<need else ""
 estimate.text="%d × %d · %d кадр/с · %d:%02d. %s Резерв примерно %.1f ГиБ.%s
Оценка времени: %.0f–%.0f мин; уточнится во время записи."%[
  pair.x,height,pair.y,int(sec)/60,int(sec)%60,free_text,need,warn,
  maxf(1.,ceilf(render_lo+sec/60.)),maxf(2.,ceilf(render_hi+sec/60.))]

func _busy(on:bool)->void:
 record_button.disabled=on
 stop_button.disabled=not on
 cancel_button.disabled=not on
 open_folder.disabled=output_path.is_empty()

func _confirm_dependencies()->void:
 if OS.get_name()!="Windows":return
 var ask:=ConfirmationDialog.new()
 ask.title="Подготовка Windows"
 ask.dialog_text="Откроется терминал Windows Package Manager. При необходимости он предложит установить Python 3.12 (Python Software Foundation) и FFmpeg (сборка Gyan). Условия и подтверждения отобразятся в терминале; игра не принимает их за тебя. После установки перезапусти Godot, чтобы обновить PATH."
 ask.ok_button_text="Открыть установку"
 ask.confirmed.connect(func():_launch_dependencies();ask.queue_free())
 ask.canceled.connect(ask.queue_free)
 add_child(ask)
 ask.popup_centered(Vector2i(565,205))

func _launch_dependencies()->void:
 var cmd:="if (-not (Get-Command winget -ErrorAction SilentlyContinue)) { Write-Host 'winget not found. Open Microsoft Store and update App Installer.'; return }; $hasPy = $false; if (Get-Command py -ErrorAction SilentlyContinue) { & py -3 --version; $hasPy = ($LASTEXITCODE -eq 0) }; if (-not $hasPy) { & winget install --id Python.Python.3.12 --exact --source winget --interactive }; if (-not ((Get-Command ffmpeg -ErrorAction SilentlyContinue) -and (Get-Command ffprobe -ErrorAction SilentlyContinue))) { & winget install --id Gyan.FFmpeg --exact --source winget --interactive }; Write-Host 'Close and reopen the Godot editor, then run a short test.'"
 var setup_pid:=OS.create_process("powershell.exe",PackedStringArray(["-NoLogo","-NoProfile","-NoExit","-Command",cmd]),true)
 status.text=("Установка открыта отдельно. После проверки в терминале полностью перезапусти Godot." if setup_pid>0 else "Не удалось открыть PowerShell. Проверь App Installer или укажи установленные Python и FFmpeg.")

func _confirm()->void:
 if scope.selected==2:
  _launch(true)
  return
 var ask:=ConfirmationDialog.new()
 ask.title="Начать запись"
 ask.dialog_text=(("Весь фильм." if scope.selected==0 else "Выбранная глава: "+String(chapters[chapter.selected].title)+".")+
  "\n"+format.get_item_text(format.selected)+", "+quality_choice.get_item_text(quality_choice.selected).to_lower()+". Если запись была прервана, продолжим с сохранённой части.")
 ask.ok_button_text="Начать запись"
 ask.confirmed.connect(func():_launch(false);ask.queue_free())
 ask.canceled.connect(ask.queue_free)
 add_child(ask)
 ask.popup_centered(Vector2i(530,178))

func _launch(is_test:bool)->void:
 if pid>0:return
 var out:=folder_field.text.strip_edges()
 if not out.is_absolute_path() or not DirAccess.dir_exists_absolute(out):
  status.text="Выбери существующую папку вне проекта."
  return
 if not FileAccess.file_exists("res://project.godot") or not FileAccess.file_exists(ProjectSettings.globalize_path(TOOL)):
  status.text="Экспорт доступен из проекта, открытого редактором Godot, не из собранного игрового EXE."
  return
 _save_form()
 dependencies_button.hide()
 var py:=python_field.text.strip_edges()
 if py.is_empty():
  status.text="Укажи команду Python 3 или путь к python.exe."
  return
 if DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(JOBS))!=OK:
  status.text="Не удалось создать папку состояния."
  return
 var key:="%d-%d"%[OS.get_process_id(),Time.get_ticks_usec()]
 var base:=ProjectSettings.globalize_path(JOBS.path_join(key))
 var config:=base+".config.json"
 var out_file:=FileAccess.open(config,FileAccess.WRITE)
 if not out_file:
  status.text="Не удалось сохранить параметры."
  return
 var span:=_range()
 var pair:=_params()
 out_file.store_string(JSON.stringify({"mode":("test" if is_test else ("full" if scope.selected==0 else "range")),
  "projection":("flat" if format.selected==0 else "sphere"),"width":pair.x,"fps":pair.y,
  "start":span.x,"end":span.y,"segment_seconds":roundi(segment.value),
  "quality":QUAL[quality_choice.selected],"encoder":("auto" if encoder.selected==0 else "cpu"),
  "sphere_foley":foley.button_pressed,"output":out,"ffbin":ff_field.text.strip_edges(),
  "godot":godot_field.text.strip_edges()}))
 out_file.close()
 state_path=base+".json"
 var argv:=PackedStringArray()
 if OS.get_name()=="Windows" and py.get_file().to_lower() in ["py","py.exe"]:argv.append("-3")
 argv.append_array([ProjectSettings.globalize_path(TOOL),"--config",config,"--status",state_path])
 pid=OS.create_process(py,argv,false)
 if pid<1:
  status.text="Не установлена поддержка записи. Нажми «Подготовить запись»."
  dependencies_button.visible=OS.get_name()=="Windows"
  return
 status_seen=false
 output_path=""
 ending=false
 bar.value=0.
 status.text="Проверяю проект и зависимости…"
 _busy(true)

func _stop(action:String)->void:
 if pid<1 or ending:return
 var out_file:=FileAccess.open(state_path.get_basename()+".control",FileAccess.WRITE)
 if not out_file:
  status.text="Не удалось передать команду записи."
  return
 out_file.store_string(action)
 out_file.close()
 ending=true
 stop_button.disabled=true
 cancel_button.disabled=true
 status.text="Остановка на ближайшей безопасной границе. Текущий незавершённый сегмент повторится."

func _process(delta:float)->void:
 if pid<1:return
 next_poll+=delta
 if next_poll<.3:return
 next_poll=0.
 if FileAccess.file_exists(state_path):
  var raw=JSON.parse_string(FileAccess.get_file_as_string(state_path))
  if raw is Dictionary:
   status_seen=true
   var stage:String=raw.get("stage","")
   status.text=String(raw.get("message",""))
   bar.value=100.*float(raw.get("done",0))/maxf(1.,float(raw.get("total",1)))
   if raw.get("eta")!=null and stage in ["capture","encode"]:
    status.text+="  Осталось на кадры ~%.1f мин."%(float(raw.eta)/60.)
   if ending and stage not in ["done","paused","canceled","error","dependency"]:status.text+="  Запрошена остановка."
   if stage in ["done","paused","canceled","error","dependency"]:
    pid=-1
    output_path=String(raw.get("folder",""))
    if stage=="done":status.text+="\n"+String(raw.get("output",""))
    if stage=="dependency":dependencies_button.visible=OS.get_name()=="Windows"
    _busy(false)
    return
 if not OS.is_process_running(pid):
  pid=-1
  if not status_seen:
   status.text="Не удалось запустить средство записи."
   dependencies_button.visible=OS.get_name()=="Windows"
  else:status.text="Процесс прервался. Запусти с теми же настройками, чтобы продолжить."
  _busy(false)

func _reveal()->void:
 if not output_path.is_empty():OS.shell_open(output_path)

func _closed()->void:
 if pid>0:
  hide()
 else:queue_free()
