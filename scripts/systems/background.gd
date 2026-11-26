extends Node2D

const Art = preload("res://scripts/systems/art.gd")
var stage := 0
var camera_x := 0.0
var elapsed := 0.0
var ambient:=false

func _process(delta: float) -> void:
	elapsed += delta
	queue_redraw()

func _draw() -> void:
	for layer in 2:
		var tex := Art.texture("world/" + ("background_" if layer==0 else "midground_") + str(stage))
		var offset := fposmod(camera_x * (0.12 if layer==0 else 0.32)+(elapsed*(5.0 if layer==0 else 1.2) if ambient else 0.0), 1600)
		for i in range(-1,2): draw_texture(tex, Vector2(i*1600-offset,0))
	if stage == 0:
		for i in 16:
			var p := Vector2(fposmod(i*137.0 - camera_x*.45 + elapsed*7,1280), 160 + fposmod(i*73.0 + sin(elapsed+i)*12,430))
			draw_circle(p,2,Color(1,1,0.7,0.55))
		if ambient:
			for i in 12:
				var p:=Vector2(fposmod(i*173.0+elapsed*16+sin(elapsed+i)*18,1340)-30,fposmod(i*91+elapsed*9,760)-20)
				var points:=PackedVector2Array([p+Vector2(-7,0),p+Vector2(0,-5),p+Vector2(8,0),p+Vector2(0,6)])
				draw_colored_polygon(points,Color(.8,1,.64,.42))
