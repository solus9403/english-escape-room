extends Node3D
const navy="142337"
const brass="ffbb53"
const paper="fff0ce"
const wood="9d593e"
const accents=["1b7677","40579b","973d39","376445","664492"]
var objects=[]
var slide
var door
var accent
var materials={}
var stations=[]
var opened=false
var annex
func open_annex():
	if annex:create_tween().tween_property(annex,"position:x",2.4,.65)
func part(parent,pos,size,col,kind=0):
	var m=MeshInstance3D.new()
	if kind==0:
		m.mesh=BoxMesh.new()
	elif kind==1:
		m.mesh=SphereMesh.new()
		m.mesh.radial_segments=10
		m.mesh.rings=5
	else:
		m.mesh=CylinderMesh.new()
		m.mesh.radial_segments=16
		m.mesh.height=1
	m.scale=size
	if not materials.has(col):
		var mat=StandardMaterial3D.new()
		mat.albedo_color=Color.from_string(col,Color.WHITE)
		mat.roughness=0.85
		if col in [wood,"dc995c","bc7e53","c88c61","b87950"]:
			mat.albedo_texture=preload("res://assets/walnut.png")
			mat.roughness=.6
			if col!=wood and col!="dc995c":mat.uv1_scale=Vector3(4,1,1)
		elif col in [navy,accent,brass]:
			mat.albedo_texture=preload("res://assets/brushed.png")
			mat.roughness=.49
			mat.metallic=.22 if col==brass else .08
		elif col=="354266":
			mat.albedo_texture=preload("res://assets/damask.png")
			mat.uv1_scale=Vector3(5,3,1)
		elif col=="rug":
			mat.albedo_color=Color.WHITE
			mat.albedo_texture=preload("res://assets/runner.png")
			mat.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		elif col=="city":
			mat.albedo_color=Color.WHITE
			mat.albedo_texture=preload("res://assets/skyline.png")
			mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		elif col in ["ffdfa0","65fcdc","ff8752"]:
			mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		materials[col]=mat
	m.material_override=materials[col]
	parent.add_child(m)
	m.position=pos
	return m
func box(p,x,y,z,w,h,d,c,k=0):
	return part(p,Vector3(x,y,z),Vector3(w,h,d),c,k)
func solid(pos,size,id=-1):
	var b=StaticBody3D.new()
	var shape=CollisionShape3D.new()
	shape.shape=BoxShape3D.new()
	shape.shape.size=size
	b.add_child(shape)
	b.set_meta("id",id)
	add_child(b)
	b.position=pos
	return b
func sign3(p,s,x,y,z,scale_px=0.006):
	var t=Label3D.new()
	t.font_size=48
	t.pixel_size=scale_px
	t.text=s
	t.modulate=Color(paper)
	t.outline_size=0
	p.add_child(t)
	t.position=Vector3(x,y,z)
	return t
