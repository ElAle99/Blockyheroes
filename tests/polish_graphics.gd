extends SceneTree
var game:Node
var checks:=0
func _initialize()->void:call_deferred("run")
func check(ok:bool,message:String)->void:
 checks+=1
 if not ok:push_error("FAIL POLISH GRAPHICS: "+message);quit(1);assert(ok,message)
 print("PASS POLISH GRAPHICS: "+message)
func inspect(node:Node)->void:
 for child in node.get_children():
  if child is Control and child.is_visible_in_tree() and (child is Label or child is Button):
   var rect:Rect2=child.get_global_rect()
   check(Rect2(-2,-2,1284,724).encloses(rect),"Límites: "+child.text.left(22))
  inspect(child)
func shot(name:String,resolution:Vector2i)->void:
 await create_timer(.35).timeout
 inspect(game.ui.root)
 await RenderingServer.frame_post_draw
 var image:Image=root.get_texture().get_image()
 print("WINDOW ",DisplayServer.window_get_size()," ROOT ",root.size," IMAGE ",image.get_size())
 check(DisplayServer.window_get_size()==resolution and abs(image.get_width()-resolution.x)<=1 and abs(image.get_height()-resolution.y)<=1,"Ventana real y lienzo 16:9 "+name)
 check(image.save_png("res://captures/v0.3.4/"+name+".png")==OK,"Captura "+name)
func run()->void:
 game=load("res://scenes/main.tscn").instantiate();root.add_child(game);await process_frame
 game.progress.path="res://.runtime/polish_graphics.json"
 for resolution in [Vector2i(1280,720),Vector2i(1366,768),Vector2i(1920,1080)]:
  root.size=resolution;DisplayServer.window_set_size(resolution);await process_frame
  var suffix:="-%dx%d"%[resolution.x,resolution.y]
  game.menu();await shot("menu"+suffix,resolution)
  for stage in 3:
   game.level=stage;game.start_level();await physics_frame
   game.hero.position.x=520;game.camera.position=Vector2(640,360);game.camera.reset_smoothing()
   game.ui.update_hud()
   await shot(str(stage)+suffix,resolution)
   var labels:Array=game.ui.hud_strip.find_children("*","Label",true,false)
   for a in labels.size():
    for b in range(a+1,labels.size()):
     if labels[a].text.is_empty() or labels[b].text.is_empty():continue
     check(not labels[a].get_global_rect().grow(-2).intersects(labels[b].get_global_rect().grow(-2)),"HUD sin solapamiento %d/%d"%[a,b])
  game.toggle_pause();game.ui.controls(true);await shot("controls"+suffix,resolution)
  game.mode="play";game.ui.build_hud();game.stars=3;game.coins=27;game.finish(true);await shot("results"+suffix,resolution)
 print("POLISH GRAPHICS: %d verificaciones aprobadas"%checks)
 game.sound.shutdown();await create_timer(.1).timeout;game.queue_free();await process_frame;quit()
