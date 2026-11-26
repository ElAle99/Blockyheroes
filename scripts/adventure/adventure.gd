extends Node2D

const Layout=preload("res://levels/adventure_layout.gd")
const Art=preload("res://scripts/systems/art.gd")
const Pickup=preload("res://scenes/components/collectible.tscn")
const Wall=preload("res://scenes/components/barrier.tscn")
const Gadget=preload("res://scenes/components/trap.tscn")
const Checkpoint=preload("res://scenes/components/checkpoint.tscn")
const Crate=preload("res://scenes/components/crate.tscn")
const Enemy=preload("res://scenes/components/enemy.tscn")
const ButtonScene=preload("res://scenes/components/button.tscn")
const CoinPatterns=preload("res://scripts/presentation/coin_patterns.gd")
var game:Node
var plan:Dictionary
var pickups:Array[Node2D]=[]
var barriers:Array[Node2D]=[]
var gadgets:Array[Node2D]=[]
var checkpoints:Array[Node2D]=[]
var checkpoint_state:Dictionary={}
var bonus_stars:=0
var deaths:=0
var grace:=0.0
var message:=""
var message_time:=0.0
var plate_crate:Node2D
var plate_gate:Node2D
var safety_switch:=Vector2.ZERO
var safety_time:=0.0
var rope:Node2D
var chase_state:="waiting"
var chase_warning:=0.0
var chase_remaining:=0.0
var boulder_x:=0.0
var alarm_tick:=0.0
var boss_phase:=1
var impact_shake:=0.0
var alarm_gate:Node2D
var failure_delay:=0.0
var coin_layout:Array[Dictionary]=[]

func _ready() -> void:
	z_index=1
	plan=Layout.plan(game.level)
	for info in plan.pickups:
		var pickup:=Pickup.instantiate();pickup.game=game;pickup.position=info.at;pickup.kind=info.kind
		pickup.power=info.get("power","dash");pickup.renewable=info.get("renewable",false)
		add_child(pickup);pickups.append(pickup)
	for info in plan.barriers:
		var wall:=Wall.instantiate();wall.game=game;wall.required_power=info.power;wall.position=Vector2(info.x,-800)
		add_child(wall);barriers.append(wall)
	for info in plan.gadgets:
		var gadget:=Gadget.instantiate();gadget.game=game;gadget.kind=info.kind;gadget.position=info.at;gadget.size=info.size
		gadget.period=info.get("period",5.0);gadget.phase_offset=info.get("phase",0.0);gadget.direction=info.get("direction",1.0)
		add_child(gadget);gadgets.append(gadget)
	for at in plan.checkpoints:
		var point:=Checkpoint.instantiate();point.game=game;point.position=at;point.spawn=at-Vector2(0,60)
		add_child(point);checkpoints.append(point)
	for rect in plan.platforms:game.platform(rect)
	for info in plan.robots:
		var enemy:=Enemy.instantiate();enemy.position=info.at;enemy.kind=1;enemy.behavior=info.behavior;enemy.game=game
		enemy.shoot.connect(func(at,velocity):game.projectiles.append({"p":at,"v":velocity,"life":5.0}))
		enemy.defeated.connect(func(at):game.effects.burst(at,Color("ffd587"),20))
		add_child(enemy);game.enemies.append(enemy)
	if game.level==1:
		plate_crate=Crate.instantiate();plate_crate.position=plan.plate.crate;add_child(plate_crate);game.crates.append(plate_crate)
		plate_gate=Wall.instantiate();plate_gate.game=game;plate_gate.required_power="plate";plate_gate.position=Vector2(plan.plate.gate,-800)
		add_child(plate_gate);barriers.append(plate_gate)
		var button:=ButtonScene.instantiate();button.position=plan.plate.at
		button.pressed.connect(func():plate_gate.open();notify("¡Caja colocada! La compuerta queda abierta"))
		add_child(button)
		safety_switch=Vector2(Layout.x(1,21900),550)
		alarm_gate=Wall.instantiate();alarm_gate.game=game;alarm_gate.required_power="alarm"
		alarm_gate.position=Vector2(plan.chase.end,-1500);alarm_gate.opened=false;alarm_gate.collision_layer=0
		add_child(alarm_gate)
	if game.level==2:
		for side in [-1,1]:
			var floor_piece:=Gadget.instantiate();floor_piece.game=game;floor_piece.kind="fade";floor_piece.size=Vector2(220,28)
			floor_piece.position=Vector2(game.level_length-(1020 if side<0 else 440),470);floor_piece.period=6.0;floor_piece.phase_offset=float(side+1)*1.5
			floor_piece.set_meta("min_phase",2)
			add_child(floor_piece);gadgets.append(floor_piece)
		for kind in ["laser","column"]:
			var trap:=Gadget.instantiate();trap.game=game;trap.kind=kind
			trap.position=Vector2(game.level_length-1100 if kind=="laser" else game.level_length-470,390 if kind=="laser" else 380)
			trap.size=Vector2(28,200) if kind=="laser" else Vector2(100,210)
			trap.set_meta("min_phase",3 if kind=="laser" else 2);trap.period=6.0;trap.phase_offset=2.5
			add_child(trap);gadgets.append(trap)
	game.hero.powers.activated.connect(on_power)
	game.hero.powers.acquired.connect(func(kind):notify(game.hero.powers.definitions[kind].description))
	game.hero.powers.shield_broken.connect(func():notify("¡Escudo agotado! Busca otro orbe"))
	checkpoint_state=game.hero.powers.snapshot()
	coin_layout=CoinPatterns.build(game,plan)
	for info in coin_layout:
		var coin:=Pickup.instantiate();coin.game=game;coin.kind="coin";coin.position=info.at
		coin.set_meta("pattern",info.pattern);add_child(coin);pickups.append(coin)
	for gadget in gadgets:
		if gadget.kind not in ["lift","float"]:continue
		for side in [-1,1]:
			var offset:=Vector2(gadget.size.x/2+side*32,-48)
			var at:Vector2=gadget.position+offset
			if not CoinPatterns.safe(at,game,plan):continue
			var coin:=Pickup.instantiate();coin.game=game;coin.kind="coin";coin.position=at;coin.follow_node=gadget;coin.follow_offset=offset
			coin.set_meta("pattern","moving_platform");add_child(coin);pickups.append(coin)

