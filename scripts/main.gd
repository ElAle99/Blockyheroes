extends Node2D

const Hero = preload("res://scripts/hero.gd")
const Art = preload("res://scripts/systems/art.gd")
const Levels = preload("res://levels/levels.gd")
const Progress = preload("res://scripts/systems/progress.gd")
const Interface = preload("res://scripts/systems/interface.gd")
const Background = preload("res://scripts/systems/background.gd")
const Platform = preload("res://scripts/components/platform.gd")
const Crate = preload("res://scripts/components/crate.gd")
const Enemy = preload("res://scripts/components/enemy.gd")
const Boss = preload("res://scripts/components/boss.gd")
const Effects = preload("res://scripts/components/effects.gd")
const Sound = preload("res://scripts/systems/audio.gd")
const Lava = preload("res://scripts/components/lava.gd")
const Adventure = preload("res://scripts/adventure/adventure.gd")
const PlatformScene = preload("res://scenes/components/platform.tscn")
const PortalScene = preload("res://scenes/components/portal.tscn")
const CaptureSetup=preload("res://scripts/adventure/capture_setup.gd")
const Navigation=preload("res://scripts/adventure/navigation.gd")
const NAMES = ["NIKO", "LUMA", "BLOOP", "TRIX"]
const TITLES = Levels.TITLES

var hero: CharacterBody2D
var world: Node2D
var ui: CanvasLayer
var hud: Label
var camera: Camera2D
var background: Node2D
var selected := 0
var level := 0
var hearts := 3
var stars := 0
var total_stars := 0
var time_left := 210.0
var mode := "menu"
var platforms: Array[Rect2] = []
var collectibles: Array[Vector2] = []
var hazards: Array[Rect2] = []
var enemies: Array[Node2D] = []
var moving: AnimatableBody2D
var clock := 0.0
var mechanism := false
var camera_x := 0.0
var capture_mode := false
var level_length := 5800.0
var data: Dictionary = {}
var progress := Progress.new()
var sound: Node
var effects: Node2D
var gate: StaticBody2D
var boss: Node2D
var projectiles: Array[Dictionary] = []
var crates: Array[Node2D] = []
var checkpoint_active := false
var checkpoint_time := -10.0
var test_mode := false
var save_warning := false
var footprint_clock := 0.0
var secret_hearts: Array[Vector2] = []
var secret_count := 0
var secret_time := -10.0
var adventure:Node2D
var coins:=0
var portal:Area2D
var navigation:Node2D

func _ready() -> void:
	get_tree().auto_accept_quit=false
	progress.load_data()
	sound=Sound.new();add_child(sound)
	var bg_layer:=CanvasLayer.new();bg_layer.layer=-10;add_child(bg_layer)
	background=Background.new();bg_layer.add_child(background)
	ui=Interface.new();ui.game=self;add_child(ui)
	menu()
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--capture="):
			capture_mode=true
			var target:=arg.get_slice("=",1)
			if target=="levels":show_levels()
			elif target=="characters":selected=1;ui.menu()
			elif target not in ["menu","characters"]:
				level=int(target.get_slice("-",0));start_level()
				if target.contains("detail"):
					hero.position=Vector2(2880,320)
					camera.position=Vector2(hero.position.x,360)
					camera.reset_smoothing()
				elif target.contains("boss"):
					hero.position=Vector2(level_length-950,540)
					camera.position=Vector2(hero.position.x+120,360)
					camera.reset_smoothing()
				CaptureSetup.prepare(self,target)
			await get_tree().process_frame
			await get_tree().process_frame
			await RenderingServer.frame_post_draw
			var out_dir:=OS.get_environment("BLOCKY_CAPTURE_DIR")
			if out_dir.is_empty():out_dir="res://captures/v0.3.4"
			DirAccess.make_dir_recursive_absolute(out_dir)
			var error:=get_viewport().get_texture().get_image().save_png(out_dir+"/"+target+".png")
			print("CAPTURE ",target," ",error)
			sound.shutdown()
			await get_tree().create_timer(.1).timeout
			get_tree().quit(error)

