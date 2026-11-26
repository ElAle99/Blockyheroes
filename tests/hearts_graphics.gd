extends SceneTree
var game:Node
var checks:=0
func _initialize()->void:call_deferred("run")
func check(ok:bool,text:String)->void:
 checks+=1
 if not ok:push_error("FAIL HEART GRAPHICS: "+text);quit(1);assert(ok,text)
 print("PASS HEART GRAPHICS: "+text)
func capture(name:String)->void:
 await process_frame;await RenderingServer.frame_post_draw
 var directory:=OS.get_environment("BLOCKY_CAPTURE_DIR")
 if directory.is_empty():directory="res://captures/v0.3.4"
 DirAccess.make_dir_recursive_absolute(directory)
 check(root.get_texture().get_image().save_png(directory+"/"+name+".png")==OK,"Captura "+name)
func run()->void:
 game=load("res://scenes/main.tscn").instantiate();root.add_child(game);await process_frame
 game.progress.path="res://.runtime/hearts-graphics.json"
 for stage in 3:
  game.level=stage;game.start_level();await physics_frame
  var item:Node
  for pickup in game.adventure.pickups:
   if pickup.kind=="heart" and not pickup.renewable:item=pickup;break
  if is_instance_valid(game.gate):game.gate.collision_layer=0
  game.hero.position=item.position+Vector2(100,16);game.hero.velocity=Vector2.ZERO;game.hero.bot_axis=0;game.hearts=1
  game.camera.position=Vector2(item.position.x+120,360);game.camera.reset_smoothing();game.ui.update_hud()
  await capture(str(stage)+"-heart-before")
  game.hero.bot_axis=-1
  for i in 90:
   if item.collected:break
   await physics_frame
  game.hero.bot_axis=0
  check(item.collected and game.hearts==2,"Corazón visible recupera vida al caminar")
  for i in 12:await physics_frame
  await capture(str(stage)+"-heart-after")
 print("HEART GRAPHICS: %d verificaciones aprobadas"%checks)
 game.sound.shutdown();await create_timer(.1).timeout;game.queue_free();await process_frame;quit()
