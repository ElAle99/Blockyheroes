extends StaticBody2D

const Art = preload("res://scripts/systems/art.gd")
@export var required_power := "dash"
@export var size := Vector2(65,1390)
var opened := false
var game: Node
var permanent := true
var collider: CollisionShape2D

func _ready() -> void:
	collider=CollisionShape2D.new();var shape:=RectangleShape2D.new();shape.size=size
	collider.shape=shape;collider.position=Vector2(size.x/2,size.y/2)
	add_child(collider)
	queue_redraw()

func try_power(kind:String) -> bool:
	if opened or kind!=required_power:return false
	open()
	return true

func open() -> void:
	if opened:return
	opened=true
	collision_layer=0
	if is_instance_valid(game):
		game.effects.burst(Vector2(position.x+30,510),Color("a6f6ff"),30,220)
		game.sound.play_sound("switch")
	queue_redraw()

func _draw() -> void:
	if opened:return
	var column:int=["dash","strike","glide","plate"].find(required_power)
	for y in range(0,int(size.y),128):
		draw_texture_rect_region(Art.texture("world/adventure"),Rect2(0,y,size.x,128),Rect2(maxi(column,0)*128,0,128,128))
	var index:int=["dash","shield","bounce","strike","glide"].find(required_power)
	if index>=0:draw_texture_rect_region(Art.texture("ui/powers"),Rect2(-4,size.y-190,72,72),Rect2(index*96,0,96,96))
