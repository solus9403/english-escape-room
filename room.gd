extends Node3D
const navy="172d42"
const brass="ffbb53"
const paper="fff0ce"
const wood="995939"
const accents=["258d89","577fcc","bb5644","318559","7756a2"]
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
		mat.albedo_color=Color(col)
		mat.roughness=0.85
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
	env.environment.background_color=Color("a3e4fc")
	env.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color=Color("fff3e6")
	env.environment.ambient_light_energy=0.76
	add_child(env)
	var sun=DirectionalLight3D.new()
	sun.rotation_degrees=Vector3(-56,-34,0)
	sun.light_color=Color("fff1dc")
	sun.light_energy=.62
	sun.shadow_enabled=not low
	add_child(sun)
	for j in 22:
		box(self,0,-.06,5.25-j*.5,10,.12,.494,["bc7e53","c88c61","b87950"][j%3])
	box(self,0,4.6,0,10,.2,11,"f1d4a2").cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for z in [-4,0,4]:
		box(self,0,4.36,z,10,.28,.22,wood)
		for x in [-2,2]:
			box(self,x,4,z,.05,.75,.05,navy)
			box(self,x,3.65,z,.95,.3,.95,brass,2)
			box(self,x,3.52,z,.83,.24,.83,paper,1)
	var rug=box(self,0,.016,0,3.95,.03,9.5,navy)
	box(self,0,.04,0,3.78,.024,9.34,brass)
	box(self,0,.06,0,3.7,.024,9.26,accent)
	for z in [-3,-1,1,3]:
		for x in [-1,1]:
			box(self,x*.15,.08,z,.4,.012,.065,paper).rotation.y=-x*.55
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
		for j in [-1,1]:
			box(back,x+.61*j,.5,.22,1.15,2.38,.08,"92d8ec")
			box(back,x+.61*j,-.38,.27,1.15,.6,.05,"57928a")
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
	var plaque=box(self,2.87,2,-5.29,3.12,2,.12,navy)
	sign3(self,"LAB  /  12",2.87,2.38,-5.2,.008)
	sign3(self,"LESSONS\n"+c.units[r],2.87,1.75,-5.2,.005)
func decor(w,l):
	box(w,0,0,0,l,5,.2,"f5dcb6")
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
	create_tween().tween_property(door,"position:x",2.3,.85)
