extends SceneTree
var game:Node
func _initialize()->void:call_deferred("run")
func run()->void:
 root.size=Vector2i(1920,1080);DisplayServer.window_set_size(root.size)
 DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED);Engine.max_fps=0
 game=load("res://scenes/main.tscn").instantiate();root.add_child(game);await process_frame
 game.progress.path=OS.get_environment("BLOCKY_TEST_DIR")+"/benchmark.json"
 game.level=0;game.start_level();game.sound.muted=true
 for i in 60:await process_frame
 var samples:Array[float]=[]
 for i in 240:
  var before:=Time.get_ticks_usec();await process_frame;samples.append((Time.get_ticks_usec()-before)/1000.0)
 var mean:=0.0
 for value in samples:mean+=value
 mean/=samples.size();samples.sort()
 var result:={"tag":OS.get_environment("BLOCKY_BENCH_TAG"),"window":str(root.size),"samples":samples.size(),"mean_ms":mean,"p95_ms":samples[int(samples.size()*.95)],"rendered_objects":RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_OBJECTS_IN_FRAME),"scope":"Static first forest screen, unlocked FPS, single local GPU; not a full-level performance guarantee."}
 var file:=FileAccess.open(OS.get_environment("BLOCKY_TEST_DIR")+"/benchmark-"+result.tag+".json",FileAccess.WRITE);file.store_string(JSON.stringify(result,"  "));file.close()
 print("BENCHMARK: ",JSON.stringify(result))
 game.sound.shutdown();await create_timer(.1).timeout;game.queue_free();await process_frame;quit()
