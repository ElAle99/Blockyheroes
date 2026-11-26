extends SceneTree

var game:Node
var failed:=0

func _initialize() -> void:call_deferred("run")

func floor_ahead(hero:CharacterBody2D,direction:float) -> bool:
	var start:Vector2=hero.position+Vector2(direction*75,20)
	var query:=PhysicsRayQueryParameters2D.create(start,start+Vector2(0,120),1)
	return not hero.get_world_2d().direct_space_state.intersect_ray(query).is_empty()

func drive() -> void:
	var hero:CharacterBody2D=game.hero
	var target:Vector2=Vector2(game.level_length-100,561)
	if not game.collectibles.is_empty():target=game.collectibles[0]
	if game.level>0 and not game.mechanism and hero.position.x>1850:target=game.data.switch-Vector2(0,10)
	var fight:bool=game.level==2 and game.stars==3 and hero.position.x>game.level_length-1150 and not game.boss.dead
	if fight:
		target=game.boss.position+Vector2(-220 if not game.boss.vulnerable else 0,66 if not game.boss.vulnerable else -120)
	var dx:float=target.x-hero.position.x
	hero.bot_axis=clampf(dx/45,-1,1)
	if absf(dx)<8:hero.bot_axis=0
	if game.level>0 and not game.mechanism and hero.position.distance_to(game.data.switch)<105:game.interact()
	if hero.is_on_floor():
		var should_jump:bool=(absf(dx)<190 and target.y<hero.position.y-45)
		if not floor_ahead(hero,1 if dx>=0 else -1) and absf(dx)>50:should_jump=true
		if hero.is_on_wall():should_jump=true
		for enemy in game.enemies:
			if is_instance_valid(enemy) and not enemy.dead and hero.position.distance_to(enemy.position)<155:should_jump=true
		for saw in game.data.saws:
			if hero.position.distance_to(saw)<170:should_jump=true
		for shot in game.projectiles:
			if hero.position.distance_to(shot.p)<110:should_jump=true
		if should_jump:hero.jump()
	elif hero.jumps==1 and hero.velocity.y>-75 and absf(dx)<290 and hero.position.y>target.y+25:
		hero.jump()
	elif hero.jumps==1 and hero.velocity.y>0 and hero.position.y>470:
		var query:=PhysicsRayQueryParameters2D.create(hero.position+Vector2(0,25),hero.position+Vector2(0,200),1)
		if hero.get_world_2d().direct_space_state.intersect_ray(query).is_empty():hero.jump()
	if hero.jumps==1 and hero.velocity.y>0:
		for enemy in game.enemies:
			if is_instance_valid(enemy) and not enemy.dead and absf(hero.position.x-enemy.position.x)<170 and hero.position.y>enemy.position.y-140:
				hero.jump();break

func run() -> void:
	game=load("res://scenes/main.tscn").instantiate();root.add_child(game)
	await process_frame
	var test_dir:=OS.get_environment("BLOCKY_TEST_DIR")
	game.sound.muted=true;game.progress.path=("res://.runtime" if test_dir.is_empty() else test_dir)+"/routes_progress.json"
	var single:=OS.get_cmdline_user_args().has("--single")
	var total:=1 if single else 12
	for character in (1 if single else 4):
		for stage in (1 if single else 3):
			game.selected=character;game.level=stage;game.start_level()
			await physics_frame
			var frame:=0
			while frame<12000 and game.mode=="play":
				drive();await physics_frame;frame+=1
				if frame%1800==0:print("ROUTE STATUS ",character,"/",stage," x=",game.hero.position," stars=",game.stars," hearts=",game.hearts," boss=",game.boss.hp if is_instance_valid(game.boss) else -1)
			if game.mode=="victory":
				print("PASS ROUTE: hero=%d stage=%d frames=%d hearts=%d"%[character,stage,frame,game.hearts])
				if OS.get_cmdline_user_args().has("--capture-results"):
					await process_frame;await process_frame;await RenderingServer.frame_post_draw
					root.get_texture().get_image().save_png("res://captures/v0.2.0/results.png")
			else:
				failed+=1
				print("FAIL ROUTE: hero=%d stage=%d mode=%s x=%s stars=%d hearts=%d"%[character,stage,game.mode,str(game.hero.position),game.stars,game.hearts])
	game.sound.shutdown();await create_timer(.1).timeout
	game.queue_free();await process_frame
	print("ROUTES: ",total-failed,"/",total," completed with physical movement; no test teleport, healing or added invulnerability")
	quit(1 if failed else 0)
