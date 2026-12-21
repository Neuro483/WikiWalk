extends SceneTree
const P=preload("res://press/physical14.gd")
const STEP:=.25

func _initialize():
 call_deferred("_test")

func _test():
 var game: Node=load("res://main.tscn").instantiate()
 root.add_child(game)
 await process_frame
 game.toggle_market()
 var initial := Vector2i(0,12)
 var opens=[initial]
 var reached: Dictionary={initial:true}
 var steps=[Vector2i(-1,0),Vector2i(1,0),Vector2i(0,-1),Vector2i(0,1)]
 var tangible: Array=game.market_blocks
 assert(tangible.size()>7)
 var i:=0
 while i<opens.size():
  var current: Vector2i=opens[i]
  var from:=Vector3(current.x*STEP,1.63,current.y*STEP)
  for delta in steps:
   var dest: Vector2i=current+delta
   var point:=Vector3(dest.x*STEP,1.63,dest.y*STEP)
   if not reached.has(dest) and game.market_floor(point) and P.market_clear(from,point,tangible):
    reached[dest]=true
    opens.append(dest)
  i+=1
 var landmarks=[Vector2(-8,-10),Vector2(-11,-14.5),Vector2(-11,-22),Vector2(0,-36),Vector2(0,-42.)]
 for loc in landmarks:
  var key:=Vector2i(roundi(loc.x/STEP),roundi(loc.y/STEP))
  assert(reached.has(key),"disconnected market landmark "+str(loc))
  print("MARKET REACH ",loc)
 print("MARKET PASS ",reached.size()," reachable cells; ",tangible.size()," physical actor/prop proxies")
 quit()
