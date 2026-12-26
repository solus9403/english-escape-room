extends "res://missions.gd"
const Bench=preload("res://bench.gd")
var grip
var overlay
var inspecting=-1
var lens
func end_grip():
	if not is_instance_valid(grip):return
	grip.release_item()
	lens=null
	if grip.kind=="drawer" and d.stage==1:room.slide.position.z=.45
	if grip.kind=="keys" and r==4 and d.stage<2:room.slot_count(0)
	reference_sheet=null
	overlay.hide()
	overlay.queue_free()
	grip=null
	inspecting=-1
func clear_panel():
	end_grip()
	super()
func inspect(i):
	if i<0:return
	if i==5 and d.stage==2 and r<4 and p.target()!=5 and p.position.distance_to(room.door.global_position)>3:
		page("출구 가까이에서 사용하세요.")
		return
	if i<3 or (i==3 and d.stage==0 and found_count()==3) or (i==4 and d.stage==1) or (i==5 and d.stage==2):
		start_grip(i)
	else:legacy(i)
func start_grip(i):
	clear_panel()
	inspecting=i
	hud.hide()
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	panel.show()
	overlay=Control.new()
	panel.add_child(overlay)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var bg=ColorRect.new()
	overlay.add_child(bg)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.color=Color("040c17c9")
	var surface=SubViewportContainer.new()
	overlay.add_child(surface)
	surface.mouse_filter=Control.MOUSE_FILTER_IGNORE
	var sc=SubViewport.new()
	sc.size=Vector2i(1280,720)
	lens=sc
	sc.own_world_3d=true
	sc.transparent_bg=true
	surface.add_child(sc)
	var cam=Camera3D.new()
	cam.projection=Camera3D.PROJECTION_ORTHOGONAL
	cam.size=720
	cam.position.z=850
	cam.far=1700
	sc.add_child(cam)
	for side in [-1,1]:
		var light=DirectionalLight3D.new()
		light.rotation_degrees=Vector3(-28 if side>0 else 22,side*39,0)
		light.light_energy=1.54 if side>0 else .75
		light.light_color=Color("ffdfab" if side>0 else "bedfff")
		sc.add_child(light)
	grip=Bench.new()
	sc.add_child(grip)
	sc.render_target_update_mode=SubViewport.UPDATE_ONCE
	grip.build(self,i)
	place(label("0%d    /    %s"%[r+1,c.sites[r][i]],25,gold,overlay),40,16,380,57)
	place(btn("놓기    Esc",resume,overlay),1068,21,165,50)
	grip.tip=place(label(grip.hint,19,white,overlay),10,622,1260,36)
	place(btn("단서 비교  J",open_notes,overlay),34,658,166,47)
	if i<3:
		sfx("clasp")
		place(btn("뒤집기   R",grip.flip,overlay,gold),530,658,220,47)
		if c.tape(r,i):
			play(r)
			place(btn("다시 듣기",play.bind(r),overlay),820,658,145,47)
	elif grip.kind!="drawer":
		place(btn("작동",grip.engage,overlay,gold),531,658,218,47)
		place(btn("초기화",start_grip.bind(i),overlay),833,658,148,47)
	place(btn("보조 조작",assisted.bind(i),overlay),1078,658,156,47)
func assisted(i):
	end_grip()
	legacy(i)
func handle_grip(e):
	if (not e is InputEventMouseMotion or grip.selected>=0) and is_instance_valid(lens):
		lens.render_target_update_mode=SubViewport.UPDATE_ONCE
	if is_instance_valid(reference_sheet):
		if e is InputEventKey and e.pressed and e.keycode==KEY_J:open_notes()
		return
	if e is InputEventKey and e.pressed and not e.echo:
		if e.keycode==KEY_R and grip.kind=="turn":grip.flip()
		elif e.keycode==KEY_J:open_notes()
		elif e.keycode==KEY_ENTER and grip.kind not in ["turn","drawer"]:grip.engage()
		return
	if e is InputEventMouseMotion or e is InputEventScreenDrag:
		grip.drag(e.position)
	elif e is InputEventMouseButton or e is InputEventScreenTouch:
		if e is InputEventMouseButton and e.button_index!=1:
			if e.pressed and e.button_index in [4,5]:grip.scroll(e.position,1 if e.button_index==4 else -1)
			return
		if not e.pressed:grip.up(e.position)
		elif e.position.y>85 and e.position.y<620:grip.down(e.position)


var reference_sheet
var page_idx=0
func open_notes():
	if is_instance_valid(reference_sheet):
		reference_sheet.free()
		reference_sheet=null
		return
	page_idx=r
	show_notes()
func show_notes():
	if is_instance_valid(reference_sheet):reference_sheet.queue_free()
	reference_sheet=PanelContainer.new()
	overlay.add_child(reference_sheet)
	place(reference_sheet,188,111,904,499)
	reference_sheet.add_theme_stylebox_override("panel",style("0b192bfc",18,18))
	var column=VBoxContainer.new()
	reference_sheet.add_child(column)
	column.add_theme_constant_override("separation",11)
	var tabs=row(column)
	for j in range(r+1):btn("0"+str(j+1),note_tab.bind(j),tabs,gold if j==page_idx else "284960")
	btn("조작 계속  J",open_notes,tabs,mint)
	var content=ScrollContainer.new()
	content.custom_minimum_size=Vector2(846,391)
	column.add_child(content)
	var list=VBoxContainer.new()
	content.add_child(list)
	for k in 3:
		if not d.found.has(page_idx*3+k):continue
		var h=row(list)
		card_image(h,page_idx,k,146)
		var l=label(c.notes[page_idx][k],19,white,h)
		l.horizontal_alignment=HORIZONTAL_ALIGNMENT_LEFT
		list.add_child(HSeparator.new())
	for j in d.keys:label(c.keys[j]+"    ·    "+c.codes[d.seed][j],21,gold,list)
func note_tab(j):
	page_idx=j
	show_notes()

