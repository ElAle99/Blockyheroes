extends RefCounted

# Explicit screenshot fixtures only. Normal play never calls this module.
# Gameplay evidence lives in physical route and input tests, not these fixtures.
static func prepare(game:Node,target:String) -> bool:
	if target.ends_with("-start"):
		game.hero.position=Vector2(560,441)
	elif target.ends_with("-middle"):
		game.hero.position=game.data.stars[0];game._physics_process(.016)
		game.hero.position=game.data.stars[1]+Vector2(-320,126)
	elif target.ends_with("-end"):
		for point in game.data.stars:
			game.hero.position=point;game._physics_process(.016)
		if game.level==2:game.boss.dead=true
		game.hero.position=Vector2(game.level_length-400,561)
	elif target.ends_with("-chase"):
		game.hero.position=Vector2(game.adventure.plan.chase.start+400,561)
		game.hero.powers.acquire("dash");game.hero.powers.activate()
		game.adventure.tick_chase(3.1);game.adventure.boulder_x=game.hero.position.x-270
	elif target.ends_with("-bounce"):
		var terrace:Rect2=game.adventure.plan.platforms[0]
		game.hero.position=Vector2(terrace.get_center().x,111)
		game.hero.powers.acquire("bounce");game.hero.powers.activate()
	elif target.ends_with("-rope"):
		for node in game.adventure.gadgets:
			if node.kind=="rope":game.hero.position=node.position+node.rope_end();game.adventure.attach_rope(node);break
	elif target.ends_with("-box"):
		game.adventure.plate_crate.position=game.adventure.plan.plate.at-Vector2(0,12)
		game.hero.position=game.adventure.plan.plate.at+Vector2(150,-14)
	elif target.ends_with("-laser"):
		for node in game.adventure.gadgets:
			if node.kind=="laser":game.hero.position=node.origin+Vector2(-160,170);break
		game.clock=1.2;game.hero.powers.acquire("shield");game.hero.powers.activate()
	elif target.ends_with("-alarm"):
		game.hero.position=Vector2(game.adventure.plan.chase.start+400,561);game.adventure.tick_chase(3.1)
	elif target.ends_with("-phase3"):
		for i in 4:game.boss.vulnerable=true;game.boss.hit_cooldown=0;game.boss.hit(true)
		game.boss.elapsed=3.4;game.hero.position=game.boss.position+Vector2(-165,-54)
		game.hero.powers.acquire("strike",true)
	elif target.ends_with("-wind"):
		for node in game.adventure.gadgets:
			if node.kind=="wind":game.hero.position=node.origin+Vector2(node.size.x-20,90);break
		game.hero.powers.acquire("glide");game.hero.powers.activate()
	else:return false
	game.camera.position=Vector2(clampf(game.hero.position.x+120,640,game.level_length-640),minf(360,game.hero.position.y))
	game.camera.reset_smoothing()
	return true
