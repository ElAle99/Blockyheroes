extends SceneTree
var game:Node
var checks:=0
var audit:Array=[]
func _initialize()->void:call_deferred("run")
func check(ok:bool,text:String)->void:
 checks+=1
 if not ok:push_error("FAIL HEARTS: "+text);quit(1);assert(ok,text)
 print("PASS HEARTS: "+text)
func run()->void:
 game=load("res://scenes/main.tscn").instantiate();root.add_child(game);await process_frame
 game.sound.muted=true;game.progress.path="res://.runtime/hearts-test.json"
 for character in 4:
  for stage in 3:
   game.selected=character;game.level=stage;game.start_level();await physics_frame
   var hearts:Array=[]
   for pickup in game.adventure.pickups:
    if pickup.kind=="heart" and not pickup.renewable:hearts.append(pickup)
   check(hearts.size()>=8,"Recuperación distribuida %d/%d"%[character,stage])
   var coordinates:Array=[]
   for pickup in hearts:
    var point:Vector2=pickup.position;coordinates.append([point.x,point.y])
    var ground:=false
    for floor_rect in game.data.ground:
     if point.x>floor_rect.position.x+20 and point.x<floor_rect.end.x-20:ground=true
    check(ground and point.y>=500 and point.y<=555,"Corazón sobre suelo accesible")
   if character==0:audit.append({"stage":stage,"count":hearts.size(),"positions":coordinates})
   var item:Node=hearts[0];var maximum:int=4 if character==2 else 3
   game.hero.position=item.position;game.hero.bot_axis=0;game.hero.velocity=Vector2.ZERO
   for i in 3:await physics_frame
   check(not item.collected and game.hearts==maximum,"Vida llena conserva corazón para después")
   game.hearts=maximum-1
   for i in 3:await physics_frame
   check(item.collected and game.hearts==maximum,"Contacto físico recupera una vida sin superar máximo")
   item.try_collect();check(game.hearts==maximum,"Un corazón no cura dos veces")
   game.respawn();check(item.collected,"Checkpoint no duplica curación gastada")
   check(game.stars==0 and game.coins==0,"Curar no altera estrellas ni monedas")
 var file:=FileAccess.open("res://docs/v0.3.4/hearts-audit.json",FileAccess.WRITE);file.store_string(JSON.stringify(audit,"  "));file.close()
 print("HEARTS: %d verificaciones aprobadas"%checks)
 game.sound.shutdown();await create_timer(.1).timeout;game.queue_free();await process_frame;quit()
