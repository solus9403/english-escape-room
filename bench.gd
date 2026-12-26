extends Node3D
# Orthographic close inspection. The same evidence nodes live on the stations.
var game
var room
var casebook
var level
var site
var held
var origin
var original
var tip
var cards=[]
var anchors=[]
var homes=[]
var choice=[]
var drums=[]
var hands=[]
var needle=[]
var path=[]
var track=[]
var selected=-1
var last
var start
var rotation_start
var initial
var slider
var moved=0.
var hint=""
var kind=""
var labels=[]

var pending=false
func refresh():
	if is_instance_valid(game.lens):game.lens.render_target_update_mode=SubViewport.UPDATE_ONCE
var grab_offset=Vector2.ZERO
const metal="394456"
const gold="ffbb53"
const wood="9d593e"
const dark="1c1b1a"
const cream="fff0ce"
const jade="65fcdc"
const red="6d2730"
const cover=["106455","6d2730","305672","394456","142337"]
func at(n,x,y,z=0):
	var ob=Node3D.new()
	n.add_child(ob)
	ob.position=Vector3(x-640,360-y,z)
	return ob
func block(n,x,y,z,w,h,d,col,rad=0):
	var ob=room.box(n,x,y,z,w,h,d,col)
	if rad>0:
		ob.mesh=room.workshop.blank(Vector3(w,h,d),rad)
		ob.scale=Vector3.ONE
	return ob
func stamp(n,value,x,y,z,size=21,col=cream):
	var text=room.sign3(n,value,x,y,z,size/48.)
	text.font=game.font
	text.outline_size=0
	text.modulate=Color(col)
	text.shaded=false
	return text
func bolt(n,x,y,z):
	room.disk(n,x,y,z,13,5,gold)
	block(n,x,y,z+3,9,1.6,1,dark).rotation.z=.74
func token(n,i):
	var obj=at(n,640,360)
	var tape=casebook.tape(level,i)
	block(obj,0,0,0,470,292,30 if tape else 18,cover[level] if i!=1 else red,8)
	for side in [-1,1]:
		block(obj,side*219,0,16,2,260,3,gold)
		block(obj,0,side*129,16,438,2,3,gold)
		for sy in [-1,1]:bolt(obj,side*204,sy*114,17)
	if tape:
		block(obj,0,2,16,364,126,7,dark,3)
		for side in [-1,1]:
			room.disk(obj,side*99,2,23,114,8,metal)
			room.ring(obj,side*99,2,30,44,4,gold,true)
			room.disk(obj,side*99,2,31,38,8,dark)
			for j in 6:
				var a=j*PI/3
				room.disk(obj,side*99+31*cos(a),2+31*sin(a),31,12,3,dark)
		stamp(obj,"SIDE   A    /    "+casebook.sites[level][i],0,92,24,23)
		stamp(obj,"II      •      M A G N E T I C     T A P E",0,-92,24,15)
	else:
		stamp(obj,"E V I D E N C E    /    0"+str(level+1),0,86,21,17)
		stamp(obj,casebook.sites[level][i],0,13,22,36)
		stamp(obj,"N°    "+str(1201+level*3+i),0,-78,23,21,gold)
		for s in [-1,1]:block(obj,s*129,-78,19,78,2,2,gold)
	var back=at(obj,640,360,-19)
	back.rotation.y=PI
	var parchment=block(back,0,0,0,445,270,6,"e7d6ad",2)
	var paper_mat=parchment.material_override.duplicate()
	paper_mat.albedo_texture=preload("res://assets/lime.jpg")
	paper_mat.albedo_color=Color("fff3d3")
	paper_mat.roughness=.93
	paper_mat.uv1_scale=Vector3(.45,.45,1)
	paper_mat.emission_enabled=true
	paper_mat.emission=Color("806949")
	paper_mat.emission_energy_multiplier=.82
	parchment.material_override=paper_mat
	if level==4:
		for j in 21:block(obj,(j-10)*16,-113,18,9,21,5,gold)
		for s in [-1,1]:
			for k in 5:block(obj,s*170,-41+14*k,19,30,6,5,metal)
	elif level==3 and i==0:
		for j in 17:
			for s in [-1,1]:block(obj,(j-8)*21,s*112,19,12,10,4,dark)
	elif i==2 or level==2:
		for j in 3:block(obj,-180+j*6,0,19,2,254,3,gold)
		for j in 13:room.disk(obj,-205,96-j*16,20,6,4,dark)
	else:
		for j in 27:block(obj,(j-13)*12,-111,19,6,2,2,cream)
	var note=casebook.notes[level][i]
	var lines=note.split("\n")
	var widest=1
	for line in lines:widest=maxi(widest,line.length())
	var px=minf(22,minf(180./lines.size(),690./widest))
	stamp(back,note,0,0,5,px,"1b2530")
	for a in [-1,1]:block(back,0,119*a,5,412,2,1,red)
	return obj
