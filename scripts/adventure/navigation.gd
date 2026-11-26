extends Node2D

const Art=preload("res://scripts/systems/art.gd")
var game:Node
var recovery_used:Dictionary={}

func next_star() -> Vector2:
 var result:=Vector2.INF
 var distance:=INF
 for point in game.collectibles:
  var candidate:float=absf(point.x-game.hero.position.x)
  if candidate<distance:distance=candidate;result=point
 return result

func guidance() -> String:
 var progress:=clampi(int(game.hero.position.x/game.level_length*100),0,100)
 var point:=next_star()
 if point.is_finite():
  var number:int=game.data.stars.find(point)+1
  return "★ %d %s en %d%%\nTramo %d/3 · recorrido %d%%"%[number,"←" if point.x<game.hero.position.x-60 else "↑" if absf(point.x-game.hero.position.x)<160 else "→",int(point.x/game.level_length*100),1 if progress<33 else 2 if progress<70 else 3,progress]
 return (("Cubo final ←" if game.hero.position.x>game.boss.position.x else "Cubo final →") if game.level==2 and not game.boss.dead else "META → Portal abierto")+"\nRecorrido %d%%"%progress

func overview() -> String:
 var items:Array[String]=[]
 for i in 3:
  var star:Vector2=game.data.stars[i]
  items.append("★%d %s"%[i+1,str(int(star.x/game.level_length*100))+"%" if game.collectibles.has(star) else "✓"])
 return " · ".join(items)+" · META 100%"

func safe_approach(star:Vector2) -> Vector2:
 # Return to solid ground before the authored two-step challenge, not to the star.
 for offset in range(560,1700,80):
  var x:=maxf(120,star.x-offset)
  var safe:=false
  for ground in game.data.ground:
   if x>ground.position.x+70 and x<ground.end.x-70:safe=true;break
  for trap in game.adventure.plan.gadgets:
   if trap.kind in ["laser","column","press","gear","log"] and absf(x-trap.at.x)<300:safe=false
  if safe:return Vector2(x,550)
 return game.data.spawn

func return_to_missing_star() -> bool:
 if game.mode!="play" or game.stars>=3 or game.hero.position.distance_to(game.portal.position)>260:return false
 var point:=next_star()
 if not point.is_finite():return false
 var spawn:=safe_approach(point)
 var state:Dictionary=game.hero.powers.snapshot()
 game.adventure.release_rope(false)
 game.data.checkpoint=spawn;game.checkpoint_active=true;game.checkpoint_time=game.clock
 game.adventure.checkpoint_state=state
 game.respawn();game.hero.hurt=2
 var id:int=game.data.stars.find(point)
 if not recovery_used.has(id):
  recovery_used[id]=true
  var allowance:float=maxf(0,(game.level_length-spawn.x)/game.hero.SPEEDS[game.selected]+150-game.time_left)
  game.time_left+=allowance;game.data.time+=allowance
 game.adventure.notify("Regreso a la estrella %d. Sube las plataformas; monedas y estrellas conservadas."%(id+1),5)
 return true

func _process(_delta:float) -> void:
 if game.mode=="play":queue_redraw()

func sign_at(at:Vector2,text:String,color:Color) -> void:
 for attempt in 4:
  var blocked:=false
  var bounds:=Rect2(at-Vector2(112,48),Vector2(224,96))
  for pickup in game.adventure.pickups:
   if not pickup.collected and bounds.has_point(pickup.position):blocked=true;break
  if not blocked:break
  at.y-=76
 draw_line(at+Vector2(0,12),at+Vector2(0,72),Color("76593d"),6)
 draw_style_box(game.sign_style(),Rect2(at-Vector2(92,26),Vector2(184,48)))
 draw_rect(Rect2(at-Vector2(92,26),Vector2(184,48)),color,false,2)
 draw_string(ThemeDB.fallback_font,at+Vector2(-84,7),text,HORIZONTAL_ALIGNMENT_CENTER,168,19,Color.WHITE)

func _draw() -> void:
 var left:float=game.camera_x-200
 var right:float=left+1700
 for i in game.data.stars.size():
  var point:Vector2=game.data.stars[i]
  if not game.collectibles.has(point) or point.x<left or point.x>right:continue
  draw_line(point+Vector2(0,-80),point+Vector2(0,-42),Color(1,.88,.3,.8),3)
  draw_colored_polygon(PackedVector2Array([point+Vector2(-10,-54),point+Vector2(10,-54),point+Vector2(0,-39)]),Color("ffe680"))
  sign_at(Vector2(point.x-700,510),"★ %d · SUBE ↗"%(i+1),Color("ffdc75"))
 for i in range(1,4):
  var x:float=[300.0,game.level_length*.33,game.level_length*.70][i-1]
  if x<left or x>right:continue
  sign_at(Vector2(x,490),"TRAMO %d / 3 →"%i,Color("80dfdf"))
 if game.level_length-900>left and game.level_length-900<right:
  sign_at(Vector2(game.level_length-900,490),"META →",Color("ffdd75"))
