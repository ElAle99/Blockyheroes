extends SceneTree

func _initialize() -> void:
	call_deferred("run")

func check(value: bool, description: String) -> void:
	if not value:
		push_error("FAIL: " + description)
		quit(1)
		assert(value,description)
	print("PASS: " + description)

func run() -> void:
	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game.progress.path = "res://.runtime/smoke_progress.json"
	game.sound.muted=true
	check(game.mode == "menu", "Menú inicial")
	for character in 4:
		game.selected = character
		game.start_level()
		await physics_frame
		check(game.hero.hero_id == character, "Selección de héroe %d" % character)
		game.hero.jump()
		check(game.hero.jumps == 1 and game.hero.velocity.y < 0, "Primer salto")
		game.hero.jump()
		check(game.hero.jumps == 2, "Doble salto")
		game.hero.jump()
		check(game.hero.jumps == 2, "Tercer salto bloqueado")
	for stage in 3:
		game.level = stage
		game.start_level()
		await physics_frame
		check(game.collectibles.size() == 3, "Tres estrellas en nivel %d" % stage)
		check(game.hazards.size() == 3 and is_instance_valid(game.moving), "Peligros y plataforma móvil")
		game.hero.position = game.collectibles[0]
		game._physics_process(0.016)
		check(game.stars == 1, "Recolección")
		game.damage()
		check(game.hearts == (3 if game.selected==2 else 2), "Daño")
		game.damage()
		check(game.hearts == (3 if game.selected==2 else 2), "Invulnerabilidad temporal")
		game.stars = 3
		game.hero.position.x = game.level_length-100
		if stage==2:game.boss.dead=true
		game._physics_process(0.016)
		check(game.mode == "victory", "Meta y resultados")
	game.start_level()
	game.time_left = 0
	game._physics_process(0.016)
	check(game.mode == "defeat", "Derrota por tiempo")
	print("SMOKE TEST COMPLETADO")
	game.queue_free()
	await process_frame
	quit()