func install(g,unit):
	game=g
	room=unit
	casebook=unit.data
	level=unit.index
	var poses=[[[.61,1.07,.16],[1.43,1.66,.24],[0,1.59,.56]],[[0,1.27,.21],[0,1.025,.11],[0,.98,.22]],[[.22,.985,.12],[.69,1.248,.2],[-.83,1.19,.14]],[[0,1.15,.48],[0,1.1,.1],[0,.94,.42]],[ [0,1.06,.52],[0,1.06,.52],[0,1.06,.52]]]
	for j in 3:
		var t=token(unit.stations[j],j)
		t.position=Vector3(poses[level][j][0],poses[level][j][1],poses[level][j][2])
		t.scale=Vector3.ONE*.0011
		if [0,4,6,7,8,10].has(level*3+j):t.rotation.x=-1.37
		unit.artifacts.append(t)
		t.visible=not g.d.found.has(level*3+j)
func release_item():
	if is_instance_valid(held) and is_instance_valid(origin):
		held.reparent(origin,false)
		held.transform=original
		held.visible=not game.d.found.has(level*3+site)
		held=null
func build(g,i):
	game=g
	room=g.room
	casebook=g.c
	level=g.r
	site=i
	if i<3:
		kind="turn"
		held=room.artifacts[i]
		origin=held.get_parent()
		original=held.transform
		held.reparent(self,false)
		held.transform=Transform3D.IDENTITY.scaled(Vector3.ONE*1.62)
		held.visible=true
		hint="물건을 좌우로 드래그해 뒷면을 찾으세요    •    휠 확대    •    R 뒤집기"
		return
	var base=at(self,640,360,-45)
	block(base,0,0,0,1040,524,46,wood,19)
	block(base,0,0,23,1008,498,17,"106455",8)
	block(base,0,0,32,976,465,6,"1c1b1a",2)
	for s in [-1,1]:
		block(base,0,s*221,36,939,2,1,gold)
		block(base,469*s,0,36,2,444,1,gold)
	for x in [-488,488]:
		for y in [-232,232]:bolt(base,x,y,34)
	if i==5:
		if level<4:keys([level])
		else:wheels(["I","II","III","IV"],[digits(),digits(),digits(),digits()])
	elif i==3:
		match level:
			0:
				var photos=[]
				for j in [5,3,1,7,2,6,4,0]:
					var person=casebook.agents[j]
					photos.append(person[0]+"\n"+person[1]+"\n"+person[3])
				sort_board(["OWNER"],photos,"녹음과 증언에 맞는 여권을 위쪽 감식대에 끌어 놓으세요")
			1:
				sort_board(["LEFT","RIGHT"],["…"+casebook.table[1]+"  /  "+casebook.table[3],"I go home at …"],"찢긴 쪽지의 문장이 이어지도록 두 조각을 맞추세요")
				kind="pieces"
			2:sort_board(["AM","PM"],["Movie","Boat","Tennis"],"활동을 오전과 오후에 놓고 영수증과 무전을 대조하세요")
			3:map_board()
			4:wheels(["Country","Subject","Food","Winter"],[["Canada","Kenya","Brazil"],["Music","Art","Math"],["a sandwich","a steak","spaghetti"],["go skiing","visit my cousins","join a space camp"]])
	else:
		match level:
			0:drawer()
			1:wheels(["ROOM","BEHIND"],[["Garden","Kitchen","Bedroom","Bathroom","Tent","Living room"],["TV","stove","mirror","chair"]])
			2:wheels(["CASE"],[digits()])
			3:wheels(["DESTINATION"],[casebook.places])
			4:keys(game.d.keys)
