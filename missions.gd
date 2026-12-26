extends "res://classroom.gd"
var dial=0
var minute=0
var pos=Vector2i.ZERO
var direction=0
var selected=-1
var typed=""
func found_count():
	var count=0
	for i in 3:
		if r*3+i in d.found:count+=1
	return count
func inspect(i):
	legacy(i)
func legacy(i):
	if i<5:
		var cue=[[null,"slip","fold","clasp",2],[3,"slip","book","ratchet","click"],["book","slip",null,"fold","clasp"],["camera","fold","book","wind","clasp"],[6,6,6,"click","ratchet"]][r][i]
		if cue!=null:sfx(cue)
	elif d.stage<2:sfx("bolt")
	if i<3:
		var k=r*3+i
		if k not in d.found:d.found.append(k)
		Save.write(d)
		read(k,not c.tape(r,i))
		return
	if i==5 and d.stage==3:return
	if i==6:
		page("05   /   Hideout")
		label("시계를 맞춘 뒤 교실 뒤쪽 통로로 들어가세요.",23)
		return
	if found_count()!=3:
		page("단서   %d / 3"%found_count())
		label("01, 02, 03 조사대의 기록이 모두 필요합니다.")
		return
	if i==5:
		if d.stage!=2:
			page("LOCKED")
			label("04와 05 장치를 먼저 해결하세요.")
		elif r==4:keypad("")
		else:bag()
	elif i==3:
		if d.stage>0:
			if r==2:
				record_table()
				return
			page("04    /    확인 완료")
			label("05 장치를 조사하세요.")
			return
		sequence=[]
		selected=-1
		match r:
			0:identify()
			1:
				dial=1
				minute=0
				clockface()
			2:records()
			3:trail()
			4:archive()
	elif d.stage==0:
		page("05    /    LOCKED")
		label("04 장치와 연결되어 있습니다.")
	elif d.stage>=2:bag()
	else:
		match r:
			0:advance(2)
			1:hideout()
			2:keypad("")
			3:
				page("Treasure   /   목적지의 표식을 누르세요")
				var h=row()
				for j in 4:btn(c.places[j],check.bind(j==c.route,2),h)
			4:
				sequence=[]
				slots()
func read(k,show_text):
	var a=int(k/3)
	var b=k%3
	page("%02d    /    %s"%[a+1,c.sites[a][b]])
	if c.tape(a,b):
		if not show_text:
			label("Where are you from?     /     How do you spell your name?" if a==0 else "What's wrong?",25,mint)
			play(a)
		var h=row()
		btn("다시 듣기",play.bind(a),h,gold)
		btn("대본 보기",read.bind(k,true),h)
	if b!=2 or a in [2,4]:
		card_image(row(),a,b,218)
	if show_text:label(c.notes[a][b],22 if b==2 else 29)
	if a==r:label(c.leads[a][b],19,gold)
	var h=row()
	btn("기록장",journal,h)
	if a==0 and b==2:btn("사진 확대",portrait_list,h)
	if a==r and b==2:btn("목표 확인",objective,h)
func objective():
	page("MISSION")
	label(c.goals[r],22)
func play(a):
	room.run_tape()
	sfx(5)
	voice.stream=load("res://assets/%s%d.wav"%["a" if a==0 else "b",d.seed])
	voice.volume_db=linear_to_db(d.fx)
	voice.play()
func journal():
	sfx("book")
	page("FIELD NOTES     /     단서 기록장")
	label(c.goals[r],21,mint)
	var strip=row()
	for k in 3:
		var photo=card_image(strip,r,k,116)
		if r*3+k not in d.found:photo.modulate=Color(.26,.3,.4)
	for a in range(r+1):
		var h=row()
		label("%02d"%(a+1),20,gold,h)
		for b in 3:
			if a*3+b in d.found:btn(c.sites[a][b],read.bind(a*3+b,not c.tape(a,b)),h)
	label("내 메모",19)
	var f=field(d.notes,650)
	f.text_changed.connect(func(v):d.notes=v)
func bag():
	sfx("clasp")
	page("INVENTORY    /    열쇠 %d · 4"%d.keys.size())
	for j in d.keys:
		var h=row()
		card_image(h,j,[0,3,4,0][j],96)
		label("%s KEY     /     %s"%[c.keys[j],c.codes[d.seed][j]],26,gold,h)
		if j==r and d.stage==2:btn("출구에 사용",inspect.bind(5),h,mint)
	btn("수집한 자료",journal)
