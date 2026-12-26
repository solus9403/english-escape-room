extends RefCounted
static var path="user://room12.save"
static func fresh(n,school,count,minutes):
	var teams=[]
	for i in count:teams.append({"name":"모둠 %d"%(i+1),"answers":{},"marks":{},"hints":0})
	return {"school":school,"teams":teams,"seed":n,"time":minutes*60.0,"expired":false,"room":0,"stage":0,"found":[],"keys":[],"notes":"","mistakes":0,"hints":0,"low":false,"fx":.8,"music":.22,"sens":.0025,"levels":{},"practice":false,"done":false,"locked":[],"claimed":[]}
static func write(d):
	var f=FileAccess.open(path,FileAccess.WRITE)
	if f:f.store_var(d)
static func read_save():
	if not FileAccess.file_exists(path):return null
	var f=FileAccess.open(path,FileAccess.READ)
	return f.get_var() if f else null
static func score(t):
	var points=-50*t.hints
	for k in t.marks:points+=t.marks[k]
	return points
static func report(d):
	var f=FileAccess.open("user://results.csv",FileAccess.WRITE)
	f.store_csv_line(["Room","Group","Score","Hints","Overtime","Practice","Marks","Answers"])
	for t in d.teams:
		f.store_csv_line([str(d.room+1),"'"+t.name,str(score(t)),str(t.hints),str(d.expired),str(d.practice),str(t.marks),str(t.answers)])
	f.close()
	if OS.has_feature("web"):JavaScriptBridge.download_buffer(FileAccess.get_file_as_bytes("user://results.csv"),"Room12.csv","text/csv")
