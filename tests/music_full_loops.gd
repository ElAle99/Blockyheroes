extends SceneTree
const Music=preload("res://scripts/systems/music_manager.gd")
var manager:Node
var checks:=0
var evidence:Array=[]
func _initialize()->void:call_deferred("run")
func check(ok:bool,text:String)->void:
 checks+=1
 if not ok:push_error("FAIL FULL MUSIC: "+text);quit(1);assert(ok,text)
 print("PASS FULL MUSIC: "+text)
func run()->void:
 manager=Music.new();root.add_child(manager);await process_frame
 manager.settings_path="user://full-music-test.cfg";manager.set_muted(false);manager.set_music_volume(.7);manager.set_paused(false)
 var capture:=AudioEffectCapture.new();capture.buffer_length=2
 var bus:=AudioServer.get_bus_index("Music");AudioServer.add_bus_effect(bus,capture)
 for id in Music.TRACKS:
  manager.play_track(id);await create_timer(1).timeout
  var player:AudioStreamPlayer=manager.active_player()
  player.seek(0);capture.clear_buffer()
  var length:float=player.stream.get_length();var loops:int=player.get_stream_playback().get_loop_count()
  var began:=Time.get_ticks_msec();var count:=0;var peak:=0.0;var squares:=0.0
  while float(Time.get_ticks_msec()-began)/1000<length+.3:
   await process_frame
   var buffer:PackedVector2Array=capture.get_buffer(capture.get_frames_available())
   for frame in buffer:
    peak=maxf(peak,maxf(absf(frame.x),absf(frame.y)));squares+=frame.length_squared()*.5
   count+=buffer.size()
  check(player.playing and player.get_stream_playback().get_loop_count()>loops,"Canción completa y bucle natural: "+id)
  check(count>AudioServer.get_mix_rate()*length*.8 and peak>.001 and peak<1,"Decodificación continua sin clipping en bus Music: "+id)
  evidence.append({"track":id,"seconds":length,"captured_frames":count,"peak":peak,"rms":sqrt(squares/maxi(1,count)),"natural_loop":true})
 AudioServer.remove_bus_effect(bus,0)
 var out:=OS.get_environment("BLOCKY_TEST_DIR")
 if out.is_empty():out="res://docs/v0.3.4"
 var file:=FileAccess.open(out+"/full-music-validation.json",FileAccess.WRITE);file.store_string(JSON.stringify(evidence,"  "));file.close()
 print("FULL MUSIC: %d verificaciones aprobadas"%checks)
 manager.shutdown();await create_timer(.1).timeout;manager.queue_free();await process_frame;quit()
