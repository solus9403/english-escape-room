extends "res://fixtures.gd"
func design(r):
	exterior()
	match r:
		0:agency()
		1:school()
		2:terminal()
		3:outpost()
		4:vault()
func desk(n,w,d,h=1,metal=false):
	for x in [-1,1]:
		for z in [-1,1]:
			var px=x*(w/2-.096)
			var pz=z*(d/2-.09)
			if index==1 or metal:
				tube(n,Vector3(px,.025,pz),Vector3(px,h-.06,pz),.032,iron)
				box(n,px,.043,pz,.085,.083,.085,ebony,2)
			else:turned(n,px,pz,h,.071,wood)
	loft(n,0,h-.098,0,w*.5,.098,d*.5,wood,[0,.005,.01,.94,.11,.975,.23,.99,.49,1.,.77,.999,.93,.989,1.,.97,1.,.001],.148)
	for a in [-1,1]:
		box(n,a*(w*.5-.123),h-.19,0,.037,.16,d-.161,wood)
		pin(n,a*(w*.5-.121),h-.14,d*.5-.028)
	rounded(n,0,h-.093,0,w-.028,.024,d-.032,brass if index!=1 else iron,.009)
	rounded(n,0,h-.137,0,w-.104,.085,d-.078,wood,.024)
	if index==1:
		box(n,0,h-.29,0,w-.19,.036,d-.116,iron)
		box(n,0,h-.214,-d*.37,w-.2,.14,.03,iron)
func sheets(n,x,y,z):
	for k in 3:
		var a=group(n,x,y+k*.013,z,k*.17)
		box(a,0,0,0,.42,.009,.55,paper)
		for i in 5:box(a,0,.007,-.16+i*.06,.31,.004,.009,navy)
func suitcase(n,px,py,pz,col,lid=false):
	var k=group(n,px,py,pz)
	loft(k,0,0,0,.708,.52,.42,skin if index==2 else col,PAD,.19)
	for j in 38:
		for y in [.069,.457]:box(k,-.546+j*.0295,y,.418,.016,.004,.005,ivory)
	for x in [-.47,.47]:
		for j in 6:disk(k,x,.105+j*.049,.439,.017,.012,ebony)
		for s in [-1,1]:box(k,x+s*.062,.431,.463,.013,.142,.026,brass)
	for x in [-1,1]:
		for y in [.068,.435]:
			rounded(k,x*.621,y,.366,.159,.119,.121,brass,.045)
			pin(k,x*.62,y,.434)
	pull(k,0,.279,.436,.405)
	for a in [-1,1]:
		box(k,a*.47,.26,0,.085,.535,.864,wood)
		box(k,a*.47,.43,.445,.139,.13,.05,brass)
		pin(k,a*.47,.427,.478,.019)
	var top=group(k,0,.52,-.42)
	loft(top,0,0,.42,.718,.18,.432,skin if index==2 else col,PAD,.221)
	box(top,0,.018,.42,1.451,.038,.87,brass)
	for a in [-1,1]:box(top,a*.47,.1,.42,.088,.159,.86,wood)
	if lid:slide=top
func archive_drawers(n,w,rows,col):
	box(n,0,rows*.177,0,w,.354*rows,.81,col)
	for j in rows:
		var y=.177+j*.354
		box(n,0,y,.43,w-.066,.322,.061,col)
		box(n,0,y+.04,.47,.39,.106,.032,brass)
		box(n,0,y+.04,.49,.32,.066,.012,paper)
		pull(n,0,y-.065,.48,.254)
		for side in [-1,1]:pin(n,side*.174,y+.04,.49,.01)
		sign3(n,"FILE     %02d"%(j+1),0,y+.04,.498,.0011).modulate=Color(ebony)
func window(n,x,y,z,w,h,mountain=false):
	var glass=box(n,x,y,z,w,h,.014,"17355a")
	var pane=StandardMaterial3D.new()
	pane.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	pane.albedo_color=Color(.19,.37,.61,.09 if mountain else .14)
	pane.roughness=.16
	pane.metallic=.39
	glass.material_override=pane
	glass.cast_shadow=0
	for side in [-1,1]:
		box(n,x+side*w*.5,y,z,w*.024,h+.18,.23,wood)
		box(n,x,y+side*h*.5,z,w+.12,.09,.24,wood)
	for a in [-1,0,1]:box(n,x+w*a*.28,y,z+.12,.052,h,.049,navy)
	box(n,x,y-h*.5,z+.14,w+.24,.083,.31,wood)
	box(n,x,y+.23*h,z+.15,w,.067,.056,navy)
