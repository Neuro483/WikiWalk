extends RefCounted
## Тяжёлые картинки новых сцен читаются с диска за несколько секунд до своего выхода,
## чтобы живой показ и сфера не спотыкались на входе в сцену. Для покадрового рендера не нужно.
const A:="res://art/claude/"
const SOON:=[ # when the scene opens, what it will ask for
 [78.2,["berlin/potsdamer_platz_today.jpg","berlin/wall_1dec1989.jpg","berlin/wall_28dec1989.jpg","berlin/crowd1989.png"]],
 [286.4,["darkroom/mailboxes.jpg","darkroom/portrait.jpg","darkroom/next_world.jpg"]],
 [314.,["yard/memories.webp"]],
 [338.,["post/carriers_xmas.webp","post/carrier_left.webp","post/carrier_horse.webp","post/carrier_dogs.webp","post/carrier_bike.webp","post/wagon.webp","post/auto.webp","post/missile.webp","post/snail.webp"]],
 [366.,["bridge/bridge_night.jpg","bridge/poor_poet.jpg","bridge/sector_sign.webp","bridge/trabant.webp"]],
 [412.,["windows/places.jpg","windows/kloppenheim.jpg"]],
 [620.7,["cinema/skeleton_dance.jpg","cinema/glasses.webp"]],
 [681.5,["ux/serpentine.webp","ux/nadar.webp","ux/operator.webp","ux/vep.webp","ux/stryge.webp","ux/pantheon_section.jpg"]],
 [712.9,["pantheon/guests.jpg"]],
 [755.,["muybridge/shadows.png"]],
 [893.,["editors/editors.webp"]],
 [944.,["pond/pond_dusk.jpg","pond/leaves_ground.jpg","pond/cobbles.jpg"]],
 [953.9,["yard/facade_brick.jpg","yard/facade_far.jpg","yard/izba.webp","yard/block9.webp","yard/garages.webp","yard/swan_white.webp","yard/swan_black.webp","yard/memories.webp"]]]
const AHEAD:=9.
static var asked:={}
static func run(t:float)->void:
 for s in SOON:
  if t<float(s[0])-AHEAD or t>=float(s[0]):continue
  for f in s[1]:
   if asked.has(f):continue
   asked[f]=true
   ResourceLoader.load_threaded_request(A+f)
