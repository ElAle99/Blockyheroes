extends SceneTree

var game:Node
var checks:=0

func _initialize() -> void:call_deferred("run")
func check(value:bool,text:String) -> void:
	checks+=1
	if not value:push_error("FAIL ADVENTURE: "+text);quit(1);assert(value,text)
	print("PASS ADVENTURE: "+text)
func gadget(kind:String) -> Node:
	for value in game.adventure.gadgets:
		if value.kind==kind:return value
	return null

func run() -> void:
	game=load("res://scenes/main.tscn").instantiate();root.add_child(game);await process_frame
	game.sound.muted=true;game.progress.path="res://.runtime/adventure_progress.json"
	game.start_level();await physics_frame
	var bridge:=gadget("bridge")
	game.hero.position=bridge.position+Vector2(bridge.size.x/2,-29);game.hero.bot_axis=0
	for i in 55:await physics_frame
	check(bridge.triggered and bridge.collision_layer==0,"Puente colapsa con pisada física")
	for i in 230:await physics_frame
	check(bridge.collision_layer==1 and not bridge.triggered,"Puente se recupera sin bloqueo permanente")
	var rope:=gadget("rope")
	game.hero.position=rope.position+rope.rope_end()+Vector2(0,15);game.interact()
	check(game.adventure.rope==rope and not game.hero.controls_enabled,"E permite agarrar una liana")
	var previous:Vector2=game.hero.position
	for i in 30:await physics_frame
	check(game.hero.position.distance_to(previous)>30,"Balanceo desplaza realmente al jugador")
	game.adventure.release_rope()
	check(game.hero.controls_enabled and game.hero.velocity.y<0 and game.hero.jumps==1,"Soltar liana transmite impulso y devuelve control")
	var spring:=gadget("mushroom")
	game.hero.position=spring.position+Vector2(50,-60);game.hero.velocity=Vector2(0,100)
	for i in 12:await physics_frame
	check(game.hero.velocity.y < -600,"Hongo gigante impulsa físicamente")
	game.level=1;game.start_level();await physics_frame
	var belt:=gadget("conveyor")
	game.hero.position=belt.position+Vector2(100,-29);game.hero.bot_axis=0
	var old_x:float=game.hero.position.x
	for i in 40:await physics_frame
	check(game.hero.position.x>old_x+25,"Cinta transporta al personaje detenido")
	var laser:=gadget("laser")
	check(laser.cycle_at(.5)=="warning" and laser.cycle_at(1.2)=="active" and laser.cycle_at(2.5)=="safe","Láser anuncia, dispara y permite pasar")
	check(laser.cycle_at(1.2)==laser.cycle_at(1.2+laser.period),"Patrón temporal determinista")
	game.clock=2.5;game.hero.position=laser.position+Vector2(14,140)
	var health:int=game.hearts
	for i in 4:await physics_frame
	check(game.hearts==health,"Ventana segura del láser no causa daño")
	game.clock=1.25;game.hero.hurt=0
	for i in 4:await physics_frame
	check(game.hearts==health-1,"Haz activo causa daño por detección física")
	game.hero.position=game.adventure.safety_switch;game.interact()
	check(laser.disabled_for>10 and laser.cycle_at(1.2)=="safe","Interruptor detiene peligros temporalmente")
	var crate:Node=game.adventure.plate_crate
	game.hero.position=crate.position-Vector2(65,0);game.hero.bot_axis=1;game.hero.hurt=2
	for i in 240:await physics_frame
	check(game.adventure.plate_gate.opened,"Transportar caja activa botón y abre puerta")
	game.hero.bot_axis=0
	game.hero.position=Vector2(game.adventure.plan.chase.start+10,550)
	for i in 200:await physics_frame
	check(game.adventure.chase_state=="active" and game.adventure.chase_remaining<65,"Alarma se activa tras aviso de tres segundos")
	game.adventure.chase_remaining=.001;game.hero.hurt=0
	game.adventure.tick_chase(.1)
	check(game.adventure.chase_state=="failed" and game.adventure.alarm_gate.collision_layer==1,"Compuerta de alarma cierra su colisión al agotarse el tiempo")
	for i in 70:await physics_frame
	check(game.adventure.chase_state in ["waiting","warning"] and absf(game.hero.position.x-game.data.checkpoint.x)<5,"Alarma agotada permite reintentar desde checkpoint")
	game.level=2;game.start_level();await physics_frame
	var boss:Node=game.boss
	var phases:Array=[];boss.phase_changed.connect(func(value):phases.append(value))
	for i in 4:
		boss.vulnerable=true;boss.hit_cooldown=0;boss.hit(true)
	check(boss.phase==3 and phases==[2,3],"Jefe recorre tres fases con señales reales")
	boss.hit_cooldown=0;boss.vulnerable=true
	check(not boss.hit(false) and boss.hp==1,"Fase final requiere poder para causar daño")
	check(boss.hit(true) and boss.dead,"Golpe de poder derrota al jefe final")
	for stage in 3:
		var plan:Dictionary=game.adventure.Layout.plan(stage)
		for wall in plan.barriers:
			var available:=false
			for pickup in plan.pickups:
				if pickup.kind=="power" and pickup.power==wall.power and pickup.at.x<wall.x and pickup.renewable:available=true
			check(available,"Suministro recuperable anterior a barrera %d/%s"%[stage,wall.power])
	print("ADVENTURE: %d verificaciones aprobadas"%checks)
	game.queue_free();await process_frame;quit()
