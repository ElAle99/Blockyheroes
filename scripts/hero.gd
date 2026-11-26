extends CharacterBody2D

signal jumped(double: bool)
signal landed
const Art = preload("res://scripts/systems/art.gd")
const PowerController = preload("res://scripts/abilities/power_controller.gd")
const SPEEDS = [350.0,300.0,280.0,310.0]
const JUMPS = [525.0,580.0,545.0,530.0]
var hero_id := 0
var jumps := 0
var hurt := 0.0
var animation := "idle"
var facing := 1.0
var phase := 0.0
var coyote := 0.12
var jump_buffer := 0.0
var sprite: AnimatedSprite2D
var bot_axis := NAN
var controls_enabled := true
var celebration := false
var celebration_time:=0.0
var dead := false
var was_grounded := false
var footsteps := 0.0
var powers: Node2D
var external_velocity := Vector2.ZERO
var jump_cut := false

func _ready() -> void:
	collision_layer = 2
	collision_mask = 5
	floor_snap_length = 10
	var collider := CollisionShape2D.new()
	var shape := CapsuleShape2D.new()
	shape.radius = 18
	shape.height = 58
	collider.shape = shape
	add_child(collider)
	powers=PowerController.new();add_child(powers)
	sprite = Art.portrait(hero_id,0.59)
	sprite.position = Vector2(0,-17)
	add_child(sprite)

func request_jump() -> void:
	jump_buffer = 0.13
	if jumps < 2: jump()

func jump() -> void:
	if jumps >= 2 or dead or celebration: return
	if jumps == 0 and not is_on_floor() and coyote <= 0: jumps = 1
	var strength:float=JUMPS[hero_id]
	if powers.active("bounce"):strength=float(powers.definitions.bounce.magnitude)*(1.1 if hero_id==2 else 1.05 if hero_id==1 else 1.0)
	velocity.y = -strength * (1.03 if hero_id==1 and jumps==1 else 1.0)
	jump_cut=false
	jumps += 1
	jump_buffer = 0
	jumped.emit(jumps==2)

func _physics_process(delta: float) -> void:
	phase += delta
	hurt = maxf(0,hurt-delta)
	if celebration and celebration_time>0:
		celebration_time=maxf(0,celebration_time-delta)
		if celebration_time<=0:celebration=false
	if dead or celebration:
		animation = "die" if dead else "celebrate"
		velocity.x = 0
		update_animation()
		return
	if not controls_enabled: return
	powers.tick(delta)
	var on_ground := is_on_floor()
	if on_ground and velocity.y >= 0:
		if not was_grounded: landed.emit()
		jumps = 0
		coyote = 0.12
	else:
		coyote = maxf(0,coyote-delta)
		if coyote <= 0 and jumps==0: jumps=1
	jump_buffer = maxf(0,jump_buffer-delta)
	if jump_buffer > 0 and on_ground: jump()
	var axis := bot_axis
	if is_nan(axis): axis = float(Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT)) - float(Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT))
	var walk := Input.is_physical_key_pressed(KEY_SHIFT)
	var speed:float=SPEEDS[hero_id]*(0.55 if walk else 1.0)
	if powers.active("glide") and not on_ground:speed*=1.35 if hero_id==1 else 1.18
	velocity.x = move_toward(velocity.x,axis*speed, (2000 if axis==0 and on_ground else 1850 if on_ground else 1350)*delta)
	if powers.active("dash"):
		velocity.x=powers.dash_direction*(float(powers.definitions.dash.magnitude)+(70 if hero_id==0 else 0))
		velocity.y=minf(velocity.y,80)
	velocity.y = minf(820,velocity.y+(300 if powers.active("glide") and velocity.y>0 else 1250)*delta)
	if powers.active("glide"):velocity.y=minf(velocity.y,float(powers.definitions.glide.magnitude)-(20 if hero_id==1 else 0))
	velocity+=external_velocity
	external_velocity=Vector2.ZERO
	if axis != 0: facing = signf(axis)
	was_grounded = on_ground
	move_and_slide()
	for i in get_slide_collision_count():
		var body = get_slide_collision(i).get_collider()
		if body.has_method("push") and absf(axis)>0: body.push(axis, 180 if hero_id!=3 else 260)
	if hurt>0: animation="damage"
	elif not is_on_floor(): animation="double_jump" if jumps==2 and velocity.y<0 else ("jump" if velocity.y<0 else "fall")
	else: animation="idle" if absf(velocity.x)<10 else ("walk" if walk else "run")
	update_animation()

func update_animation() -> void:
	sprite.flip_h = facing<0
	if sprite.animation != animation: sprite.play(animation)
	sprite.modulate.a = 0.4 if hurt>0 and int(phase*15)%2==0 else 1.0
	sprite.speed_scale=1.8 if powers.active("dash") else 1.0
	sprite.rotation=0.18*facing if powers.active("dash") else (-0.12*facing if powers.active("strike") else 0.0)

func release_jump() -> void:
	if velocity.y < -130 and not jump_cut and not powers.active("bounce"):
		velocity.y*=0.52
		jump_cut=true
