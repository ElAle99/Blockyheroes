extends Area2D

signal pressed
const Art=preload("res://scripts/systems/art.gd")
@export var requires_crate:=true
var latched:=false

func _ready() -> void:
	collision_layer=0;collision_mask=4 if requires_crate else 2
	var collider:=CollisionShape2D.new();var shape:=RectangleShape2D.new();shape.size=Vector2(120,26)
	collider.shape=shape;add_child(collider)
	body_entered.connect(func(body):
		if not latched and (not requires_crate or body.has_method("push")):
			latched=true;pressed.emit();queue_redraw())

func _draw() -> void:
	draw_texture_rect(Art.prop(4),Rect2(-60,-15,120,30),false,Color("85f9bc") if latched else Color.WHITE)
