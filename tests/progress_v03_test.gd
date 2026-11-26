extends SceneTree

const Progress=preload("res://scripts/systems/progress.gd")
var checks:=0
func _initialize() -> void:call_deferred("run")
func check(value:bool,text:String) -> void:
	checks+=1
	if not value:push_error("FAIL SAVE: "+text);quit(1);assert(value,text)
	print("PASS SAVE: "+text)
func run() -> void:
	var path:="res://.runtime/migration_test.json"
	var file:=FileAccess.open(path,FileAccess.WRITE)
	file.store_string(JSON.stringify({"version":2,"unlocked":3,"best":{"0":{"score":4300}},"hall":[{"hero":"NIKO","level":0,"score":4300,"seconds":23}]}));file.close()
	var progress:=Progress.new();progress.path=path;progress.load_data()
	check(progress.unlocked==3,"Migración conserva niveles desbloqueados")
	check(progress.legacy_best.size()==1 and progress.legacy_hall.size()==1,"Conserva récords históricos")
	check(FileAccess.file_exists(path+".v02.bak"),"Copia del guardado 0.2 antes de migrar")
	progress.record(2,"LUMA",3,395,2,1,4,1,7)
	var loaded:=Progress.new();loaded.path=path;loaded.load_data()
	check(loaded.unlocked==3 and loaded.best["2"].powers==7 and loaded.best["2"].bonus==4,"Carga estadísticas de aventura")
	check(loaded.legacy_hall.size()==1 and loaded.hall.size()==1,"Histórico y récord nuevo se conservan por separado")
	check(loaded.last_save_ok and loaded.save_data(),"Guardado atómico repetible")
	print("SAVE V03: %d verificaciones aprobadas"%checks);quit()
