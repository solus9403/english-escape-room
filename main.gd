extends "res://interaction.gd"
var radar
var guide
var last_task=""
var timer
var status
var prompt
var auto_save=0.
var steps=0.
var walking=false
var minutes=33
var count=6
var scenario=0
var assist=false
var active=false
var plan_tick=0.
var sampling=0.0
var elapsed=0.0
var frames=0
var worst=0.0
func _ready():
	setup()
	add_child(p)
	for a in [music,fx,voice,feet]:add_child(a)
	music.stream=load("res://assets/bed.wav")
	music.finished.connect(music.play)
	timer=badge("",555,18,170)
	status=badge("",20,18,340)
	prompt=badge("",343,632,594)
	radar=place(Control.new(),1082,92,178,178)
	hud.add_child(radar)
	radar.mouse_filter=Control.MOUSE_FILTER_IGNORE
	radar.draw.connect(draw_plan)
	guide=place(HBoxContainer.new(),20,80,304,80)
	guide.add_theme_constant_override("separation",6)
	hud.add_child(guide)
	place(label("+",30,white,hud),620,340,40,40)
	place(btn("Tab   가방",bag,hud),22,646)
	place(btn("J   기록",journal,hud),165,646)
	place(btn("H   힌트",hints,hud),958,646)
	place(btn("설정   Esc",pause_game,hud),1104,646)
	place(btn("조작 전환",toggle,hud),1116,18)
	pads=Control.new()
	hud.add_child(pads)
	pads.hide()
	for i in 6:
		var b=place(btn(["◀","▲","▼","▶","L","R"][i],func():pass,pads),24+i*68,553,62,56)
		b.button_down.connect(pad.bind(i))
		b.button_up.connect(pad.bind(-1))
	place(btn("조사   E",inspect_target,pads,gold),1100,553)
	d=Save.fresh(0,false,1,40)
	load_room()
	menu()
func badge(t,x,y,w):
	var l=place(label(t,23,white,hud),x,y,w,51)
	l.add_theme_stylebox_override("normal",style("102539ed"))
	return l
func menu():
	active=false
	hud.hide()
	page("E N G L I S H    E S C A P E     •     NIGHT SHIFT",false)
	label("The Secret of Room 12",50)
	label("사라진 요원의 마지막 행적을 추적하고, 네 열쇠로 12호실을 여세요.",21,mint)
	label("WASD  이동     •     마우스  시점     •     E  조사     •     Esc  설정",20)
	var preview=row()
	for i in 5:
		var v=VBoxContainer.new()
		preview.add_child(v)
		card_image(v,i,[0,3,4,0,3][i],132)
		label(["요원 식별","비밀 시간","거짓 기록","목적지","최종 금고"][i],16,gold,v)
	var h=row()
	btn("‹",cycle.bind(-1),h)
	label("CASE   0%d    /    03"%(scenario+1),24,gold,h)
	btn("›",cycle.bind(1),h)
	h=row()
	btn("Adventure    /    40분",start.bind(false),h,gold,25)
	btn("Classroom    /    수업 설정",config,h,mint,25)
	if Save.read_save()!=null:btn("저장한 게임 이어서 하기",restore)
	label("새로 시작하면 이전 진행 기록을 교체합니다.    •    F  전체 화면",17)
func cycle(delta):
	scenario=(scenario+delta+3)%3
	menu()
func config():
	page("CLASSROOM     /     수업 준비",false)
	label("4분 준비   +   33분 미션   +   3분 복습",25,mint)
	for i in 2:
		var h=row()
		btn("-",adjust.bind(i,-1),h)
		label("%d 모둠"%count if i==0 else "%d 분"%minutes,26,white,h)
		btn("+",adjust.bind(i,1),h)
	label("각 모둠이 조사 결과를 기록한 뒤 교사가 답안을 확정합니다.\nT 키 또는 설정에서 모둠 이름과 점수를 관리하세요.",22)
	btn("수업 시작",start.bind(true),null,gold)
	btn("돌아가기",menu)
func adjust(i,v):
	if i==0:count=clampi(count+v,1,8)
	else:minutes=clampi(minutes+v,1,90)
	config()
func start(school):
	d=Save.fresh(scenario,school,count if school else 1,minutes if school else 40)
	active=true
	load_room()
	music.play()
	Save.write(d)
	resume()
func restore():
	d=Save.read_save()
	active=true
	load_room()
	music.play()
	if d.done:results()
	else:pause_game()
const ORIGINS=[Vector3.ZERO,Vector3(4,0,-19.5),Vector3(4,0,-35),Vector3(4,0,-50.5),Vector3(4,0,-66)]
var wing={}
var shared_lights=[]
func build_section(j):
	if wing.has(j):return wing[j]
	var unit=preload("locations.gd").new()
	add_child(unit)
	unit.build(c,j,d.low,wing.is_empty())
	if wing.is_empty():
		for light in unit.get_children():
			if light is DirectionalLight3D or light is WorldEnvironment:
				light.reparent(self)
				shared_lights.append(light)
	var maker=Bench.new()
	maker.install(self,unit)
	maker.free()
	unit.position=ORIGINS[j]
	wing[j]=unit
	return unit