func digits():
	return ["0","1","2","3","4","5","6","7","8","9"]
func slot(x,y,title,w=166):
	anchors.append(Vector2(x,y))
	choice.append(-1)
	var n=at(self,x,y)
	block(n,0,0,0,w,125,12,metal,5)
	block(n,0,0,7,w-12,114,8,dark,3)
	stamp(n,title,0,85,10,20,jade)
func tile(x,y,title,w=153):
	var t=at(self,x,y,30)
	homes.append(Vector2(x,y))
	cards.append(t)
	block(t,0,0,0,w,102,10,"e1c99c",4)
	block(t,0,40,6,w-12,4,2,red)
	stamp(t,title,0,-3,8,15 if kind=="sort" and level==1 else 18,"162431")
	return t
func sort_board(slots,options,help):
	kind="sort"
	hint=help
	for j in slots.size():slot(640+(j-(slots.size()-1)*.5)*217,251,slots[j])
	for j in options.size():
		var cols=4 if options.size()>4 else options.size()
		tile(640+(j%cols-(cols-1)*.5)*212,410+int(j/cols)*114,options[j])
	labels=options
func key_model(n,j):
	room.ring(n,-44,0,0,24,6,room.brass,true)
	room.ring(n,-44,0,0,14,2,room.brass,true)
	block(n,19,0,0,90,12,12,gold,4)
	for k in 4:block(n,27+k*11,-8,0,7,13+5*((j+k)%3),9,gold,2)
	stamp(n,casebook.keys[j],0,-44,12,16,cream)
func keys(ids):
	kind="keys"
	hint="황동 열쇠를 홈에 끌어 놓으세요    •    잘못 꽂은 열쇠는 다시 빼낼 수 있습니다"
	for j in ids.size():
		var x=640+(j-(ids.size()-1)*.5)*216
		slot(x,262,"0"+str(j+1) if ids.size()>1 else "EXIT")
		var t=at(self,x,469,24)
		key_model(t,ids[j])
		homes.append(Vector2(x,469))
		cards.append(t)
	labels=ids.duplicate()
func drawer():
	kind="drawer"
	hint="황동 손잡이를 아래로 당긴 뒤 안쪽 열쇠를 집으세요"
	var inside=at(self,640,275,4)
	block(inside,0,0,-6,718,235,6,red,2)
	for s in [-1,1]:
		block(inside,358*s,-84,1,21,386,13,wood,5)
		block(inside,358*s,-84,10,6,367,6,gold)
		for j in 6:bolt(inside,s*324,78-j*34,6)
	key_model(inside,0)
	slider=at(self,640,307,48)
	block(slider,0,0,0,730,255,51,wood,18)
	for s in [-1,1]:
		block(slider,0,s*109,26,698,5,5,gold)
		room.disk(slider,s*131,0,39,54,28,gold)
	room.tube(slider,Vector3(-133,0,56),Vector3(133,0,56),13,gold)
	stamp(slider,"A R C H I V E    •    1 2",0,70,29,18)
