extends Node
const MusicSystem=preload("res://scripts/systems/music_manager.gd")
var music_manager:Node
var muted:bool:
 get:return music_manager.muted if is_instance_valid(music_manager) else false
 set(value):
  if is_instance_valid(music_manager):music_manager.set_muted(value)
var music:AudioStreamPlayer:
 get:return music_manager.active_player()

func _ready()->void:
 music_manager=MusicSystem.new();add_child(music_manager)

func play_music(id:String)->void:
 music_manager.set_paused(false);music_manager.play_track(id)

func shutdown()->void:
 if is_instance_valid(music_manager):music_manager.shutdown()
 for child in get_children():
  if child is AudioStreamPlayer:child.stop();child.stream=null
func _exit_tree()->void:shutdown()

func play_sound(sound:String)->void:
 if muted or DisplayServer.get_name()=="headless":return
 var player:=AudioStreamPlayer.new();player.bus="SFX"
 player.stream=load("res://assets/audio/"+sound+".wav")
 player.volume_db=-4 if sound in ["alarm","hurt"] else -8
 add_child(player);player.finished.connect(player.queue_free);player.play()
