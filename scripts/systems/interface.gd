extends CanvasLayer

const Art=preload("res://scripts/systems/art.gd")
const HudStrip=preload("res://scripts/presentation/hud_strip.gd")
const Notifications=preload("res://scripts/presentation/notifications.gd")
const ACCENTS=[Color("51d8f1"),Color("fca1d4"),Color("9de568"),Color("ffc366")]
const SKILLS=["Gato explorador · Ágil y veloz","Conejita mágica · Salto elevado","Gelatina alegre · Rebote + resistencia","Mapache inventor · Empuja y activa"]
var game:Node
var root:Control
var hud:Label
var hud_strip:Control
var notifications:Control
var tutorial_seen:Dictionary={}
var last_message:=""
var last_message_time:=0.0
var combo:=0
var combo_time:=-10.0
var counted_coins:=0
var alarm_flash:ColorRect

func clear() -> void:
	if is_instance_valid(root):remove_child(root);root.queue_free()
	hud_strip=null;notifications=null
	root=Control.new();root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);root.mouse_filter=Control.MOUSE_FILTER_IGNORE;add_child(root)
	root.modulate.a=.88
	root.create_tween().tween_property(root,"modulate:a",1.0,.2)

func style(color:Color,border:=Color("416b84"),radius:=18) -> StyleBoxFlat:
	var box:=StyleBoxFlat.new();box.bg_color=color;box.border_color=border
	box.set_border_width_all(2);box.set_corner_radius_all(radius);box.shadow_color=Color(.02,.07,.12,.3);box.shadow_size=7;box.shadow_offset=Vector2(0,4)
	return box

func panel(rect:Rect2,color:=Color("123650"),border:=Color("416b84")) -> Panel:
	var p:=Panel.new();p.position=rect.position;p.size=rect.size;p.mouse_filter=Control.MOUSE_FILTER_IGNORE
	p.add_theme_stylebox_override("panel",style(color,border));root.add_child(p);return p

