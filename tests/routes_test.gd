extends SceneTree

var game:Node
var failed:=0

func _initialize() -> void:call_deferred("run")

func run() -> void:
	game=load("res://scenes/main.tscn").instantiate();root.add_child(game);await process_frame
	var test_dir:=OS.get_environment("BLOCKY_TEST_DIR")
	game.sound.muted=true;game.progress.path=("res://.runtime" if test_dir.is_empty() else test_dir)+"/routes_v03.json"
	var driver_path:=OS.get_environment("BLOCKY_TEST_SOURCE")
	if driver_path.is_empty():driver_path="res://tests/adventure_driver.gd"
	var driver=load(driver_path).new();driver.game=game
	var characters:Array=[0,1,2,3]
	var stages:Array=[0,1,2]
	for arg in OS.get_cmdline_user_args():
		if arg=="--single":characters=[0];stages=[0]
		if arg.begins_with("--character="):characters=[int(arg.get_slice("=",1))]
		if arg.begins_with("--stage="):stages=[int(arg.get_slice("=",1))]
	var total:=characters.size()*stages.size()
	for character in characters:
		for stage in stages:
			game.selected=character;game.level=stage;game.start_level();await physics_frame
			print("LEVEL AUDIT hero=%d stage=%d bounds=0..%.0f stars=%s portal=%s"%[character,stage,game.level_length,str(game.data.stars),str(game.portal.position)])
			var frame:=0
			var retries:=0
			while frame<42000 and game.mode!="victory":
				if game.mode=="defeat":
					if not game.checkpoint_active or retries>=6:break
					retries+=1;game.resume_checkpoint()
				if game.mode!="play":break
				var previous_stars:int=game.stars
				driver.drive();await physics_frame;frame+=1
				if game.stars!=previous_stars:print("STAR COLLECTED hero=%d stage=%d count=%d position=%s"%[character,stage,game.stars,str(game.hero.position)])
				if frame%3600==0:print("ROUTE STATUS %d/%d %.1fs x=%.0f stars=%d hp=%d retries=%d power=%s"%[character,stage,game.clock,game.hero.position.x,game.stars,game.hearts,retries,game.hero.powers.equipped])
			if game.mode=="victory" and game.stars==3 and game.hero.position.distance_to(game.portal.position)<110 and (stage<2 or game.boss.dead):
				print("PASS ROUTE: hero=%d stage=%d seconds=%.1f retries=%d powers=%d hp=%d"%[character,stage,game.clock,retries,game.hero.powers.uses,game.hearts])
				if OS.get_cmdline_user_args().has("--capture-results"):
					await process_frame;await process_frame;await RenderingServer.frame_post_draw
					root.get_texture().get_image().save_png("res://captures/v0.3.4/results.png")
			else:
				failed+=1
				print("FAIL ROUTE: hero=%d stage=%d mode=%s position=%s stars=%d retries=%d phase=%d"%[character,stage,game.mode,str(game.hero.position),game.stars,retries,game.boss.phase if is_instance_valid(game.boss) else 0])
	game.sound.shutdown();await create_timer(.1).timeout;game.queue_free();await process_frame
	print("ROUTES: %d/%d complete; physical movement, acquired powers, normal checkpoint retries; no test teleport or altered health"%[total-failed,total])
	quit(1 if failed else 0)
