extends Area2D

const Art = preload("res://scripts/systems/art.gd")
@export var kind := "energy"
@export var power := "dash"
@export var renewable := false
var game: Node
var cooldown := 0.0
var collected := false
var elapsed := 0.0
var origin := Vector2.ZERO
var follow_node:Node2D
var follow_offset:=Vector2.ZERO
var draw_scale:=1.0
var draw_alpha:=1.0
var draw_offset:=Vector2.ZERO
var absorbing:=false
var phase:=0.0

func _ready() -> void:
	origin=position
	phase=fposmod(origin.x*.017+origin.y*.031,TAU)
	collision_layer=0;collision_mask=2
	var collider:=CollisionShape2D.new();var shape:=CircleShape2D.new();shape.radius=17 if kind=="coin" else 27
	collider.shape=shape;add_child(collider)
	body_entered.connect(func(body):
		if body==game.hero:try_collect(false))

func try_collect(replace:=false) -> bool:
	if cooldown>0 or collected or game.mode!="play":return false
	if kind=="heart" and game.hearts>=(4 if game.selected==2 else 3):return false
	if kind=="power":
		if not game.hero.powers.acquire(power,replace):return false
	elif kind=="energy":game.hero.powers.collect_energy()
	elif kind=="bonus":game.adventure.bonus_stars+=1
	elif kind=="heart":game.hearts=mini(4 if game.selected==2 else 3,game.hearts+1)
	elif kind=="coin":game.coins+=1
	collected=not renewable
	cooldown=4.0 if renewable else 99999.0
	if kind=="coin":
		game.effects.burst(position,Color("ffdf79"),7,100)
		game.effects.popup(position-Vector2(0,25),"+1",Color("ffe493"))
		game.sound.play_sound("coin")
		absorbing=true
		var tween:=create_tween().set_parallel(true)
		tween.tween_property(self,"draw_offset",game.hero.position-position-Vector2(0,15),.23).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tween.tween_property(self,"draw_scale",.15,.23)
		tween.tween_property(self,"draw_alpha",0.0,.23)
		tween.chain().tween_callback(func():absorbing=false;queue_redraw())
	else:
		game.effects.burst(position,Color("ff9fbd") if kind=="heart" else Color("bffbff") if kind!="bonus" else Color("ffe391"),10)
		if kind=="heart":game.effects.popup(position-Vector2(0,30),"+1 ♥",Color("ffb4ca"))
		game.sound.play_sound("crystal" if kind=="energy" else "star")
	queue_redraw()
	return true

func reset_dispenser() -> void:
	if renewable:cooldown=0;collected=false

func _physics_process(delta:float) -> void:
	if game.mode!="play":return
	elapsed+=delta;cooldown=maxf(0,cooldown-delta)
	if is_instance_valid(follow_node):position=follow_node.global_position+follow_offset
	# A waiting dispenser offers its replacement automatically once the slot is empty.
	if cooldown<=0 and not collected and kind=="power" and game.hero.powers.equipped.is_empty() and game.hero.position.distance_to(position)<35:try_collect()
	if cooldown<=0 and not collected and kind=="heart" and game.hero.position.distance_to(position)<40:try_collect()
	if absf(position.x-game.camera_x-640)<850 or absorbing:queue_redraw()

func _draw() -> void:
	if collected and not absorbing:return
	var tint:=Color(1,1,1,.3) if cooldown>0 else Color.WHITE
	var p:=Vector2(0,sin(elapsed*(2.2+phase*.08)+phase)*4)+draw_offset
	if kind=="coin":
		var frame:=int((elapsed*11+phase*2))%12
		var extent:=Vector2.ONE*40*draw_scale
		draw_texture_rect_region(Art.texture("ui/polish_coin"),Rect2(p-extent/2,extent),Rect2(frame*96,0,96,96),Color(1,1,1,draw_alpha))
		if not collected and sin(elapsed*3+phase)>.82:
			var glint:=p+Vector2(18,-17)
			draw_line(glint-Vector2(4,0),glint+Vector2(4,0),Color("fff8d0"),1.5)
			draw_line(glint-Vector2(0,4),glint+Vector2(0,4),Color("fff8d0"),1.5)
		return
	if kind=="power":
		var i:int=game.hero.powers.IDS.find(power)
		draw_texture_rect_region(Art.texture("ui/powers"),Rect2(p-Vector2(27,27),Vector2(54,54)),Rect2(i*96,0,96,96),tint)
	elif kind=="bonus":draw_texture_rect(Art.prop(11),Rect2(p-Vector2(19,19),Vector2(38,38)),false,Color("ffb7f4"))
	elif kind=="heart":
		draw_circle(p,30+sin(elapsed*3+phase)*3,Color(1,.35,.55,.13))
		draw_texture_rect(Art.prop(10),Rect2(p-Vector2(25,25),Vector2(50,50)),false,tint)
	else:draw_texture_rect(Art.texture("ui/polish_crystal"),Rect2(p-Vector2(18,23),Vector2(36,46)),false,tint)
