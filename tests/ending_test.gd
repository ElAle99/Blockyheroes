extends SceneTree
var game:Node
var checks:=0
var audit:Array=[]
func _initialize()->void:call_deferred("run")
func check(ok:bool,message:String)->void:
 checks+=1
 if not ok:push_error("FAIL ENDING: "+message);quit(1);assert(ok,message)
 print("PASS ENDING: "+message)
func run()->void:
 game=load("res://scenes/main.tscn").instantiate();root.add_child(game);await process_frame
 game.sound.muted=true;game.progress.path="res://.runtime/ending-test.json"
 var driver_path:=OS.get_environment("BLOCKY_TEST_SOURCE")
 if driver_path.is_empty():driver_path="res://tests/adventure_driver.gd"
 var driver=load(driver_path).new();driver.game=game
 for hero in 4:
  for stage in 3:
   game.selected=hero;game.level=stage;game.start_level();await physics_frame
   check(game.collectibles.size()==3,"Exactamente tres estrellas %d/%d"%[hero,stage])
   var points:Array=[]
   for i in 3:
    var point:Vector2=game.data.stars[i];points.append([point.x,point.y])
    var clear:bool=point.x>0 and point.x<game.level_length and point.y>100 and point.y<560
    for platform in game.platforms:
     if platform.has_point(point):clear=false
    check(clear,"Estrella dentro de límites y fuera de sólidos %d/%d/%d"%[hero,stage,i])
   check(game.data.stars[0].x<game.level_length*.25 and game.data.stars[1].x>game.level_length*.38 and game.data.stars[1].x<game.level_length*.6 and game.data.stars[2].x>game.level_length*.75,"Distribución inicio, mitad y final")
   check(game.portal.position.x+72<game.level_length and game.camera.limit_right==int(game.level_length),"Portal visible dentro del límite de cámara")
   if hero==0:audit.append({"stage":stage,"bounds":[0,game.level_length],"stars":points,"portal":[game.portal.position.x,game.portal.position.y]})
   game.hero.position=game.collectibles[0];game._physics_process(.016)
   check(game.stars==1 and game.collectibles.size()==2,"Primera estrella se cuenta una sola vez")
   game._physics_process(.016);check(game.stars==1,"Contacto repetido no duplica estrellas")
   game.hero.position=game.portal.position;game._physics_process(.016)
   check(game.mode=="play" and not game.portal.unlocked(),"Portal bloqueado permite permanecer y regresar")
   check("2 estrellas" in game.ui.notifications.current.get("text","") or "portal" in str(game.ui.notifications.queue),"Aviso exacto de estrellas pendientes")
   game.adventure.chase_state="complete";game.coins=7;game.mechanism=true
   for wall in game.adventure.barriers:wall.open()
   var expected:Vector2=game.navigation.next_star()
   driver.target_override=expected
   game.interact()
   check(game.hero.position.x<expected.x and game.hero.position.distance_to(expected)>100,"E devuelve al desafío, no regala estrella")
   var original:Vector2=game.hero.position
   game.respawn();await physics_frame
   check(game.stars==1 and game.coins==7 and game.collectibles.size()==2,"Checkpoint conserva estrellas pendientes y monedas")
   check(game.adventure.chase_state=="complete" and game.hero.position.distance_to(original)<10,"Regreso no reactiva persecución completada")
   var frame:=0
   while game.stars<2 and frame<600:
    driver.drive();await physics_frame;frame+=1
   game.hero.bot_axis=0
   check(game.stars==2,"Desafío recuperado físicamente por héroe %d nivel %d"%[hero,stage])
   var remaining:Vector2=game.collectibles[0]
   game.hero.position=Vector2(100,550);game.camera.position=Vector2(640,360);game.camera.reset_smoothing()
   for i in 4:await physics_frame
   check(game.collectibles.has(remaining),"Mover cámara no elimina la tercera estrella")
   game.hero.position=remaining;game._physics_process(.016)
   game.hero.position=Vector2(game.portal.position.x,100);game._physics_process(.016)
   check(game.mode=="play","Cruzar la coordenada X sin tocar el portal no gana")
   check(game.portal.unlocked()==(stage<2),"Castillo exige jefe derrotado además de tres estrellas")
   if stage==2:game.boss.dead=true
   game.hero.position=game.portal.position;game._physics_process(.016)
   check(game.mode=="victory" and game.progress.best[str(stage)].stars==3,"Contacto con portal produce victoria y resultado guardado")
   var reloaded=game.Progress.new();reloaded.path=game.progress.path;reloaded.load_data()
   check(reloaded.best[str(stage)].stars==3,"Cargar progreso conserva el resultado sin eliminar estrellas de una partida nueva")
   var total:int=game.total_stars;game.portal.try_finish()
   check(game.total_stars==total,"Portal no duplica la victoria")
   game.start_level();await physics_frame
   check(game.stars==0 and game.collectibles.size()==3,"Reiniciar restaura exactamente tres estrellas")
 var file:=FileAccess.open("res://docs/v0.3.4/level-audit.json",FileAccess.WRITE);file.store_string(JSON.stringify(audit,"  "));file.close()
 print("ENDING: %d verificaciones aprobadas"%checks)
 game.sound.shutdown();await create_timer(.1).timeout;game.queue_free();await process_frame;quit()
