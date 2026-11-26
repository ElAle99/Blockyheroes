extends SceneTree


var game:Node
var checks:=0
func _initialize() -> void:call_deferred("run")
func check(value:bool,text:String) -> void:
	checks+=1
	if not value:push_error("FAIL POLISH: "+text);quit(1);assert(value,text)
	print("PASS POLISH: "+text)

func independent_position_check(point:Vector2) -> bool:
	# Check actual level geometry without invoking the generator's own filter.
	if not Rect2(90,20,game.level_length-140,555).has_point(point):return false
	for terrain in game.platforms:
		if terrain.has_point(point):return false
	for star in game.data.stars:
		if point.distance_to(star)<60:return false
	for other in game.adventure.plan.pickups:
		if point.distance_to(other.at)<44:return false
	return true

func run() -> void:
	game=load("res://scenes/main.tscn").instantiate();root.add_child(game);await process_frame
	game.sound.muted=true;game.progress.path="res://.runtime/polish_progress.json"
	for stage in 3:
		game.level=stage;game.start_level();await process_frame;await process_frame
		var count:=0;var moving:=0;var types:Dictionary={}
		for pickup in game.adventure.pickups:
			if pickup.kind!="coin":continue
			count+=1;types[pickup.get_meta("pattern")]=true
			if is_instance_valid(pickup.follow_node):moving+=1
			else:check(independent_position_check(pickup.origin),"Posición de moneda segura %d/%d"%[stage,count])
		check(count>70 and count<520,"Cantidad acotada de monedas, nivel %d"%stage)
		check(types.size()>=4 and moving>0,"Arcos, grupos, guías y plataformas móviles")
		check(game.collectibles.size()==3 and game.coins==0,"Monedas separadas de las tres estrellas")
		check(game.ui.hud_strip.get_global_rect().end.y<=112,"HUD dentro de 112 píxeles")
		check(game.ui.notifications.current.is_empty(),"Sin mensaje permanente de controles")
		var coin:Node
		for pickup in game.adventure.pickups:
			if pickup.kind=="coin" and pickup.get_meta("pattern")=="tutorial_arc":coin=pickup;break
		game.hero.position=coin.position;game.hero.velocity=Vector2.ZERO
		for i in 4:await physics_frame
		check(game.coins>=1 and coin.collected and coin.absorbing,"Recogida física y animación de absorción")
		check(game.stars==0,"Recoger moneda no altera estrellas")
		var old_count:int=game.coins
		coin.try_collect();check(game.coins==old_count,"No se puede cobrar una moneda dos veces")
		game.respawn();check(game.coins==old_count and coin.collected,"Checkpoint conserva monedas sin duplicarlas")
		var notifications:Node=game.ui.notifications
		notifications.reset_seen();notifications.push("tutorial","Espacio para saltar",20,3,"AYUDA",true)
		notifications.push("danger","Roca cercana",100,2,"PELIGRO")
		check(notifications.current.id=="danger" and notifications.queue.size()==1,"Peligro desplaza tutorial en una única tarjeta")
		notifications.push("danger","Corre",100,2,"PELIGRO")
		check(notifications.queue.size()==1,"Mismo aviso se actualiza sin apilarse")
		notifications.reset_seen();game.hero.position.x=450;game.ui.update_hud()
		check(game.ui.tutorial_seen.has("double_jump"),"Tutorial contextual se activa por zona")
		var before:int=game.ui.tutorial_seen.size();game.ui.update_hud();check(game.ui.tutorial_seen.size()==before,"Tutorial no se repite cada fotograma")
		game.toggle_pause()
		for item in game.ui.root.get_children():
			if item is Button and item.text=="CONTROLES":item.pressed.emit();break
		check(game.mode=="paused","Ayuda accesible sin perder la partida pausada")
	game.level=0;game.start_level();await physics_frame
	game.coins=19;game.stars=3;game.finish(true)
	check(game.progress.best["0"].coins==19,"Monedas guardadas en el resultado")
	var saved=game.Progress.new();saved.path=game.progress.path;saved.load_data()
	check(saved.best["0"].coins==19 and saved.unlocked>=2,"Carga conserva monedas y desbloqueo")
	check(game.effects.particles.size()<=240 and game.effects.floaters.size()<=12,"Efectos con presupuesto acotado")
	print("POLISH: %d verificaciones aprobadas"%checks)
	game.sound.shutdown();await create_timer(.1).timeout;game.queue_free();await process_frame;quit()