func _notification(what:int) -> void:
	if what==NOTIFICATION_WM_CLOSE_REQUEST and is_instance_valid(sound):
		sound.shutdown()
		await get_tree().create_timer(.1).timeout
		get_tree().quit()

func clean_world() -> void:
	if is_instance_valid(world):
		remove_child(world);world.queue_free()
	if is_instance_valid(camera):
		remove_child(camera);camera.queue_free()
	world=null;hero=null;camera=null;boss=null;gate=null

func menu() -> void:
	mode="menu";clean_world();camera_x=0
	sound.music.pitch_scale=1.0
	sound.play_music("menu")
	background.stage=0;background.camera_x=0
	ui.menu();queue_redraw()

func show_levels() -> void:
	mode="levels";clean_world();camera_x=0
	sound.play_music("menu")
	background.stage=0;background.camera_x=0
	ui.levels();queue_redraw()

func platform(rect: Rect2, mobile:=false) -> void:
	platforms.append(rect)
	var body:=PlatformScene.instantiate();body.rect=rect;body.stage=level;body.mobile=mobile
	if level==2 and (rect.position.x==level_length-1020 or rect.position.x==level_length-440):body.set_meta("boss_floor",true)
	body.active=level==0;world.add_child(body)
	if mobile:moving=body

func start_level() -> void:
	mode="play";clean_world()
	sound.music.pitch_scale=1.0
	sound.play_music(sound.music_manager.LEVEL_TRACKS[level])
	world=Node2D.new();add_child(world)
	data=Levels.get_level(level);level_length=data.length
	platforms.clear();hazards.clear();enemies.clear();collectibles.clear();crates.clear();projectiles.clear();secret_hearts.clear()
	secret_count=0;secret_time=-10;coins=0
	hearts=4 if selected==2 else 3;stars=0;time_left=data.time;clock=0;mechanism=false;checkpoint_active=false;checkpoint_time=-10
	for rect in data.ground:platform(rect)
	for rect in data.ledges:platform(rect)
	platform(data.mobile,true)
	collectibles.assign(data.stars);hazards.assign(data.hazards)
	secret_hearts.assign(data.secrets)
	for spawn in data.enemies:
		var enemy:=Enemy.new();enemy.kind=level;enemy.position=spawn
		enemy.defeated.connect(func(at):effects.burst(at,Color("ba8ee5"),18);sound.play_sound("star"))
		world.add_child(enemy);enemies.append(enemy)
	for i in 3:
		var crate:=Crate.new();crate.position=Vector2(1370+i*170 if level==1 else 3160+i*100,530)
		crate.destructible=i==2;world.add_child(crate);crates.append(crate)
	if level>0:
		gate=StaticBody2D.new();gate.position=data.gate.position
		var collision:=CollisionShape2D.new();var shape:=RectangleShape2D.new();shape.size=data.gate.size
		collision.shape=shape;collision.position=data.gate.size/2;gate.add_child(collision);world.add_child(gate)
	effects=Effects.new();effects.z_index=30;world.add_child(effects)
	hero=Hero.new();hero.hero_id=selected;hero.position=data.spawn;hero.z_index=10
	world.add_child(hero)
	hero.jumped.connect(func(double):
		effects.burst(hero.position+Vector2(0,24),Color("b0ffff") if double else Color("fcf0c6"),12)
		sound.play_sound("jump"))
	hero.landed.connect(func():effects.burst(hero.position+Vector2(0,29),Color("e9d8b0"),8,80))
	if level==2:
		var lava:=Lava.new();lava.width=level_length;lava.z_index=40;world.add_child(lava)
		boss=Boss.new();boss.position=Vector2(level_length-620,495);boss.z_index=5
		boss.power_gate_enabled=true;boss.engaged=false
		boss.shoot.connect(func(at,direction):projectiles.append({"p":at,"v":Vector2(direction*265,0),"life":5.0}))
		boss.volley.connect(func(at,velocity):projectiles.append({"p":at,"v":velocity,"life":5.0}))
		boss.defeated.connect(func():
			effects.burst(boss.position,Color("ffd775"),70,300);sound.play_sound("win");projectiles.clear()
			hero.celebration=true;hero.celebration_time=1.3;hero.hurt=2
			adventure.grace=2;adventure.notify("¡Cubo derrotado! El portal está abierto",4))
		world.add_child(boss)
	adventure=Adventure.new();adventure.game=self;world.add_child(adventure)
	if is_instance_valid(boss):boss.phase_changed.connect(adventure.set_boss_phase)
	portal=PortalScene.instantiate();portal.game=self;portal.position=Vector2(level_length-130,520);world.add_child(portal)
	navigation=Navigation.new();navigation.game=self;world.add_child(navigation)
	camera=Camera2D.new();camera.position=Vector2(640,360)
	camera.position_smoothing_enabled=true;camera.position_smoothing_speed=6
	camera.limit_left=0;camera.limit_right=int(level_length);camera.limit_top=-600;camera.limit_bottom=720
	add_child(camera);camera.reset_smoothing()
	background.stage=level;background.camera_x=0
	ui.begin_level();ui.build_hud();hud=ui.hud;ui.update_hud();queue_redraw()

