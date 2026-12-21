extends RefCounted
# Reuse the published bird rig, but match the gray photographic pigeon used
# for its resting profile. Don't alter the source material or other cameos.
static func apply(bird:Node3D)->void:
 var finish:=preload("res://art/pigeon_finish/rock-dove.png")
 for node in bird.find_children("*","MeshInstance3D",true,false):
  var mesh:=node as MeshInstance3D
  if not mesh.mesh:continue
  for index in mesh.mesh.get_surface_count():
   var original:=mesh.get_active_material(index) as StandardMaterial3D
   if not original or not original.albedo_texture:continue
   var copy:=original.duplicate() as StandardMaterial3D
   copy.albedo_texture=finish
   mesh.set_surface_override_material(index,copy)