func agency():
	box(self,0,.026,0,3.19,.04,6.81,brass)
	box(self,0,.055,0,3.11,.022,6.72,"rug")
	for side in [-1,1]:
		var w=group(self,side*4.83,0,0,-side*PI/2)
		for x in [-2.6,2.6]:
			window(w,x,2.46,0,4.1,2.75)
			for j in range(11):box(w,x,3.78-.125*j,.23,4.18,.062,.125,wood).rotation.x=.38
		for z in [-4,0,4]:box(self,0,4.26,z,10,.25,.29,wood)
	for z in [-2.9,1.4]:
		box(self,0,3.95,z,.038,.92,.038,brass)
		taper(self,0,3.59,z,.344,.57,.164,"235444")
		box(self,0,3.789,z,.293,.106,.293,brass,2)
		ring(self,0,3.418,z,.572,.018,brass)
		box(self,0,3.405,z,1.15,.04,1.15,brass,2)
		box(self,0,3.35,z,.93,.13,.93,flame,1)
		aura(self,Vector3(0,3.26,z),2.4,"ffb960",.38)
		lamp(Vector3(0,3.02,z),5,2.16,"ffbd79")
	var b=stop(0,-3.84,2.1,2.7,1.4,PI/2)
	desk(b,2.71,1.42)
	var rec=group(b,-.17,1.1,0)
	prop(rec,"Recorder")
	for x in [-.32,.32]:
		var reel=group(rec,x,.36,.456)
		reels.append(reel)
		for j in 3:
			var a=TAU*j/3
			disk(reel,.135*sin(a),.135*cos(a),0,.084,.025,iron)
	sheets(b,.82,1.04,.21)
	tag(b,0,1.04,.74)
	lamp(Vector3(-2.8,2.3,2.1),3.94,1.7,"ffc983")
	var wall=stop(1,-2.15,-1.4,3.76,.48,.53,2.84)
	for a in [-1,1]:box(wall,a*1.62,1.33,0,.08,2.66,.1,iron)
	box(wall,0,1.77,0,3.78,1.93,.15,wood)
	slab(wall,0,1.77,.087,3.63,1.81,.044,"cork",2,1)
	var last=Vector3.ZERO
	for j in 8:
		var x=-1.3+(j%4)*.85
		var y=1.33+int(j/4)*.84
		var k=group(wall,x,y,.128)
		k.rotation.z=.14*sin(j*4.3)
		box(k,0,0,0,.52,.65,.026,paper)
		if j in [0,2,5,7]:
			var photo=MeshInstance3D.new()
			k.add_child(photo)
			photo.mesh=QuadMesh.new()
			photo.mesh.size=Vector2(.452,.454)
			photo.position=Vector3(0,.052,.022)
			var em=StandardMaterial3D.new()
			em.albedo_texture=preload("res://assets/evidence.jpg")
			var cell=[0,2,5,7].find(j)
			em.uv1_scale=Vector3(.483,.483,1)
			em.uv1_offset=Vector3((cell%2)*.5+.008,int(cell/2)*.5+.008,0)
			em.roughness=.57
			photo.material_override=em
		else:
			for i in 6:box(k,0,.18-i*.073,.028,.39,.013,.02,navy)
		sign3(k,"E  -  0"+str(j+1),0,-.246,.044,.0015)
		var pin=Vector3(x,y+.24,.21)
		part(wall,pin,Vector3.ONE*.07,amber,1)
		if j>0:rod(wall,last,pin,.015,"dd2726")
		if j>=4:rod(wall,Vector3(-1.3+((j+2)%4)*.85,1.57,.211),pin,.019,"d62921")
		last=pin
	tag(wall,1,2.87,.08)
	lamp(Vector3(-1.45,2.36,-.43),2.91,.96,"ffc783")
	var files=stop(2,3.94,-1.1,2.86,1.02,-PI/2)
	for i in 3:archive_drawers(group(files,(i-1)*.91,0,0),.9,6,"3e544e")
	tag(files,2,2.29,.42)
	lamp(Vector3(2.7,2.47,-1),3.48,1.15,"92d5ff")
	var lost=stop(3,3.45,2.61,2.39,1.07,-1.98)
	box(lost,0,1.16,0,2.29,2.32,.82,wood)
	for j in 8:
		var x=(j%4-1.5)*.548
		var y=.68+int(j/4)*.98
		box(lost,x,y,.42,.506,.88,.057,navy)
		var shelf=group(lost,x,y-.088,.509)
		box(shelf,0,-.308,0,.518,.04,.28,wood)
		sign3(lost,"0"+str(j+1),x,y+.29,.47,.0028)
		match j:
			0:
				rounded(shelf,0,0,0,.106,.57,.039,skin,.019)
				disk(shelf,0,0,.033,.284,.064,brass)
				disk(shelf,0,0,.074,.239,.026,ivory)
				for k in 12:
					var a=TAU*k/12
					box(shelf,.1*sin(a),.1*cos(a),.089,.009,.019,.005,ebony).rotation.z=-a
				box(shelf,.03,.026,.093,.01,.093,.008,ebony).rotation.z=-.83
				box(shelf,-.03,.01,.096,.01,.079,.007,ebony).rotation.z=1.15
			1:
				loft(shelf,0,-.264,0,.196,.272,.143,cloth,[0,.97,.2,1.,.5,.95,.7,.83,.88,.59,.97,.29,1.,.002])
				rounded(shelf,0,-.19,.116,.33,.094,.081,ebony,.039)
			2:
				rounded(shelf,0,-.084,0,.231,.446,.065,nickel,.031)
				rounded(shelf,0,-.084,.035,.212,.413,.021,ebony,.01)
				disk(shelf,0,-.257,.049,.023,.007,nickel)
			3:
				taper(shelf,0,-.105,0,.39,.012,.118,cloth)
				ring(shelf,.04,.157,0,.054,.012,brass,true)
				box(shelf,0,-.018,0,.024,.361,.024,wood,2)
			4:
				for t in [-1,1]:
					ring(shelf,t*.114,0,0,.094,.011,brass,true)
					tube(shelf,Vector3(t*.207,0,0),Vector3(t*.19,.145,-.063),.008,ebony)
				box(shelf,0,.018,0,.036,.012,.011,brass)
			5:
				rounded(shelf,0,-.064,0,.26,.42,.109,cloth,.053)
				for t in [-1,1]:rounded(shelf,t*.153,-.057,0,.09,.396,.086,cloth,.041).rotation.z=t*.18
				box(shelf,0,-.06,.063,.013,.411,.01,brass)
			6,7:
				for t in [-1,1]:
					var boot=group(shelf,t*.105,-.231,0)
					loft(boot,0,0,0,.077,.104,.154,skin if j==6 else ivory,PAD,.62)
					loft(boot,0,.04,-.047,.076,.17 if j==6 else .37,.077,skin if j==6 else ivory,PAD,.67)
	tag(lost,3,2.36,.47)
	var drawer=stop(4,2.76,-4.48,2.64,1.18)
	desk(drawer,2.62,1.24)
	archive_drawers(drawer,2.48,2,wood)
	slide=group(drawer,0,.84,.45)
	box(slide,0,0,0,2.5,.27,.29,wood)
	pull(slide,0,0,.155,.416)
	tag(drawer,4,1.19,.37)
	sheets(drawer,.91,1.03,0)
	for n in [drawer,b]:
		var light=group(n,-.98,1,0)
		bank_lamp(light)
		lamp(light.global_position+Vector3(0,.44,.13),1.74,.96,"ffbe61")
	sign3(self,"INVESTIGATIONS    /    12",0,3.48,-5.18,.0047)
	for j in 4:archive_drawers(group(post(-4+j*.95,-4.69,.94,.84,2.5),0,0,0),.92,7,iron)
