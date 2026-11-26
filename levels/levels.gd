extends RefCounted
const AdventureLayout=preload("res://levels/adventure_layout.gd")

const TITLES = ["Bosque Saltarín", "Fábrica de Trampas", "Castillo del Caos"]
const OBJECTIVES = ["Explora el bosque · Reúne 3 estrellas · Busca el portal", "Activa el interruptor · Abre la compuerta · Reúne 3 estrellas", "Reúne 3 estrellas · Esquiva los ataques · Vence al Cubo"]

static func get_level(stage: int) -> Dictionary:
	var data := {"length": 5800.0 + stage*480, "time": [210.0,240.0,300.0][stage], "spawn":Vector2(120,530), "checkpoint":Vector2(3020,530)}
	var ground: Array[Rect2] = []
	var ledges: Array[Rect2] = []
	if stage==0:
		ground.assign([Rect2(0,590,1120,160),Rect2(1240,590,1050,160),Rect2(2420,590,1200,160),Rect2(3750,590,970,160),Rect2(4850,590,950,160)])
		ledges.assign([Rect2(560,475,230,32),Rect2(860,390,200,32),Rect2(1500,490,260,32),Rect2(1890,405,240,32),Rect2(2600,470,230,32),Rect2(2860,370,220,32),Rect2(3270,450,240,32),Rect2(3980,480,240,32),Rect2(4310,390,230,32),Rect2(5100,470,240,32)])
	elif stage==1:
		ground.assign([Rect2(0,590,980,160),Rect2(1110,590,1090,160),Rect2(2330,590,1210,160),Rect2(3670,590,1010,160),Rect2(4810,590,1470,160)])
		ledges.assign([Rect2(470,480,220,32),Rect2(770,385,180,32),Rect2(1300,470,210,32),Rect2(1690,385,220,32),Rect2(2610,470,220,32),Rect2(2910,370,230,32),Rect2(3240,465,200,32),Rect2(3910,485,210,32),Rect2(4230,390,260,32),Rect2(5150,475,230,32),Rect2(5520,390,210,32)])
	else:
		ground.assign([Rect2(0,590,1000,160),Rect2(1130,590,1160,160),Rect2(2420,590,1120,160),Rect2(3670,590,970,160),Rect2(4770,590,1990,160)])
		ledges.assign([Rect2(430,480,200,32),Rect2(750,390,200,32),Rect2(1390,475,240,32),Rect2(1780,375,220,32),Rect2(2640,470,220,32),Rect2(2920,370,230,32),Rect2(3290,455,180,32),Rect2(3900,475,220,32),Rect2(4230,380,220,32),Rect2(4990,485,230,32),Rect2(5740,470,240,32),Rect2(6320,470,240,32)])
	data.ground = ground
	data.ledges = ledges
	data.stars = [Vector2(950 if stage==0 else 850,335),Vector2(3020,315),Vector2(4410 if stage==0 else 4360,335 if stage==0 else 325)]
	data.hazards = [Rect2(ground[0].end.x,630,130,100),Rect2(ground[2].end.x,630,130,100),Rect2(ground[3].end.x,630,130,100)]
	data.enemies = [Vector2(1700,550),Vector2(3350,550),Vector2(5080,550)]
	data.mobile = Rect2(2250 if stage==0 else 2140,470,170,30)
	data.switch = Vector2(2040,570)
	data.gate = Rect2(2500,430,48,160)
	data.saws = [] if stage==0 else [Vector2(1540,535),Vector2(4050,530),Vector2(5410,500)]
	data.secrets = [Vector2(1990 if stage==0 else 1810,350 if stage==0 else 325),Vector2(5220,415)]
	var old_length:float=data.length
	data.length=AdventureLayout.length(stage)
	data.time=[420.0,450.0,480.0][stage]
	var plan:=AdventureLayout.plan(stage)
	# Append carefully spaced encounters to the existing onboarding terrain.
	# Water/lava bays are genuine gaps with floating bodies, never painted hazards.
	var cursor:=old_length
	var bays:Array=[]
	bays.append_array(plan.waters);bays.append_array(plan.terrain_gaps)
	bays.sort_custom(func(a,b):return a.position.x<b.position.x)
	for bay in bays:
		if bay.position.x>cursor:ground.append(Rect2(cursor,590,bay.position.x-cursor,160))
		cursor=bay.end.x
	ground.append(Rect2(cursor,590,data.length-cursor,160))
	var second:=AdventureLayout.x(stage,34500)
	var third:=AdventureLayout.x(stage,65000)
	ledges.append(Rect2(second-420,470,200,32))
	ledges.append(Rect2(second-120,370,240,32))
	ledges.append(Rect2(third-420,480,220,32))
	ledges.append(Rect2(third-120,390,240,32))
	data.stars=[data.stars[0],Vector2(second,315),Vector2(third,335)]
	if stage==2:
		ledges.append(Rect2(data.length-1020,470,240,32))
		ledges.append(Rect2(data.length-440,470,240,32))
	return data
