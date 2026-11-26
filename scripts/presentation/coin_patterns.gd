extends RefCounted

const Config=preload("res://resources/presentation/coins.tres")

static func arc(start:Vector2,span:float,height:float,count:=5) -> Array[Vector2]:
	var points:Array[Vector2]=[]
	for i in count:
		var t:=float(i)/maxi(1,count-1)
		points.append(start+Vector2(span*t,-sin(t*PI)*height))
	return points

static func cluster(rect:Rect2) -> Array[Vector2]:
	var points:Array[Vector2]=[]
	var count:=clampi(int((rect.size.x-36)/Config.spacing),2,4)
	var width:float=(count-1)*Config.spacing
	for i in count:points.append(Vector2(rect.get_center().x-width/2+i*Config.spacing,rect.position.y-54))
	return points

static func safe(point:Vector2,game:Node,plan:Dictionary) -> bool:
	if point.y<30 or point.y>565 or point.x<100 or point.x>game.level_length-60:return false
	for star in game.data.stars:
		if point.distance_to(star)<72:return false
	for item in plan.pickups:
		if point.distance_to(item.at)<(52 if item.kind=="energy" else 70):return false
	for wall in plan.barriers:
		if absf(point.x-wall.x)<145:return false
	if game.level>0 and absf(point.x-game.data.gate.position.x)<110:return false
	for trap in plan.gadgets:
		if trap.kind in ["press","column","laser","gear","log"]:
			var danger:Rect2=Rect2(trap.at,trap.size).grow(90 if trap.kind!="log" else 200)
			if danger.has_point(point):return false
	for solid in game.platforms:
		if solid.grow(12).has_point(point):return false
	return true

static func build(game:Node,plan:Dictionary) -> Array[Dictionary]:
	var candidates:Array[Dictionary]=[]
	for p in arc(Vector2(330,522),350,88,6):candidates.append({"at":p,"pattern":"tutorial_arc"})
	var grounds:Array=game.data.ground
	for i in range(grounds.size()-1):
		var left:Rect2=grounds[i];var right:Rect2=grounds[i+1]
		var gap:=right.position.x-left.end.x
		if gap>0 and gap<=190:
			for p in arc(Vector2(left.end.x-70,left.position.y-Config.ground_clearance),gap+140,Config.jump_height,5):candidates.append({"at":p,"pattern":"gap_arc"})
	var platforms:Array=[]
	platforms.append_array(game.data.ledges);platforms.append_array(plan.platforms)
	for i in platforms.size():
		if i%Config.platform_every!=0:continue
		for p in cluster(platforms[i]):candidates.append({"at":p,"pattern":"platform_cluster"})
	for p in arc(Vector2(game.level_length-620,520),350,100,6):candidates.append({"at":p,"pattern":"portal_guide"})
	var result:Array[Dictionary]=[]
	var cells:Dictionary={}
	for item in candidates:
		var p:Vector2=item.at
		var key:=Vector2i(roundi(p.x/35),roundi(p.y/35))
		if not cells.has(key) and safe(p,game,plan):
			cells[key]=true;result.append(item)
			if result.size()>=Config.max_coins:break
	return result
