extends RefCounted

const SLOT="user://motel.sav"
const LOOP="user://endless.sav"
const SCHEMA=1

static func write(s,path=SLOT):
	var tmp=path+".tmp"
	var file=FileAccess.open(tmp,FileAccess.WRITE)
	if not file:
		return false
	file.store_var({"version":SCHEMA,"state":s})
	file.flush()
	if file.get_error()!=OK:
		return false
	file.close()
	if read_one(tmp).is_empty():
		return false
	var d=DirAccess.open("user://")
	if FileAccess.file_exists(path) and not read_one(path).is_empty():
		if d.rename(path,path+".bak")!=OK:
			return false
	return d.rename(tmp,path)==OK

static func read_one(path):
	if not FileAccess.file_exists(path):
		return {}
	var f=FileAccess.open(path,FileAccess.READ)
	if not f or f.get_length()<12 or f.get_length()>4000000:
		return {}
	var box=f.get_var(false)
	if box is Dictionary and box.get("version")==SCHEMA and box.get("state") is Dictionary:
		var s=box.state
		if s.has_all(["rooms","day","guests","phase","cash","rng"]) and s.rooms.size()==17:
			return s
	return {}

static func read_save(path=SLOT):
	var s=read_one(path)
	return read_one(path+".bak") if s.is_empty() else s
