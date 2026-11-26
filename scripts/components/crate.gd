extends CharacterBody2D

const Art = preload("res://scripts/systems/art.gd")
var broken := false
var destructible := false

func _ready() -> void:
	collision_layer = 4
	collision_mask = 1
	var collider := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(54,54)
	collider.shape = shape
	add_child(collider)

func _physics_process(delta: float) -> void:
	velocity.y += 1250*delta
	velocity.x = move_toward(velocity.x,0,500*delta)
	move_and_slide()

func push(direction: float, strength: float) -> void:
	velocity.x = direction*strength

func smash() -> void:
	if destructible:
		broken = true
		queue_free()

func _draw() -> void:
	draw_texture_rect(Art.prop(3),Rect2(-30,-30,60,60),false,Color("f3c7e8") if destructible else Color.WHITE)