func notify(text:String,seconds:=3.0) -> void:
	message=text;message_time=seconds

func set_boss_phase(value:int) -> void:
	boss_phase=value
	notify("¡FASE %d! Nuevos ataques · Recoge poderes"%value,4)
	if value>=2:
		for body in game.world.get_children():
			if body.get_meta("boss_floor",false):body.collision_layer=0;body.hide()

func checkpoint(spawn:Vector2) -> void:
	if spawn.x<=game.data.checkpoint.x:return
	game.data.checkpoint=spawn;game.checkpoint_active=true;game.checkpoint_time=game.clock
	checkpoint_state=game.hero.powers.snapshot()
	game.effects.burst(spawn,Color("b1ffcd"),18)
	game.sound.play_sound("switch")
	notify("Punto de control · Puedes reanudar desde aquí")

func restore_checkpoint() -> void:
	grace=2.0;deaths+=1
	game.hero.controls_enabled=true;failure_delay=0;game.sound.music.pitch_scale=1.0
	game.hero.powers.restore(checkpoint_state)
	release_rope(false)
	for pickup in pickups:pickup.reset_dispenser()
	for gadget in gadgets:gadget.reset_safe()
	if is_instance_valid(plate_crate) and not plate_gate.opened:plate_crate.position=plan.plate.crate
	if chase_state!="complete":chase_state="waiting";chase_warning=0
	if is_instance_valid(alarm_gate):alarm_gate.collision_layer=0;alarm_gate.position.y=-1500
	game.projectiles.clear()
	notify("Reanudado · Los dispensadores vuelven a estar disponibles")

func on_power(kind:String) -> void:
	game.sound.play_sound("power")
	game.effects.burst(game.hero.position,game.hero.powers.definitions[kind].color,22,200)
	impact_shake=3 if kind=="strike" else 1.5
	if kind=="strike":attack("strike")

func attack(kind:String) -> void:
	var hero:CharacterBody2D=game.hero
	var reach:=250.0 if kind=="glide" else float(hero.powers.definitions.strike.magnitude)+(55 if hero.hero_id==3 else 0) if kind=="strike" else 105.0
	for wall in barriers:
		if wall.opened or absf(hero.position.x-(wall.position.x+wall.size.x/2))>reach:continue
		if kind=="glide" and hero.position.y>300:continue
		if wall.try_power(kind):game.sound.play_sound("impact");impact_shake=5
	for enemy in game.enemies:
		if not is_instance_valid(enemy) or enemy.dead:continue
		if hero.position.distance_to(enemy.position)<reach and (kind=="strike" or enemy.behavior!="guard"):
			enemy.stomp();impact_shake=3
	if kind=="strike":
		for crate in game.crates:
			if is_instance_valid(crate) and hero.position.distance_to(crate.position)<reach:
				if crate.destructible:crate.smash()
				else:crate.push(hero.facing,650)
	if is_instance_valid(game.boss) and hero.position.distance_to(game.boss.position)<reach+30 and game.boss.hit(true):
		game.effects.burst(game.boss.position,Color("fff3ae"),35);game.sound.play_sound("impact");impact_shake=7

