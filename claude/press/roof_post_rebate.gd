extends RefCounted
## Lower the single legacy decorative cap under the later floor of the
## cinematic service bay. The support shaft remains where it carries load.
## This operates on Godot vertices and on the corresponding collision,
## not on a camera-dependent mask. The ordinary play chunk keeps its post.
const BANK_TOP:=17.715
const SHAFT_KNEE:=17.15
const LEGACY_TOP:=18.60
static func seat(positions:PackedVector3Array,expected:int)->PackedVector3Array:
 var selected:=PackedInt32Array()
 for i in range(0,positions.size(),3):
  var a:=positions[i]
  var b:=positions[i+1]
  var c:=positions[i+2]
  # Six-sided post centered at (18, 12, 5), max radius .73 and height 6.6.
  if not holds(a) or not holds(b) or not holds(c):continue
  if maxf(a.y,maxf(b.y,c.y))>17.76:selected.append(i)
 if selected.size()!=expected:
  push_warning("Roof service-post rebating skipped: unmatched baked geometry (%d/%d)." % [selected.size(),expected])
  return positions
 for start in selected:
  for i in range(start,start+3):
   var q:=positions[i]
   if q.y>SHAFT_KNEE:q.y=remap(q.y,SHAFT_KNEE,LEGACY_TOP,SHAFT_KNEE,BANK_TOP)
   positions[i]=q
 return positions

static func holds(v:Vector3)->bool:
 return absf(v.x-18.)<.731 and absf(v.z-5.)<.634 and v.y>11.99
