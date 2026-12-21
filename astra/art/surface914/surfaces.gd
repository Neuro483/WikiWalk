extends RefCounted
## Low-resolution albedo scans applied in construction helpers, never as a screen filter.
## Shipped graphics, photo cards, skies, portal and light shaders keep their authored materials.
const T := {
 "asphalt":preload("res://art/surface914/road.jpg"),
 "plaster":preload("res://art/surface914/plaster.jpg"),
 "bark":preload("res://art/surface914/bark.jpg"),
 "foliage":preload("res://art/surface914/foliage.jpg"),
 "wood":preload("res://art/surface914/wood.jpg"),
 "roof":preload("res://art/surface914/roof.jpg"),
 "metal":preload("res://art/surface914/metal.jpg"),
 "leather":preload("res://art/surface914/leather.jpg"),
 "stone":preload("res://art/surface914/stone.jpg"),
 "ground":preload("res://art/surface914/ground.jpg"),
 "tile":preload("res://art/surface914/tile.jpg"),
 "paint":preload("res://art/surface914/paint.jpg"),
 "fabric":preload("res://art/surface914/fabric.jpg"),
 "brick":preload("res://art/surface914/brick.jpg")
}
## Luminous lamps, star/depth markers, link prisms and highlights stay clean.
const LIGHT := ["ffe490","ff945c","77ffff","fffce5","ffda86","ffed94","7190b1"]

static func category(c: String, kind: int = 0, stage: int = -1) -> String:
 if c in ["424261","525070","514565","363454","524469","563959","321c31"]:return "roof" if stage in [17,18,19,20] else "plaster"
 if c in ["dfac95","d99980","f6c6a0","a77780","ffd6ae","79536b","9a7684","bc8792","fff3d4","e3dec8","dfddd4","cdd9e5"]:return "plaster"
 if c in ["9a633a","211b29","291f2b","24833a"]:return "bark"
 if c in ["68c72e","238245","187854","183745","a74424","db7328","b9361e"]:return "foliage"
 if c in ["75b635","85c942","539341","71685e","202f38"]:return "ground"
 if c in ["844239","65332f","b88551","654450","ab5133","59435a","483a52","746456","523645","562b38","502d37","cc975f","bd7b42","c27949","ffbc62","ac693d","c67a43","664331","c16b38","a17849"]:return "wood"
 if c in ["582d2b","352d31","342734","635049","554644","826e57","635358","924e52","bd614c","b02231","741732","9c7677","71586b","866571","ab8480"]:return "brick"
 if c in ["70625d","715f51","493c3c","635354","998065","aaa99c","928ba1","83778a","d9bfb0"]:return "stone"
 if c in ["bfbfae","ac927b","bfaa8b","ae9f89","483b38","504341","352f30","392f32","8b909e","514154"]:return "tile"
 if c in ["303741"]:return "asphalt"
 if c in ["20203c","2243aa","151228","141224","151528","141220","172136","29182b","311d24","c3b6a2","ce4032","c63731","ab523b","d2c7af","b9322d","282857"]:return "metal"
 if c in ["851934","ad364c","e63528","f03846","ef4937"]:return "fabric" if stage==15 or stage==16 else "leather"
 if c in ["222032","482a29","492b31"]:return "leather"
 if c=="d9b677":return "stone" if stage in [13,14,16] else "plaster"
 return "paint"

static func apply(mat: StandardMaterial3D, role: String, density: float = .55, world_space: bool = false, use_uv: bool = false) -> void:
 if not T.has(role):return
 mat.albedo_texture=T[role]
 mat.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
 mat.roughness=1.
 mat.uv1_triplanar=not use_uv
 mat.uv1_world_triplanar=world_space and not use_uv
 mat.uv1_scale=Vector3.ONE*density
 mat.resource_name="WikiWalk texture: "+role

## Several shipped architecture imports carry opaque, color-only physical faces.
## Their emission, translucent window masks, photo/CRT faces and original textures are not replaced.
static func touch_imports(instance: Node3D, model: String) -> void:
 if model not in ["Desktop","StreetLights","Roof_Dormer_RoundTile"]:return
 for m in instance.find_children("*","MeshInstance3D",true,false):
  if not m.mesh:continue
  if model=="Desktop" and str(m.name).to_lower() not in ["computerbody","keyboard","mouse","monitorfoot","monitoraxistilt","speakers"]:continue
  for i in m.mesh.get_surface_count():
   var mat=m.get_surface_override_material(i)
   if not mat:mat=m.mesh.surface_get_material(i)
   if not (mat is StandardMaterial3D) or mat.albedo_texture or mat.emission_enabled or mat.albedo_color.a<.99:continue
   if model=="Desktop" and mat.albedo_color.s>.49:continue # authored blue display, not casing
   var copy:=mat.duplicate() as StandardMaterial3D
   var role: String={"Desktop":"paint","StreetLights":"metal","Roof_Dormer_RoundTile":"roof"}[model]
   apply(copy,role,6.0 if model=="Desktop" else 1.15)
   m.set_surface_override_material(i,copy)
