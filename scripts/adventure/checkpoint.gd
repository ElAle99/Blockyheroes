extends Area2D

var game:Node
var activated:=false
var spawn:=Vector2.ZERO

func _ready() -> void:
	collision_layer=0;collision_mask=2
	var collider:=CollisionShape2D.new();var shape:=RectangleShape2D.new();shape.size=Vector2(80,180)
	collider.shape=shape;collider.position.y=-70;add_child(collider)
	body_entered.connect(func(body):
		if body==game.hero and not activated:
			activated=true;game.adventure.checkpoint(spawn);queue_redraw())

func _draw() -> void:
	draw_line(Vector2.ZERO,Vector2(0,-100),Color("d0c8b4"),5)
	draw_colored_polygon(PackedVector2Array([Vector2(0,-100),Vector2(58,-84),Vector2(0,-65)]),Color("7bf5c6") if activated else Color("ffdf74"))