func label(text:String,rect:Rect2,size_value:=24,color:=Color.WHITE,align:=HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var result:=Label.new();result.text=text;result.position=rect.position;result.size=rect.size;result.horizontal_alignment=align;result.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	result.add_theme_font_size_override("font_size",size_value);result.add_theme_color_override("font_color",color);result.mouse_filter=Control.MOUSE_FILTER_IGNORE;root.add_child(result);return result

func button(text:String,rect:Rect2,action:Callable,accent:=Color("64ddc6"),disabled:=false) -> Button:
	var result:=Button.new();result.text=text;result.position=rect.position;result.size=rect.size;result.disabled=disabled;result.pivot_offset=rect.size/2
	result.add_theme_font_size_override("font_size",21)
	result.add_theme_color_override("font_color",Color("102d46"));result.add_theme_color_override("font_hover_color",Color("102d46"));result.add_theme_color_override("font_focus_color",Color("102d46"));result.add_theme_color_override("font_disabled_color",Color("b7c8d3"))
	result.add_theme_stylebox_override("normal",style(accent,accent.lightened(.2),12));result.add_theme_stylebox_override("hover",style(accent.lightened(.13),Color.WHITE,12));result.add_theme_stylebox_override("pressed",style(accent.darkened(.12),Color.WHITE,12));result.add_theme_stylebox_override("disabled",style(Color("4a6176"),Color("72889a"),12))
	var focus:=style(accent,Color("fff3b6"),12);focus.set_border_width_all(3);result.add_theme_stylebox_override("focus",focus)
	result.mouse_entered.connect(func():
		if not result.disabled:result.create_tween().tween_property(result,"scale",Vector2.ONE*1.025,.12))
	result.mouse_exited.connect(func():result.create_tween().tween_property(result,"scale",Vector2.ONE,.12))
	result.pressed.connect(action);root.add_child(result);return result

func image(texture:Texture2D,rect:Rect2,color:=Color.WHITE) -> TextureRect:
	var result:=TextureRect.new();result.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;result.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	result.texture=texture;result.position=rect.position;result.size=rect.size;result.modulate=color;result.mouse_filter=Control.MOUSE_FILTER_IGNORE;root.add_child(result);return result

func title(text:String,subtitle:String) -> void:
	panel(Rect2(24,24,1232,190),Color(.025,.09,.16,.94),Color("558ba1"))
	label(text,Rect2(55,42,1170,70),48,Color("ffdf70"))
	label(subtitle,Rect2(58,120,1150,42),22,Color("c0eaf1"))
	label("BLOCKY HEROES · VISUAL POLISH 0.3.1",Rect2(60,175,1160,22),14,Color("7fc4d3"))

func menu() -> void:
	clear();game.background.ambient=true
	panel(Rect2(24,20,1232,199),Color(.025,.09,.16,.91),Color("6191a9"))
	image(Art.texture("ui/logo"),Rect2(48,24,448,174))
	label("¡TU PRÓXIMA AVENTURA!",Rect2(540,45,670,47),30,Color("ffe099"))
	label("Cuatro héroes. Tres mundos llenos de secretos.\nElige tu compañero y encuentra las estrellas.",Rect2(543,103,670,65),22,Color("d3f0f3"))
	label("AVENTURA ÁGIL · 0.3.4",Rect2(544,177,650,23),14,Color("8ddbd0"))
	for i in 4:
		var index:=i;var x:=52+i*300;var selected:bool=game.selected==i
		var card:=panel(Rect2(x,242,276,374),Color("123b54"),ACCENTS[i] if selected else Color("47728a"))
		if selected:
			var glow:StyleBoxFlat=card.get_theme_stylebox("panel").duplicate();glow.set_border_width_all(3);glow.shadow_color=Color(ACCENTS[i],.3);glow.shadow_size=13;card.add_theme_stylebox_override("panel",glow)
		label(["EXPLORADOR","SOÑADORA","REBOTADOR","INVENTOR"][i],Rect2(x+16,257,244,24),13,ACCENTS[i],HORIZONTAL_ALIGNMENT_CENTER)
		var sprite:=Art.portrait(i,1.04);sprite.position=Vector2(x+138,381);sprite.play("celebrate" if selected else "idle");root.add_child(sprite)
		if selected:
			var bob:=sprite.create_tween().set_loops();bob.tween_property(sprite,"position:y",377.0,.8).set_trans(Tween.TRANS_SINE);bob.tween_property(sprite,"position:y",381.0,.8).set_trans(Tween.TRANS_SINE)
		label(game.NAMES[i],Rect2(x+12,471,252,38),28,ACCENTS[i],HORIZONTAL_ALIGNMENT_CENTER)
		var desc:=label(SKILLS[i].replace(" · ","\n"),Rect2(x+8,512,260,46),16,Color("dfedf2"),HORIZONTAL_ALIGNMENT_CENTER);desc.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		button("SELECCIONADO" if selected else "ELEGIR",Rect2(x+24,570,228,40),func():game.selected=index;game.sound.play_sound("switch");menu(),ACCENTS[i])
	button("CONTROLES",Rect2(52,645,245,47),controls,Color("d5e9ee"))
	button("ELEGIR AVENTURA  →",Rect2(389,637,500,59),func():game.show_levels(),Color("ffda69"))
	button("RÉCORDS",Rect2(983,645,245,47),hall,Color("d5e9ee"))

func levels() -> void:
	clear();game.background.ambient=true;title("ELIGE TU AVENTURA","Del bosque al castillo · El progreso se guarda en este equipo")
	for i in 3:
		var index:=i;var x:=64+i*392;var locked:bool=i>=game.progress.unlocked
		panel(Rect2(x,245,368,365));image(Art.texture("world/background_"+str(i)),Rect2(x+12,258,344,163),Color(.55,.55,.65) if locked else Color.WHITE)
		label("0%d  %s"%[i+1,game.TITLES[i]],Rect2(x+20,435,330,38),23,ACCENTS[i])
		var best:Dictionary=game.progress.best.get(str(i),{})
		label("Completa el nivel anterior" if locked else "Mejor: %d puntos"%best.get("score",0),Rect2(x+20,484,330,32),18,Color("d5e9ee"))
		button("BLOQUEADO" if locked else "JUGAR  →",Rect2(x+24,546,320,47),func():game.level=index;game.total_stars=0;game.start_level(),ACCENTS[i],locked)
	button("← HÉROES",Rect2(64,644,250,48),func():game.menu(),Color("d5e9ee"))
	panel(Rect2(760,644,456,46),Color(.04,.13,.21,.9))
	label("%s está listo para la aventura"%game.NAMES[game.selected],Rect2(770,646,436,42),19,Color("d9f5f0"),HORIZONTAL_ALIGNMENT_CENTER)

func controls(return_to_pause:=false) -> void:
	clear();title("CÓMO JUGAR","Todos los controles en un solo lugar · No ocupan la pantalla durante la partida")
	panel(Rect2(160,250,960,365))
	label("A/D o flechas: mover · Shift: caminar\nEspacio: salto variable, doble salto y soltar liana\nQ: activar poder · F: impulso con 100 de energía\nE: interactuar, cambiar orbe, empujar cajas y agarrar liana\nEsc / P: pausa · R: reiniciar nivel\nM: sonido · F11: pantalla completa",Rect2(208,277,870,295),22)
	button("← VOLVER",Rect2(490,644,300,48),func():
		if return_to_pause:pause_menu()
		else:game.menu())

func hall(legacy:=false) -> void:
	clear();title("SALÓN DE LA FAMA","Histórico 0.2.0" if legacy else "Tus diez mejores resultados · Monedas, estrellas y desafíos")
	panel(Rect2(150,245,980,370))
	var entries:Array=game.progress.legacy_hall if legacy else game.progress.hall
	var lines:="Todavía no hay resultados. ¡Empieza una aventura!" if entries.is_empty() else ""
	for i in mini(10,entries.size()):
		var entry:Dictionary=entries[i];lines+="%02d   %-6s   Nivel %d    %d pts    %.1f s   ·   %d monedas\n"%[i+1,entry.hero,entry.level+1,entry.score,entry.seconds,entry.get("coins",0)]
	label(lines,Rect2(190,263,900,335),20,Color("e3f4f8"))
	button("← VOLVER",Rect2(490,644,300,48),func():game.menu())
	if not game.progress.legacy_hall.is_empty():button("RÉCORDS ACTUALES" if legacy else "HISTÓRICO 0.2",Rect2(850,644,350,48),func():hall(not legacy),Color("d5e9ee"))

func begin_level() -> void:
	tutorial_seen.clear();last_message="";last_message_time=0;counted_coins=0;combo=0;combo_time=-10

func build_hud() -> void:
	clear();game.background.ambient=false
	alarm_flash=ColorRect.new();alarm_flash.size=Vector2(1280,720);alarm_flash.color=Color(1,.15,.1,0);alarm_flash.mouse_filter=Control.MOUSE_FILTER_IGNORE;root.add_child(alarm_flash)
	hud_strip=HudStrip.new();hud_strip.game=game;root.add_child(hud_strip);hud=hud_strip.hero_label
	notifications=Notifications.new();root.add_child(notifications)
	button("Ⅱ",Rect2(1195,25,46,46),func():game.toggle_pause(),Color("ffdd7d"))

func star_collected(count:int) -> void:
	if is_instance_valid(notifications):notifications.push("star_"+str(count),"¡Estrella principal %d de 3! El portal te espera."%count,80,3.0,"★ ESTRELLA CONSEGUIDA")

func tutorial(id:String,text:String,priority:=20,heading:="EXPLORA") -> void:
	if tutorial_seen.has(id):return
	tutorial_seen[id]=true;notifications.push(id,text,priority,4.0,heading,true)

func update_hud() -> void:
	if not is_instance_valid(hud_strip) or not is_instance_valid(game.hero):return
	hud_strip.refresh()
	alarm_flash.color=Color(1,.15,.1,(.04+.05*maxf(0,sin(game.clock*8))) if game.level==1 and game.adventure.chase_state=="active" else 0)
	if game.coins>counted_coins:
		combo=(combo if game.clock-combo_time<1.6 else 0)+(game.coins-counted_coins);combo_time=game.clock
		if combo>=5 and notifications.current.is_empty():notifications.push("coin_combo","%d monedas seguidas. ¡Buen camino!"%combo,10,1.8,"¡BUENA RACHA!");combo=0
	counted_coins=game.coins
	if game.level==2 and game.hero.position.x>game.level_length-1100 and is_instance_valid(game.boss) and not game.boss.dead:
		var text:="Fase %d: esquiva el fuego y busca el brillo azul."%game.boss.phase
		if game.boss.vulnerable:text="¡Ahora! Q · Golpe poderoso." if game.boss.phase==3 else "¡Ahora! Salta sobre el Cubo para atacarlo."
		notifications.push("boss",text,100,.5,"CUBO CORRUPTO · FASE %d"%game.boss.phase)
	elif game.adventure.chase_state in ["active","warning","failed"]:
		var text:="Corre y salta. Q o F te dan un Superimpulso." if game.level==0 else "Salida antes de %.0f segundos. Sigue avanzando."%maxf(0,game.adventure.chase_remaining)
		notifications.push("chase",text,100,.5,"¡LA ROCA SE ACERCA!" if game.level==0 else "ALARMA INDUSTRIAL")
	if game.adventure.message_time>0 and (game.adventure.message!=last_message or game.adventure.message_time>last_message_time+.1):
		var text:String=game.adventure.message
		var priority:=75 if text.begins_with("Q:") else 95 if "FASE" in text or "cerrada" in text or "agotado" in text else 50
		notifications.push("event:"+text,text,priority,3.5,"PODER OBTENIDO" if priority==75 else "AVENTURA")
	last_message=game.adventure.message;last_message_time=game.adventure.message_time
	if game.hero.position.x>330 and game.hero.position.x<1100:tutorial("double_jump","Pulsa Espacio otra vez en el aire para alcanzar la ruta alta.",20,"ESPACIO + ESPACIO")
	for sign in game.adventure.plan.signs:
		if absf(game.hero.position.x-sign.x)<230:tutorial("zone:"+str(sign.x),sign.text,40,"SIGUIENTE DESAFÍO")
	for wall in game.adventure.barriers:
		if not wall.opened and absf(game.hero.position.x-wall.position.x)<220:tutorial("wall:"+str(wall.position.x),{"dash":"Activa Superimpulso con Q para romper esta barrera.","strike":"Equipa Golpe poderoso y pulsa Q cerca del acero.","glide":"Activa Planeo con Q y asciende por la corriente.","plate":"Empuja una caja sobre el botón para abrir la puerta."}.get(wall.required_power,"Busca el mecanismo."),55,"PASO ESPECIAL")
	if game.level==1 and game.hero.position.distance_to(game.adventure.safety_switch)<160:tutorial("safety","E detiene los láseres y engranajes cercanos durante 15 s.",55,"INTERRUPTOR DE SEGURIDAD")
	if game.hero.position.x>game.level_length-350 and game.stars<3:notifications.push("portal","Te faltan %d estrellas principales. Sigue la flecha del HUD. E junto al portal te devuelve al desafío pendiente."%(3-game.stars),105,2,"PORTAL · REGRESO SEGURO")
	if game.checkpoint_active and game.clock-game.checkpoint_time<3:tutorial("checkpoint:"+str(game.data.checkpoint.x),"Progreso del nivel guardado. Puedes reanudar desde esta bandera.",40,"PUNTO DE CONTROL")

func pause_menu() -> void:
	clear();panel(Rect2(0,0,1280,720),Color(.025,.08,.14,.88));panel(Rect2(360,110,560,500))
	label("AVENTURA EN PAUSA",Rect2(390,145,500,60),32,Color("ffdf70"),HORIZONTAL_ALIGNMENT_CENTER)
	button("CONTINUAR",Rect2(430,224,420,48),func():game.toggle_pause())
	button("CONTROLES",Rect2(430,282,420,48),func():controls(true),Color("d5e9ee"))
	button("REINICIAR NIVEL",Rect2(430,340,420,48),func():game.start_level(),Color("ffda80"))
	button("MENÚ PRINCIPAL",Rect2(430,398,420,48),func():game.menu(),Color("d5e9ee"))
	button("SONIDO",Rect2(430,462,420,42),func():audio_settings(),Color("a3dce9"))
	label(game.navigation.overview(),Rect2(393,510,494,28),14,Color("ffe58b"),HORIZONTAL_ALIGNMENT_CENTER)
	label("M · Música y efectos    F11 · Pantalla completa",Rect2(393,545,494,28),17,Color("b9dce3"),HORIZONTAL_ALIGNMENT_CENTER)

func results(won:bool,score:=0) -> void:
	clear();panel(Rect2(0,0,1280,720),Color(.025,.08,.14,.88));panel(Rect2(220,54,840,612))
	label(("¡BLOCKY HEROES!" if game.level==2 else "¡NIVEL COMPLETADO!") if won else "¡UNA NUEVA OPORTUNIDAD!",Rect2(245,78,790,64),36,Color("ffdf70"),HORIZONTAL_ALIGNMENT_CENTER)
	label(game.TITLES[game.level]+" · "+game.NAMES[game.selected],Rect2(280,152,720,38),25,Color("c4ecf2"),HORIZONTAL_ALIGNMENT_CENTER)
	var sprite:=Art.portrait(game.selected,1.0);sprite.position=Vector2(379,325);sprite.play("celebrate" if won else "die");root.add_child(sprite)
	var stats:="★ %d / 3 estrellas\nMonedas: %d\nTiempo: %.1f s\nSecretos: %d / 2\nPuntuación: %d"%[game.stars,game.coins,game.data.time-game.time_left,game.secret_count,score]
	label(stats if won else "Cada intento cuenta.\nMonedas reunidas: %d\nConservas tus niveles desbloqueados.\n¡Vuelve a intentarlo!"%game.coins,Rect2(520,220,480,215),24)
	button("SIGUIENTE NIVEL →" if won and game.level<2 else "VOLVER A JUGAR",Rect2(400,465,480,54),func():
		if won and game.level<2:game.level+=1
		if not won and game.checkpoint_active:game.resume_checkpoint()
		else:game.start_level(),Color("ffda69"))
	button("SELECCIÓN DE NIVELES",Rect2(400,540,480,48),func():game.show_levels(),Color("c6e4ec"))
	label("Poderes: %d · Extras ★ %d · Reapariciones: %d"%[game.hero.powers.uses,game.adventure.bonus_stars,game.adventure.deaths],Rect2(280,615,720,26),16,Color("bbf4e8"),HORIZONTAL_ALIGNMENT_CENTER)
	if won and not game.progress.last_save_ok:label("No se pudo guardar el progreso.",Rect2(300,590,680,24),16,Color("ffb6b6"),HORIZONTAL_ALIGNMENT_CENTER)

func audio_settings()->void:
	clear();panel(Rect2(0,0,1280,720),Color(.025,.08,.14,.9));panel(Rect2(330,90,620,540))
	label("MÚSICA Y EFECTOS",Rect2(370,115,540,58),32,Color("ffe284"),HORIZONTAL_ALIGNMENT_CENTER)
	var manager:Node=game.sound.music_manager
	for i in 2:
		var is_music:bool=i==0
		var value:float=manager.music_volume if is_music else manager.sfx_volume
		var y:float=208+i*90
		var caption:=label(("Música" if is_music else "Efectos")+" · %d%%"%roundi(value*100),Rect2(385,y-30,510,28),21)
		var slider:=HSlider.new();slider.name="MusicVolume" if is_music else "SFXVolume";slider.position=Vector2(390,y+8);slider.size=Vector2(500,28);slider.min_value=0;slider.max_value=100;slider.step=1;slider.value=value*100;root.add_child(slider)
		slider.value_changed.connect(func(amount):
			caption.text=("Música" if is_music else "Efectos")+" · %d%%"%int(amount)
			if is_music:manager.set_music_volume(amount/100)
			else:manager.set_sfx_volume(amount/100))
	var pause_option:=CheckButton.new();pause_option.text="Pausar música al pausar el juego";pause_option.position=Vector2(385,382);pause_option.size=Vector2(510,44);pause_option.button_pressed=manager.pause_music;root.add_child(pause_option);pause_option.toggled.connect(manager.set_pause_music)
	var mute_option:=CheckButton.new();mute_option.text="Silenciar todo (M)";mute_option.position=Vector2(385,436);mute_option.size=Vector2(510,44);mute_option.button_pressed=manager.muted;root.add_child(mute_option);mute_option.toggled.connect(func(value):manager.set_muted(value,true))
	label("Los cambios se guardan en este equipo.",Rect2(385,490,510,30),17,Color("b9dce3"))
	button("← VOLVER A PAUSA",Rect2(415,550,450,48),func():pause_menu(),Color("d5e9ee"))
