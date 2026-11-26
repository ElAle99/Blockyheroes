extends Node2D

const Art=preload("res://scripts/systems/art.gd")
var width:=6760.0
var elapsed:=0.0

func _process(delta:float) -> void:
	elapsed+=delta;queue_redraw()

func _draw() -> void:
	var offset:=fposmod(elapsed*28,256)
	for x in range(-256,int(width)+256,256):
		draw_texture_rect(Art.texture("world/lava"),Rect2(x+offset,684+sin(elapsed*2+x)*3,257,50),false)
