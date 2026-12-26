extends Node3D
const navy="142337"
const brass="ffbb53"
const paper="fff0ce"
const wood="9d593e"
const accents=["1b7677","40579b","973d39","376445","664492"]
var index=0
var workshop=preload('joinery.gd').new()
var economical=false
var data
var locks=[]
var motion=[]
var clock_hands=[]
var globe
var reels=[]
var slot_lights=[]
var terrain={}
const flame="ffdfa0"
const ice="65fcdc"
const amber="ff8752"
const iron="394456"
const ivory="dec698"
const cloth="6d2730"
const tile="stone"
const surfaces=["cork","kiln","brick","lime","stone","alloy","oak"]
func finish(mesh,key,u,v):
	if key=="range":key="alpine"
	if key=="brick":key="kiln"
	var id=str([key,u,v])
	if not terrain.has(id):
		var mat=StandardMaterial3D.new()
		mat.albedo_texture=load("res://assets/"+key+".jpg")
		mat.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		if key in surfaces:
			mat.normal_enabled=true
			mat.normal_texture=load("res://assets/"+key+"_n.jpg")
			mat.normal_scale=.82
			mat.roughness={"oak":.63,"alloy":.37,"stone":.35}.get(key,.8)
			if key=="alloy":mat.metallic=.46
		elif key=="alpine":mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.uv1_scale=Vector3(u,v,1)
		terrain[id]=mat
	mesh.material_override=terrain[id]
	return mesh
func group(parent,x,y,z,ang=0):
	var n=Node3D.new()
	parent.add_child(n)
	n.position=Vector3(x,y,z)
	n.rotation.y=ang
	return n
func post(x,z,w,d,h,ang=0,id=-1):
	var b=solid(Vector3(x,h*.5,z),Vector3(w,h,d),id)
	b.rotation.y=ang
	var n=group(b,0,-h*.5,0)
	return n
func contact(x,z,w,d,angle=0):
	var plane=MeshInstance3D.new()
	plane.mesh=PlaneMesh.new()
	plane.mesh.size=Vector2(w*1.94,d*1.98)
	var mat=ShaderMaterial.new()
	mat.shader=Shader.new()
	mat.shader.code="shader_type spatial; render_mode unshaded, blend_mix, depth_draw_never; void fragment(){vec2 q=abs(UV-vec2(0.5))*2.0; ALBEDO=vec3(0.003,0.004,0.008); ALPHA=0.56*(1.0-smoothstep(0.12,0.91,length(q)));}"
	plane.material_override=mat
	plane.position=Vector3(x,.012,z)
	plane.rotation.y=angle
	plane.cast_shadow=0
	add_child(plane)
func stop(i,x,z,w,d,angle=0,h=2.35):
	var b=post(x,z,w,d,h,angle,i)
	stations[i]=b
	contact(x,z,w,d,angle)
	return b
func tag(b,i,y,z,sz=.0041):
	var title="%02d   %s"%[i+1,data.sites[index][i]]
	var width=maxf(1.04,title.length()*sz*26)
	box(b,0,y,z,width,.318,.049,navy)
	box(b,0,y-.148,z+.031,width,.014,.012,ice if index==4 else brass)
	sign3(b,title,0,y,z+.031,sz)
func rod(parent,a,b,d,col):
	var u=box(parent,0,0,0,d,d,a.distance_to(b),col)
	u.position=(a+b)*.5
	u.basis=Basis.looking_at(b-a,Vector3.RIGHT if abs((b-a).normalized().y)>.97 else Vector3.UP).scaled_local(Vector3(d,d,a.distance_to(b)))
	return u
func disk(n,x,y,z,d,t,col):
	var o=box(n,x,y,z,d,t,d,col,2)
	o.rotation.x=PI/2
	return o