func prepare_next():
	if r<4:
		var next=build_section(r+1)
		next.visible=d.stage>=3
func load_room():
	end_grip()
	last_task=""
	for light in shared_lights:
		remove_child(light)
		light.queue_free()
	shared_lights.clear()
	for unit in wing.values():
		remove_child(unit)
		unit.queue_free()
	wing.clear()
	r=d.room
	c=Cases.new(d.seed)
	room=build_section(r)
	if r>0:room.shutter.position.y=1.5
	if d.stage>=2:prepare_next()
	walking=false
	steps=0.
	p.position=room.position+Vector3(0,.94,3.73 if r==4 else 4.27)
	p.rotation.y=0
	p.eye.rotation.x=[-.046,-.1,-.038,-.118,-.024][r]
	p.speed=d.sens
	music.volume_db=linear_to_db(d.music)
	if r==1 and d.stage>=1:room.open_annex()
	if d.stage>=2:room.reveal()
	if d.stage>=3:room.unlock()
	sequence=[]
	pad(-1)
func pad(i):
	p.pad=[Vector2.LEFT,Vector2.UP,Vector2.DOWN,Vector2.RIGHT][i] if i>=0 and i<4 else Vector2.ZERO
	p.turn=1 if i==4 else (-1 if i==5 else 0)
func toggle():
	assist=not assist
	resume()
func resume():
	super()
	hud.show()
	pad(-1)
	pads.visible=assist
	if not assist:Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	if active:Save.write(d)
func _physics_process(dt):
	if not active or panel.visible or d.done:return
	if d.stage>=3 and wing.has(r+1):wing[r+1].visible=true
	var before=p.position
	p.walk(dt)
	var local=room.to_local(p.position)
	if r>0 and (r!=1 or local.x< -3) and local.z>(9.19 if r==1 else 5.19):
		p.position.z=room.position.z+(9.19 if r==1 else 5.19)
	if d.stage>=3 and local.z<(-6.65 if r==4 else -10.45):
		if r==4:
			d.done=true
			sfx(8)
			results()
		else:
			d.room+=1
			d.stage=0
			r=d.room
			room=wing[r]
			sequence=[]
			selected=-1
			sfx("bolt")
			create_tween().tween_property(room.shutter,"position:y",1.5,.52)
			last_task=""
		Save.write(d)
		return
	if r>0 and wing.has(r-1) and wing[r-1].visible and local.z<(8 if r==1 else 4.4):
		wing[r-1].visible=false
		wing[r-1].process_mode=Node.PROCESS_MODE_DISABLED
	var moved=p.position.distance_to(before)
	if moved>dt*.28:
		steps+=moved
		if not walking or steps>=1.34:
			step_sound()
			steps=0.
		walking=true
	else:
		walking=false
		steps=0.
func _process(dt):
	if not active:return
	if OS.has_feature("web") and not panel.visible and elapsed<6:
		sampling+=dt
		elapsed+=dt
		frames+=1
		worst=maxf(worst,dt)
		if sampling>=2:
			print("Room12 FPS ",snappedf(frames/sampling,.1)," / max frame ms ",snappedf(worst*1000,.1)," / Godot static bytes ",OS.get_static_memory_usage())
			sampling=0.
			frames=0
			worst=0.
	if not paused and not d.done and not d.practice:
		d.time=maxf(0,d.time-dt)
		if d.time<=0:d.expired=true
	auto_save+=dt
	if auto_save>5:
		auto_save=0
		Save.write(d)
	var left=ceili(d.time)
	timer.text="연습" if d.practice else ("시간 초과" if left==0 else "%02d : %02d"%[int(left/60),left%60])
	status.text="%02d   /   %s    %d·3"%[r+1,c.titles[r],found_count()]
	status.add_theme_font_size_override("font_size",18)
	plan_tick+=dt
	if plan_tick>.05 and not panel.visible:
		plan_tick=0
		radar.queue_redraw()
	var aim=next_site()
	var code=str([r,aim,d.stage,d.found.size()])
	if code!=last_task:
		last_task=code
		for old in guide.get_children():
			guide.remove_child(old)
			old.queue_free()
		for k in 3:
			var photo=card_image(guide,r,k,86)
			photo.modulate=Color.WHITE if r*3+k in d.found else Color(.82,.84,.95) if aim==k else Color(.5,.57,.65,.95)
		if aim in [3,4]:card_image(guide,r,aim,98)
		for j in d.keys:
			var key=label(str(c.codes[d.seed][j]),18,gold,guide)
			key.add_theme_stylebox_override("normal",style("0e1e32e0",6,4))
	var i=p.target()
	if i>=0 and not room.is_ancestor_of(p.ray.get_collider()):i=-1
	prompt.text="E    /    "+c.sites[r][i] if i>=0 and i<=5 else ("열린 문을 통과하세요." if d.stage>=3 else task_line(aim))
	prompt.add_theme_font_size_override("font_size",19)
