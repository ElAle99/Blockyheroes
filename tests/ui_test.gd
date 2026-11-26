extends SceneTree

var game:Node
var checks:=0

func _initialize() -> void:call_deferred("run")

func check(value:bool,text:String) -> void:
	checks+=1
	if not value:push_error("FAIL UI: "+text);quit(1);assert(value,text)
	print("PASS UI: "+text)

func get_button(text:String) -> Button:
	for node in game.ui.root.get_children():
		if node is Button and node.text==text:return node
	return null

func visible_bounds() -> void:
	for item in game.ui.root.find_children("*","Control",true,false):
		if item is Label or item is Button or item is TextureRect:
			var description:String="imagen" if item is TextureRect else item.text.left(18)
			var rect:Rect2=item.get_global_rect()
			check(rect.position.x>=-1 and rect.position.y>=-1 and rect.end.x<=1281 and rect.end.y<=721,"Elemento dentro del lienzo: "+description)

func run() -> void:
	game=load("res://scenes/main.tscn").instantiate();root.add_child(game);await process_frame
	game.sound.muted=true;game.progress.path="res://.runtime/ui_progress.json"
	visible_bounds()
	var cards:Array=[]
	for item in game.ui.root.get_children():
		if item is Button and item.text=="ELEGIR":cards.append(item)
	check(cards.size()==3,"Cuatro tarjetas, una seleccionada")
	cards[0].pressed.emit();await process_frame
	check(game.selected==1,"Selección real mediante botón")
	get_button("ELEGIR AVENTURA  →").pressed.emit();await process_frame
	check(game.mode=="levels","Botón de selección de nivel")
	game.progress.unlocked=1;game.ui.levels();await process_frame
	var locked:=0
	for item in game.ui.root.get_children():
		if item is Button and item.disabled:locked+=1
	check(locked==2,"Dos niveles bloqueados inicialmente")
	visible_bounds()
	get_button("JUGAR  →").pressed.emit();await process_frame
	check(game.mode=="play" and game.hero.hero_id==1,"Iniciar partida desde UI")
	visible_bounds()
	get_button("Ⅱ").pressed.emit();await process_frame
	check(game.mode=="paused","Pausa mediante botón")
	visible_bounds()
	get_button("CONTINUAR").pressed.emit();await process_frame
	check(game.mode=="play","Continuar mediante botón")
	game.finish(true);await process_frame
	visible_bounds()
	check(game.progress.unlocked==2,"Completar desbloquea el siguiente")
	get_button("SIGUIENTE NIVEL →").pressed.emit();await process_frame
	check(game.level==1 and game.mode=="play","Siguiente nivel desde resultados")
	game.menu();await process_frame
	get_button("CONTROLES").pressed.emit();await process_frame;visible_bounds()
	get_button("← VOLVER").pressed.emit();await process_frame
	get_button("RÉCORDS").pressed.emit();await process_frame;visible_bounds()
	print("UI: %d verificaciones aprobadas"%checks)
	game.queue_free();await process_frame;quit()
