extends SceneTree
var game:Node
var checks:=0
var audit:Array=[]
func _initialize()->void:call_deferred("run")
func check(ok:bool,text:String)->void:
 checks+=1
 if not ok:push_error("FAIL MUSIC: "+text);quit(1);assert(ok,text)
 print("PASS MUSIC: "+text)
func run()->void:
 game=load("res://scenes/main.tscn").instantiate();root.add_child(game);await process_frame
 game.progress.path="res://.runtime/music-test-progress.json"
 var manager:Node=game.sound.music_manager
 manager.settings_path="res://.runtime/audio-test.cfg";manager.set_muted(false);manager.set_music_volume(.7);manager.set_sfx_volume(.85);manager.set_pause_music(true)
 check(AudioServer.get_bus_index("Music")!=AudioServer.get_bus_index("SFX") and AudioServer.get_bus_index("Music")>0,"Buses Music y SFX independientes")
 check(manager.players.size()==2,"Dos slots fijos para crossfade controlado")
 var capture:=AudioEffectCapture.new();capture.buffer_length=2.0
 var bus:=AudioServer.get_bus_index("Music");AudioServer.add_bus_effect(bus,capture)
 for id in manager.TRACKS:
  manager.play_track(id);await create_timer(1).timeout
  var player:AudioStreamPlayer=manager.active_player()
  check(player.playing and player.stream is AudioStreamOggVorbis and player.stream.loop,"OGG reproducido y bucle activo: "+id)
  var length:float=player.stream.get_length()
  check(length>=48 and length<56,"Duración OGG válida: "+id)
  var position:float=player.get_playback_position();var transitions:int=manager.transitions
  manager.play_track(id);await create_timer(.08).timeout
  check(manager.transitions==transitions and player.get_playback_position()>position,"Solicitar misma pista conserva posición: "+id)
  var playing:=0
  for slot in manager.players:
   if slot.playing:playing+=1
  check(playing==1,"Una sola canción al terminar transición: "+id)
  var loop_before:int=player.get_stream_playback().get_loop_count()
  capture.clear_buffer();player.seek(length-.35);await create_timer(1.05).timeout
  check(player.playing and player.get_stream_playback().get_loop_count()>loop_before and player.get_playback_position()<2,"Bucle real cruza final sin reiniciar manualmente: "+id)
  var samples:PackedVector2Array=capture.get_buffer(capture.get_frames_available())
  var peak:=0.0;var squares:=0.0;var quiet:=0;var max_quiet:=0
  for sample in samples:
   var amplitude:float=maxf(absf(sample.x),absf(sample.y));peak=maxf(peak,amplitude);squares+=amplitude*amplitude
   quiet=quiet+1 if amplitude<.00001 else 0;max_quiet=maxi(max_quiet,quiet)
  var silence:float=float(max_quiet)/AudioServer.get_mix_rate()
  check(samples.size()>1000 and peak>.0001 and silence<.1,"Señal continua alrededor de unión (<100 ms de silencio): "+id)
  audit.append({"id":id,"length":length,"samples":samples.size(),"peak_music_bus":peak,"rms":sqrt(squares/maxi(1,samples.size())),"longest_quiet_seconds":silence})
  manager.set_paused(true);var paused_at:float=player.get_playback_position();await create_timer(.12).timeout
  check(absf(player.get_playback_position()-paused_at)<.02,"Pausa conserva cursor: "+id)
  manager.set_paused(false);await create_timer(.12).timeout
  check(player.get_playback_position()>paused_at,"Reanuda sin reiniciar: "+id)
 manager.play_track("forest");await create_timer(.12).timeout;manager.play_track("menu");manager.play_track("factory");await create_timer(1).timeout
 var playing:=0
 for slot in manager.players:
  if slot.playing:playing+=1
 check(playing==1 and manager.requested_track=="factory","Cambios rápidos no dejan pistas huérfanas")
 game.level=0;game.start_level();await create_timer(1).timeout
 var player:AudioStreamPlayer=manager.active_player();var before:float=player.get_playback_position()
 game.start_level();await create_timer(.12).timeout
 check(manager.active_player()==player and player.get_playback_position()>before,"Reintentar nivel no reinicia ni duplica música")
 game.checkpoint_active=true;before=player.get_playback_position();game.respawn();await create_timer(.12).timeout
 check(player.get_playback_position()>before and manager.players.size()==2,"Checkpoint conserva música y slots")
 game.toggle_pause();check(player.stream_paused,"Pausa del juego pausa música por defecto")
 game.ui.audio_settings();await process_frame
 game.ui.root.get_node("MusicVolume").value=32;game.ui.root.get_node("SFXVolume").value=91
 check(is_equal_approx(manager.music_volume,.32) and is_equal_approx(manager.sfx_volume,.91) and manager.last_save_ok,"Sliders reales ajustan y guardan Music/SFX")
 manager.set_pause_music(false);check(not player.stream_paused,"Opción permite continuar música durante pausa")
 manager.music_volume=.1;manager.sfx_volume=.1;manager.load_settings();manager.apply_mix()
 check(is_equal_approx(manager.music_volume,.32) and is_equal_approx(manager.sfx_volume,.91) and not manager.pause_music,"Preferencias se recuperan del archivo")
 game.toggle_pause();manager.set_music_volume(0)
 check(AudioServer.is_bus_mute(bus) and not AudioServer.is_bus_mute(AudioServer.get_bus_index("SFX")),"Música a cero no silencia efectos")
 manager.set_music_volume(.7);manager.set_sfx_volume(.85);manager.set_pause_music(true)
 AudioServer.remove_bus_effect(bus,0)
 var file:=FileAccess.open("res://docs/v0.3.4/audio-validation.json",FileAccess.WRITE);file.store_string(JSON.stringify(audit,"  "));file.close()
 print("MUSIC: %d verificaciones aprobadas"%checks)
 game.sound.shutdown();await create_timer(.1).timeout;game.queue_free();await process_frame;quit()