func toggle_pause() -> void:
	if mode=="play":
		mode="paused";world.process_mode=Node.PROCESS_MODE_DISABLED;ui.pause_menu()
		sound.music_manager.set_paused(true)
	elif mode=="paused":
		mode="play";world.process_mode=Node.PROCESS_MODE_INHERIT;ui.build_hud();hud=ui.hud;ui.update_hud()
		sound.music_manager.set_paused(false)

func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.keycode==KEY_SPACE and not event.is_pressed() and mode=="play":hero.release_jump()
	if not event.is_pressed() or event.is_echo():return
	if event.keycode==KEY_M:sound.music_manager.set_muted(not sound.muted,true)
	if event.keycode==KEY_F11:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if DisplayServer.window_get_mode()==DisplayServer.WINDOW_MODE_FULLSCREEN else DisplayServer.WINDOW_MODE_FULLSCREEN)
	if event.keycode in [KEY_ESCAPE,KEY_P]:
		if mode in ["play","paused"]:toggle_pause()
		elif mode!="menu":menu()
	if mode!="play":return
	if event.keycode==KEY_SPACE and not adventure.release_rope():hero.request_jump()
	if event.keycode==KEY_Q:hero.powers.activate()
	if event.keycode==KEY_F:hero.powers.energy_burst()
	if event.keycode==KEY_R:start_level()
	if event.keycode==KEY_E:interact()

func interact() -> void:
	if navigation.return_to_missing_star():return
	if adventure.interact():return
	var reach:=210.0 if selected==3 else 110.0
	if hero.position.distance_to(data.switch)<reach and level>0:
		mechanism=true;moving.active=true
		gate.collision_layer=0
		effects.burst(data.switch,Color("99f2e8"),24)
		sound.play_sound("switch")
	for crate in crates:
		if is_instance_valid(crate) and crate.position.distance_to(hero.position)<reach:
			if crate.destructible:
				effects.burst(crate.position,Color("ffc28b"),20);crate.smash();sound.play_sound("switch")
			else:crate.push(hero.facing,260 if selected==3 else 180)

func damage(reason:="enemy") -> void:
	if mode!="play" or hero.hurt>0:return
	if hero.powers.absorb(reason):
		hero.hurt=.6;effects.burst(hero.position,Color("c9deff"),15);sound.play_sound("power");return
	hearts-=1;hero.hurt=1.8;hero.velocity.y=-310
	adventure.impact_shake=4
	effects.burst(hero.position,Color("ffa1ad"),18);sound.play_sound("hurt")
	if hearts<=0:finish(false)

func respawn() -> void:
	hero.position=data.checkpoint if checkpoint_active else data.spawn
	hero.velocity=Vector2.ZERO;hero.jumps=0;hero.coyote=.12
	adventure.restore_checkpoint()
	camera.position=Vector2(hero.position.x,360);camera.reset_smoothing()

