extends RefCounted

# Compact adventure: retain authored encounters, shorten travel between them.
static func length(stage:int) -> float:return [66000.0,70000.0,74000.0][stage]

static func x(stage:int, value:float) -> float:
	if value<=6000:return value
	return 6000+(value-6000)*(length(stage)-6000)/([72000.0,78000.0,84000.0][stage]-6000)

static func plan(stage:int) -> Dictionary:
	var result:Dictionary={"pickups":[],"barriers":[],"gadgets":[],"checkpoints":[],"signs":[],"platforms":[],"robots":[],"waters":[],"terrain_gaps":[]}
	var names:Array=[
		[[6200,"Aprende Q: Superimpulso"],[15000,"Puentes frágiles y troncos"],[18000,"Terrazas del Superrebote"],[29000,"Lianas y rutas ocultas · E"],[37000,"El río de los hongos"],[55000,"¡Peligro! Se aproxima una roca"],[67000,"El último salto del bosque"]],
		[[6200,"Q: Golpe poderoso · Acero blindado"],[11000,"Cintas, prensas y engranajes"],[23000,"Láseres: espera la luz verde"],[28000,"Lleva la caja al botón"],[37000,"Escudo y precisión industrial"],[55000,"ALARMA · ¡Busca la salida!"],[68000,"Elevadores de la torre"]],
		[[6200,"Q: Planeo · Asciende por el viento"],[13000,"El suelo parpadea antes de desaparecer"],[23000,"Columnas del caos"],[39000,"Combina impulso y golpe"],[51000,"Puentes sobre lava"],[68000,"Ruta alta: riesgo y recompensa"],[81000,"Cubo Corrupto · Tres fases"]]
	][stage]
	for pair in names:result.signs.append({"x":x(stage,pair[0]),"text":pair[1]})
	for value in range(6500,int([72000,78000,84000][stage])-2000,5500):result.checkpoints.append(Vector2(x(stage,value),590))
	for value in range(400,5600,280):result.pickups.append({"at":Vector2(value,525),"kind":"energy"})
	for value in range(7000,int([72000,78000,84000][stage])-1000,1300):
		result.pickups.append({"at":Vector2(x(stage,value),520),"kind":"energy"})
	var supplies:Array=[
		[[6400,"dash"],[17700,"bounce"],[28500,"glide"],[36500,"shield"],[55000,"dash"],[58400,"dash"],[67500,"bounce"]],
		[[6400,"strike"],[21000,"shield"],[32000,"dash"],[37000,"glide"],[55000,"dash"],[58500,"shield"],[69000,"bounce"]],
		[[6400,"glide"],[12000,"shield"],[22000,"bounce"],[39600,"dash"],[41600,"strike"],[50500,"glide"],[68000,"bounce"],[81800,"strike"],[81950,"shield"]]
	][stage]
	for supply in supplies:result.pickups.append({"at":Vector2(x(stage,supply[0]),540),"kind":"power","power":supply[1],"renewable":true})
	var walls:Array=[[[7000,"dash"],[59000,"dash"]],[[7000,"strike"]],[[7100,"glide"],[40200,"dash"],[42200,"strike"]]][stage]
	for wall in walls:result.barriers.append({"x":x(stage,wall[0]),"power":wall[1]})
	if stage==0:
		for value in [11500,15000,22000,45500,69000]:
			result.gadgets.append({"kind":"bridge","at":Vector2(x(stage,value),470),"size":Vector2(220,28)})
		for value in [9600,25000,41000,49500]:result.gadgets.append({"kind":"log","at":Vector2(x(stage,value),525),"size":Vector2(95,64)})
		for value in [17000,36500,68500]:result.gadgets.append({"kind":"mushroom","at":Vector2(x(stage,value),570),"size":Vector2(110,28)})
		for value in [29000,47000]:result.gadgets.append({"kind":"rope","at":Vector2(x(stage,value),190),"size":Vector2(1,1)})
		for value in [35500,52000]:
			result.waters.append(Rect2(x(stage,value),610,850,110))
			for i in 4:result.gadgets.append({"kind":"float","at":Vector2(x(stage,value)+i*210,540-i%2*45),"size":Vector2(165,28),"phase":float(i)})
		result.platforms.append(Rect2(x(stage,18500),140,260,32))
		result.pickups.append({"at":Vector2(x(stage,18500)+130,95),"kind":"bonus"})
	elif stage==1:
		for value in [10000,15000,45000,66000]:result.gadgets.append({"kind":"conveyor","at":Vector2(x(stage,value),585),"size":Vector2(470,28),"direction":-1.0 if value==15000 else 1.0})
		for value in [12000,18000,47000,61000]:result.gadgets.append({"kind":"press","at":Vector2(x(stage,value),380),"size":Vector2(110,210),"period":5.5})
		for value in [23500,24500,37500,59000]:result.gadgets.append({"kind":"laser","at":Vector2(x(stage,value),390),"size":Vector2(28,200),"period":4.8})
		for value in [14000,35000,62000]:result.gadgets.append({"kind":"gear","at":Vector2(x(stage,value),515),"size":Vector2(90,90)})
		for value in [48000,69000]:result.robots.append({"at":Vector2(x(stage,value),550),"behavior":"shooter"})
		result.robots.append({"at":Vector2(x(stage,27700),550),"behavior":"guard"})
		result.plate={"crate":Vector2(x(stage,28200),550),"at":Vector2(x(stage,28500),575),"gate":x(stage,29000)}
	else:
		result.checkpoints.append(Vector2(length(stage)-1450,590))
		result.pickups.append({"at":Vector2(length(stage)-1000,415),"kind":"power","power":"strike","renewable":true})
		result.pickups.append({"at":Vector2(length(stage)-850,415),"kind":"heart","renewable":true})
		result.pickups.append({"at":Vector2(length(stage)-1250,540),"kind":"power","power":"shield","renewable":true})
		result.gadgets.append({"kind":"wind","at":Vector2(x(stage,7100)-430,170),"size":Vector2(320,420)})
		for value in [13000,14500,54000,69000]:result.gadgets.append({"kind":"fade","at":Vector2(x(stage,value),455),"size":Vector2(200,28),"period":4.5})
		for value in [23000,28000,46000,74000]:result.gadgets.append({"kind":"column","at":Vector2(x(stage,value),380),"size":Vector2(110,210),"period":6.0})
		for value in [18000,32000,72000]:result.gadgets.append({"kind":"laser","at":Vector2(x(stage,value),390),"size":Vector2(28,200),"period":5.5})
		for value in [51000,58000]:
			result.waters.append(Rect2(x(stage,value),610,850,110))
			for i in 4:result.gadgets.append({"kind":"float","at":Vector2(x(stage,value)+i*210,540-i%2*40),"size":Vector2(165,28),"phase":float(i)})
		result.platforms.append(Rect2(x(stage,68500),140,260,32))
		result.pickups.append({"at":Vector2(x(stage,68500)+130,95),"kind":"bonus"})
		result.robots.append({"at":Vector2(x(stage,76000),550),"behavior":"shooter"})
	for value in range(8500,int([72000,78000,84000][stage])-4000,8000):
		result.gadgets.append({"kind":"falling","at":Vector2(x(stage,value),440),"size":Vector2(170,28)})
		result.gadgets.append({"kind":"lift","at":Vector2(x(stage,value+900),470),"size":Vector2(180,28),"phase":float(value%7)})
		result.platforms.append(Rect2(x(stage,value+1450),390,240,32))
		result.pickups.append({"at":Vector2(x(stage,value+1450)+120,340),"kind":"bonus"})
	result.chase={"start":x(stage,56000),"end":x(stage,65000),"duration":65.0} if stage<2 else {}
	# Short, paced encounters between the authored set pieces. Reserve safe
	# landing/refill/checkpoint areas, so a required power is never in a pit.
	for value in range(8500,int([72000,78000,84000][stage])-2200,1500):
		var at:=x(stage,value)
		var reserved:=absf(at-x(stage,34500))<650 or absf(at-x(stage,65000))<650
		for point in result.checkpoints:
			if absf(point.x-at)<600:reserved=true
		for pickup in result.pickups:
			if pickup.kind=="power" and absf(pickup.at.x-at)<700:reserved=true
		for wall in result.barriers:
			if absf(wall.x-at)<650:reserved=true
		for bay in result.waters:
			if at>bay.position.x-500 and at<bay.end.x+500:reserved=true
		if stage==1 and value>27300 and value<29600:reserved=true
		if reserved:continue
		var index:=int(value/900)%5
		if index in [0,1,3]:
			result.terrain_gaps.append(Rect2(at,590,110+index*10,160))
			if index==1:result.gadgets.append({"kind":"bridge" if stage==0 else "fade","at":Vector2(at-10,560),"size":Vector2(160,28),"period":5.5})
		elif index==2:
			result.gadgets.append({"kind":"log" if stage==0 else "press" if stage==1 else "column","at":Vector2(at,525 if stage==0 else 380),"size":Vector2(90,64 if stage==0 else 210),"period":6.0})
		else:
			result.platforms.append(Rect2(at,470,180,32))
			result.platforms.append(Rect2(at+290,370,180,32))
			result.pickups.append({"at":Vector2(at+380,320),"kind":"bonus"})
	add_recovery_hearts(result,stage)
	return result

static func add_recovery_hearts(plan:Dictionary,stage:int) -> void:
	var stations:Array[Vector2]=[Vector2(2800,590)]
	stations.append_array(plan.checkpoints)
	for station in stations:
		for offset in [-160,160,-320,320,-480,480]:
			var point:=station+Vector2(offset,-45)
			if point.x<800 or point.x>length(stage)-1700:continue
			var safe:=true
			for gap in plan.waters+plan.terrain_gaps:
				if point.x>gap.position.x-80 and point.x<gap.end.x+80:safe=false
			for trap in plan.gadgets:
				if trap.kind in ["press","column","laser","gear","log","wind"] and Rect2(trap.at,trap.size).grow(180).has_point(point):safe=false
			for robot in plan.robots:
				if point.distance_to(robot.at)<220:safe=false
			for enemy_x in [1700,3350,5080]:
				if absf(point.x-enemy_x)<200:safe=false
			for wall in plan.barriers:
				if absf(point.x-wall.x)<190:safe=false
			for pickup in plan.pickups:
				if point.distance_to(pickup.at)<95:safe=false
			if stage>0 and absf(point.x-2500)<150:safe=false
			if not safe:continue
			plan.pickups.append({"at":point,"kind":"heart","renewable":false})
			break
