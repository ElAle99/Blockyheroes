extends Node2D

signal defeated(at: Vector2)
signal shoot(at: Vector2, velocity: Vector2)
@export var behavior: String="patrol"
const Art = preload("res://scripts/systems/art.gd")
var kind := 0
var origin := Vector2.ZERO
var elapsed := 0.0
var dead := false
var flash := 0.0
var sprite: Sprite2D
var patrol_range := 85.0
var shot_timer:=2.2
var game:Node

func _ready() -> void:
	origin = position
	if behavior=="guard":patrol_range=0
	sprite = Sprite2D.new()
	sprite.texture = Art.texture("enemies/enemy_"+str(kind))
	sprite.hframes = 4
	sprite.scale = Vector2.ONE*0.58
	add_child(sprite)

func _physics_process(delta: float) -> void:
	if dead: return
	elapsed += delta
	position.x = origin.x + sin(elapsed*(1.3+kind*.25))*patrol_range
	sprite.frame = int(elapsed*7)%4
	sprite.flip_h = cos(elapsed*(1.3+kind*.25))<0
	flash = maxf(0,flash-delta)
	if behavior=="shooter":
		shot_timer-=delta
		if shot_timer<.7:flash=.1
		if shot_timer<=0:
			var direction:float=-1 if not is_instance_valid(game) or game.hero.position.x<position.x else 1
			shoot.emit(position+Vector2(direction*35,-5),Vector2(direction*235,0))
			shot_timer=2.8
	sprite.modulate = Color(2,2,2) if flash>0 else Color.WHITE

func stomp() -> void:
	if dead: return
	dead=true
	defeated.emit(position)
	var tween := create_tween()
	tween.tween_property(sprite,"scale",Vector2(0.8,0.05),0.16)
	tween.tween_callback(queue_free)

func _draw() -> void:
	if behavior=="guard" and not dead:
		draw_arc(Vector2.ZERO,43,PI*.55,PI*1.45,24,Color("a9eaff"),5)
		draw_texture_rect_region(Art.texture("ui/powers"),Rect2(-15,-67,30,30),Rect2(288,0,96,96))
