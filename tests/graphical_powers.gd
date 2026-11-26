extends SceneTree

var game:Node
var checks:=0

func _initialize() -> void:call_deferred("run")
func check(value:bool,text:String) -> void:
	checks+=1
	if not value:push_error("FAIL GRAPHIC POWER: "+text);quit(1);assert(value,text)
	print("PASS GRAPHIC POWER: "+text)
func key(code:Key,pressed:bool) -> void:
	var event:=InputEventKey.new();event.physical_keycode=code;event.keycode=code;event.pressed=pressed;Input.parse_input_event(event)
func capture(name:String) -> void:
	await process_frame;await process_frame;await RenderingServer.frame_post_draw
	var directory:=OS.get_environment("BLOCKY_CAPTURE_DIR")
	if directory.is_empty():directory="res://captures/v0.3.4"
	DirAccess.make_dir_recursive_absolute(directory)
	check(root.get_texture().get_image().save_png(directory+"/"+name+".png")==OK,"Captura "+name)
func focus() -> void:
	game.camera.position=Vector2(clampf(game.hero.position.x+120,640,game.level_length-640),minf(360,game.hero.position.y));game.camera.reset_smoothing()

func run() -> void:
	game=load("res://scenes/main.tscn").instantiate();root.add_child(game);await process_frame
	var test_dir:=OS.get_environment("BLOCKY_TEST_DIR")
	game.progress.path=("res://.runtime" if test_dir.is_empty() else test_dir)+"/graphical_powers_progress.json"
	game.level=0;game.start_level();await physics_frame
	var wall:Node=game.adventure.barriers[0]
	game.hero.position=Vector2(wall.position.x-180,561);game.hero.powers.acquire("dash");focus()
	key(KEY_Q,true);await process_frame;await physics_frame;key(KEY_Q,false)
	check(game.hero.powers.active("dash"),"Q activa impulso desde teclado")
	await capture("0-power")
	for i in 50:await physics_frame
	check(wall.opened,"Impulso de teclado rompe barrera")
	game.hero.bot_axis=0;game.hero.powers.reset_active();game.hero.powers.acquire("shield",true)
	key(KEY_Q,true);await process_frame;await physics_frame;key(KEY_Q,false)
	var hp:int=game.hearts
	game.projectiles.append({"p":game.hero.position+Vector2(50,0),"v":Vector2(-240,0),"life":2.0})
	for i in 18:await physics_frame
	check(game.hearts==hp and game.hero.powers.shield_charges==2,"Escudo intercepta proyectil real")
	focus();await capture("0-shield")
	game.level=1;game.start_level();await physics_frame
	var press:Node
	for trap in game.adventure.gadgets:
		if trap.kind=="press":press=trap;break
	game.hero.position=press.origin+Vector2(-160,180);game.clock=.3;focus();await capture("1-mechanisms")
	game.hero.position=Vector2(game.adventure.plan.chase.start+100,561);game.adventure.tick_chase(3.1);focus()
	await capture("1-alarm")
	check(game.adventure.chase_state=="active","Alarma gráfica con cuenta atrás")
	game.level=2;game.start_level();await physics_frame
	var wind:Node
	for trap in game.adventure.gadgets:
		if trap.kind=="wind":wind=trap;break
	game.hero.position=wind.origin+Vector2(wind.size.x-20,360);game.hero.powers.acquire("glide")
	key(KEY_Q,true);await process_frame;await physics_frame;key(KEY_Q,false)
	for i in 80:await physics_frame
	check(game.adventure.barriers[0].opened,"Planeo de teclado abre ruta ascendente")
	focus();await capture("2-wind")
	game.hero.position=game.boss.position+Vector2(-165,-54);game.hero.velocity=Vector2.ZERO
	for i in 4:game.boss.vulnerable=true;game.boss.hit_cooldown=0;game.boss.hit(true)
	game.boss.elapsed=3.4;game.hero.powers.reset_active();game.hero.powers.acquire("strike",true);focus()
	await capture("2-phase3")
	for i in 55:await physics_frame
	key(KEY_Q,true);await process_frame;await physics_frame;key(KEY_Q,false)
	check(game.boss.dead and game.hero.celebration,"Golpe final de teclado y celebración")
	await capture("2-boss")
	print("GRAPHICAL POWERS: %d verificaciones aprobadas"%checks)
	game.sound.shutdown();await create_timer(.1).timeout;game.queue_free();await process_frame;quit()
