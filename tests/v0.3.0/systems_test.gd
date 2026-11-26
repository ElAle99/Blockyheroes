extends SceneTree

var checks:=0
var game:Node
const Art=preload("res://scripts/systems/art.gd")
const Progress=preload("res://scripts/systems/progress.gd")

func _initialize() -> void:call_deferred("run")

func check(value:bool,description:String) -> void:
	checks+=1
	if not value:
		push_error("FAIL: "+description);quit(1);assert(value,description)
	print("PASS: "+description)

func run() -> void:
	game=load("res://scenes/main.tscn").instantiate();root.add_child(game)
	await process_frame
	game.sound.muted=true
	game.progress.path="res://.runtime/test_progress.json"
	for character in 4:
		var frames:=Art.frames(character)
		check(frames.get_animation_names().size()==9,"Nueve animaciones, héroe %d"%character)
		for animation in Art.ANIMATIONS:
			check(frames.get_frame_count(animation)==6,"Seis frames: %d %s"%[character,animation])
		game.selected=character;game.start_level()
		for i in 45:await physics_frame
		check(game.hero.is_on_floor(),"Colisión suelo: %d"%character)
		check(game.hearts==(4 if character==2 else 3),"Resistencia diferenciada")
		var x:float=game.hero.position.x
		game.hero.bot_axis=1
		for i in 20:await physics_frame
		check(game.hero.position.x>x+20,"Movimiento real: %d"%character)
		game.hero.bot_axis=0
		game.hero.jump()
		for i in 10:await physics_frame
		check(game.hero.velocity.y<0 and not game.hero.is_on_floor(),"Salto físico")
		game.hero.jump();check(game.hero.jumps==2,"Segundo salto")
		game.hero.jump();check(game.hero.jumps==2,"Tercer salto bloqueado")
	for stage in 3:
		game.level=stage;game.start_level();await physics_frame
		check(game.level_length>=5800,"Longitud nivel %d"%stage)
		check(game.collectibles.size()==3,"Estrellas definidas")
		game.hearts=1
		game.hero.position=game.secret_hearts[0];game._physics_process(.016)
		check(game.secret_count==1 and game.hearts==2,"Secreto recupera corazón")
		check(game.platforms.size()>=16,"Recorrido con plataformas")
		for i in 15:await physics_frame
		check(absf(game.moving.position.x-game.data.mobile.position.x)<1,"Plataforma móvil conserva posición horizontal")
		game.moving.active=true
		game.hero.position=game.moving.position+Vector2(85,-29)
		game.hero.velocity=Vector2.ZERO;game.hero.bot_axis=0
		for i in 75:await physics_frame
		check(absf(game.hero.position.y-game.moving.position.y+29)<5,"Transporte real sobre plataforma móvil")
		var original_time:float=game.time_left
		game.toggle_pause()
		for i in 10:await physics_frame
		check(game.time_left==original_time and game.mode=="paused","Pausa detiene reloj")
		game.toggle_pause();check(game.mode=="play","Continuar pausa")
		if stage>0:
			check(game.gate.collision_layer==1,"Compuerta inicialmente sólida")
			game.hero.position=game.data.switch;game.interact()
			check(game.mechanism and game.gate.collision_layer==0 and game.moving.active,"Interruptor abre compuerta")
		var crate:Node=game.crates[0];crate.push(1,180)
		check(crate.velocity.x>0,"Caja empujable")
		var breakable:Node=game.crates[2];breakable.smash()
		check(breakable.broken,"Caja destructible")
		var enemy:Node=game.enemies[0];enemy.stomp()
		check(enemy.dead,"Enemigo derrotado")
		game.hero.position=Vector2(3020,561)
		for i in 4:await physics_frame
		check(game.checkpoint_active,"Checkpoint al avanzar")
		game.hero.position=Vector2(3200,850);game._physics_process(.016)
		check(game.hero.position.distance_to(game.data.checkpoint)<5,"Reaparición en checkpoint")
		game.hero.hurt=0;game.hearts=1;game.damage()
		check(game.mode=="defeat","Derrota por corazones")
	game.level=2;game.start_level();await physics_frame
	var boss:Node=game.boss
	check(not boss.hit(),"Jefe protegido al atacar")
	for i in 5:
		boss.vulnerable=true;boss.hit_cooldown=0
		check(boss.hit(true),"Golpe a jefe vulnerable %d"%i)
	check(boss.dead and boss.hp==0,"Jefe derrotado tras cinco golpes")
	var p:=Progress.new();p.path="res://.runtime/save_roundtrip.json"
	p.record(0,"NIKO",3,85,2);p.record(1,"LUMA",3,110,3)
	var other:=Progress.new();other.path=p.path;other.load_data()
	check(other.unlocked==3 and other.best.size()==2,"Guardar y cargar progreso")
	for i in 15:p.record(0,"TRIX",3,90+i,3)
	check(p.hall.size()==10 and p.hall[0].score>=p.hall[9].score,"Top diez ordenado")
	var corrupt:=FileAccess.open("res://.runtime/corrupt.json",FileAccess.WRITE);corrupt.store_string("bad");corrupt.close()
	other.path="res://.runtime/corrupt.json";other.load_data()
	check(other.unlocked==3,"Guardado dañado no rompe estado")
	game.level=0;game.start_level()
	for i in 30:await physics_frame
	game.hero.position=Vector2(1115,561);game.hero.velocity=Vector2(350,0);game.hero.bot_axis=1
	for i in 4:await physics_frame
	check(not game.hero.is_on_floor() and game.hero.coyote>0,"Tolerancia al abandonar suelo")
	game.hero.jump()
	check(game.hero.jumps==1 and game.hero.velocity.y<0,"Salto durante coyote time")
	game.hero.position=Vector2(300,548);game.hero.velocity=Vector2(0,180);game.hero.jumps=2;game.hero.bot_axis=0
	game.hero.request_jump()
	for i in 8:await physics_frame
	check(game.hero.velocity.y<0 and game.hero.jumps==1,"Salto anticipado al aterrizar")
	game.menu();await process_frame
	check(game.mode=="menu" and game.world==null,"Volver al menú libera nivel")
	print("SYSTEMS: %d verificaciones aprobadas"%checks)
	game.queue_free();await process_frame
	quit()
