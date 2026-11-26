extends SceneTree

var game:Node
var checks:=0
func _initialize() -> void:call_deferred("run")
func check(value:bool,text:String) -> void:
	checks+=1
	if not value:push_error("FAIL MOVEMENT: "+text);quit(1);assert(value,text)
	print("PASS MOVEMENT: "+text)
func arc(short_jump:bool) -> float:
	game.start_level()
	for i in 35:await physics_frame
	game.hero.bot_axis=0;game.hero.jump()
	var top:float=game.hero.position.y
	for i in 80:
		if short_jump and i==5:game.hero.release_jump()
		await physics_frame
		top=minf(top,game.hero.position.y)
	return top
func run() -> void:
	game=load("res://scenes/main.tscn").instantiate();root.add_child(game);await process_frame
	game.sound.muted=true;game.progress.path="res://.runtime/movement_progress.json"
	for character in 4:
		game.selected=character
		var full:float=await arc(false)
		var short_jump:float=await arc(true)
		check(short_jump>full+25,"Altura variable según liberación: héroe %d"%character)
		game.hero.bot_axis=1
		for i in 20:await physics_frame
		game.hero.bot_axis=0
		for i in 15:await physics_frame
		check(absf(game.hero.velocity.x)<2,"Frenado preciso: héroe %d"%character)
		game.hero.jump();game.hero.bot_axis=-1
		for i in 20:await physics_frame
		check(game.hero.velocity.x<0,"Control aéreo: héroe %d"%character)
	game.level=0;game.start_level();await physics_frame
	game.hero.position=Vector2(300,540);game.hero.bot_axis=1
	for i in 22:await physics_frame
	check(game.hero.powers.energy==20 and game.stars==0,"Fragmento por Area2D no altera estrellas principales")
	for character in 4:
		for stage in 3:
			game.selected=character;game.level=stage;game.start_level();await physics_frame
			var target:Vector2=game.data.stars[1]
			game.hero.position=Vector2(target.x-320,441);game.hero.velocity=Vector2.ZERO;game.hero.bot_axis=0
			for i in 12:await physics_frame
			game.hero.jump()
			for i in 180:
				game.hero.bot_axis=clampf((target.x-game.hero.position.x)/45,-1,1)
				if game.hero.jumps==1 and game.hero.velocity.y>-75:game.hero.jump()
				await physics_frame
			check(game.hero.is_on_floor() and absf(game.hero.position.y-341)<3,"Escalón permite aterrizar en plataforma principal %d/%d"%[character,stage])
	print("MOVEMENT: %d verificaciones aprobadas"%checks)
	game.queue_free();await process_frame;quit()