func build(c,r,low):
	accent=accents[r]
	var env=WorldEnvironment.new()
	env.environment=Environment.new()
	env.environment.background_mode=Environment.BG_COLOR
	env.environment.background_color=Color("071328")
	env.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color=Color("91a8ef")
	env.environment.ambient_light_energy=.34
	add_child(env)
	var sun=DirectionalLight3D.new()
	sun.rotation_degrees=Vector3(-56,-34,0)
	sun.light_color=Color("96c4ff")
	sun.light_energy=.19
	sun.shadow_enabled=not low
	add_child(sun)
	for j in 22:
		box(self,0,-.06,5.25-j*.5,10,.12,.494,["bc7e53","c88c61","b87950"][j%3])
	box(self,0,4.6,0,10,.2,11,"192644").cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for z in [-4,0,4]:
		box(self,0,4.36,z,10,.28,.22,wood)
		for x in [-2,2]:
			box(self,x,4,z,.05,.75,.05,navy)
			box(self,x,3.73,z,.43,.28,.43,brass,2)
			box(self,x,3.59,z,.89,.18,.89,navy,2)
			box(self,x,3.49,z,.95,.05,.95,brass,2)
			box(self,x,3.41,z,.73,.21,.73,"ffdfa0",1)
			aura(self,Vector3(x,3.3,z),2.6,"ffad57",.52)
			if not low or z==0:lamp(Vector3(x,3.1,z),4.35,1.96 if not low else 4.5,"ffb96f")
	var rug=box(self,0,.016,0,3.95,.03,9.5,navy)
	box(self,0,.04,0,3.78,.024,9.34,brass)
	box(self,0,.06,0,3.7,.024,9.26,"rug")
	for z in [-4.05,4.05]:
		for x in [-1,1]:
			box(self,x*.15,.08,z,.4,.012,.046,"65fcdc").rotation.y=-x*.55
	for side in [-1,1]:
		var wall=solid(Vector3(5.1*side,2,0),Vector3(.2,5,11))
		wall.rotation.y=-side*PI/2
		# Keep physical wall aligned to the local long axis.
		wall.get_child(0).shape.size=Vector3(11,5,.2)
		decor(wall,11)
		for z in [-3.8,0,3.8]:
			var shelf=solid(Vector3(side*4.48,1,z),Vector3(1,2,1.5))
			shelf.rotation.y=-side*PI/2
			shelf.get_child(0).shape.size=Vector3(1.5,2,1)
			box(shelf,0,0,0,1.52,2,.8,wood)
			for h in [0,1]:
				box(shelf,0,h-.5,.42,1.35,.83,.04,navy)
				for j in 7:
					var ht=.4+((j+h+r)%4)*.09
					box(shelf,-.55+j*.18,h-.88+ht/2,.48,.15,ht,.24,[brass,accent,"cb5947",paper][(j+h)%4])
			box(shelf,0,1.19,0,.5,.42,.5,"cc6847",2)
			for j in 7:
				var a=j*PI*2/7
				box(shelf,.23*sin(a),1.53,.23*cos(a),.36,.79,.32,["389668","65b458"][j%2],1).rotation.z=-sin(a)*.7
		var front=solid(Vector3(side*3.05,2,-5.6),Vector3(4,5,.2))
		decor(front,4)
	if r==1:
		annex=solid(Vector3(0,1.6,5.6),Vector3(2.2,3.2,.18),6)
		annex.rotation.y=PI
		box(annex,0,0,0,2.2,3.2,.22,navy)
		sign3(annex,"05   /   Hideout",0,.35,.15,.005)
		box(self,0,-.03,7.5,10,.09,4,wood)
		box(self,0,3.6,7.5,10,.2,4,paper)
		for side in [-1,1]:
			var seg=solid(Vector3(side*3.05,2,5.6),Vector3(3.9,5,.2))
			box(seg,0,0,0,3.9,5,.2,accent)
			var edge=solid(Vector3(side*5.1,2,7.5),Vector3(.2,5,4))
			box(edge,0,0,0,.2,5,4,paper)
			var bed=solid(Vector3(side*3,0.4,8),Vector3(2,1,2.7))
			box(bed,0,0,0,2,.8,2.7,wood)
			box(bed,0,.45,0,2,.2,2.7,paper)
			box(bed,0,.61,.77,1.45,.25,.59,paper,1)
			box(bed,0,.61,-.46,2.05,.18,1.82,accent)
	var back=solid(Vector3(0,2,9.6 if r==1 else 5.6),Vector3(10,5,.2))
	back.rotation.y=PI
	decor(back,10)
	for x in [-3,0,3]:
		box(back,x,.5,.15,2.6,2.65,.1,wood)
		box(back,x,.5,.22,2.37,2.38,.08,"city")
		box(back,x,.5,.32,.07,2.4,.09,navy)
		box(back,x,.83,.32,2.4,.07,.09,navy)
		box(back,x,-.73,.34,2.7,.11,.48,wood)
	box(self,0,3.75,-5.5,2.3,1.6,.24,navy)
	sign3(self,"ROOM   %02d"%(r+1) if r<4 else "FINAL",0,3.53,-5.32,.007)
	door=solid(Vector3(0,1.48,-5.42),Vector3(2.1,3,.23),5)
	box(door,0,0,0,2.1,3,.25,navy)
	box(door,0,0,.14,1.85,2.78,.08,accent)
	for x in [-1,1]:
		box(self,x*1.1,1.49,-5.25,.12,3,.2,brass)
		box(self,x*1.13,1.6,-6.55,.15,3.4,2.7,accent)
	box(self,0,0,-6.7,2.2,.1,2.6,wood)
	box(door,0,.38,.21,1.45,.65,.1,navy)
	sign3(door,"EXIT",0,.38,.28,.008)
	box(door,.64,-.18,.3,.17,.17,.3,brass)
	for i in 5:
		var side=-1 if i%2==0 else 1
		var b=solid(Vector3(side*3.86,1.16,2.1-int(i/2)*4.1) if i<4 else Vector3(-2.9,1.16,-4.86),Vector3(2.36,2.32,1.35),i)
		if i==4 and r==1:
			b.position=Vector3(0,1.16,8.83)
			b.rotation.y=PI
		stations.append(b)
		if i<4:b.rotation.y=-side*PI/2
		box(b,0,-.68,0,2.25,.94,1.18,navy)
		box(b,0,-.66,.6,2.08,.73,.05,accent)
		box(b,0,-.18,0,2.47,.15,1.36,"dc995c")
		box(b,0,-.27,0,2.44,.05,1.34,brass)
		box(b,0,.8,-.59,2.35,1.85,.13,wood)
		box(b,0,.8,-.5,2.22,1.7,.06,accent)
		box(b,0,1.35,-.41,2.42,.49,.12,navy)
		sign3(b,"%02d   %s"%[i+1,c.sites[r][i]],0,1.35,-.33,.00485)
		prop(b,c.sites[r][i])
		details(b,i)
	night_door()
	if r==1:lamp(Vector3(0,2.65,7.25),4.7,2.1,"8cbfff")
	var plaque=box(self,2.87,2,-5.29,3.12,2,.12,navy)
	sign3(self,"LAB  /  12",2.87,2.38,-5.2,.008)
	sign3(self,"LESSONS\n"+c.units[r],2.87,1.75,-5.2,.005)
	for h in [1.12,2.88]:box(self,2.87,h,-5.19,2.94,.035,.04,brass)
	for j in 7:
		box(self,2.28+j*.19,1.32,-5.19,.124,.068,.04,"65fcdc" if j<=r else accent)
