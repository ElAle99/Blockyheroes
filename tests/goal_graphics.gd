extends SceneTree
var game:Node
var checks:=0
func _initialize()->void:call_deferred("run")
func check(ok:bool,text:String)->void:
 checks+=1
 if not ok:push_error("FAIL GOAL GRAPHICS: "+text);quit(1);assert(ok,text)
 print("PASS GOAL GRAPHICS: "+text)
func capture(name:String)->void:
 await create_timer(.3).timeout;await RenderingServer.frame_post_draw
 var directory:=OS.get_environment("BLOCKY_CAPTURE_DIR")
 if directory.is_empty():directory="res://captures/v0.3.4/goals"
 DirAccess.make_dir_recursive_absolute(directory)
 check(root.get_texture().get_image().save_png(directory+"/"+name+".png")==OK,"Captura "+name)
func run()->void:
 game=load("res://scenes/main.tscn").instantiate();root.add_child(game);await process_frame
 var test_dir:=OS.get_environment("BLOCKY_TEST_DIR")
 game.progress.path=("res://.runtime" if test_dir.is_empty() else test_dir)+"/goal-graphics.json"
 for stage in 3:
  for phase in ["start","middle","end"]:
   game.level=stage;game.start_level();await physics_frame
   check(game.CaptureSetup.prepare(game,str(stage)+"-"+phase),"Preparación "+phase)
   game.ui.notifications.reset_seen();game.adventure.message="";game.adventure.message_time=0
   if phase=="end":game.ui.notifications.push("arrival","Tres estrellas reunidas. Entra en el portal para completar el nivel.",90,3,"META ENCONTRADA")
   await capture(str(stage)+"-"+phase)
  game.hero.bot_axis=1
  for i in 150:
   if game.mode=="victory":break
   await physics_frame
  check(game.mode=="victory","Caminar hasta el portal muestra resultados")
  await capture(str(stage)+"-results")
 print("GOAL GRAPHICS: %d verificaciones aprobadas"%checks)
 game.sound.shutdown();await create_timer(.1).timeout;game.queue_free();await process_frame;quit()