func clock():
	kind="clock"
	hint="짧은 금색 시침과 긴 붉은 분침 끝을 끌어 귀가 시각에 맞추세요"
	var n=at(self,640,360)
	room.disk(n,0,0,0,435,15,"eee1c1")
	room.ring(n,0,0,12,218,8,gold,true)
	for i in 60:
		var a=i*TAU/60
		block(n,199*sin(a),199*cos(a),12,3 if i%5 else 6,10 if i%5 else 18,3,dark).rotation.z=-a
		if i%5==0:stamp(n,str(i/5 if i else 12),166*sin(a),166*cos(a),15,25,dark)
	for i in 2:
		var ob=at(n,640,360,26+i*16)
		var length=106+70*i
		block(ob,0,length*.5,0,13-i*5,length,11,gold if i==0 else red,3)
		room.disk(ob,0,length,1,30,13,gold if i==0 else red)
		hands.append(ob)
	room.disk(n,0,0,60,36,12,dark)
	for a in [-1,1]:
		room.ring(n,0,0,12,211+12*a,2,metal,true)
		for k in 4:bolt(n,256*a,140-k*90,16)
	choice=[10,10]
	set_clock()
func set_clock():
	room.set_time(choice[0],choice[1])
	for i in 2:hands[i].rotation.z=room.clock_hands[i].rotation.z
func wheels(names,lists):
	kind="wheel"
	hint="각 원통을 위아래로 끌어 금색 표시선에 맞추세요    •    휠로 한 칸씩 회전"
	labels=lists
	for j in lists.size():
		var x=640+(j-(lists.size()-1)*.5)*227
		var n=at(self,x,360)
		anchors.append(Vector2(x,360))
		choice.append(0)
		block(n,0,0,0,218,300,23,dark,10)
		stamp(n,names[j],0,185,24,19,jade)
		var roll=at(n,640,360,5)
		drums.append(roll)
		var count=lists[j].size()
		var rows=count if count>=8 else count*ceili(8./count)
		for k in rows:
			var a=k*TAU/rows
			var plate=at(roll,640,360)
			plate.rotation.x=-a
			var h=226*tan(PI/rows)
			block(plate,0,0,112,191,h,8,metal,3)
			var value=lists[j][k%count]
			stamp(plate,value,0,0,118,minf(32,282./value.length()))
		for s in [-1,1]:
			block(n,s*104,0,117,13,28,10,gold,4)
			block(n,0,s*125,118,206,23,14,wood,6)
			block(n,0,s*48,120,206,3,3,gold)
		roll.set_meta("pitch",TAU/rows)
func rotate_wheel(i,delta):
	var roll=drums[i]
	choice[i]=posmod(choice[i]+delta,labels[i].size())
	roll.rotation.x+=delta*roll.get_meta("pitch")
	game.sfx("ratchet")
func map_board():
	kind="map"
	hint="황동 말을 START에서 한 칸씩 끌어 경로를 재현하세요    •    이전 칸으로 되돌리기"
	for y in 3:
		for x in 3:
			var point=Vector2(640+(x-1)*224,510-y*150)
			var cell=at(self,point.x,point.y)
			block(cell,0,0,0,207,135,12,"305672" if x==1 else metal,5)
			stamp(cell,[["","START",""],["Bank","N","Park"],["Market","N","Museum"]][y][x],0,39,9,18)
			anchors.append(point)
			if x!=1 and y!=0:
				var town=room.group(cell,0,-8,15)
				if y==1 and x==2:
					for k in 3:
						block(town,-44+k*44,-15,4,6,39,9,wood)
						room.disk(town,-44+k*44,6,7,39,12,"106455")
				else:
					for k in 4:block(town,-46+k*30,-4,4,12,38,13,cream,3)
					block(town,0,20,6,123,10,16,red if y==2 else gold)
					block(town,0,-27,6,128,8,14,cream)
	var pawn=at(self,640,510,40)
	room.disk(pawn,0,0,0,65,15,gold)
	room.disk(pawn,0,0,10,51,10,red)
	stamp(pawn,"N",0,0,18,26)
	cards.append(pawn)
	path=[1]