func _physics_process(delta: float) -> void:
	if mode!="play":return
	clock+=delta;time_left=maxf(0,time_left-delta)
	camera.position=Vector2(clampf(hero.position.x+hero.facing*120,640,level_length-640),minf(360,hero.position.y))
	camera_x=camera.get_screen_center_position().x-640
	background.camera_x=camera_x
	hero.position.x=clampf(hero.position.x,24,level_length-30)
	for i in range(collectibles.size()-1,-1,-1):
		if hero.position.distance_to(collectibles[i])<42:
			effects.burst(collectibles[i],Color("ffdf74"),24);sound.play_sound("star")
			collectibles.remove_at(i);stars+=1
			ui.star_collected(stars)
	for i in range(secret_hearts.size()-1,-1,-1):
		if hero.position.distance_to(secret_hearts[i])<40:
			hearts=mini(4 if selected==2 else 3,hearts+1);secret_count+=1;secret_time=clock
			effects.burst(secret_hearts[i],Color("ffa4c7"),24);secret_hearts.remove_at(i);sound.play_sound("star")
	for hazard in hazards:
		if hazard.has_point(hero.position+Vector2(0,24)):
			damage("void")
			if mode!="play":return
			respawn()
			break
	for origin in data.saws:
		var saw:Vector2=origin+Vector2(sin(clock*1.6+origin.x)*45,0)
		if hero.position.distance_to(saw)<50:damage("saw")
	for enemy in enemies:
		if not is_instance_valid(enemy) or enemy.dead:continue
		var relative:Vector2=hero.position-enemy.position
		if absf(relative.x)<42 and absf(relative.y)<55:
			if hero.powers.active("dash") and enemy.behavior!="guard":enemy.stomp()
			elif hero.velocity.y>70 and relative.y < -22:
				if enemy.behavior!="guard":enemy.stomp()
				hero.velocity.y=-float(hero.powers.definitions.bounce.magnitude)*(1.12 if selected==2 else 1.0) if hero.powers.active("bounce") else -650 if selected==2 else -480
				hero.jumps=1
			else:damage()
	for i in range(projectiles.size()-1,-1,-1):
		var shot:Dictionary=projectiles[i];shot.p+=shot.v*delta;shot.life-=delta
		if hero.position.distance_to(shot.p)<34:damage("projectile");shot.life=0
		if shot.life<=0:projectiles.remove_at(i)
	if is_instance_valid(boss) and not boss.dead:
		boss.engaged=hero.position.x>level_length-1500
		var relative:Vector2=hero.position-boss.position
		if absf(relative.x)<83 and relative.y>-105 and relative.y<88:
			if hero.velocity.y>60 and relative.y < -45:
				var hit:bool=boss.hit(hero.powers.active("strike") or hero.powers.active("dash"))
				hero.velocity.y=-580 if hit else -480
				hero.jumps=1;hero.hurt=maxf(hero.hurt,0.6 if hit else 0.3)
				effects.burst(hero.position,Color("b8ffff") if hit else Color("ffdc8a"),22)
				sound.play_sound("hurt" if hit else "jump")
			else:damage()
	if mode!="play":return
	if hero.position.y>780:
		damage()
		if mode!="play":return
		respawn()
	if not checkpoint_active and hero.position.x>3000 and hero.is_on_floor():
		checkpoint_active=true;checkpoint_time=clock;effects.burst(data.checkpoint,Color("baffc7"),25);sound.play_sound("switch")
	if hero.is_on_floor() and absf(hero.velocity.x)>120:
		footprint_clock+=delta
		if footprint_clock>.12:effects.burst(hero.position+Vector2(0,28),Color("f5e3bf"),2,35);footprint_clock=0
	if time_left<=0:finish(false);return
	if portal.try_finish():return
	ui.update_hud();queue_redraw()

func finish(won:bool) -> void:
	if mode!="play":return
	mode="victory" if won else "defeat"
	hero.celebration=won;hero.dead=not won
	var score:=0
	if won:
		score=progress.record(level,NAMES[selected],stars,data.time-time_left,hearts,secret_count,adventure.bonus_stars,adventure.deaths,hero.powers.uses,coins)
		sound.play_sound("win");effects.burst(hero.position,Color("ffdf74"),55,250)
	for enemy in enemies:
		if is_instance_valid(enemy):enemy.set_physics_process(false)
	if is_instance_valid(boss):boss.set_physics_process(false)
	moving.set_physics_process(false)
	for crate in crates:
		if is_instance_valid(crate):crate.set_physics_process(false)
	ui.results(won,score)