func interact() -> bool:
	for pickup in pickups:
		if pickup.kind=="power" and pickup.position.distance_to(game.hero.position)<90 and pickup.try_collect(true):return true
	if game.level==1 and game.hero.position.distance_to(safety_switch)<120:
		safety_time=15
		for gadget in gadgets:
			if gadget.kind in ["laser","gear"] and absf(gadget.position.x-safety_switch.x)<18000:gadget.stop_for(15)
		game.sound.play_sound("switch");notify("Seguridad activa: láseres y engranajes detenidos · 15 s")
		return true
	for gadget in gadgets:
		if gadget.interact():return true
	return false

func attach_rope(gadget:Node2D) -> void:
	rope=gadget;game.hero.controls_enabled=false
	notify("Balanceo · Pulsa Espacio para soltarte",4)

func release_rope(launch:=true) -> bool:
	if not is_instance_valid(rope):return false
	game.hero.controls_enabled=true
	if launch:
		game.hero.velocity=Vector2(cos(game.clock*1.4)*540,-550);game.hero.jumps=1
	rope=null
	return true

func _physics_process(delta:float) -> void:
	if game.mode!="play":return
	grace=maxf(0,grace-delta);message_time=maxf(0,message_time-delta);safety_time=maxf(0,safety_time-delta);impact_shake=maxf(0,impact_shake-delta*15)
	if is_instance_valid(rope):game.hero.position=rope.global_position+rope.rope_end()+Vector2(0,15)
	for kind in ["dash","strike","glide"]:
		if game.hero.powers.active(kind):attack(kind)
	for water in plan.waters:
		if water.has_point(game.hero.position):
			game.damage("void")
			if game.mode=="play":game.respawn()
	if not plan.chase.is_empty():tick_chase(delta)
	if game.mode=="play" and is_instance_valid(game.camera):
		game.camera.offset=Vector2(sin(game.clock*74),cos(game.clock*61))*impact_shake
	queue_redraw()

func tick_chase(delta:float) -> void:
	var x:float=game.hero.position.x
	if chase_state=="failed":
		failure_delay-=delta
		if failure_delay<=0:game.respawn()
		return
	if x>plan.chase.end and chase_state!="complete":
		chase_state="complete";notify("¡Escapaste! El portal está cerca",4);game.sound.music.pitch_scale=1.0
		if is_instance_valid(alarm_gate):alarm_gate.open();alarm_gate.collision_layer=0
	if chase_state=="waiting" and x>plan.chase.start and x<plan.chase.end:
		chase_state="warning";chase_warning=3;chase_remaining=plan.chase.duration;boulder_x=x-720
		notify("¡UNA ROCA! Corre y usa Q / F" if game.level==0 else "ALARMA · ¡Sal de la fábrica antes de 65 s!",3)
	if chase_state=="warning":
		chase_warning-=delta
		if chase_warning<=0:chase_state="active";game.sound.music.pitch_scale=1.15
	if chase_state=="active":
		chase_remaining-=delta;alarm_tick-=delta
		if is_instance_valid(alarm_gate):
			alarm_gate.opened=false
			alarm_gate.position.y=-800-clampf(chase_remaining/plan.chase.duration,0,1)*700
			alarm_gate.collision_layer=1 if chase_remaining<=0 else 0
		if alarm_tick<=0:game.sound.play_sound("alarm");alarm_tick=1.5
		if game.level==0:
			boulder_x+=296*delta
			if game.hero.position.distance_to(Vector2(boulder_x,510))<100:
				game.damage("crush")
				if game.mode=="play":game.respawn()
		elif chase_remaining<=0:
			chase_state="failed";failure_delay=1.0;game.hero.controls_enabled=false
			notify("¡Compuerta cerrada! Volviendo al punto de control",2)
			game.damage("void")

func draw_atlas(index:int,rect:Rect2,color:=Color.WHITE) -> void:
	draw_texture_rect_region(Art.texture("world/adventure"),rect,Rect2(index*128,0,128,128),color)

func _draw() -> void:
	if not is_instance_valid(game.hero):return
	var view_left:float=game.camera_x-250
	var view_right:float=view_left+1800
	for water in plan.waters:
		if water.end.x<view_left or water.position.x>view_right:continue
		draw_rect(water,Color("58bfdc") if game.level==0 else Color("ff9e39"))
		for i in range(0,int(water.size.x),70):draw_arc(water.position+Vector2(i,fmod(game.clock*15+i,15)),22,0,PI,14,Color("c6faff") if game.level==0 else Color("ffed8e"),3)
	if game.level==1:
		if safety_switch.x>view_left and safety_switch.x<view_right:
			draw_texture_rect(Art.prop(4),Rect2(safety_switch-Vector2(30,25),Vector2(60,60)),false,Color("9effd9") if safety_time>0 else Color.WHITE)
		draw_texture_rect(Art.prop(4),Rect2(plan.plate.at-Vector2(40,0),Vector2(80,35)),false,Color("9effd9") if plate_gate.opened else Color.WHITE)
	if game.level==0 and chase_state in ["warning","active"]:
		draw_atlas(6,Rect2(boulder_x-100,410,200,200))