func use_key():
	if p.target()!=5 and p.position.distance_to(room.door.global_position)>3:
		page("출구 가까이에서 사용하세요.")
		return
	if r in d.keys and d.stage==2:advance(3)
func gate():
	if d.school and r not in d.locked:
		page("공식 제출 전")
		btn("모둠 답안 기록 및 확정",teams)
		return false
	return true
func wrong():
	if not d.school:d.mistakes+=1
	sfx(10)
	page("LOCKED    /    기록이 일치하지 않습니다.")
	label(["나라와 첫 글자만으로 부족합니다. 머리와 옷을 함께 보세요.","시계는 귀가 시각, 은신처는 같은 과목과 시각의 행입니다.","오전과 오후가 맞아도 음식이나 증상이 다를 수 있습니다.","취미와 계획이 모두 맞는 사람의 길을 따라가세요.","첫 칸, 마지막 칸, 이웃한 두 칸을 차례로 고정하세요."][r],20)
	if d.stage<2:btn("장치 다시 조작",inspect.bind(3+d.stage),null,gold)
	btn("기록장",journal)
func check(ok,next):
	if not gate():return
	if ok:advance(next)
	else:wrong()
func advance(n):
	d.stage=n
	if n==1:
		sfx([2,1,"ratchet","click",7][r])
		if r==0:sfx("bolt")
		if r==1:room.open_annex()
		page("04   /   UNLOCKED")
		var steps=row()
		card_image(steps,r,3,186)
		label("  →  ",32,mint,steps)
		card_image(steps,r,4,186)
		label(["잠금이 풀렸습니다. 05 서랍 손잡이를 당겨 열쇠를 꺼내세요.","뒤쪽에 열린 통로로 들어가 05에서 방과 물건을 찾으세요.","일치한 기록의 끝 숫자  %s  /  05 가방의 원통을 돌리세요."%c.trip_rows[[2,3,1][d.seed]][4] ,"05 보물 상자에 목적지를 표시하세요.","05에 열쇠를 순서대로 꽂으세요."][r],22)
	elif n==2:
		if r in [2,3]:sfx("bolt")
		room.reveal()
		if r<4:collect()
		else:
			sfx(7)
			page("KEYS READY")
			label("출구에서 열쇠 순서대로 숫자를 입력하세요.")
	else:
		sfx("vault" if r==4 else 1)
		room.unlock()
		resume()
	Save.write(d)
func collect():
	call("prepare_next")
	if r not in d.keys:d.keys.append(r)
	d.stage=2
	sfx(4)
	page("KEY FOUND")
	card_image(row(),r,[0,3,4,0][r],210)
	label(c.handoff[r],21,mint)
	label("%s KEY      /      %s"%[c.keys[r],c.codes[d.seed][r]],42,gold)
	label("출구를 조사하고 열쇠를 사용하세요.",22)
	Save.write(d)
func lost():
	page("Lost & Found    /    요원의 소지품을 가져가세요")
	label("Whose item is this?     /     "+c.agent[0],27,mint)
	var h
	for j in 8:
		if j%2==0:h=row()
		var a=c.agents[[5,3,1,7,2,6,4,0][j]]
		btn("%s     /     It's %s's."%[a[4],a[0]],check.bind(a==c.agent,1),h)
func clockface():
	page("Clock    /    귀가 시각을 맞추세요")
	var board=Control.new()
	board.custom_minimum_size=Vector2(720,220)
	stack.add_child(board)
	board.draw.connect(func():
		var o=Vector2(360,110)
		board.draw_circle(o,106,Color(white))
		for i in 12:board.draw_circle(o+Vector2.UP.rotated(i*PI/6)*92,4,Color(ink))
		board.draw_line(o,o+Vector2.UP.rotated((dial+minute/60.)*PI/6)*56,Color(ink),9)
		board.draw_line(o,o+Vector2.UP.rotated(minute*PI/30)*82,Color("cc5442"),6))
	var h=row()
	btn("시 +",tick.bind(true),h)
	label("%d:%02d"%[dial,minute],32,gold,h)
	btn("분 +10",tick.bind(false),h)
	btn("May I come in?",check.bind("%d:%02d"%[dial,minute]==c.table[1],1))