func school():
	for side in [-1,1]:
		var w=group(self,side*4.83,0,0,-side*PI/2)
		for j in 3:
			if side==-1:window(w,(j-1)*3.45,2.57,0,3,2.5)
			box(w,(j-1)*3.45,.63,.02,3.46,1.23,.12,"3b6055")
		for z in [-2.8,1.6]:
			box(self,side*2,3.82,z,2.89,.18,.58,iron)
			for k in [-.15,.15]:box(self,side*2,3.724,z+k,2.72,.05,.08,"cffaff")
			lamp(Vector3(side*2,3.45,z),4.75,1.21,"a3c9ff")
	for side in [-1,1]:
		for row in 3:
			var z=-1.71+row*1.94
			var active=side<0 and row==2
			var seat=stop(1,side*1.69,z,1.67,1.55) if active else post(side*1.69,z,1.67,1.55,1.13)
			desk(seat,1.65,.85,.89)
			contact(side*1.69,z+.07,1.72,1.81)
			var chair=group(seat,0,0,.71)
			chair_frame(chair)
			study_tools(seat,row)
			if active:
				sheets(seat,0,.95,0)
				tag(seat,1,1.32,.25,.0036)
				lamp(Vector3(-1.68,1.63,2.02),1.6,.61,"ffce7f")
			else:
				field_book(seat,.157,.89,.019,.14*(row-1)*side,[cloth,navy,accent][row])
	var board=stop(0,-3,-5,3.68,.38)
	box(board,0,1.87,0,3.61,1.98,.14,wood)
	box(board,0,1.87,.09,3.44,1.81,.068,"173932")
	box(board,0,.91,.15,3.71,.08,.24,wood)
	sign3(board,"MONDAY     /     Class 5",0,2.41,.15,.0045)
	sign3(board,"A R T      +      M U S I C\n\n?    :    ?      =     HOME",0,1.78,.15,.0042)
	tag(board,0,3,.07)
	var tt=stop(2,4.65,-.81,3.74,.51,-PI/2)
	box(tt,0,1.9,0,3.52,2.26,.13,navy)
	for j in 6:
		for k in 3:
			var x=(k-1)*1.13
			var y=2.64-j*.292
			box(tt,x,y,.1,1.087,.259,.073,"3e515e")
			sign3(tt,data.timetable[j][k],x,y,.16,.00295)
	tag(tt,2,3.16,.11)
	var clock=stop(3,2.94,-5,2,.59,0,3.34)
	loft(clock,0,2.41,-.05,.963,.27,.963,wood,[0,.01,.01,.95,.21,.988,.34,1.,.53,.96,.62,.99,.84,.946,1.,.9,1.,.02]).rotation.x=PI/2
	for i in 60:
		var a=i*TAU/60
		box(clock,.765*sin(a),2.41+.765*cos(a),.243,.01,.046,.009,ebony).rotation.z=-a
	disk(clock,0,2.41,.2,1.68,.068,paper)
	ring(clock,0,2.41,.247,.836,.036,brass,true)
	ring(clock,0,2.41,.243,.504,.008,wood,true)
	disk(clock,0,2.41,.337,.12,.052,brass)
	for j in 12:
		var a=j*PI/6
		sign3(clock,str(j if j else 12),.608*sin(a),2.41+.608*cos(a),.26,.0025).modulate=Color(ebony)
		box(clock,.736*sin(a),2.41+.736*cos(a),.26,.047,.116,.026,navy).rotation.z=-a
	for j in 2:
		var pivot=group(clock,0,2.41,.293+.03*j)
		clock_hands.append(pivot)
		box(pivot,0,.23+.09*j,0,.061-j*.024,.46+.18*j,.024,navy if j==0 else cloth)
	set_time(10,10)
	tag(clock,3,1.27,.19)
	lamp(Vector3(3,2.41,-3.4),2.88,1.36,"ffce86")
	for j in 5:
		var unit=post(4.41,1.81+j*.71,.69,.89,2.45,-PI/2)
		box(unit,0,1.22,0,.68,2.44,.89,"305672")
		for k in 4:box(unit,0,1.81+k*.086,.456,.36,.039,.03,navy)
		box(unit,-.18,1.26,.47,.095,.29,.085,brass)
		sign3(unit,"B"+str(j+1),0,2.27,.46,.0035)
	annex=solid(Vector3(0,1.6,5.6),Vector3(2.14,3.2,.18),6)
	annex.rotation.y=PI
	slab(annex,0,0,0,2.15,3.2,.22,"oak")
	sign3(annex,"05   /   Hideout",0,.35,.15,.005)
	box(self,0,.012,7.5,10,.024,4,"rug")
	box(self,0,3.68,7.5,10,.2,4,navy)
	box(self,0,3.74,5.6,2.35,1.05,.26,iron)
	for side in [-1,1]:
		box(post(side*5.1,7.5,.2,4,4),0,2,0,.2,4,.2*20,wood)
		var bed=post((-1.99 if side<0 else 2.88),7.92,2,2.8,1.09)
		box(bed,0,.32,0,2,.64,2.8,wood)
		box(bed,0,.73,0,2,.24,2.81,paper)
		box(bed,0,.874,-.35,2.025,.16,2.06,accent)
		box(bed,0,.93,.97,1.53,.28,.68,paper,1)
	var hideout=stop(4,0,8.96,1.8,.78,PI)
	archive_drawers(hideout,1.78,3,wood)
	prop(group(hideout,0,1.24,0),"Hideout")
	tag(hideout,4,2.54,0)
	lamp(Vector3(0,2.6,7.12),4.6,2.54,"ffae6c")
	for i in range(5):
		var x=-4.29+i*.61
		box(self,x,.975,-4.78,.31,.076,.083,[ivory,brass,cloth][i%3])
	for k in 3:
		var h=group(self,-4.45,3.83,-3.58+3.48*k)
		box(h,0,0,0,.13,.129,3.3,iron)
		for j in 6:
			box(h,.01,-.76,-1.46+j*.076,.105,1.52,.071,cloth if j%2 else "4a1b27")
	sign3(self,"NIGHT SCHOOL",0,3.41,-5.24,.0054)
