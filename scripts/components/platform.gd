extends AnimatableBody2D

const Art = preload("res://scripts/systems/art.gd")
var rect := Rect2()
var stage := 0
var mobile := false
var active := true
var origin := Vector2.ZERO
var elapsed := 0.0
static var tile_sets: Dictionary = {}

func _ready() -> void:
	origin = rect.position
	position = origin
	var shape := RectangleShape2D.new()
	shape.size = rect.size
	var collider := CollisionShape2D.new()
	collider.shape = shape
	collider.position = rect.size/2
	collider.one_way_collision = rect.size.y <= 32
	collider.one_way_collision_margin = 8
	add_child(collider)
	# Godot 4 TileMapLayer paints complete terrain cells; the body's collider
	# remains a single continuous rectangle, including the final partial cell.
	var key:=str(stage)+"/"+str(int(rect.size.y))
	if not tile_sets.has(key):
		var tiles:=TileSet.new()
		tiles.tile_size=Vector2i(192,int(rect.size.y))
		var atlas:=TileSetAtlasSource.new()
		atlas.texture=Art.texture("world/tile_"+str(stage))
		atlas.texture_region_size=tiles.tile_size
		atlas.create_tile(Vector2i.ZERO)
		tiles.add_source(atlas,0)
		tile_sets[key]=tiles
	var layer:=TileMapLayer.new()
	layer.tile_set=tile_sets[key]
	for x in int(rect.size.x/192):layer.set_cell(Vector2i(x,0),0,Vector2i.ZERO)
	layer.position=Vector2.ZERO
	add_child(layer)
	if not mobile: set_physics_process(false)

func _physics_process(delta: float) -> void:
	if active: elapsed += delta
	position = origin + Vector2(0,-sin(elapsed*1.15)*65)

func _draw() -> void:
	var tex := Art.texture("world/tile_"+str(stage))
	var x:=int(rect.size.x/192)*192
	var remaining:=rect.size.x-x
	if remaining>0:
		draw_texture_rect_region(tex,Rect2(x,0,remaining,rect.size.y),Rect2(0,0,remaining,rect.size.y))