func ring(n,x,y,z,r,t,col,vertical=false):
	var o=MeshInstance3D.new()
	var m=TorusMesh.new()
	m.inner_radius=r-t
	m.outer_radius=r+t
	m.rings=48
	m.ring_segments=8
	o.mesh=m
	n.add_child(o)
	o.position=Vector3(x,y,z)
	if vertical:o.rotation.x=PI/2
	if not materials.has(col):
		var sample=box(n,0,0,0,.001,.001,.001,col)
		sample.queue_free()
	o.material_override=materials[col]
	return o
func slab(n,x,y,z,w,h,d,key,u=1,v=1):
	return finish(box(n,x,y,z,w,h,d,wood),key,u,v)
func _process(dt):
	if globe:globe.rotate_y(.11*dt)
	for a in motion:a.rotate_y(dt*.24)
func run_tape():
	for n in reels:create_tween().tween_property(n,"rotation:z",n.rotation.z-TAU*3,4)
func set_time(hour,minute):
	if clock_hands.size()==2:
		clock_hands[0].rotation.z=-(hour+minute/60.)*PI/6
		clock_hands[1].rotation.z=-minute*PI/30
func slot_count(count):
	for i in slot_lights.size():slot_lights[i].material_override=materials[ice if i<count else iron]
func reveal():
	if opened:return
	opened=true
	if index==4:
		slot_count(4)
		return
	if slide:
		if index in [2,3]:create_tween().tween_property(slide,"rotation:x",-1.36,.6)
		else:create_tween().tween_property(slide,"position",slide.position+Vector3(.88,0,0) if index==1 else Vector3(0,.84,.93),.54)
	var n=stations[4]
	var k=group(n,0,1.49,.48)
	ring(k,-.17,0,0,.104,.034,brass,true)
	box(k,.08,0,0,.32,.053,.056,brass)
	for x in [.12,.21]:box(k,x,-.044,0,.045,.104,.052,brass)
	aura(k,Vector3.ZERO,.85,"ffcb60",.45)
func unlock():
	for strip in locks:strip.material_override=materials[ice]
	if index==4:create_tween().tween_property(door,"position:y",5.2,1.56)
	else:create_tween().tween_property(door,"position:x",2.45,.85)
func surface(at):
	if at.z< -4.92:return "metal"
	match index:
		0:return "rug" if abs(at.x)<1.55 and abs(at.z)<3.35 else "wood"
		1:return "wood" if at.z<5.5 else "rug"
		2:return "stone"
		3:return "wood"
	return "metal"