func terminal():
	# Island platform between a sleeper and the station arcade.
	var train=post(-4.12,0,1.71,10.82,3.34,PI/2)
	box(train,0,1,0,10.8,1.48,1.68,"67212b")
	box(train,0,2.98,.849,10.7,.29,.045,"cfa967")
	for h in [.61,1.56,3.15]:box(train,0,h,.878,10.8,.05,.06,brass)
	box(train,0,3.16,0,10.84,.35,1.85,iron)
	for k in 7:
		var u=-4.56+k*1.52
		box(train,u,1.778,.91,1.52,.14,.12,brass)
		for side in [-1,1]:box(train,u+side*.69,2.35,.91,.15,1.22,.11,navy)
		box(train,u,2.76,.99,1.09,.058,.04,flame)
		for side in [-1,1]:box(train,u+side*.51,2.33,.987,.112,.92,.069,cloth)
		disk(train,u,.37,.73,.67,.23,navy)
		disk(train,u,.37,.86,.29,.08,iron)
	sign3(train,"M I D N I G H T      E X P R E S S",0,1.15,.959,.005)
	for j in range(22):
		box(self,-2.68,.021,-5.25+j*.5,.15,.024,.385,brass)
	for x in [-2.88]:box(self,x,.019,0,.072,.022,10.91,brass)
	for z in range(-5,6,2):
		for side in [-1,1]:
			rod(self,Vector3(side*4.82,3.5,z),Vector3(0,5.74,z),.19,iron)
			rod(self,Vector3(side*4.8,3,z),Vector3(side*2.9,4.51,z),.13,iron)
		box(self,0,4.33,z,9.9,.126,.109,iron)
		if z in [-3,1,5]:
			box(self,.17,4,z,.032,.76,.032,navy)
			box(self,.17,3.72,z,.8,.149,.8,iron,2)
			box(self,.17,3.61,z,.63,.16,.63,flame,1)
			lamp(Vector3(.17,3.25,z),5.22,2.12,"ffc995")
			aura(self,Vector3(.17,3.42,z),2.1,"ffc06d",.34)
	for j in [-1,1]:
		var col=post(2.63,j*2.07,.42,.42,4.75)
		box(col,0,2.28,0,.31,4.56,.31,iron)
		for y in [.3,3.51]:box(col,0,y,0,.54,.59,.54,navy)
		box(col,0,2.9,0,.7,.93,.62,"1d4344")
		for angle in [0,PI]:sign3(group(col,0,0,0,angle),"12",0,2.9,.33,.009)
	for j in range(6):
		var a=group(self,-3.13,2.37,-4.56+j*1.52,PI/2)
		box(a,0,0,.007,.042,1.06,.042,iron)
		box(a,0,.188,.007,1.04,.055,.055,iron)
	var bench=stop(0,-1.85,1.38,2.63,.93,PI/2)
	for u in [-.91,.91]:
		box(bench,u,.39,0,.087,.78,.7,iron)
		box(bench,u,1.04,-.32,.07,1.19,.09,iron)
	for j in 5:
		box(bench,0,.74,-.35+.159*j,2.64,.11,.14,wood)
		box(bench,0,1+j*.145,-.36,2.62,.132,.086,wood)
	bench_trim(bench)
	field_book(bench,0,.801,.041,-.17,skin)
	sheets(bench,0,.914,.04)
	thermos(bench,.87,.802,.083)
	tag(bench,0,1.77,-.29)
	var cafe=stop(1,4.15,2.69,3.58,1.54,-PI/2)
	slab(cafe,0,.56,0,3.58,1.12,1.47,"brick")
	slab(cafe,0,1.145,0,3.72,.116,1.69,"oak")
	box(cafe,0,2.32,-.69,3.69,2.65,.09,navy)
	for j in 11:box(cafe,-1.64+.332*j,3.25,.1,.33,.15,1.74,cloth if j%2 else ivory).rotation.x=.19
	sign3(cafe,"C A F É    /    24 H",0,2.65,-.583,.006)
	for i in 5:thermos(cafe,-1.22+i*.29,1.205,.3)
	for j in 7:
		var bottle=group(cafe,-1.31+j*.426,1.206,-.422)
		taper(bottle,0,.205,0,.41,.103,.112,[emerald,cloth,navy][j%3])
		taper(bottle,0,.461,0,.107,.112,.038,[emerald,cloth,navy][j%3])
		box(bottle,0,.556,0,.083,.13,.083,brass,2)
		box(bottle,0,.244,0,.223,.167,.223,ivory,2)
	box(cafe,.82,1.43,.16,.69,.42,.691,iron)
	box(cafe,.82,1.782,.06,.57,.29,.19,navy)
	sign3(cafe,"$  8.50",.82,1.79,.168,.0022)
	sheets(cafe,.27,1.24,.48)
	tag(cafe,1,.88,.75)
	lamp(Vector3(3.31,2.51,2.84),3,1.55,"ffa771")
	var clinic=stop(2,4.1,-3.12,2.79,1.21,-PI/2)
	box(clinic,0,.59,0,2.81,1.18,1.24,"d7e1d9")
	box(clinic,0,1.29,-.56,2.85,2.58,.16,"144440")
	box(clinic,0,2.78,-.5,.97,.97,.17,ivory)
	for i in 2:box(clinic,0,2.78,-.39,.65,.187,.082,cloth).rotation.z=i*PI/2
	prop(group(clinic,0,1.31,0),"Clinic radio")
	rod(clinic,Vector3(-.56,2,0),Vector3(-1,2.64,0),.026,iron)
	tag(clinic,2,.87,.64)
	lamp(Vector3(2.91,2.4,-3.05),3.64,1.15,"95ffd6")
	var board=stop(3,4.46,-.36,2.66,.7,-PI/2,3.14)
	box(board,0,1.95,0,2.64,2.35,.27,navy)
	for j in 4:
		var y=2.27-j*.32
		box(board,0,y,.16,2.56,.269,.049,iron)
		sign3(board,["06  ·  PORT     08  10","09  ·  CITY     10  30","12  ·  LAKE     11  45","15  ·  HILL     12  00"][j],0,y,.201,.0036).modulate=Color(brass)
	tag(board,3,2.78,.24)
	var trolley=stop(4,-1.69,-3.3,1.95,1.31,.28)
	box(trolley,0,.35,0,1.88,.13,1.23,iron)
	for x in [-.71,.71]:
		disk(trolley,x,.19,.47,.418,.14,navy)
		box(trolley,x,1,-.54,.077,1.42,.077,brass)
	box(trolley,0,1.68,-.54,1.52,.095,.095,brass)
	suitcase(trolley,0,.4,0,"67362c",true)
	tag(trolley,4,1.9,-.5)
	lamp(Vector3(-1.9,2.47,-2.38),3,1.24,"ffb774")
	box(self,0,3.83,-4.9,5.61,.82,.17,navy)
	sign3(self,"PLATFORM   12          DEPARTURES",0,3.83,-4.79,.0052).modulate=Color(brass)