func xy(ob):
	return Vector2(ob.position.x+640,360-ob.position.y)
func place_at(ob,v,z):
	ob.position=Vector3(v.x-640,360-v.y,z)
func nearest(points,v,radius):
	var idx=-1
	for j in points.size():
		var dist=points[j].distance_to(v)
		if dist<radius:
			radius=dist
			idx=j
	return idx
func down(v):
	refresh()
	if pending:return
	last=v
	start=v
	selected=-1
	match kind:
		"turn":
			selected=0
			rotation_start=held.rotation
		"wheel":
			selected=nearest(anchors,v,158)
			if selected>=0 and absf(anchors[selected].x-v.x)>107:selected=-1
		"clock":
			var vec=v-Vector2(640,360)
			var tips=[]
			for j in 2:tips.append(Vector2.UP.rotated(-hands[j].rotation.z)*(106+70*j))
			selected=nearest(tips,vec,65)
			if selected<0 and vec.length()<210:selected=0 if vec.length()<130 else 1
		"drawer":
			if moved>.82 and v.distance_to(Vector2(640,275))<92:
				result(true)
				return
			if absf(v.x-640)<184 and absf(v.y-xy(slider).y)<70:
				selected=0
				initial=moved
				game.sfx("clasp")
		_:
			for j in cards.size():
				var delta=xy(cards[j])-v
				if absf(delta.x)<85 and absf(delta.y)<57:
					selected=j
					grab_offset=delta
					cards[j].position.z=128
					game.sfx("clasp" if kind=="keys" else "slip")
					break
func drag(v):
	refresh()
	if selected<0 or pending:return
	match kind:
		"turn":
			held.rotation=Vector3(clampf(rotation_start.x+(v.y-start.y)*.005,-1.24,1.24),rotation_start.y+(v.x-start.x)*.009,0)
		"wheel":
			var count=int((last.y-v.y)/34)
			if count!=0:
				rotate_wheel(selected,count)
				last.y-=count*34
		"drawer":
			moved=clampf(initial+(v.y-start.y)/149.,0,1)
			slider.position.y=53-moved*154
			room.slide.position.z=.45+moved*.48
		"clock":
			var angle=fposmod((v-Vector2(640,360)).angle()+PI*.5,TAU)
			var k=roundi(angle*6/PI)%12
			k=(12 if k==0 else k) if selected==0 else k*5
			if choice[selected]!=k:
				game.sfx("click")
				choice[selected]=k
				set_clock()
		_:place_at(cards[selected],v+grab_offset,128)
func up(v):
	if selected<0 or pending:return
	drag(v)
	var j=selected
	selected=-1
	if kind=="turn":
		if held.basis.z.normalized().z<-.61:
			held.rotation=Vector3(0,PI,0)
			discover()
	elif kind=="drawer":
		game.sfx("bolt" if moved>.82 else "clasp")
	elif kind=="map":
		var dest=nearest(anchors,xy(cards[0]),89)
		var from=path.back()
		if dest>=3 and abs(dest%3-from%3)+absi(int(dest/3)-int(from/3))==1:
			if path.size()>=2 and path[-2]==dest:
				path.pop_back()
				track.pop_back().queue_free()
			elif not path.has(dest):
				var a=anchors[from]
				var b=anchors[dest]
				track.append(room.tube(self,Vector3(a.x-640,360-a.y,14),Vector3(b.x-640,360-b.y,14),5,gold))
				path.append(dest)
			game.sfx("click")
		elif dest==1 and path.size()==2:
			path.pop_back()
			track.pop_back().queue_free()
		place_at(cards[0],anchors[path.back()],40)
	elif kind in ["sort","keys","second","pieces"]:
		var t=nearest(anchors,xy(cards[j]),96)
		var old=choice.find(j)
		if old!=-1:choice[old]=-1
		if t>=0:
			if choice[t]!=-1:place_at(cards[choice[t]],homes[choice[t]],28)
			choice[t]=j
			game.sfx("bolt" if kind=="keys" else "click")
		place_at(cards[j],homes[j] if t<0 else anchors[t],26)
		if kind=="keys" and level==4:room.slot_count(4-choice.count(-1))
