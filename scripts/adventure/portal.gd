extends Area2D

const Art=preload("res://scripts/systems/art.gd")
var game:Node
var elapsed:=0.0

func _ready() -> void:
 collision_layer=0;collision_mask=2
 var collider:=CollisionShape2D.new();var shape:=CircleShape2D.new();shape.radius=66
 collider.shape=shape;add_child(collider)
 body_entered.connect(func(body):
  if body==game.hero:try_finish())

func unlocked() -> bool:
 return game.stars==3 and (game.level<2 or game.boss.dead)

func try_finish() -> bool:
 if game.mode!="play" or not unlocked() or game.hero.position.distance_to(position)>92:return false
 game.total_stars+=game.stars
 game.finish(true)
 return true

func _process(delta:float) -> void:
 elapsed+=delta;queue_redraw()

func _draw() -> void:
 var ready:=unlocked()
 draw_circle(Vector2(0,-12),88+sin(elapsed*3)*5,Color(.35,1,.8,.16) if ready else Color(1,.85,.3,.12))
 draw_texture_rect(Art.prop(9),Rect2(-72,-108,144,190),false,Color.WHITE if ready else Color(.8,.8,.95))
 var box:=StyleBoxFlat.new();box.bg_color=Color(.03,.09,.16,.95);box.set_corner_radius_all(8)
 draw_style_box(box,Rect2(-106,-153,212,36))
 var title:="META · ABIERTA" if ready else "META · %d/3 ★"%game.stars
 draw_string(ThemeDB.fallback_font,Vector2(-99,-128),title,HORIZONTAL_ALIGNMENT_CENTER,198,20,Color("ffe58b"))