func tick(hour):
	if hour:dial=dial%12+1
	else:minute=(minute+10)%60
	sfx("ratchet" if hour else "click")
	room.set_time(dial,minute)
	clockface()
func hideout():
	page("Sure.    /    방을 고르고 물건 뒤를 확인하세요")
	var h
	for i in 6:
		if i%3==0:h=row()
		btn(c.timetable[i][2],choose_room.bind(i),h,gold if selected==i else "284960")
	h=row()
	for item in ["mirror","TV","chair","stove"]:btn(item,check.bind(selected==d.seed and item==c.table[3],2),h,mint)
func choose_room(i):
	selected=i
	hideout()
func record_table():
	page("Travel records")
	for a in c.trip_rows:label("%s → %s     /     %s + juice     /     %s     /     %s"%a,22)
func records():
	page("Records    /    사진 두 장을 시간 순서로 놓으세요")
	for a in c.trip_rows:label("%s → %s     /     %s + juice     /     %s     /     %s"%a,22)
	label("   →   ".join(sequence) if sequence else "AM      →      PM",25,mint)
	var h=row()
	for a in ["Movie","Tennis","Boat"]:
		if a not in sequence:btn(a,append_photo.bind(a),h)
	btn("초기화",inspect.bind(3),h)
	if sequence.size()==2:btn("순서 확정",match_record,null,gold)
func append_photo(a):
	sfx("slip")
	if sequence.size()>=2:return
	sequence.append(a)
	records()
func keypad(v):
	typed=v
	sfx(6)
	page("PIN    /    "+("EXIT" if r==4 else "Suitcase"))
	if r==4:
		var tray=row()
		for j in c.order:card_image(tray,j,[0,3,4,0][j],94)
		btn("열쇠 숫자 대조",bag)
	label(typed+"—".repeat((4 if r==4 else 1)-typed.length()),36,gold)
	for j in 3:
		var h=row()
		for i in 3:
			var digit=str(1+j*3+i)
			btn("    "+digit+"    ",press.bind(digit),h)
	var line=row()
	btn("지우기",keypad.bind(""),line)
	btn("0",press.bind("0"),line)
	btn("OPEN",check.bind((d.keys.size()==4 and typed==c.pin) if r==4 else typed==c.trip_rows[[2,3,1][d.seed]][4],3 if r==4 else 2),line,gold)
func press(v):
	if typed.length()<(4 if r==4 else 1):keypad(typed+v)
func reset_map():
	pos=Vector2i.ZERO
	direction=0
	town()
func location():
	return [Vector2i(-1,1),Vector2i(1,1),Vector2i(1,2),Vector2i(-1,2)].find(pos)
func town():
	page("Town map    /    북쪽을 보고 출발합니다")
	label(c.people[c.route]+"    /    "+c.paths[c.route]+"    /    Then go one block.",21,mint)
	for y in [2,1,0]:
		var h=row()
		for x in [-1,0,1]:
			var cell=[["·","START","·"],["Bank","+","Park"],["Market","+","Museum"]][y][x+1]
			var here=pos==Vector2i(x,y)
			var l=label((["↑  ","→  ","↓  ","←  "][direction] if here else "")+cell,26,ink if here else white,h)
			l.custom_minimum_size=Vector2(186,67)
			l.add_theme_stylebox_override("normal",style(gold if here else "284960"))
	var h=row()
	btn("Turn left",move_map.bind(-1),h)
	btn("Go straight",move_map.bind(0),h,mint)
	btn("Turn right",move_map.bind(1),h)
	btn("초기화",reset_map,h)
	btn("도착 확인",check.bind(location()==c.route,1))
func move_map(v):
	sfx("click" if v else "ratchet")
	if v:direction=(direction+v+4)%4
	else:
		var nxt=pos+[Vector2i.UP*-1,Vector2i.RIGHT,Vector2i.UP,Vector2i.LEFT][direction]
		if abs(nxt.x)<=1 and nxt.y>=0 and nxt.y<=2:pos=nxt
	town()
func archive():
	page("Archive    /    앞선 네 방의 기록을 순서대로 복원하세요")
	label("Country    /    Subject    /    Food    /    Winter",22,mint)
	var options=[c.agents.slice(0,3).map(func(a):return a[1]),["Art","Music","Math"],["spaghetti","a steak","a sandwich"],c.plans]
	for i in 4:
		var h=row()
		for j in 3:
			var k=(j+i)%3
			btn(options[i][k],pick.bind(i,k),h,gold if sequence.size()>i and sequence[i]==k else "284960")
	btn("기록 대조",check.bind(sequence==[d.seed,d.seed,d.seed,d.seed],1))
