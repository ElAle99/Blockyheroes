extends Control

const Art=preload("res://scripts/systems/art.gd")
var game:Node
var hero_label:Label
var title_label:Label
var route_label:Label
var heart_label:Label
var star_label:Label
var coin_label:Label
var time_label:Label
var power_label:Label
var active_label:Label
var energy_label:Label
var extras_label:Label
var power_icon:TextureRect
var energy_bar:ProgressBar
var bar:ProgressBar
var last_hearts:=-1
var last_stars:=-1
var last_coins:=-1
var display_energy:=0.0
var energy_tween:Tween
var power_id:="uninitialized"
var target_energy:=-1.0

func box(color:Color,border:Color) -> StyleBoxFlat:
	var style:=StyleBoxFlat.new();style.bg_color=color;style.border_color=border;style.set_border_width_all(1);style.set_corner_radius_all(14)
	return style

func text(parent:Node,value:String,size_value:int,width:=0) -> Label:
	var label:=Label.new();label.text=value;label.add_theme_font_size_override("font_size",size_value);label.mouse_filter=Control.MOUSE_FILTER_IGNORE
	if width>0:label.custom_minimum_size.x=width
	label.vertical_alignment=VERTICAL_ALIGNMENT_CENTER;parent.add_child(label)
	return label

func icon(parent:Node,texture:Texture2D,extent:Vector2) -> TextureRect:
	var item:=TextureRect.new();item.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;item.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	item.texture=texture;item.custom_minimum_size=extent;item.mouse_filter=Control.MOUSE_FILTER_IGNORE;parent.add_child(item)
	return item

func badge(parent:Node,texture:Texture2D,width:int) -> Label:
	var row:=HBoxContainer.new();row.custom_minimum_size.x=width;row.mouse_filter=Control.MOUSE_FILTER_IGNORE;row.add_theme_constant_override("separation",5);parent.add_child(row)
	icon(row,texture,Vector2(28,28))
	return text(row,"0",21)

func _ready() -> void:
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE);offset_left=18;offset_right=-18;offset_top=12;offset_bottom=110
	var panel:=PanelContainer.new();panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);panel.mouse_filter=Control.MOUSE_FILTER_IGNORE
	var accents:Array[Color]=[Color("5fcfb6"),Color("f9bf65"),Color("c7a4f0")]
	panel.add_theme_stylebox_override("panel",box(Color(.035,.1,.17,.91),accents[game.level]));add_child(panel)
	var margin:=MarginContainer.new();margin.add_theme_constant_override("margin_left",12);margin.add_theme_constant_override("margin_right",12);margin.add_theme_constant_override("margin_top",7);margin.add_theme_constant_override("margin_bottom",7);margin.mouse_filter=Control.MOUSE_FILTER_IGNORE;panel.add_child(margin)
	var column:=VBoxContainer.new();column.add_theme_constant_override("separation",3);column.mouse_filter=Control.MOUSE_FILTER_IGNORE;margin.add_child(column)
	var top:=HBoxContainer.new();top.add_theme_constant_override("separation",10);top.mouse_filter=Control.MOUSE_FILTER_IGNORE;column.add_child(top)
	var portrait:=Control.new();portrait.custom_minimum_size=Vector2(44,42);portrait.mouse_filter=Control.MOUSE_FILTER_IGNORE;top.add_child(portrait)
	var sprite:=Art.portrait(game.selected,.30);sprite.position=Vector2(22,24);portrait.add_child(sprite)
	var identity:=VBoxContainer.new();identity.custom_minimum_size.x=235;identity.add_theme_constant_override("separation",0);identity.mouse_filter=Control.MOUSE_FILTER_IGNORE;top.add_child(identity)
	hero_label=text(identity,game.NAMES[game.selected],20)
	title_label=text(identity,"%02d · %s"%[game.level+1,game.TITLES[game.level]],14);title_label.add_theme_color_override("font_color",Color("b9d9e8"))
	heart_label=text(top,"",21,125);heart_label.add_theme_color_override("font_color",Color("ff8c9f"))
	var spacer:=Control.new();spacer.size_flags_horizontal=Control.SIZE_EXPAND_FILL;spacer.mouse_filter=Control.MOUSE_FILTER_IGNORE;top.add_child(spacer)
	route_label=text(spacer,"",14);route_label.position=Vector2(4,0);route_label.size=Vector2(240,42)
	star_label=badge(top,Art.texture("ui/polish_star"),100)
	var coin:=AtlasTexture.new();coin.atlas=Art.texture("ui/polish_coin");coin.region=Rect2(0,0,96,96)
	coin_label=badge(top,coin,116)
	time_label=text(top,"00:00",23,92)
	var pause_space:=Control.new();pause_space.custom_minimum_size.x=50;pause_space.mouse_filter=Control.MOUSE_FILTER_IGNORE;top.add_child(pause_space)
	var lower:=HBoxContainer.new();lower.add_theme_constant_override("separation",8);lower.mouse_filter=Control.MOUSE_FILTER_IGNORE;column.add_child(lower)
	power_icon=icon(lower,Art.texture("ui/polish_empty"),Vector2(30,30))
	power_label=text(lower,"Q · Recoge un orbe",17,260)
	active_label=text(lower,"",15,230);active_label.add_theme_color_override("font_color",Color("c5f3eb"))
	var flex:=Control.new();flex.size_flags_horizontal=Control.SIZE_EXPAND_FILL;flex.mouse_filter=Control.MOUSE_FILTER_IGNORE;lower.add_child(flex)
	icon(lower,Art.texture("ui/polish_crystal"),Vector2(23,29))
	energy_bar=ProgressBar.new();energy_bar.custom_minimum_size=Vector2(158,11);energy_bar.size_flags_vertical=Control.SIZE_SHRINK_CENTER;energy_bar.show_percentage=false;energy_bar.mouse_filter=Control.MOUSE_FILTER_IGNORE
	var rail:=StyleBoxFlat.new();rail.bg_color=Color("284f67");rail.set_corner_radius_all(5)
	var fill:=StyleBoxFlat.new();fill.bg_color=Color("69e2fa");fill.set_corner_radius_all(5)
	energy_bar.add_theme_stylebox_override("background",rail);energy_bar.add_theme_stylebox_override("fill",fill);lower.add_child(energy_bar)
	energy_label=text(lower,"0 / 100",15,86)
	extras_label=text(lower,"",14,85);extras_label.add_theme_color_override("font_color",Color("e4bbef"))
	bar=ProgressBar.new();bar.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE);bar.offset_top=-3;bar.offset_bottom=0;bar.show_percentage=false;bar.mouse_filter=Control.MOUSE_FILTER_IGNORE
	var progress_fill:=fill.duplicate();progress_fill.bg_color=accents[game.level];bar.add_theme_stylebox_override("background",rail);bar.add_theme_stylebox_override("fill",progress_fill);add_child(bar)
	refresh()

