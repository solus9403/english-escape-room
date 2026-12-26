extends "res://panel.gd"
const Cases=preload("cases.gd")
const Save=preload("save.gd")
var p=preload("pilot.gd").new()
var music=AudioStreamPlayer.new()
var fx=AudioStreamPlayer.new()
var feet=AudioStreamPlayer.new()
var stride=0
var voice=AudioStreamPlayer.new()
var d
var r=0
var c
var room
var pads
var paused=false
var sequence=[]
func resume():
	paused=false
	super()
var pool=[]
var sounds={}
var cursor=0
func sample(id):
	var path="res://assets/"+str(id)+".wav"
	if not sounds.has(path):sounds[path]=load(path)
	return sounds[path]
func step_sound():
	stride=(stride+1)%4
	var surface=room.surface(room.to_local(p.position))
	feet.stream=sample(surface+str(stride))
	feet.pitch_scale=randf_range(.94,1.045)
	feet.volume_db=linear_to_db(d.fx*.9)
	feet.play()
func sfx(id):
	if str(id)=="0":
		step_sound()
		return
	if pool.is_empty():
		for i in 6:
			var a=AudioStreamPlayer.new()
			add_child(a)
			pool.append(a)
	var player=pool[cursor]
	cursor=(cursor+1)%pool.size()
	player.pitch_scale=randf_range(.95,1.055) if str(id) in ["3","5","slip","click","ratchet"] else 1.0
	player.volume_db=linear_to_db(d.fx*(.56 if str(id) in ["slip","click","ratchet"] else .83))
	player.stream=sample(id)
	player.play()
func pause_game():
	paused=true
	page("PAUSED    /    일시정지")
	label(c.goals[r],21,mint)
	label("WASD 또는 ↑↓ 이동   •   ←→ 회전   •   E 또는 클릭 조사   •   F 전체 화면\n조작 전환 후 화면 버튼과 우클릭 드래그 사용 가능",18)
	for i in 3:
		var h=row()
		label(["효과음","배경음","마우스 감도"][i],21,white,h)
		var slider=HSlider.new()
		slider.custom_minimum_size=Vector2(360,34)
		slider.max_value=100
		slider.value=[d.fx*100,d.music*100,d.sens*20000][i]
		slider.value_changed.connect(change.bind(i))
		h.add_child(slider)
	var line=row()
	btn("그래픽  "+("낮음" if d.low else "기본"),action.bind(0),line)
	btn("화면 조작 전환",Callable(self,"toggle"),line)
	btn("안전 위치",action.bind(1),line)
	if d.school:
		line=row()
		btn("모둠 관리   T",teams,line,gold)
		btn("+5분",action.bind(2),line)
		btn("연습 "+("ON" if d.practice else "OFF"),action.bind(3),line)
		btn("진행 보조",support,line)
	line=row()
	btn("저장 후 처음으로",action.bind(4),line)
	btn("계속하기",resume,line,mint)
func change(v,i):
	match i:
		0:d.fx=v/100
		1:
			d.music=v/100
			music.volume_db=linear_to_db(d.music)
		2:
			d.sens=maxf(.0004,v/20000)
			p.speed=d.sens
func action(i):
	match i:
		0:d.low=not d.low
		2:d.time+=300
		3:d.practice=not d.practice
		4:
			Save.write(d)
			music.stop()
			voice.stop()
			call("menu")
			return
		5:
			d.stage=0
			d.keys.erase(r)
			d.locked.erase(r)
			for j in 3:d.found.erase(r*3+j)
			for t in d.teams:
				t.answers.erase(r)
				for k in 6:t.marks.erase(r*10+k)
		6:
			for j in 3:
				if not d.found.has(r*3+j):d.found.append(r*3+j)
			if r<4 and not d.keys.has(r):d.keys.append(r)
			d.stage=3
	if i in [0,1,5,6]:call("load_room")
	if i in [1,5,6]:resume()
	else:pause_game()
func support():
	page("교사 진행 보조")
	btn("현재 방 처음부터  /  해당 방 답안과 채점 초기화",action.bind(5))
	if r in d.locked:
		label(c.solution(r),26,gold)
		btn("이 방 통과 처리",action.bind(6))
	else:btn("모둠 답안 확정 후 해설 보기",teams)
