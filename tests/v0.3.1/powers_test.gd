extends SceneTree

var game:Node
var checks:=0

func _initialize() -> void:call_deferred("run")
func check(value:bool,text:String) -> void:
	checks+=1
	if not value:push_error("FAIL POWER: "+text);quit(1);assert(value,text)
	print("PASS POWER: "+text)

func run() -> void:
	game=load("res://scenes/main.tscn").instantiate();root.add_child(game);await process_frame
	game.progress.path="res://.runtime/powers_test_progress.json";game.sound.muted=true
	game.start_level();await physics_frame
	var powers:Node=game.hero.powers
	check(powers.equipped.is_empty() and powers.energy==0,"No hay poderes permanentes iniciales")
	for kind in powers.IDS:
		powers.restore({})
		check(powers.acquire(kind),"Adquirir "+kind)
		check(not powers.acquire("dash"),"Inventario no reemplaza sin permiso")
		check(powers.activate() and powers.active(kind),"Activar "+kind)
		check(not powers.activate(),"Cooldown impide repetir "+kind)
		powers.tick(20)
		check(not powers.active(kind),"Agotamiento temporal "+kind)
		if powers.charges>0:
			check(powers.activate() and powers.charges==0 and powers.equipped.is_empty(),"Última carga del golpe se consume")
			powers.tick(20)
	check(powers.energy==0 and not powers.energy_burst(),"Impulso energético bloqueado sin energía")
	for i in 5:powers.collect_energy()
	check(powers.energy==100 and powers.energy_burst() and powers.energy==0,"Cinco fragmentos habilitan y consumen impulso")
	powers.restore({});powers.acquire("shield");powers.activate()
	var hearts:int=game.hearts
	for i in 3:
		game.hero.hurt=0;game.damage("projectile")
		check(game.hearts==hearts,"Escudo absorbe impacto %d"%i)
	game.hero.hurt=0;game.damage("projectile")
	check(game.hearts==hearts-1 and not powers.active("shield"),"Escudo se rompe tras tres cargas")
	powers.restore({});powers.acquire("shield");powers.activate();game.hero.hurt=0
	game.damage("void");check(game.hearts==hearts-2,"El escudo no protege del vacío")
	for character in 4:
		game.selected=character;game.level=0;game.start_level();await physics_frame
		var wall:Node=game.adventure.barriers[0]
		game.hero.position=Vector2(wall.position.x-90,561);game.hero.bot_axis=1
		game.hero.powers.acquire("dash");game.hero.powers.activate()
		for i in 35:await physics_frame
		check(wall.opened and game.hero.position.x>wall.position.x+100,"Impulso rompe barrera con física: héroe %d"%character)
		game.level=1;game.start_level();await physics_frame
		wall=game.adventure.barriers[0];game.hero.position=Vector2(wall.position.x-100,561)
		game.hero.powers.acquire("strike");game.hero.powers.activate();await physics_frame
		check(wall.opened,"Golpe abre acero: héroe %d"%character)
		game.level=2;game.start_level();await physics_frame
		wall=game.adventure.barriers[0]
		var wind:Node
		for gadget in game.adventure.gadgets:
			if gadget.kind=="wind":wind=gadget;break
		game.hero.position=wind.position+Vector2(wind.size.x-20,360);game.hero.bot_axis=0
		game.hero.powers.acquire("glide");game.hero.powers.activate()
		var before:float=game.hero.position.y
		for i in 100:await physics_frame
		check(game.hero.position.y<before-150 and wall.opened,"Planeo y corriente abren sello: héroe %d"%character)
		game.level=0;game.start_level();await physics_frame
		game.hero.powers.acquire("bounce");game.hero.powers.activate();game.hero.jump()
		check(game.hero.velocity.y<=-960,"Superrebote real: héroe %d"%character)
		var terrace:Rect2=game.adventure.plan.platforms[0]
		game.hero.position=Vector2(terrace.get_center().x,561);game.hero.velocity=Vector2.ZERO;game.hero.jumps=0;game.hero.coyote=.12;game.hero.bot_axis=0
		game.hero.jump()
		var before_bonus:int=game.adventure.bonus_stars
		for i in 170:
			if game.hero.jumps==1 and game.hero.velocity.y>-80:game.hero.jump()
			await physics_frame
		check(game.adventure.bonus_stars>before_bonus,"Superrebote alcanza estrella elevada con física: héroe %d"%character)
		game.hero.position=game.enemies[0].position-Vector2(0,35);game.hero.velocity=Vector2(0,200)
		game._physics_process(.016)
		check(game.hero.velocity.y<=-960,"Superrebote amplifica pisotón: héroe %d"%character)
	game.level=0;game.start_level();await physics_frame
	var supply:Node
	for pickup in game.adventure.pickups:
		if pickup.kind=="power":supply=pickup;break
	game.hero.position=supply.position-Vector2(95,0);game.hero.bot_axis=1
	for i in 22:await physics_frame
	check(game.hero.powers.equipped=="dash","Adquisición mediante Area2D al caminar")
	supply.cooldown=4;game.adventure.checkpoint_state={"equipped":"strike","charges":2,"energy":60}
	game.respawn()
	check(game.hero.powers.equipped=="strike" and game.hero.powers.energy==60 and supply.cooldown==0,"Checkpoint restaura inventario y dispensadores")
	game.checkpoint_active=true;game.hearts=1;game.hero.hurt=0;game.damage()
	game.resume_checkpoint()
	check(game.mode=="play" and game.hearts==3 and not game.hero.dead,"Reanudar tras derrota desde checkpoint")
	print("POWERS: %d verificaciones aprobadas"%checks)
	game.queue_free();await process_frame;quit()