func pulse(label:Control,color:=Color.WHITE) -> void:
	label.pivot_offset=label.size/2
	label.scale=Vector2.ONE*1.12;label.modulate=color
	var tween:=label.create_tween().set_parallel(true);tween.tween_property(label,"scale",Vector2.ONE,.22);tween.tween_property(label,"modulate",Color.WHITE,.28)

func refresh() -> void:
	if not is_instance_valid(game.hero):return
	var powers:Node=game.hero.powers
	if is_instance_valid(game.navigation):route_label.text=game.navigation.guidance()
	heart_label.text="♥".repeat(game.hearts)+"♡".repeat(maxi(0,(4 if game.selected==2 else 3)-game.hearts))
	star_label.text="%d / 3"%game.stars;coin_label.text=str(game.coins)
	time_label.text="%02d:%02d"%[int(ceil(game.time_left))/60,int(ceil(game.time_left))%60]
	if last_hearts>=0 and game.hearts!=last_hearts:pulse(heart_label,Color("ffa7ad"))
	if last_stars>=0 and game.stars!=last_stars:pulse(star_label,Color("fff0a2"))
	if last_coins>=0 and game.coins!=last_coins:pulse(coin_label,Color("ffde7e"))
	last_hearts=game.hearts;last_stars=game.stars;last_coins=game.coins
	if power_id!=powers.equipped:
		power_id=powers.equipped
		if power_id.is_empty():power_icon.texture=Art.texture("ui/polish_empty")
		else:
			var atlas:=AtlasTexture.new();atlas.atlas=Art.texture("ui/powers");atlas.region=Rect2(powers.IDS.find(power_id)*96,0,96,96);power_icon.texture=atlas
		pulse(power_icon)
	power_label.text="Q · "+(powers.definitions[power_id].title+" ×%d"%powers.charges if not power_id.is_empty() else "Recoge un orbe")
	var effects:Array[String]=[]
	for kind in powers.timers:
		if powers.active(kind):effects.append("%s %.1fs"%[{"dash":"Impulso","shield":"Escudo","bounce":"Rebote","strike":"Golpe","glide":"Planeo"}[kind],powers.timers[kind]])
	active_label.text=" · ".join(effects.slice(0,2));active_label.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS;active_label.custom_minimum_size.x=230;active_label.clip_text=true
	if target_energy!=powers.energy:
		target_energy=powers.energy
		if is_instance_valid(energy_tween):energy_tween.kill()
		energy_tween=create_tween();energy_tween.tween_property(self,"display_energy",float(powers.energy),.18)
	energy_bar.value=display_energy;energy_label.text="F · LISTO" if powers.energy>=100 else "%d / 100"%int(powers.energy)
	extras_label.text="Extra ★ %d"%game.adventure.bonus_stars
	bar.value=game.hero.position.x/game.level_length*100