func resume_checkpoint() -> void:
	if not checkpoint_active:start_level();return
	mode="play";hero.dead=false;hero.celebration=false;hero.controls_enabled=true
	hearts=4 if selected==2 else 3;hero.hurt=2.0
	if time_left<90:time_left=90;data.time=maxf(data.time,clock+90)
	for enemy in enemies:
		if is_instance_valid(enemy) and not enemy.dead:enemy.set_physics_process(true)
	if is_instance_valid(boss):boss.set_physics_process(true)
	moving.set_physics_process(true)
	respawn();ui.build_hud();hud=ui.hud;ui.update_hud()

func prop(index:int, at:Vector2, size:Vector2, tint:=Color.WHITE) -> void:
	draw_texture_rect(Art.prop(index),Rect2(at-size/2,size),false,tint)

func _draw() -> void:
	if mode in ["menu","levels"]:return
	if data.is_empty():return
	# Decorations authored over the illustrated tile terrain. No geometry-only final characters.
	if level==0:
		for segment in data.ground:
			for x in range(int(segment.position.x)+90,int(segment.end.x)-50,170):
				if x<camera_x-150 or x>camera_x+1450:continue
				var index:=0 if x%3==0 else (1 if x%2==0 else 2)
				prop(index,Vector2(x,568),Vector2(85,85) if index==0 else Vector2(70,70))
	else:
		for x in range(200,int(level_length),440):
			if x<camera_x-100 or x>camera_x+1400:continue
			if level==2:prop(8,Vector2(x,360),Vector2(60,85))
			else:
				draw_string(ThemeDB.fallback_font,Vector2(x,560),"⚠",HORIZONTAL_ALIGNMENT_LEFT,-1,25,Color("ffdc65"))
	for p in collectibles:
		var center:Vector2=p+Vector2(0,sin(clock*3+p.x)*4)
		draw_circle(center,37+sin(clock*2+p.x)*3,Color(1,.89,.3,.12))
		draw_texture_rect(Art.texture("ui/polish_star"),Rect2(center-Vector2(34,34),Vector2(68,68)),false)
	for p in secret_hearts:prop(10,p+Vector2(0,sin(clock*2)*3),Vector2(35,35))
	for r in hazards:
		if level==2:
			for x in range(int(r.position.x),int(r.end.x),64):
				draw_texture_rect(Art.texture("world/lava"),Rect2(x,r.position.y+sin(clock*3)*3,70,100),false)
		else:prop(7,Vector2(r.get_center().x,r.position.y),Vector2(r.size.x,90))
	for origin in data.saws:
		var p:Vector2=origin+Vector2(sin(clock*1.6+origin.x)*45,0)
		draw_set_transform(p,clock*3)
		prop(6,Vector2.ZERO,Vector2(84,84))
		draw_set_transform(Vector2.ZERO)
	if level>0:
		prop(4,data.switch-Vector2(0,12),Vector2(66,66),Color("9cffe0") if mechanism else Color.WHITE)
		prop(5,data.gate.get_center()-Vector2(0,180 if mechanism else 0),Vector2(60,170))
	# Checkpoint flag and tutorial sign are deliberately unobtrusive.
	draw_line(Vector2(3030,590),Vector2(3030,510),Color("d6c3a3"),4)
	draw_colored_polygon(PackedVector2Array([Vector2(3030,510),Vector2(3073,523),Vector2(3030,540)]),Color("76edb8") if checkpoint_active else Color("ffdc77"))
	for shot in projectiles:
		prop(8,shot.p,Vector2(45,45))

func sign_style() -> StyleBoxFlat:
	var style:=StyleBoxFlat.new();style.bg_color=Color("29516b");style.set_corner_radius_all(10)
	return style