func decor(w,l):
	box(w,0,0,0,l,5,.2,"354266")
	box(w,0,-1.26,.12,l,1.55,.1,accent)
	for h in [-1.9,-.48,1.97]:box(w,0,h,.2,l,.12,.18,wood)
func prop(b,s):
	if s in ["Recorder","Clinic radio","Camera"]:
		box(b,0,.31,0,1.39,.8,.59,navy)
		box(b,0,.33,.3,1.3,.63,.06,"d56a42")
		for x in [-.32,.32]:
			box(b,x,.36,.36,.48,.48,.09,navy,1)
			box(b,x,.36,.42,.24,.24,.04,paper,1)
		box(b,0,.75,0,.8,.12,.22,brass)
		if s=="Camera":box(b,0,.3,.49,.68,.68,.39,navy,1)
	elif s=="Clock":
		for j in 2:box(b,0,.48,-.29+j*.07,1.18-j*.12,1.18-j*.12,.12,[navy,paper][j],1)
		for j in 12:box(b,.46*sin(j*PI/6),.48+.46*cos(j*PI/6),-.12,.045,.07,.04,navy)
		box(b,0,.68,-.07,.045,.42,.06,navy)
		box(b,.12,.48,-.06,.3,.06,.06,"dc4933")
	elif s=="Hideout":
		slide=Node3D.new()
		b.add_child(slide)
		box(slide,0,.5,0,1.2,1.2,.16,brass)
		box(slide,0,.5,.09,1.06,1.06,.08,"99deea")
		for j in 2:box(slide,.15+j*.17,.65,.15,.05,.58,.02,paper).rotation.z=-.43
	elif s in ["Drawer","Suitcase","Treasure","Key slots","Hideout"]:
		slide=Node3D.new()
		b.add_child(slide)
		box(slide,0,.26,0,1.66,.68,.92,wood)
		box(slide,0,.58,0,1.75,.11,.98,navy)
		for x in [-.61,.61]:box(slide,x,.24,0,.12,.68,.98,brass)
		box(slide,0,.29,.5,.29,.26,.08,brass)
		box(slide,0,.29,.56,.07,.14,.04,navy)
		if s=="Suitcase":box(slide,0,.72,0,.7,.19,.14,navy)
	elif s in ["Passports","Explorers","Lost & Found"]:
		for j in 4:
			var x=-.78+j*.52
			box(b,x,.49,-.4,.45,.78,.04,paper)
			box(b,x,.35,-.35,.34,.3,.05,[brass,navy,"de6856","419979"][j],1)
			box(b,x,.57,-.32,.3,.33,.06,"de995e",1)
			box(b,x,.69,-.28,.33,.18,.06,navy,1)
	else:
		for j in [-1,0,1]:
			var page=box(b,j*.56,.48,-.36,.54,.82,.04,paper)
			page.rotation.z=j*.14
			for k in 4:box(b,j*.56,.67-k*.11,-.32,.36,.024,.03,navy)
			box(b,j*.56,.87,-.29,.09,.09,.09,"df5038",1)
		box(b,0,0,0,1,.15,.69,navy)
		box(b,0,.08,0,.95,.05,.64,paper)
