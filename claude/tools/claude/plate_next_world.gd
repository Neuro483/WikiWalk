extends "res://tools/wikiwalk360/capture_360.gd"
## Снимает «отпечаток» следующей сцены для ленты из ящика (04:56,94) без самого ящика:
## Godot --path . --rendering-driver opengl3 --resolution 640x360 -s res://tools/claude/plate_next_world.gd -- --out=<папка> --size=4096 --upright=1 --times=296.95
func _initialize()->void:
 process_frame.connect(func():
  for n in root.find_children("LeadMailbox037","",true,false):n.hide())
 super()