func tripod(n,h):
	for j in 3:
		var a=TAU*j/3
		var toe=Vector3(.58*cos(a),0,.58*sin(a))
		var pivot=Vector3(0,h,0)
		tube(n,pivot,toe,.023,brass)
		tube(n,pivot,pivot.lerp(toe,.56),.038,ebony)
		tube(n,pivot.lerp(toe,.48),pivot.lerp(toe,.54),.046,nickel)
		tube(n,pivot.lerp(toe,.95),toe,.036,ebony)
	box(n,0,h,0,.31,.16,.31,iron,2)
func outpost():
	# Timber ribs and panoramic mountain glass, around a survey island.
	for j in 8:
		var a=j*PI/4
		var oblique=j%2!=0
		var rad=4.78 if oblique else (5.26 if j in [0,4] else 4.83)
		var wall=group(self,rad*sin(a),0,rad*cos(a),a+PI)
		if oblique:
			var segment=post(rad*sin(a),rad*cos(a),4.46,.22,4.71,a+PI)
			pass
		if j not in [0,4]:
			window(wall,0,2.98,.15,4.08 if oblique else 3.72,3.65,true)
			slab(wall,0,.54,.23,4.12,1.08,.21,"oak")
		var start=Vector3(4.69*sin(a),4.68,4.69*cos(a))
		rod(self,start,Vector3(0,6.1,0),.208,wood)
		box(wall,1.95,2.31,.21,.213,4.62,.264,wood)
		box(wall,1.95,2.98,.412,.19,.59,.174,flame,2)
		for y in [2.682,3.278]:
			box(wall,1.95,y,.412,.246,.083,.246,brass,2)
		for x in [-.086,.086]:box(wall,1.95+x,2.98,.466,.018,.59,.018,iron,2)
		aura(wall,Vector3(1.95,2.98,.51),1.62,"ffbc64",.48)
	for j in 3:ring(self,0,4.64+j*.44,0,4.8-j*1.43,.073,wood)
	box(self,0,6.14,0,15,.1,15,"142034",2)
	for j in 8:
		var a=TAU*j/8
		rod(self,Vector3(1.37*sin(a),3.84,1.37*cos(a)),Vector3(2.01*sin(a),5.61,2.01*cos(a)),.024,iron)
	box(self,0,.021,0,4.3,.036,4.3,"23544c",2)
	for j in [1.36,1.87,2.06]:ring(self,0,.054,0,j,.017,brass)
	var map=stop(3,0,0,2.48,2.43)
	turned(map,0,0,1.07,.47,wood)
	taper(map,0,.142,0,.176,.94,.669,wood)
	taper(map,0,.895,0,.242,.658,1.19,wood)
	for y in [.112,.236,.813,1.045]:ring(map,0,y,0,.846 if y<.16 else .667 if y<1 else 1.391,.022,brass)
	loft(map,0,.974,0,1.436,.173,1.436,wood,[0,.03,.01,.91,.14,.94,.2,.98,.34,.97,.45,.999,.65,1.,.76,.99,.82,.98,.92,.99,1.,.946,1.,.001])
	for i in 96:
		var a=i*TAU/96
		box(map,1.317*sin(a),1.152,1.317*cos(a),.009,.01,.052 if i%4 else .098,brass).rotation.y=a
	ring(map,0,1.16,0,1.36,.043,brass)
	slab(map,0,1.169,0,2.16,.036,1.32,"survey")
	for j in 8:
		var a=j*PI/4
		box(map,1.239*sin(a),1.189,1.239*cos(a),.05,.026,.16,brass).rotation.y=a
	tag(map,3,1.32,1.11)
	var cam=stop(0,-3.37,1.48,1.13,1.12,1.05)
	tripod(cam,1.18)
	var body=group(cam,0,1.32,0)
	body.scale=Vector3.ONE*.81
	lens_camera(body)
	tag(cam,0,.94,.31,.00335)
	var plan=stop(1,2.32,2.86,2.05,1.12,-.58)
	desk(plan,2.22,1.17)
	box(plan,0,1.65,-.42,1.44,1.46,.11,wood)
	box(plan,0,1.65,-.34,1.28,1.31,.06,paper)
	for j in 5:box(plan,0,1.23+j*.167,-.29,1.16,.018,.021,iron)
	for j in 7:box(plan,-.57+j*.19,1.56,-.29,.015,.68,.021,iron)
	sign3(plan,"DECEMBER",0,2.08,-.256,.0039).modulate=Color(cloth)
	sheets(plan,0,1.018,.22)
	tag(plan,1,2.56,-.32,.00335)
	var people=stop(2,3.51,-1.53,1.94,1.42,-1.1)
	desk(people,2,1.42)
	globe=group(people,0,1.846,0,2.4)
	var earth=box(globe,0,0,0,1.27,1.27,1.27,"275478",1)
	earth.mesh.radial_segments=48
	earth.mesh.rings=24
	finish(earth,"atlas",1,1)
	ring(people,0,1.846,0,.825,.043,brass,true)
	box(people,0,1.05,0,.81,.145,.81,wood,2)
	tag(people,2,1.11,.709)
	var chest=stop(4,-2.92,-2.57,1.88,1.3,.63)
	slab(chest,0,.24,0,1.86,.48,1.29,"oak")
	suitcase(chest,0,.502,0,wood,true)
	for x in [-.62,.62]:box(chest,x,.805,.437,.082,.645,.062,brass)
	tag(chest,4,1.48,-.35)
	for j in 4:
		var a=TAU*j/4+.768
		lamp(Vector3(2.99*sin(a),2.62,2.99*cos(a)),4.3,1.44,"ffbc75")
	lamp(Vector3(0,3.24,0),5,1.69,"d9f5ff")
	sign3(self,"N    /    SUMMIT   12",0,3.53,-5.14,.005)
	for i in 2:ring(self,0,3.84+i*.12,0,1.37,.032,flame if i else brass)
