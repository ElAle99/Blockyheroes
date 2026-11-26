extends SceneTree
var game:Node
var checks:=0
func _initialize()->void:call_deferred("run")
func check(ok:bool,text:String)->void:
 checks+=1
 if not ok:push_error("FAIL AUDIO GRAPHICS: "+text);quit(1);assert(ok,text)
 print("PASS AUDIO GRAPHICS: "+text)
func run()->void:
 game=load("res://scenes/main.tscn").instantiate();root.add_child(game);await process_frame
 game.progress.path="res://.runtime/audio-ui-progress.json";game.start_level();await physics_frame;game.toggle_pause()
 for resolution in [Vector2i(1280,720),Vector2i(1366,768),Vector2i(1920,1080)]:
  root.size=resolution;DisplayServer.window_set_size(resolution);game.ui.audio_settings();await create_timer(.25).timeout
  var items:Array=[]
  for node in game.ui.root.get_children():
   if node is Label or node is Button or node is Slider:items.append(node)
  for item in items:
   var valid:=Rect2(-1,-1,1282,722).encloses(item.get_global_rect())
   for other in items:
    if other!=item and item.get_global_rect().grow(-1).intersects(other.get_global_rect().grow(-1)):valid=false
   check(valid,"Control visible sin solapamiento "+item.name)
  check(DisplayServer.window_get_size()==resolution,"Resolución de opciones de audio")
  await RenderingServer.frame_post_draw
  check(root.get_texture().get_image().save_png("res://captures/v0.3.4/audio-%dx%d.png"%[resolution.x,resolution.y])==OK,"Captura de opciones de audio")
 print("AUDIO GRAPHICS: %d verificaciones aprobadas"%checks)
 game.sound.shutdown();await create_timer(.1).timeout;game.queue_free();await process_frame;quit()
