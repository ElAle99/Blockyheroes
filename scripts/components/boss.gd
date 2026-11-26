extends Node2D

signal defeated
signal shoot(at: Vector2, direction: float)
signal phase_changed(value: int)
signal volley(at: Vector2, velocity: Vector2)
const Art = preload("res://scripts/systems/art.gd")
var hp := 5
var elapsed := 0.0
var cooldown := 0.0
var hit_cooldown := 0.0
var vulnerable := false
var origin := Vector2.ZERO
var sprite: Sprite2D
var dead := false
var phase:=1
var power_gate_enabled:=false
var engaged:=true

func _ready() -> void:
	origin = position
	sprite = Sprite2D.new()
	sprite.texture = Art.texture("enemies/enemy_2")
	sprite.hframes=4
	sprite.scale=Vector2.ONE*1.5
	add_child(sprite)

func _physics_process(delta: float) -> void:
	if dead or not engaged: return
	elapsed += delta
	cooldown=maxf(0,cooldown-delta)
	hit_cooldown=maxf(0,hit_cooldown-delta)
	var cycle := fmod(elapsed,6.6 if phase==1 else 6.0)
	vulnerable = cycle>3.1
	position.y = origin.y - (sin(cycle*PI/3.0)*28 if cycle<3.0 else 0.0)
	sprite.frame=int(elapsed*5)%4
	sprite.modulate=Color("b0ffff") if vulnerable else Color.WHITE
	if not vulnerable and cooldown<=0:
		shoot.emit(position+Vector2(-85,25),-1.0)
		if phase>=2:volley.emit(position+Vector2(-70,-15),Vector2(-245,-85))
		if phase==3:volley.emit(position+Vector2(70,20),Vector2(265,0))
		cooldown=[1.15,.95,.8][phase-1]
	queue_redraw()

func hit(powered:=false) -> bool:
	if not vulnerable or hit_cooldown>0 or dead: return false
	if phase==3 and power_gate_enabled and not powered:return false
	hp-=1
	hit_cooldown=0.8
	var next_phase:=3 if hp<=1 else 2 if hp<=3 else 1
	if next_phase!=phase:
		phase=next_phase;phase_changed.emit(phase);elapsed=0
	if hp<=0:
		dead=true
		defeated.emit()
		var tween:=create_tween()
		tween.tween_property(sprite,"scale",Vector2.ZERO,.6)
		tween.tween_callback(hide)
	return true

func _draw() -> void:
	if dead: return
	draw_style_box(bar_style(Color("273451")),Rect2(-80,-115,160,14))
	draw_style_box(bar_style(Color("ff768b")),Rect2(-78,-113,156*hp/5.0,10))

func bar_style(color: Color) -> StyleBoxFlat:
	var s:=StyleBoxFlat.new();s.bg_color=color;s.set_corner_radius_all(5)
	return s