func vault():
	# A circular lock chamber, ringed by angled equipment bays.
	for j in 12:
		var a=TAU*j/12
		if j in [0,6]:continue
		var rack=post(4.68*sin(a),4.68*cos(a),2.47,.47,5.4,a+PI)
		slab(rack,0,2.68,0,2.46,5.36,.47,"alloy",1,2)
		box(rack,0,2.46,.244,1.884,4.66,.084,navy)
		for side in [-1,1]:
			box(rack,side*1.09,2.6,.332,.136,5.2,.18,iron)
			box(rack,side*1.09,2.65,.428,.045,4.2,.019,ice if j%3 else amber)
		for k in 9:
			box(rack,0,.49+k*.481,.344,1.75,.361,.09,iron)
			box(rack,-.26,.49+k*.481,.397,1.022,.198,.039,navy)
			box(rack,.586,.49+k*.481,.404,.16,.048,.017,ice if k%3 else amber)
	for rad in [1.81,1.94,3.79]:
		ring(self,0,.029,0,rad,.022,ice if rad!=1.94 else iron)
	for j in 12:
		var a=TAU*j/12
		box(self,2.874*sin(a),.014,2.874*cos(a),.034,.021,1.66,iron).rotation.y=a
		rod(self,Vector3.ZERO+Vector3(0,5.08,0),Vector3(4.62*sin(a),5.08,4.62*cos(a)),.144,iron)
	for j in 3:
		ring(self,0,4.88-j*.36,0,3.51-j*.78,.132,iron)
		ring(self,0,4.75-j*.36,0,3.51-j*.78,.044,ice)
	var core=stop(3,0,-.52,1.97,1.97,0,3.29)
	loft(core,0,0,0,.995,1.18,.995,navy,[0,.01,.01,.99,.13,1.,.24,.964,.31,.89,.69,.89,.81,.96,.85,.94,.93,1.,1.,.97,1.,.01],1.,0.,.024)
	for y in [.41,.51,.61,.71,.81]:ring(core,0,y,0,.917,.017,nickel)
	for y in [.12,.29,1.12,3.52,3.69]:ring(core,0,y,0,.93,.047,ice if y==1.12 else iron)
	box(core,0,4.27,0,1.82,1.28,1.82,navy,2)
	for j in 24:
		var a=j*TAU/24
		var k=group(core,0,0,0,a)
		box(k,0,.684,.989,.091,.595,.038,iron)
		box(k,0,.85,1.011,.029,.213,.014,ice if j%3==0 else navy)
		pin(k,0,.467,1.016,.021)
	for y in [.345,1.068,3.75,3.96]:ring(core,0,y,0,.98,.044,nickel)
	var atom=group(core,0,2.35,0)
	motion.append(atom)
	for j in 3:
		var band=ring(atom,0,0,0,.75+.074*j,.028,ice if j!=1 else flame)
		band.rotation=Vector3(1.2,j*1.03,0)
	box(atom,0,0,0,.678,.678,.678,ice,1)
	aura(core,Vector3(0,2.35,.4),3.67,"45caff",.74)
	tag(core,3,1.36,1)
	for j in 4:
		var a=[-1.04,1.04,-2.11,2.11][j]
		var id=[0,1,2,4][j]
		var panel=stop(id,3.22*sin(a),3.22*cos(a),1.42,1.06,a+PI)
		box(panel,0,.15,0,1.32,.3,1.02,iron)
		loft(panel,0,.182,0,.514,1.36,.391,navy,[0,.98,.1,1.,.16,.81,.32,.63,.63,.64,.83,.81,1.,1.],.48)
		for side in [-1,1]:
			for line in 3:
				var last=Vector3(side*.46,.21,.15)
				for m in 12:
					var t=(m+1)/12.
					var tip=Vector3(side*(.46+.17*sin(PI*t)),.21+1.23*t,.15-line*.1*sin(PI*t))
					tube(panel,last,tip,.025,iron if line else brass)
					last=tip
		var screen=group(panel,0,1.63,0)
		screen.rotation.x=-.32
		box(screen,0,0,0,1.44,1.06,.249,iron)
		box(screen,0,0,.147,1.29,.924,.063,navy)
		vault_console(screen,id)
		if id==4:
			for k in 4:
				slot_lights.append(box(screen,-.45+k*.3,0,.194,.186,.5,.056,iron))
				box(screen,-.45+k*.3,0,.23,.065,.235,.041,navy)
		else:
			sign3(screen,["01","04","02  /  03"][id],0,.066,.21,.008).modulate=Color(ice)
			for k in 7:box(screen,-.478+k*.154,-.302,.202,.105,.029,.035,ice if k<j+2 else iron)
		tag(panel,id,2.35,0)
		lamp(panel.to_global(Vector3(0,2.65,.79)),3.97,1.6,"718bff" if j%2 else "36c3e8")
	lamp(Vector3(0,2.32,0),4,1.86,"4efbff")
	sign3(self,"VAULT   /   12",0,3.65,-5.03,.006)


