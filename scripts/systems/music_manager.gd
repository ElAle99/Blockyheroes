extends Node

const TRACKS={
 "menu":"res://assets/audio/music/01_Menu_Aventura_Brillante.ogg",
 "forest":"res://assets/audio/music/02_Bosque_Saltarin_Salta_y_Brilla.ogg",
 "factory":"res://assets/audio/music/03_Fabrica_de_Trampas_Engranajes.ogg",
 "castle":"res://assets/audio/music/04_Castillo_del_Caos_Batalla_Final.ogg"}
const LEVEL_TRACKS=["forest","factory","castle"]
const BASE_GAIN=0.19952623 # -14 dB before the player's Music preference
var players:Array[AudioStreamPlayer]=[]
var track_ids:Array[String]=["",""]
var requested_track:=""
var transition:Tween
var music_volume:=.7
var sfx_volume:=.85
var muted:=false
var pause_music:=true
var paused:=false
var settings_path:="user://audio_settings.cfg"
var last_save_ok:=true
var transitions:=0

func _ready()->void:
 name="MusicManager";process_mode=Node.PROCESS_MODE_ALWAYS
 for bus in ["Music","SFX"]:
  if AudioServer.get_bus_index(bus)<0:
   AudioServer.add_bus();AudioServer.set_bus_name(AudioServer.bus_count-1,bus)
 for i in 2:
  var player:=AudioStreamPlayer.new();player.name="MusicSlot%d"%i;player.bus="Music";player.volume_linear=0
  add_child(player);players.append(player)
 load_settings();apply_mix()

func load_settings()->void:
 var config:=ConfigFile.new()
 if config.load(settings_path)!=OK:return
 var music_value:Variant=config.get_value("audio","music",.7)
 var sfx_value:Variant=config.get_value("audio","sfx",.85)
 if music_value is float or music_value is int:music_volume=clampf(float(music_value),0,1) if is_finite(float(music_value)) else .7
 if sfx_value is float or sfx_value is int:sfx_volume=clampf(float(sfx_value),0,1) if is_finite(float(sfx_value)) else .85
 pause_music=bool(config.get_value("audio","pause_music",true));muted=bool(config.get_value("audio","muted",false))

func save_settings()->bool:
 var config:=ConfigFile.new()
 config.set_value("audio","music",music_volume);config.set_value("audio","sfx",sfx_volume)
 config.set_value("audio","pause_music",pause_music);config.set_value("audio","muted",muted)
 var temp:=settings_path+".tmp"
 last_save_ok=config.save(temp)==OK
 if last_save_ok:last_save_ok=DirAccess.rename_absolute(temp,settings_path)==OK
 return last_save_ok

func apply_mix()->void:
 for info in [["Music",music_volume],["SFX",sfx_volume]]:
  var index:=AudioServer.get_bus_index(info[0])
  AudioServer.set_bus_volume_db(index,linear_to_db(maxf(.0001,info[1])))
  AudioServer.set_bus_mute(index,muted or info[1]<=0)
 for player in players:player.stream_paused=paused and pause_music

func set_music_volume(value:float)->void:
 music_volume=clampf(value,0,1);apply_mix();save_settings()
func set_sfx_volume(value:float)->void:
 sfx_volume=clampf(value,0,1);apply_mix();save_settings()
func set_paused(value:bool)->void:
 paused=value;apply_mix()
func set_pause_music(value:bool)->void:
 pause_music=value;apply_mix();save_settings()
func set_muted(value:bool,persist:=false)->void:
 muted=value;apply_mix()
 if persist:save_settings()

func play_track(id:String)->void:
 if not TRACKS.has(id) or id==requested_track:return
 requested_track=id;transitions+=1
 if is_instance_valid(transition):transition.kill()
 var target:AudioStreamPlayer
 for i in players.size():
  if track_ids[i]==id and players[i].playing:target=players[i];break
 if not is_instance_valid(target):
  target=players[0] if players[0].volume_linear<=players[1].volume_linear else players[1]
  target.stop();target.stream=load(TRACKS[id])
  if target.stream is AudioStreamOggVorbis:
   target.stream.loop=true;target.stream.loop_offset=0
  target.volume_linear=0;target.pitch_scale=1;track_ids[players.find(target)]=id
  if DisplayServer.get_name()!="headless":target.play()
 transition=create_tween().set_parallel(true)
 for player in players:
  transition.tween_property(player,"volume_linear",BASE_GAIN if player==target else 0.0,.8)
 transition.chain().tween_callback(func():
  for player in players:
   if player!=target:player.stop())
 apply_mix()

func active_player()->AudioStreamPlayer:
 var index:=track_ids.find(requested_track)
 return players[maxi(0,index)]

func shutdown()->void:
 if is_instance_valid(transition):transition.kill()
 for player in players:player.stop();player.stream=null
func _exit_tree()->void:shutdown()