func pick(i,k):
	sfx("slip")
	while sequence.size()<=i:sequence.append(-1)
	sequence[i]=k
	archive()
func slots():
	page("Key slots    /    열쇠를 순서대로 꽂으세요")
	var tray=row()
	for k in 4:
		var col=VBoxContainer.new()
		tray.add_child(col)
		if k<sequence.size():
			var j=sequence[k]
			card_image(col,j,[0,3,4,0][j])
			label(c.keys[j],17,gold,col)
		else:
			var slot=label(str(k+1),27,white,col)
			slot.custom_minimum_size=Vector2(144,90)
			slot.add_theme_stylebox_override("normal",style("182d42"))
	var h=row()
	for i in d.keys:
		if i not in sequence:btn(c.keys[i],insert_key.bind(i),h)
	btn("다시 배치",inspect.bind(4))
	if sequence.size()==4:btn("잠금 해제",check.bind(sequence==c.order,2),null,mint)
func insert_key(i):
	room.slot_count(sequence.size()+1)
	sfx("bolt")
	sequence.append(i)
	sfx(5)
	slots()

func portrait_list():
	page("Passport photos")
	for j in 2:
		var h=row()
		for i in 4:
			var a=c.agents[j*4+i]
			btn(a[0],portrait.bind(a),h)
func portrait(a):
	sfx("camera")
	page(a[0]+"   /   "+a[1])
	var board=Control.new()
	board.custom_minimum_size=Vector2(720,300)
	stack.add_child(board)
	board.draw.connect(func():
		var x=Vector2(360,135)
		board.draw_circle(x+Vector2(0,115),76,Color(a[3]))
		if a[2]=="long straight":board.draw_rect(Rect2(268,70,184,140),Color("60382b"))
		board.draw_circle(x,83,Color("ffbd86"))
		for i in 8:board.draw_circle(x+Vector2((i-3.5)*19,-59+abs(i-3.5)*4),29 if a[2]=="short curly" else 25,Color("60382b"))
		for i in [-1,1]:board.draw_circle(x+Vector2(i*31,4),8,Color(ink))
		board.draw_arc(x+Vector2(0,20),25,.4,2.74,20,Color(ink),4))
	label(a[2]+" hair   /   "+a[3]+" T-shirt")
	btn("사진 목록",portrait_list)
	if r==0 and found_count()==3 and d.stage==0:btn("요원 지목으로 돌아가기",identify)

func identify():
	page("01     /     요원 지목")
	var proofs=row()
	for j in 3:card_image(proofs,0,j,144)
	label(c.notes[0][1],21,mint)
	for i in 2:
		var h=row()
		for j in 4:
			var person=c.agents[[5,3,1,7,2,6,4,0][4*i+j]]
			var col=VBoxContainer.new()
			h.add_child(col)
			label(person[1]+"  ·  "+person[3],16,white,col).custom_minimum_size.x=150
			btn(person[0],suspect.bind(person),col)
	btn("녹음 다시 듣기",play.bind(0))
	btn("여권 사진 대조",portrait_list)
func suspect(person):
	if person==c.agent:
		sfx("click")
		lost()
	else:wrong()
func trail():
	page("04     /     필름의 주인")
	label(c.notes[3][0]+"     "+c.notes[3][1],20,mint)
	for j in 4:
		var h=row()
		card_image(h,3,2,85)
		btn(c.people[j]+"    /    "+"   ·   ".join(c.rows[j]),pick_guide.bind(j),h)
func pick_guide(j):
	if j==c.route:reset_map()
	else:wrong()
func match_record():
	if sequence!=c.trip.slice(0,2):
		wrong()
		return
	page("03     /     위조되지 않은 승차 기록을 고르세요")
	var h=row()
	for j in 3:card_image(h,2,j)
	label("AM   →   PM           /           ORDER           /           CLINIC           /           PIN",17,mint)
	for a in c.trip_rows:btn("%s → %s     /     %s     /     %s     /     %s"%a,check.bind(a.slice(0,4)==c.trip.slice(0,4),1))
	btn("기록장",journal)