func reveal():
	if slide and not opened:
		opened=true
		create_tween().tween_property(slide,"position",Vector3(.24,0,.56),.55)
		box(stations[4],-.61,.92,.14,.35,.35,.11,brass,1)
		box(stations[4],-.25,.92,.14,.64,.1,.11,brass)
		box(stations[4],0,.83,.14,.1,.17,.11,brass)
func unlock():
	for strip in locks:strip.material_override=materials["65fcdc"]
	create_tween().tween_property(door,"position:x",2.3,.85)
var locks=[]
func lamp(at,radius,power,tint):
	var light=OmniLight3D.new()
	light.position=at
	light.omni_range=radius
	light.omni_attenuation=.82
	light.light_energy=power
	light.light_color=Color(tint)
	light.light_specular=.48
	add_child(light)
func aura(parent,at,width,tint,strength):
	var glow=MeshInstance3D.new()
	glow.mesh=QuadMesh.new()
	glow.mesh.size=Vector2.ONE*width
	var mat=StandardMaterial3D.new()
	mat.billboard_mode=BaseMaterial3D.BILLBOARD_ENABLED
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.blend_mode=BaseMaterial3D.BLEND_MODE_ADD
	mat.albedo_texture=preload("res://assets/halo.png")
	mat.albedo_color=Color(tint)*strength
	mat.albedo_color.a=1
	glow.material_override=mat
	glow.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(glow)
	glow.position=at
func night_door():
	lamp(Vector3(0,2.6,-4.46),3.8,1.5,"4ae3ee")
	box(self,0,3.06,-5.11,2.27,.12,.18,navy)
	box(self,0,3.02,-4.99,1.53,.042,.048,"65fcdc")
	aura(self,Vector3(0,3,-4.88),2.65,"36eae3",.27)
	for side in [-1,1]:
		box(door,.83*side,0,.205,.039,2.59,.04,brass)
		locks.append(box(self,side*1.07,1.54,-5.12,.044,2.65,.05,"ff8752"))
		for y in [.27,1.4,2.68]:
			box(self,side*1.09,y,-5.13,.28,.17,.22,navy)
			box(self,side*1.09,y,-5,.091,.091,.055,brass,1)
	for y in [-1.25,-.69,.92,1.25]:box(door,0,y,.21,1.63,.045,.05,brass)
	for j in 9:box(door,-.47+j*.118,-.97,.23,.058,.29,.045,navy).rotation.z=-.46
	for side in [-1,1]:
		for z in [-3.75,0,3.75]:
			var x=4.72*side
			box(self,x,3.46,z,.35,.91,.35,brass,2)
			box(self,x,3.46,z,.37,.75,.37,"ffdfa0",2)
			aura(self,Vector3(x-side*.29,3.46,z),1.72,"ff9645",.48)
		for y in [3.94,4.09]:box(self,side*4.58,y,0,.076,.076,10.95,brass)
func details(b,i):
	for side in [-1,1]:
		box(b,side*1.08,-.66,.65,.045,.81,.055,brass)
		box(b,side*1.106,.58,-.355,.036,1.21,.043,brass)
		for j in [-1,1]:
			var x=side*.51
			var y=-.67+j*.172
			box(b,x,y,.641,.97,.316,.044,wood)
			box(b,x,y,.672,.42,.105,.031,brass)
			box(b,x,y,.692,.29,.054,.02,navy)
			box(b,x,y-.077,.721,.32,.043,.077,brass)
		box(b,side*.99,-1.105,.59,.15,.11,.155,brass)
	box(b,0,1.087,-.32,2.19,.025,.049,"65fcdc")
	box(b,0,1.632,-.37,2.42,.042,.118,brass)
	for k in 3:box(b,-.98+k*.096,-.188,.7,.052,.042,.035,"65fcdc" if k<=i else brass)
	var at=b.to_global(Vector3(0,.85,.59))
	lamp(at,1.96,.76,"ffd599")
	for j in 2:
		var x=.72+j*.22
		box(b,x,.04,.33,.145,.29,.145,"172638",2)
		box(b,x,.087,.33,.148,.119,.148,brass,2)
		box(b,x,.225,.33,.083,.099,.083,"65fcdc",2)
		aura(b,Vector3(x,.22,.39),.64,"55efe1",.34)
