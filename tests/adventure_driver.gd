extends RefCounted

var game:Node
var waiting:=false
var target_override:=Vector2.INF
var committed_wall:Node

func floor_ahead(hero:CharacterBody2D,direction:float) -> bool:
	var start:Vector2=hero.position+Vector2(direction*75,20)
	return not hero.get_world_2d().direct_space_state.intersect_ray(PhysicsRayQueryParameters2D.create(start,start+Vector2(0,120),1)).is_empty()

func supply(kind:String,wall_x:float) -> Node:
	var choice:Node
	var best:=INF
	for pickup in game.adventure.pickups:
		if pickup.kind!="power" or pickup.power!=kind or pickup.position.x>wall_x or pickup.collected:continue
		var distance:float=absf(pickup.position.x-game.hero.position.x)
		if distance<best:choice=pickup;best=distance
	return choice

func drive() -> void:
	var hero:CharacterBody2D=game.hero
	var target:=Vector2(game.level_length-100,561)
	var pushing:=false
	var is_supply:=false
	if not game.collectibles.is_empty():target=game.collectibles[0]
	if target_override.is_finite():target=target_override
	if game.level>0 and not game.mechanism and hero.position.x>1850:
		target=game.data.switch-Vector2(0,10)
		if hero.position.distance_to(game.data.switch)<105:game.interact()
	var wall:Node
	for candidate in game.adventure.barriers:
		if not candidate.opened and candidate.position.x<target.x and candidate.position.x>hero.position.x-120:
			if not is_instance_valid(wall) or candidate.position.x<wall.position.x:wall=candidate
	if not is_instance_valid(wall):committed_wall=null
	if is_instance_valid(wall) and (hero.position.x>wall.position.x-3200 or wall==committed_wall):
		committed_wall=wall
		var kind:String=wall.required_power
		if kind=="plate":
			var crate:Node=game.adventure.plate_crate
			target=Vector2(game.adventure.plan.plate.at.x+100,561)
			if hero.position.x>crate.position.x-15:target=crate.position-Vector2(70,0)
			pushing=true
			if hero.position.x<crate.position.x and hero.position.distance_to(crate.position)<110:game.interact()
		elif hero.powers.equipped!=kind and not hero.powers.active(kind):
			var pickup:=supply(kind,wall.position.x)
			if is_instance_valid(pickup):
				target=pickup.position;is_supply=true
				if hero.position.distance_to(pickup.position)<85:game.interact()
		else:
			target=Vector2(wall.position.x-45,561)
			if kind=="glide":
				for gadget in game.adventure.gadgets:
					if gadget.kind=="wind":target=gadget.position+Vector2(gadget.size.x-20,100)
				if absf(hero.position.x-target.x)<100 and not hero.powers.active(kind):hero.powers.activate()
			elif absf(hero.position.x-wall.position.x)<150 and not hero.powers.active(kind):hero.powers.activate()
	var fight:bool=game.level==2 and game.stars==3 and hero.position.x>game.level_length-1800 and not game.boss.dead
	if fight:
		target=game.boss.position+Vector2(-220 if not game.boss.vulnerable else 0,66 if not game.boss.vulnerable else -120)
		if game.boss.phase==3:
			if hero.powers.equipped!="strike":
				var pickup:=supply("strike",game.boss.position.x)
				if is_instance_valid(pickup):
					target=pickup.position;is_supply=true
					if hero.position.distance_to(pickup.position)<85:game.interact()
			else:
				target=game.boss.position+Vector2(-130,-90)
				if game.boss.vulnerable and hero.position.distance_to(game.boss.position)<200:hero.powers.activate()
	var dx:float=target.x-hero.position.x
	hero.bot_axis=clampf(dx/45,-1,1)
	if absf(dx)<8:hero.bot_axis=0
	waiting=false
	if not fight:
		for trap in game.adventure.gadgets:
			if trap.kind not in ["press","column","laser"] or trap.disabled_for>0:continue
			var distance:float=trap.origin.x-hero.position.x
			if distance<45 or distance>230 or dx<0 or hero.position.y<360:continue
			var future:=fposmod(game.clock+trap.phase_offset+distance/hero.SPEEDS[hero.hero_id],trap.period)
			if future<1.95 or future>trap.period-.3:
				hero.bot_axis=0;waiting=true
	if hero.is_on_floor() and not waiting:
		var should_jump:bool=absf(dx)<190 and target.y<hero.position.y-45
		if not floor_ahead(hero,1 if dx>=0 else -1) and absf(dx)>50:should_jump=true
		if hero.is_on_wall() and not pushing and not is_instance_valid(wall):should_jump=true
		for enemy in game.enemies:
			if is_instance_valid(enemy) and not enemy.dead and hero.position.distance_to(enemy.position)<155:should_jump=true
		for saw in game.data.saws:
			if hero.position.distance_to(saw)<170:should_jump=true
		for trap in game.adventure.gadgets:
			if trap.kind in ["log","gear"] and hero.position.distance_to(trap.position+trap.size/2)<170:should_jump=true
		for shot in game.projectiles:
			if hero.position.distance_to(shot.p)<110:should_jump=true
		if should_jump:hero.jump()
	elif hero.jumps==1 and hero.velocity.y>-75 and absf(dx)<290 and hero.position.y>target.y+25:
		hero.jump()
	elif hero.jumps==1 and hero.velocity.y>0 and hero.position.y>470:
		if hero.get_world_2d().direct_space_state.intersect_ray(PhysicsRayQueryParameters2D.create(hero.position+Vector2(0,25),hero.position+Vector2(0,200),1)).is_empty():hero.jump()
	if hero.jumps==1 and hero.velocity.y>0:
		for enemy in game.enemies:
			if is_instance_valid(enemy) and not enemy.dead and absf(hero.position.x-enemy.position.x)<170 and hero.position.y>enemy.position.y-140:hero.jump();break