var slide
var door
var accent
var materials={}
static var shared_sky:Sky
var stations=[]
var artifacts=[]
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
		m.mesh.radial_segments=16 if economical or size.length()<.22 else 32
		m.mesh.rings=8 if economical or size.length()<.22 else 16
	else:
		m.mesh=CylinderMesh.new()
		m.mesh.radial_segments=16 if economical or size.length()<.22 else 32
		m.mesh.height=1
	m.scale=size
	if not materials.has(col):
		var mat=StandardMaterial3D.new()
		mat.albedo_color=Color.from_string(col,Color.WHITE)
		mat.roughness=0.85
		if col in [iron,brass,navy]:
			mat.metallic=.32
			mat.roughness=.34
		if col in [wood,brass,iron,navy,accent,"hide","b6afa0","3e544e","305672","6d2730","1c1b1a"]:
			var texture="gunmetal"
			mat.albedo_color=Color.from_string(col,Color.WHITE).lightened(.145)
			mat.roughness=.38
			mat.metallic=.36
			if col==wood:
				texture="rosewood"
				mat.albedo_color=Color("fff7e2")
				mat.roughness=.435
				mat.metallic=0.
			elif col=="hide" or col=="6d2730":
				texture="hide"
				mat.roughness=.66
				mat.metallic=0.
				mat.albedo_color=Color.WHITE if col=="hide" else Color("bc5049")
			elif col==brass:
				texture="patina"
				mat.albedo_color=Color.WHITE
				mat.roughness=.29
				mat.metallic=.57
			elif col==iron:mat.albedo_color=Color("8396ac")
			elif col=="b6afa0":mat.albedo_color=Color.WHITE
			mat.albedo_texture=load("res://assets/"+texture+".jpg")
			mat.normal_enabled=not economical
			mat.normal_texture=load("res://assets/"+texture+"_n.jpg")
			mat.normal_scale=.63 if texture in ["hide","rosewood"] else .42
			mat.vertex_color_use_as_albedo=true
			if not economical:
				mat.roughness_texture=mat.albedo_texture
				mat.roughness_texture_channel=BaseMaterial3D.TEXTURE_CHANNEL_GREEN
				mat.roughness=minf(1.,mat.roughness*1.68)
			mat.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		elif col in ["143653","106455","235444"]:
			mat.roughness=.135
			mat.metallic=.39
		elif col=="354266":
			mat.albedo_texture=preload("res://assets/damask.png")
			mat.uv1_scale=Vector3(5,3,1)
		elif col=="rug":
			mat.albedo_color=Color.WHITE
			mat.albedo_texture=preload("res://assets/runner.png")
			mat.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		elif col=="city":
			mat.albedo_color=Color.WHITE
			mat.albedo_texture=preload("res://assets/citynight.jpg")
			mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		elif col in ["ffdfa0","65fcdc","ff8752"]:
			mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		materials[col]=mat
	m.material_override=materials[col]
	parent.add_child(m)
	m.position=pos
	return m
func rounded(p,x,y,z,w,h,d,c,r):
	var m=box(p,x,y,z,w,h,d,c)
	m.set_meta("round",r)
	return m
func tube(n,a,b,r,col):
	var axis=b-a
	var ob=part(n,(a+b)*.5,Vector3(2*r,axis.length(),2*r),col,2)
	ob.quaternion=Quaternion(Vector3.UP,axis.normalized())
	return ob
func taper(n,x,y,z,h,bottom,top,col):
	var ob=box(n,x,y,z,1,h,1,col,2)
	ob.mesh.top_radius=top
	ob.mesh.bottom_radius=bottom
	return ob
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
	t.outline_size=2
	p.add_child(t)
	t.position=Vector3(x,y,z)
	return t
var shutter
func build(c,r,low,lighting=true):
	data=c
	economical=low
	index=r
	stations.resize(5)
	accent=accents[r]
	var env=WorldEnvironment.new()
	env.environment=Environment.new()
	env.environment.background_mode=Environment.BG_COLOR
	env.environment.background_color=Color("071328")
	env.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color=Color("91a8ef")
	env.environment.ambient_light_energy=.31
	if shared_sky==null:
		shared_sky=Sky.new()
		var skylight=ProceduralSkyMaterial.new()
		skylight.sky_top_color=Color("273957")
		skylight.sky_horizon_color=Color("948376")
		skylight.ground_horizon_color=Color("4b4545")
		skylight.ground_bottom_color=Color("191522")
		shared_sky.sky_material=skylight
	env.environment.sky=shared_sky
	env.environment.reflected_light_source=Environment.REFLECTION_SOURCE_SKY
	if lighting:add_child(env)
	else:env.free()
	var sun=DirectionalLight3D.new()
	sun.rotation_degrees=Vector3(-56,-34,0)
	sun.light_color=Color("96c4ff")
	sun.light_energy=.134
	sun.shadow_enabled=not low
	sun.directional_shadow_mode=DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.directional_shadow_max_distance=17.
	sun.shadow_normal_bias=.72
	sun.shadow_bias=.055
	if lighting:add_child(sun)
	else:sun.free()
	shell(r)
	design(r)
	merge_fixtures()