func flip():
	refresh()
	held.rotation=Vector3(0,PI if held.basis.z.z>=0 else 0,0)
	if held.basis.z.z<0:discover()
func scroll(v,dir):
	if kind=="turn":held.scale=Vector3.ONE*clampf(held.scale.x+.14*dir,.8,2.1)
	elif kind=="wheel":
		var j=nearest(anchors,v,155)
		if j>=0:rotate_wheel(j,dir)
func discover():
	var id=level*3+site
	if not game.d.found.has(id):
		game.d.found.append(id)
		game.Save.write(game.d)
		game.sfx("fold")
	tip.text="단서 수집 완료    •    J 기록장에서 다시 확인할 수 있습니다"
func result(ok):
	if not ok:
		if not game.d.school:game.d.mistakes+=1
		game.sfx(10)
		tip.text=casebook.hints[level][2]
		tip.add_theme_font_size_override("font_size",17)
		return
	pending=true
	game.end_grip()
	if site==5:
		if level==4:game.advance(3)
		else:game.use_key()
	elif game.gate():game.advance(site-2)
func engage():
	refresh()
	if pending:return
	match kind:
		"sort","keys":
			if -1 in choice:
				tip.text="빈 홈을 먼저 채우세요"
				return
			var values=choice.map(func(i):return labels[i])
			if kind=="keys":
				result(values==casebook.order if level==4 else values==[level])
			elif level==0:
				if values[0].split("\n")[0]!=casebook.agent[0]:result(false)
				else:second([casebook.agent[0]+"   /   ITEM"],casebook.agents.map(func(person):return person[4]+"\n"+person[0]+"’s"),"여권 속 요원의 소지품을 위에 놓으세요")
			elif values==casebook.trip.slice(0,2):
				second(["RECORD"],casebook.trip_rows.map(func(a):return a[2]+"\n"+a[3]+"\n"+a[0]+" / "+a[1]+"  ·  "+a[4]),"음식, 증상과 오전·오후가 모두 맞는 기록을 놓으세요")
			else:result(false)
		"pieces":
			if choice!=[1,0]:
				result(false)
				return
			for item in get_children():
				if item!=get_child(0):item.queue_free()
			clock()
			tip.text=hint
			game.sfx("ratchet")
		"second":
			if choice[0]<0:return
			result(labels[choice[0]].get_slice("\n",0)==casebook.agent[4] if level==0 else casebook.trip_rows[choice[0]].slice(0,4)==casebook.trip.slice(0,4))
		"clock":result("%d:%02d"%choice==casebook.table[1])
		"map":result(path==[[1,4,3],[1,4,5],[1,4,7,8],[1,4,7,6]][casebook.route])
		"wheel":
			var values=[]
			for i in choice.size():values.append(labels[i][choice[i]])
			if site==5:result("".join(values)==casebook.pin and game.d.keys.size()==4)
			elif level==1:result(values==casebook.table.slice(2,4))
			elif level==2:result(values[0]==casebook.trip_rows[[2,3,1][game.d.seed]][4])
			elif level==3:result(values[0]==casebook.places[casebook.route])
			else:result(values==[casebook.agent[1],casebook.table[0],casebook.trip[2],casebook.plans[game.d.seed]])
func second(slots,values,help):
	for item in get_children():
		if item!=get_child(0):item.queue_free()
	cards=[]
	choice=[]
	homes=[]
	anchors=[]
	sort_board(slots,values,help)
	kind="second"
	tip.text=help
	game.sfx("click")



