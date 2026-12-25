extends RefCounted
const SLOT="user://nations.json"
const BACKUP="user://nations.previous.json"
const TEMP="user://nations.tmp"
static func save(s:Dictionary):
	var f=FileAccess.open(TEMP,FileAccess.WRITE)
	if f==null:return false
	f.store_string(JSON.stringify(s));f.flush();f.close()
	# Keep the last completed save. A temp file never becomes the sole valid save.
	if FileAccess.file_exists(SLOT):
		var old=FileAccess.get_file_as_string(SLOT)
		if JSON.parse_string(old) is Dictionary:
			var backup=FileAccess.open(BACKUP+".tmp",FileAccess.WRITE)
			if backup:
				backup.store_string(old);backup.flush();backup.close()
				DirAccess.rename_absolute(BACKUP+".tmp",BACKUP)
	return DirAccess.rename_absolute(TEMP,SLOT)==OK
static func load_into(g):
	for path in [SLOT,BACKUP]:
		if FileAccess.file_exists(path):
			var d=JSON.parse_string(FileAccess.get_file_as_string(path))
			if g.restore(d):return true
	return false
static func clear():
	for path in [SLOT,BACKUP,TEMP]:
		if FileAccess.file_exists(path):DirAccess.remove_absolute(path)
static func settings():
	var a={"sound":true,"haptic":true,"motion":false,"speed":1,"contrast":false,"text":0,"intro":false,"advisor":true}
	if FileAccess.file_exists("user://settings.json"):
		var d=JSON.parse_string(FileAccess.get_file_as_string("user://settings.json"))
		if d is Dictionary:a.merge(d,true)
	return a
static func write_settings(a):
	var f=FileAccess.open("user://settings.tmp",FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(a));f.flush();f.close();DirAccess.rename_absolute("user://settings.tmp","user://settings.json")