func _input(e):
	if grip!=null and not (e is InputEventKey and e.keycode in [KEY_ESCAPE,KEY_F]):
		handle_grip(e)
		return
	if e is InputEventKey and e.pressed and not e.echo:
		if get_viewport().gui_get_focus_owner() is LineEdit and e.keycode!=KEY_ESCAPE:return
		if e.keycode==KEY_F:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if DisplayServer.window_get_mode()==DisplayServer.WINDOW_MODE_FULLSCREEN else DisplayServer.WINDOW_MODE_FULLSCREEN)
		if not active or d.done:return
		if e.keycode==KEY_ESCAPE:
			get_viewport().set_input_as_handled()
			if panel.visible:resume()
			else:pause_game()
			return
		if panel.visible:return
		match e.keycode:
			KEY_E:inspect_target()
			KEY_TAB:
				get_viewport().set_input_as_handled()
				bag()
			KEY_J:journal()
			KEY_H:hints()
			KEY_T:
				if d.school:teams()
	if panel.visible or not active:return
	if e is InputEventMouseMotion and (Input.mouse_mode==Input.MOUSE_MODE_CAPTURED or e.button_mask==MOUSE_BUTTON_MASK_RIGHT):p.look(e.relative)
	if e is InputEventScreenDrag:p.look(e.relative)
	if e is InputEventMouseButton and e.pressed and e.button_index==1:
		if Input.mouse_mode==Input.MOUSE_MODE_CAPTURED:inspect_target()
		elif e.position.y>82 and e.position.y<540:
			var q=PhysicsRayQueryParameters3D.create(p.eye.global_position,p.eye.global_position+p.eye.project_ray_normal(e.position)*5)
			q.exclude=[p.get_rid()]
			var hit=get_world_3d().direct_space_state.intersect_ray(q)
			if hit and room.is_ancestor_of(hit.collider) and hit.collider.get_meta("id",-1)>=0:inspect(hit.collider.get_meta("id"))
			elif not assist:Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
func inspect_target():
	var i=p.target()
	if i>=0 and room.is_ancestor_of(p.ray.get_collider()):inspect(i)
func _notification(what):
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and active and not panel.visible:pause_game()

func next_site():
	if d.stage>=2:return 5
	for k in 3:
		if not d.found.has(r*3+k):return k
	return mini(5,3+d.stage)
func task_line(aim):
	if aim<3:return "%02d  %s    /    "%[aim+1,c.sites[r][aim]]+c.leads[r][aim]
	if aim==3:return "04    /    "+c.goals[r]
	if aim==4:return "05    /    "+c.leads[r][3]
	return "EXIT    /    "+("열쇠 순서대로 숫자를 입력하세요." if r==4 else "출구에서 열쇠를 사용하세요.")
func draw_plan():
	var base=Vector2(89,84 if r!=1 else 66)
	var scale_px=9.6 if r==1 else 12.
	var rect=Rect2(0,0,178,178)
	radar.draw_style_box(style("081728da",14),rect)
	radar.draw_rect(Rect2(base-Vector2(5,5.5)*scale_px,Vector2(10,15 if r==1 else 11)*scale_px),Color("638394"),false,1.5)
	var aim=next_site()
	if r==1:radar.draw_line(base+Vector2(-3,5.5)*scale_px,base+Vector2(5,5.5)*scale_px,Color("638394"),2)
	for i in 6:
		var v=room.to_local(room.stations[i].global_position) if i<5 else Vector3(0,0,-5.4)
		var at=base+Vector2(v.x,v.z)*scale_px
		var active_pin=i==aim
		var color=Color(gold if active_pin else mint if (i<3 and r*3+i in d.found) or (i>=3 and i<aim) else "8294a8")
		if active_pin:radar.draw_arc(at,12+sin(Time.get_ticks_msec()*.005)*1.5,0,TAU,28,color,1.7,true)
		radar.draw_circle(at,8.5,color)
		radar.draw_string(font,at+Vector2(-4,4),str(i+1) if i<5 else "E",HORIZONTAL_ALIGNMENT_LEFT,-1,12,Color(ink))
	var loc=room.to_local(p.position)
	var center=(base+Vector2(loc.x,loc.z)*scale_px).clamp(Vector2(8,8),Vector2(170,170))
	var pts=PackedVector2Array()
	for v in [Vector2(0,-10),Vector2(-7,7),Vector2(0,4),Vector2(7,7)]:pts.append(center+v.rotated(-p.rotation.y))
	radar.draw_colored_polygon(pts,Color.WHITE)