func design(_r):pass
func shell(r):
	var height=[4.45,4.2,6.4,6.3,5.6][r]
	var key=["brick","lime","brick","oak","alloy"][r]
	slab(self,0,-.055,0,10,.11,11,["oak","oak","stone","oak","alloy"][r],3,3)
	if r!=3:slab(self,0,height+.1,0,10,.2,11,"alloy" if r==4 else "oak",3,3).cast_shadow=0
	for side in [-1,1]:
		var wall=post(5.1*side,0,11,.2,height,-side*PI/2)
		if r==0 or (r==1 and side==-1):
			var sill=1.085 if r==0 else 1.32
			var top=3.835 if r==0 else 3.82
			slab(wall,0,sill*.5,0,11,sill,.2,key,5,1)
			slab(wall,0,(top+height)*.5,0,11,height-top,.2,key,5,1)
			for x in ([-5.075,0,5.075] if r==0 else [-5.225,-1.725,1.725,5.225]):
				slab(wall,x,(top+sill)*.5,0,(1.1 if x==0 else .85) if r==0 else (.55 if abs(x)>5 else .45),top-sill,.2,key)
		elif r!=3 and not (r==2 and side==-1):slab(wall,0,height*.5,0,11,height,.2,key,5,2.6)
		var front=post(side*3.05,-5.6,4,.2,height)
		slab(front,0,height*.5,0,4,height,.2,key,1.97,2.6)
		if r==1:
			var back=post(3.05 if side>0 else -2,5.6,4 if side>0 else 2,.2,4)
			slab(back,0,2,0,4 if side>0 else 2,4,.2,key)
		else:
			pass
		box(self,side*1.12,1.6,-6.53,.16,3.2,2.58,navy)
		box(self,side*1.06,1.51,-5.33,.16,3,.32,iron)
		locks.append(box(self,side*1.05,1.51,-5.15,.037,2.8,.04,amber))
	if r==0:
		slab(post(0,5.6,10,.2,height),0,height*.5,0,10,height,.2,key,5,2.6)
	else:
		var entry=-4 if r==1 else 0
		var depth=9.6 if r==1 else 5.6
		if r==1:
			slab(post(1,9.6,8,.2,4),0,2,0,8,4,.2,key)
			slab(post(-3,7.55,.16,4.12,4),0,2,0,.16,4,4.12,"oak")
			box(self,-4,3.57,5.6,2,1,.22,iron)
			lamp(Vector3(-4,2.65,6.5),3,1.4,"77caff")
		else:
			for a in [-1,1]:slab(post(a*3,5.6,4,.2,height),0,height*.5,0,4,height,.2,key)
		box(self,entry,(height+3)*.5,depth,2,height-3,.24,iron)
		shutter=solid(Vector3(entry,4.6,depth),Vector3(2,3,.15))
		slab(shutter,0,0,0,2,3,.16,"alloy")
		for a in [-1,1]:box(shutter,a*.85,0,-.097,.022,2.77,.015,amber)
		sign3(shutter,"ROOM   0"+str(r+1),0,0,-.1,.005).rotation.y=PI
	for a in [-1,1]:
		slab(post(a*1.11,-7.75,.18,4.6,3.3),0,1.6,0,.18,3.2,4.6,"alloy")
		for j in 4:
			box(self,a*1.005,1.5,-6-j, .075,3,.084,iron)
			box(self,a*.96,1.68,-6-j,.022,1.84,.034,ice)
	slab(self,0,-.065,-7.75,2.1,.126,4.6,"alloy")
	box(self,0,3.13,-7.75,2.1,.26,4.6,navy)
	for j in 3:
		for a in [-1,1]:box(self,a*.138,.006,-6.6-j,.36,.012,.045,brass).rotation.y=-a*.58
	if r==4:
		slab(self,0,1.54,-9.83,2.05,3.1,.19,"oak")
		for a in [-1,1]:box(self,a*.77,1.5,-9.71,.084,2.88,.05,flame)
		sign3(self,"FREEDOM",0,1.77,-9.69,.006)
	lamp(Vector3(0,2.66,-7.78),3.44,1.4,"76cfe9")
	slab(self,0,(height+3)/2,-5.6,2.17,height-3,.2,key)
	
	box(self,0,3.05,-5.31,2.33,.18,.3,navy)
	box(self,0,3.02,-5.14,1.65,.055,.04,ice)
	door=solid(Vector3(0,1.48,-5.41),Vector3(2.1,3,.23),5)
	box(door,0,0,0,2.09,3,.24,navy)
	box(door,0,0,.13,1.91,2.81,.07,accent)
	if r==4:
		disk(door,0,0,.22,1.93,.19,iron)
		for j in 12:
			var a=PI*j/6
			box(door,.84*sin(a),.84*cos(a),.34,.103,.22,.1,brass).rotation.z=-a
		ring(door,0,0,.37,.67,.037,ice,true)
	elif r==2:
		for x in [-.44,.44]:
			box(door,x,.3,.18,.81,1.2,.08,iron)
			box(door,x,.3,.23,.71,1.1,.05,navy)
	else:
		for h in [-.87,.12,.96]:
			box(door,0,h,.18,1.6,.64,.056,wood if r!=3 else iron)
			box(door,0,h,.21,1.46,.52,.046,navy if r==0 else accent)
		box(door,.75,-.28,.31,.34,.09,.19,brass)
	box(door,0,.12,.395,1.03,.42,.052,navy)
	sign3(door,"EXIT",0,.12,.43,.0064)
	lamp(Vector3(0,2.42,-4.35),3.55,1.25,"78e6ff")