func teams():
	paused=true
	page("TEAMS     /     %02d"%(r+1))
	var locked=r in d.locked
	if locked:
		label(c.solution(r),23,mint)
		label("각 단원 +100   /   방 +300   /   최종 +500   /   말하기 +100   /   오답 -30",17)
	else:label("모둠 이름과 공식 답안을 입력하세요. 모르면 ‘?’로 제출하세요.",20)
	for t in d.teams:
		var h=row()
		var namebox=field(t.name,128,h)
		namebox.max_length=12
		namebox.text_changed.connect(func(v):t.name=v)
		var f=field(t.answers.get(r,""),180,h)
		f.editable=not locked
		f.text_changed.connect(func(v):t.answers[r]=v)
		if locked:
			var tags=c.units[r].split("   ") if r<4 else []
			var names=[tags[0],tags[1],tags[2],"방","말하기","오답"] if r<4 else ["","","","최종","말하기","오답"]
			for j in 6:
				if names[j]=="":continue
				btn(("[O] " if t.marks.has(10*r+j) else "")+names[j],mark.bind(t,j),h,mint if t.marks.has(10*r+j) else "284960",17)
		label("%d점"%Save.score(t),19,gold,h)
	var h=row()
	if not locked:btn("전원 확정 및 정답 공개",lock_answers,h,gold)
	else:btn("답안 수정",unlock_answers,h)
	btn("말하기",speaking,h)
	btn("결과 저장",report,h)
	btn("진행 보조",support,h)
func mark(t,j):
	var k=r*10+j
	if t.marks.has(k):t.marks.erase(k)
	else:t.marks[k]=[100,100,100,500 if r==4 else 300,100,-30][j]
	Save.write(d)
	teams()
func lock_answers():
	for t in d.teams:
		if t.answers.get(r,"").strip_edges()=="":
			page("빈 답안이 있습니다.")
			btn("돌아가기",teams)
			return
	d.locked.append(r)
	Save.write(d)
	teams()
func unlock_answers():
	d.locked.erase(r)
	teams()
func speaking():
	page("BONUS    /    짝과 영어로 묻고 답하세요")
	label(["Whose watch is this?","What's your favorite subject?","What would you like?","What will you do this winter?","Where are you from?"][r],32)
	label("각자의 답을 말하면 교사가 말하기 점수를 체크합니다.",21,mint)
	btn("채점표",teams)
func report():
	Save.report(d)
	page("CSV 저장",not d.done)
	label("브라우저 다운로드" if OS.has_feature("web") else ProjectSettings.globalize_path("user://results.csv"),16)
	btn("돌아가기",results if d.done else teams)
func results():
	paused=true
	page("ESCAPED     /     ROOM 12",false)
	label(("연습 완료" if d.practice else ("시간 초과 후 탈출" if d.expired else "탈출 성공"))+"     •     %d초 남음"%int(d.time),24,mint)
	if d.school:
		for t in d.teams:label("%s     /     %d점     /     힌트 %d회"%[t.name,Save.score(t),t.hints],20)
		btn("결과 저장",report)
	else:label("%d점   /   오답 %d회   /   힌트 %d회"%[2900-d.mistakes*30-d.hints*50,d.mistakes,d.hints])
	var h=row()
	for j in 4:btn("복습  %d"%(j+1),review.bind(j),h)
	btn("처음으로",action.bind(4),h,gold)
func review(j):
	page("LESSONS    /    "+c.units[j],false)
	for i in 3:label(c.notes[j][i],18 if i==2 else 21)
	btn("결과",results)
func hints():
	page("HINT     /     "+c.titles[r])
	var level=d.levels.get(r,0)
	for j in level:label("%d    %s"%[j+1,c.hints[r][j]],20)
	if level<3:
		label("다음 힌트   -50점",20,gold)
		var h=row()
		if d.school:
			for i in d.teams.size():
				var t=d.teams[i]
				if t.hints<3:btn("%d조 · %d"%[i+1,3-t.hints],use_hint.bind(i),h)
			btn("교사 도움",use_hint.bind(-1))
		else:btn("힌트 열기",use_hint.bind(0))
func use_hint(i):
	if i>=0:
		d.teams[i].hints+=1
		d.hints+=1
	d.levels[r]=d.levels.get(r,0)+1
	Save.write(d)
	hints()
