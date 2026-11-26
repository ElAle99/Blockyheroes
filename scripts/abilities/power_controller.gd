extends Node2D

signal activated(kind: String)
signal acquired(kind: String)
signal shield_broken
const IDS = ["dash", "shield", "bounce", "strike", "glide"]
var definitions: Dictionary = {}
var equipped := ""
var charges := 0
var energy := 0.0
var shield_charges := 0
var timers: Dictionary = {"dash":0.0,"shield":0.0,"bounce":0.0,"strike":0.0,"glide":0.0}
var uses := 0
var fragments := 0
var cooldown := 0.0
var elapsed := 0.0
var dash_direction := 1.0

func _ready() -> void:
	for id in IDS: definitions[id] = load("res://resources/powers/"+id+".tres")
	z_index = 15

func acquire(kind: String, replace := false) -> bool:
	if not definitions.has(kind) or (not equipped.is_empty() and not replace): return false
	equipped = kind
	charges = definitions[kind].charges
	acquired.emit(kind)
	return true

func collect_energy(value := 20.0) -> void:
	energy = minf(100, energy+value)
	fragments += 1

func active(kind: String) -> bool:
	return float(timers.get(kind,0)) > 0

func activate() -> bool:
	if cooldown > 0: return false
	if equipped.is_empty(): return energy_burst()
	var kind := equipped
	timers[kind] = definitions[kind].duration
	if kind == "shield": shield_charges = int(definitions[kind].magnitude)
	if kind == "dash": dash_direction = get_parent().facing
	charges -= 1
	if charges <= 0: equipped = ""
	cooldown = 0.4
	uses += 1
	activated.emit(kind)
	return true

func energy_burst() -> bool:
	if energy < 100 or cooldown > 0: return false
	energy -= 100
	timers.dash = definitions.dash.duration
	dash_direction = get_parent().facing
	cooldown = 0.4
	uses += 1
	activated.emit("dash")
	return true

func absorb(reason: String) -> bool:
	if reason in ["void","crush","lava"] or not active("shield") or shield_charges <= 0: return false
	shield_charges -= 1
	if shield_charges == 0:
		timers.shield = 0
		shield_broken.emit()
	return true

func tick(delta: float) -> void:
	elapsed += delta
	cooldown = maxf(0,cooldown-delta)
	for kind in timers: timers[kind] = maxf(0,float(timers[kind])-delta)
	if not active("shield"): shield_charges = 0
	queue_redraw()

func reset_active() -> void:
	for kind in timers: timers[kind] = 0.0
	shield_charges = 0
	cooldown = 0

func snapshot() -> Dictionary:
	return {"equipped":equipped,"charges":charges,"energy":energy}

func restore(state: Dictionary) -> void:
	reset_active()
	equipped = state.get("equipped", "")
	charges = int(state.get("charges",0))
	energy = float(state.get("energy",0))

func title() -> String:
	return definitions[equipped].title if not equipped.is_empty() else "Sin poder · recoge un orbe"

func _draw() -> void:
	if active("shield"):
		draw_circle(Vector2(0,-10),48,Color(.6,.7,1,.13))
		draw_arc(Vector2(0,-10),48,0,TAU,48,Color(.75,.85,1,.9),3)
		for i in shield_charges:
			var p:=Vector2.from_angle(elapsed*2+i*TAU/3)*48+Vector2(0,-10)
			draw_circle(p,4,Color.WHITE)
	if active("dash"):
		for i in 5:
			draw_line(Vector2(-dash_direction*(40+i*15),-35+i*13),Vector2(-dash_direction*(80+i*15),-35+i*13),Color(.5,.92,1,.8-i*.12),3)
	if active("glide"):
		draw_arc(Vector2(0,-35),65,PI+.2,TAU-.2,32,Color(1,.7,.95,.9),5)
		draw_line(Vector2(-59,-55),Vector2(-17,7),Color(1,.8,1,.7),2)
		draw_line(Vector2(59,-55),Vector2(17,7),Color(1,.8,1,.7),2)
	if active("bounce"):draw_arc(Vector2(0,26),28,0,PI,20,Color(.7,1,.5,.9),4)
	if active("strike"):
		var direction:float=get_parent().facing
		draw_arc(Vector2(direction*50,-10),54,-1.2 if direction>0 else 1.95,1.2 if direction>0 else 4.35,24,Color(1,.8,.45,.9),8)
