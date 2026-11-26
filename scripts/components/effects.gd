extends Node2D

var particles: Array[Dictionary] = []
var rng := RandomNumberGenerator.new()
var floaters:Array[Dictionary]=[]

func popup(at:Vector2,text:String,color:Color) -> void:
	if floaters.size()>=12:floaters.pop_front()
	floaters.append({"p":at,"text":text,"life":.7,"color":color})

func burst(at: Vector2, color: Color, count:=12, power:=150.0) -> void:
	count=mini(count,maxi(0,240-particles.size()))
	for i in count:
		particles.append({"p":at,"v":Vector2(rng.randf_range(-power,power),rng.randf_range(-power,-20)),"life":rng.randf_range(.3,.65),"max":.65,"color":color,"size":rng.randf_range(2,5)})

func _process(delta: float) -> void:
	for i in range(floaters.size()-1,-1,-1):
		floaters[i].life-=delta;floaters[i].p.y-=35*delta
		if floaters[i].life<=0:floaters.remove_at(i)
	for i in range(particles.size()-1,-1,-1):
		var p: Dictionary=particles[i]
		p.life-=delta
		p.v.y+=280*delta
		p.p+=p.v*delta
		if p.life<=0:particles.remove_at(i)
	queue_redraw()

func _draw() -> void:
	for entry in floaters:
		var color:Color=entry.color;color.a=minf(1,entry.life*3)
		draw_rect(Rect2(entry.p-Vector2(13,17),Vector2(30,23)),Color(.04,.1,.17,color.a*.85))
		draw_string(ThemeDB.fallback_font,entry.p,entry.text,HORIZONTAL_ALIGNMENT_LEFT,-1,17,color)
	for p in particles:
		var color:Color=p.color;color.a=clampf(p.life/p.max,0,1)
		draw_circle(p.p,p.size,color)
