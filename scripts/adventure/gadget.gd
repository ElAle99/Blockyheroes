extends AnimatableBody2D

const Art=preload("res://scripts/systems/art.gd")
@export var kind: String="bridge"
@export var size:=Vector2(160,28)
@export var period:=5.0
@export var phase_offset:=0.0
@export var direction:=1.0
var game:Node
var origin:=Vector2.ZERO
var age:=0.0
var triggered:=false
var disabled_for:=0.0
var danger:=false
var warning:=false
var state:="safe"
var sensor:Area2D
var riders:Array=[]
var elapsed:=0.0

func _ready() -> void:
	origin=position
	var solid:bool=kind in ["bridge","falling","fade","float","lift","conveyor"]
	collision_layer=1 if solid else 0
	collision_mask=0
	if solid:
		var collider:=CollisionShape2D.new();var shape:=RectangleShape2D.new();shape.size=size
		collider.shape=shape;collider.position=size/2;collider.one_way_collision=true;collider.one_way_collision_margin=8
		add_child(collider)
	sensor=Area2D.new();sensor.collision_layer=0;sensor.collision_mask=2
	var area_shape:=RectangleShape2D.new()
	area_shape.size=Vector2(size.x,70) if solid or kind=="mushroom" else size
	var area_collider:=CollisionShape2D.new();area_collider.shape=area_shape
	area_collider.position=Vector2(size.x/2,-16) if solid or kind=="mushroom" else size/2
	sensor.add_child(area_collider);add_child(sensor)

func stop_for(seconds:float) -> void:
	disabled_for=maxf(disabled_for,seconds)

func reset_safe() -> void:
	triggered=false;age=0;disabled_for=2
	position=origin
	if kind in ["bridge","falling","fade","float","lift","conveyor"]:collision_layer=1
	modulate.a=1

func cycle_at(seconds:float) -> String:
	var cycle:=fposmod(seconds+phase_offset,period)
	if disabled_for>0:return "safe"
	if kind in ["laser","press","column"]:
		return "warning" if cycle<1.0 else "active" if cycle<1.7 else "safe"
	if kind=="fade":return "warning" if cycle>period-1.5 and cycle<period-.8 else "active" if cycle>=period-.8 else "safe"
	return "safe"

func _physics_process(delta:float) -> void:
	if game.mode!="play":return
	if int(get_meta("min_phase",1))>game.adventure.boss_phase:
		danger=false;warning=false;state="safe"
		return
	elapsed=game.clock
	disabled_for=maxf(0,disabled_for-delta)
	state=cycle_at(elapsed)
	danger=state=="active";warning=state=="warning"
	var hero:CharacterBody2D=game.hero
	var touching:bool=sensor.overlaps_body(hero)
	var offset:=Vector2.ZERO
	if kind in ["bridge","falling"]:
		if touching and hero.is_on_floor() and not triggered:triggered=true;age=0
		if triggered:
			age+=delta;warning=age<.7
			if age>.7:
				offset.y=pow((age-.7)*15,2)
				collision_layer=0;modulate.a=.35
			if age>4:reset_safe();offset=Vector2.ZERO
	elif kind=="fade":
		collision_layer=0 if danger else 1
		modulate.a=.2 if danger else .6 if warning else 1
	elif kind=="float":offset=Vector2(sin(elapsed*.8+phase_offset)*22,sin(elapsed*1.5+phase_offset)*18)
	elif kind=="lift":offset=Vector2(0,sin(elapsed*.9+phase_offset)*100)
	elif kind=="conveyor" and touching and hero.is_on_floor():hero.move_and_collide(Vector2(direction*95*delta,0))
	elif kind=="mushroom":
		if touching and hero.velocity.y>0 and age<=0:
			hero.velocity.y=-920*(1.12 if hero.hero_id==2 else 1);hero.jumps=1;age=.4
			game.effects.burst(hero.position,Color("ffc7f0"),20);game.sound.play_sound("jump")
		age=maxf(0,age-delta)
	elif kind=="wind":
		if touching and hero.powers.active("glide"):hero.velocity.y=maxf(-360,hero.velocity.y-2100*delta)
	elif kind in ["press","column"]:
		var cycle:=fposmod(elapsed+phase_offset,period)
		offset.y=-230 if cycle<1 or cycle>2.2 else -230*(1-clampf((cycle-1)*5,0,1))
	elif kind=="log":offset.x=sin(elapsed*1.3+phase_offset)*130
	position=origin+offset
	if touching and disabled_for<=0 and game.adventure.grace<=0:
		if (kind in ["press","column","laser"] and danger) or kind in ["log","gear"]:
			game.damage("crush" if kind in ["press","column"] else "laser" if kind=="laser" else "log")
	queue_redraw()

func interact() -> bool:
	if kind!="rope":return false
	var end:=rope_end()
	if game.hero.position.distance_to(global_position+end)>120:return false
	game.adventure.attach_rope(self)
	return true

func rope_end() -> Vector2:
	var angle:=sin(elapsed*1.4)*.85
	return Vector2(sin(angle)*300,cos(angle)*300)

func _draw() -> void:
	if int(get_meta("min_phase",1))>game.adventure.boss_phase:return
	if kind=="wind":
		for i in 9:
			var y:=fposmod(i*55-elapsed*100,size.y)
			draw_arc(Vector2(size.x/2,y),size.x*.36,PI+.3,TAU-.3,12,Color(.8,.95,1,.45),3)
		return
	if kind=="rope":
		var end:=rope_end()
		draw_line(Vector2.ZERO,end,Color("c9a46a"),7)
		draw_line(end-Vector2(28,0),end+Vector2(28,0),Color("72543f"),10)
		return
	var index:int={"bridge":4,"falling":4,"fade":4,"float":12,"lift":12,"conveyor":8,"mushroom":7,"press":9,"column":9,"laser":10,"gear":11,"log":5}.get(kind,4)
	var rect:=Rect2(Vector2.ZERO,size)
	var region:=Rect2(index*128,0,128,128)
	if kind in ["bridge","falling","fade"]:region=Rect2(index*128,30,128,52)
	if kind in ["float","lift"]:region=Rect2(index*128,40,128,40)
	if kind=="conveyor":
		region=Rect2(index*128,43,128,46)
		if direction<0:draw_set_transform(Vector2(size.x,0),0,Vector2(-1,1))
	if kind=="mushroom":rect=Rect2(0,-56,size.x,100)
	if kind=="gear":draw_set_transform(size/2,elapsed*2);rect=Rect2(-size/2,size)
	draw_texture_rect_region(Art.texture("world/adventure"),rect,region,Color("ffdc80") if warning else Color.WHITE)
	draw_set_transform(Vector2.ZERO)
	if kind=="laser":
		var color:=Color(1,.35,.5,.85) if danger else Color(1,.8,.35,.6) if warning else Color(.4,1,.8,.3)
		draw_line(Vector2(size.x/2,-130),Vector2(size.x/2,size.y),color,10 if danger else 2)
	if warning:
		draw_texture_rect(Art.texture("ui/polish_warning"),Rect2(Vector2(24,65 if kind in ["press","column"] else -52),Vector2(42,42)),false)