func lamp(at,radius,power,tint):
	var light=OmniLight3D.new()
	light.position=at
	light.omni_range=radius
	light.omni_attenuation=.82
	light.light_energy=power
	light.light_color=Color(tint)
	light.light_specular=.82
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

# Batch only immobile boxes. Collision nodes and movable parts stay independent.
func merge_fixtures():
	var groups={}
	var movable=[door,annex,slide,globe]+motion+clock_hands+reels+slot_lights+locks
	for m in find_children("*","MeshInstance3D",true,false):
		if m.cast_shadow==0:continue
		var small=m.scale.length()<.27
		if small:m.cast_shadow=0
		if m.mesh is BoxMesh:
			if not economical and not small:workshop.finish(m)
		elif not (m.mesh is CylinderMesh or m.mesh is SphereMesh):continue
		var node=m
		while node!=self and node not in movable:node=node.get_parent()
		if node!=self:continue
		var mat=m.material_override
		var key=[mat,m.mesh if m.mesh is ArrayMesh else m.mesh.get_class(),m.cast_shadow]
		if m.mesh is CylinderMesh or m.mesh is SphereMesh:key.append(m.mesh.radial_segments)
		if m.mesh is CylinderMesh and m.mesh.top_radius!=m.mesh.bottom_radius:
			if not is_equal_approx(m.mesh.top_radius,.002):continue
			m.scale*=Vector3(m.mesh.bottom_radius,1,m.mesh.bottom_radius)
			m.mesh.bottom_radius=1.
			m.mesh.top_radius=.002
			key.append("pine")
		if not groups.has(key):groups[key]=[]
		groups[key].append(m)
	for key in groups:
		var mat=key[0]
		var parts=groups[key]
		if parts.size()<3:continue
		var batch=MultiMeshInstance3D.new()
		batch.multimesh=MultiMesh.new()
		batch.multimesh.transform_format=MultiMesh.TRANSFORM_3D
		batch.multimesh.mesh=parts[0].mesh
		batch.multimesh.instance_count=parts.size()
		batch.material_override=mat
		batch.cast_shadow=parts[0].cast_shadow
		add_child(batch)
		for j in parts.size():
			batch.multimesh.set_instance_transform(j,global_transform.affine_inverse()*parts[j].global_transform)
			parts[j].hide()
			parts[j].queue_free()

