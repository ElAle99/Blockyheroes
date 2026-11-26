extends RefCounted

var path := "user://progress_v2.json"
var unlocked := 1
var best: Dictionary = {}
var hall: Array = []
var last_save_ok := true
var legacy_best:Dictionary={}
var legacy_hall:Array=[]

func load_data() -> void:
	if not FileAccess.file_exists(path): return
	var parser:=JSON.new()
	if parser.parse(FileAccess.get_file_as_string(path)) != OK:return
	var data = parser.data
	if not data is Dictionary or int(data.get("version",0)) not in [2,3]: return
	unlocked = clampi(int(data.get("unlocked",1)), 1, 3)
	if int(data.get("version",0))==2:
		legacy_best=data.get("best",{}) if data.get("best",{}) is Dictionary else {}
		legacy_hall=data.get("hall",[]) if data.get("hall",[]) is Array else []
		best={};hall=[]
		if not FileAccess.file_exists(path+".v02.bak"):DirAccess.copy_absolute(path,path+".v02.bak")
		return
	best = data.get("best", {}) if data.get("best", {}) is Dictionary else {}
	hall = data.get("hall", []) if data.get("hall", []) is Array else []
	legacy_best=data.get("legacy_best",{}) if data.get("legacy_best",{}) is Dictionary else {}
	legacy_hall=data.get("legacy_hall",[]) if data.get("legacy_hall",[]) is Array else []

func record(stage: int, hero_name: String, stars: int, seconds: float, hearts: int, secrets:=0, bonus:=0, deaths:=0, powers:=0, coins:=0) -> int:
	var score := maxi(0, stars * 1000 + hearts * 200 + maxi(0, 1800 - int(seconds)*3) + secrets*250 + bonus*150 - deaths*50 + coins*20)
	unlocked = maxi(unlocked, mini(3, stage+2))
	var key := str(stage)
	if score > int(best.get(key, {}).get("score",0)):
		best[key] = {"score":score,"seconds":snappedf(seconds,0.1),"stars":stars,"hero":hero_name,"bonus":bonus,"deaths":deaths,"powers":powers,"coins":coins}
	hall.append({"level":stage,"hero":hero_name,"score":score,"seconds":snappedf(seconds,0.1),"version":"0.3.1","coins":coins})
	hall.sort_custom(func(a,b): return a.score > b.score)
	if hall.size() > 10: hall.resize(10)
	last_save_ok=save_data()
	return score

func save_data() -> bool:
	var file := FileAccess.open(path + ".tmp", FileAccess.WRITE)
	if file == null: return false
	file.store_string(JSON.stringify({"version":3,"unlocked":unlocked,"best":best,"hall":hall,"legacy_best":legacy_best,"legacy_hall":legacy_hall}, "\t"))
	file.close()
	return DirAccess.rename_absolute(path + ".tmp", path) == OK
