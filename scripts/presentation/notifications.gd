extends Control

var card:PanelContainer
var title_label:Label
var body_label:Label
var queue:Array[Dictionary]=[]
var current:Dictionary={}
var remaining:=0.0
var seen:Dictionary={}
var animation:Tween
var clock:=0.0

func _ready() -> void:
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	size=Vector2(1280,720)
	card=PanelContainer.new();card.position=Vector2(24,128);card.size=Vector2(410,92);card.mouse_filter=Control.MOUSE_FILTER_IGNORE
	var style:=StyleBoxFlat.new();style.bg_color=Color(.035,.1,.17,.95);style.border_color=Color("76cfd5");style.set_border_width_all(2);style.set_corner_radius_all(14)
	style.content_margin_left=18;style.content_margin_right=18;style.content_margin_top=12;style.content_margin_bottom=14
	style.shadow_size=5;style.shadow_color=Color(0,0,0,.25)
	card.add_theme_stylebox_override("panel",style);add_child(card)
	var column:=VBoxContainer.new();column.mouse_filter=Control.MOUSE_FILTER_IGNORE;column.add_theme_constant_override("separation",5);card.add_child(column)
	title_label=Label.new();title_label.add_theme_font_size_override("font_size",15);title_label.add_theme_color_override("font_color",Color("ffe6a1"));title_label.mouse_filter=Control.MOUSE_FILTER_IGNORE;column.add_child(title_label)
	body_label=Label.new();body_label.custom_minimum_size=Vector2(370,40);body_label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;body_label.add_theme_font_size_override("font_size",18);body_label.mouse_filter=Control.MOUSE_FILTER_IGNORE;column.add_child(body_label)
	card.hide()

func push(id:String,text:String,priority:=40,duration:=3.5,heading:="AVENTURA",once:=false) -> void:
	if text.is_empty():return
	if current.get("id","")==id:
		remaining=maxf(remaining,duration);body_label.text=text;return
	if once and seen.has(id):return
	for entry in queue:
		if entry.id==id:entry.text=text;return
	var entry:Dictionary={"id":id,"text":text,"priority":priority,"duration":duration,"heading":heading,"expires":clock+duration+2}
	if current.is_empty() or priority>int(current.get("priority",0)):
		if not current.is_empty() and remaining>1 and int(current.priority)<priority:queue.append(current.duplicate())
		show_entry(entry)
	else:
		queue.append(entry)
		queue.sort_custom(func(a,b):return a.priority>b.priority)
		if queue.size()>6:queue.resize(6)
	if once:seen[id]=true

func show_entry(entry:Dictionary) -> void:
	current=entry;remaining=entry.duration
	title_label.text=entry.heading;body_label.text=entry.text
	var box:StyleBoxFlat=card.get_theme_stylebox("panel").duplicate();box.border_color=Color("ff9876") if entry.priority>=90 else Color("ffdf7d") if entry.priority>=70 else Color("76cfd5")
	card.add_theme_stylebox_override("panel",box)
	if is_instance_valid(animation):animation.kill()
	card.modulate.a=0;card.position.y=138;card.show()
	animation=create_tween().set_parallel(true)
	animation.tween_property(card,"modulate:a",1.0,.16)
	animation.tween_property(card,"position:y",128.0,.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

func _process(delta:float) -> void:
	clock+=delta
	if current.is_empty():return
	remaining-=delta
	if remaining>0:return
	current={}
	while not queue.is_empty():
		var entry:Dictionary=queue.pop_front()
		if entry.get("expires",clock+1)>clock:show_entry(entry);return
	if is_instance_valid(animation):animation.kill()
	animation=create_tween();animation.tween_property(card,"modulate:a",0.0,.2);animation.tween_callback(card.hide)

func reset_seen() -> void:
	seen.clear();queue.clear();current={};remaining=0
	if is_instance_valid(card):card.hide()
