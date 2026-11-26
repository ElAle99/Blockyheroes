extends SceneTree

var game:Node
var checks:=0

func _initialize() -> void:call_deferred("run")

func check(value:bool,text:String) -> void:
	checks+=1
	if not value:push_error("FAIL GRAPHICS: "+text);quit(1);assert(value,text)
	print("PASS GRAPHICS: "+text)

func key(code:Key,pressed:bool) -> void:
	var event:=InputEventKey.new();event.keycode=code;event.physical_keycode=code;event.pressed=pressed
	Input.parse_input_event(event)

func capture(name:String) -> void:
	await process_frame;await process_frame;await RenderingServer.frame_post_draw
	var err:=root.get_texture().get_image().save_png("res://captures/v0.3.1/"+name+".png")
	check(err==OK,"Captura "+name)

func run() -> void:
	game=load("res://scenes/main.tscn").instantiate();root.add_child(game);await process_frame
	game.progress.path="res://.runtime/graphics_progress.json"
	await capture("menu")
	game.level=0;game.start_level()
	for i in 30:await physics_frame
	var x:float=game.hero.position.x
	key(KEY_D,true)
	for i in 25:await physics_frame
	key(KEY_D,false)
	check(game.hero.position.x>x+60,"Movimiento con eventos físicos de teclado")
	key(KEY_SPACE,true);await physics_frame;key(KEY_SPACE,false)
	for i in 5:await physics_frame
	check(game.hero.velocity.y<0,"Salto desde teclado")
	key(KEY_SPACE,true);await physics_frame;key(KEY_SPACE,false)
	check(game.hero.jumps==2,"Doble salto desde teclado")
	await capture("input-jump")
	key(KEY_ESCAPE,true);await process_frame;key(KEY_ESCAPE,false)
	check(game.mode=="paused","ESC pausa")
	await capture("pause")
	key(KEY_ESCAPE,true);await process_frame;key(KEY_ESCAPE,false)
	check(game.mode=="play","ESC continúa")
	game.hearts=1;game.hero.hurt=0;game.damage()
	await capture("defeat")
	game.start_level();game.stars=3;game.hero.position.x=game.level_length-100;game._physics_process(.016)
	await capture("results")
	print("GRAPHICS: %d verificaciones aprobadas"%checks)
	game.sound.shutdown();await create_timer(.1).timeout
	game.queue_free();await process_frame;quit()
