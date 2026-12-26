extends "res://room.gd"
const skin="hide"
const ebony="1c1b1a"
const nickel="b6afa0"
const emerald="106455"
func pin(n,x,y,z,r=.016):
	disk(n,x,y,z,r*2,.012,brass)
	box(n,x,y,z+.008,r*1.45,.003,.003,ebony).rotation.z=.44
func pull(n,x,y,z,w):
	for s in [-1,1]:
		disk(n,x+s*w/2,y,z,.077,.028,brass)
		disk(n,x+s*w/2,y,z+.045,.034,.08,brass)
		box(n,x+s*w/2,y,z+.09,.05,.05,.05,brass,1)
	tube(n,Vector3(x-w*.5,y,z+.09),Vector3(x+w*.5,y,z+.09),.021,brass)
func turned(n,x,z,h,thick,c):
	taper(n,x,h*.49,z,h*.82,thick*.61,thick,c)
	for k in [0.046,.124,.81,.89,.96]:
		var size=thick*(.84 if k<.3 else 1.12)
		box(n,x,k*h,z,2*size,h*.075,2*size,brass if k<.1 or k==.89 else c,2)
	box(n,x,.22*h,z,thick*1.83,h*.15,thick*1.83,c,1)
func chair_frame(n):
	for s in [-1,1]:
		for z in [-.21,.2]:
			var foot=Vector3(s*.299,.025,z*1.17)
			tube(n,foot,Vector3(.25*s,.456,z),.021,iron)
			box(n,foot.x,.032,foot.z,.066,.064,.066,ebony,2)
		tube(n,Vector3(s*.249,.42,.194),Vector3(s*.264,.994,.302),.021,iron)
		tube(n,Vector3(s*.25,.39,-.214),Vector3(s*.25,.39,.214),.021,iron)
	rounded(n,0,.46,0,.694,.073,.591,wood,.034)
	rounded(n,0,.497,0,.622,.044,.517,skin,.021)
	rounded(n,0,.94,.289,.715,.274,.081,wood,.039).rotation.x=.133
	for s in [-1,1]:
		pin(n,s*.263,.941,.343,.019)
		pin(n,s*.263,.859,.329,.014)
func bank_lamp(n):
	taper(n,0,.04,0,.08,.214,.159,brass)
	taper(n,0,.106,0,.057,.125,.071,brass)
	box(n,0,.319,0,.058,.414,.058,brass,2)
	for y in [.197,.466,.52]:box(n,0,y,0,.089,.05,.089,brass,2)
	for s in [-1,1]:
		tube(n,Vector3(0,.496,0),Vector3(s*.279,.55,0),.014,brass)
		tube(n,Vector3(s*.279,.55,0),Vector3(s*.279,.72,0),.014,brass)
		box(n,s*.286,.718,0,.06,.06,.06,brass,1)
	rounded(n,0,.706,0,.53,.239,.337,emerald,.109)
	rounded(n,0,.624,0,.557,.055,.349,brass,.025)
	rounded(n,0,.59,0,.507,.052,.305,flame,.02)
	tube(n,Vector3(.19,.59,.107),Vector3(.19,.294,.107),.004,brass)
	box(n,.19,.29,.107,.031,.046,.031,brass,1)
	aura(n,Vector3(0,.54,.093),.88,"ffbc57",.29)
func lens_camera(n):
	rounded(n,0,.34,0,1.41,.714,.538,ebony,.119)
	rounded(n,0,.347,.013,1.42,.511,.55,skin,.094)
	rounded(n,-.541,.338,.22,.31,.62,.32,ebony,.112)
	rounded(n,0,.645,0,1.399,.169,.55,nickel,.054)
	rounded(n,0,.728,.008,.52,.254,.524,iron,.072)
	rounded(n,0,.752,.269,.242,.096,.021,ebony,.008)
	sign3(n,"LUMEN",0,.75,.285,.00101)
	for s in [-1,1]:
		box(n,.462*s,.772,0,.218,.102,.218,iron,2)
		box(n,.462*s,.841,0,.193,.033,.193,brass,2)
		pin(n,.602*s,.65,.288)
	for j in 9:
		var z=.318+j*.057
		disk(n,0,.341,z,[.72,.694,.653,.634,.663,.661,.664,.677,.664][j],.063,[nickel,ebony,iron,brass,ebony,iron,ebony,iron,ebony][j])
	disk(n,0,.341,.807,.583,.037,ebony)
	for r in [.283,.227,.179]:
		ring(n,0,.341,.837,r,.008,iron,true)
	box(n,0,.341,.843,.403,.403,.101,"143653",1)
	box(n,-.061,.413,.891,.081,.034,.011,"99ceed",1).rotation.z=.47
	for k in 32:
		var a=k*PI/16
		box(n,.335*sin(a),.341+.335*cos(a),.616,.014,.014,.179,ebony).rotation.z=-a
func receiver(n,radio):
	rounded(n,0,.31,0,1.386,.806,.592,skin,.092)
	rounded(n,0,.317,.291,1.316,.735,.062,nickel,.029)
	rounded(n,0,.32,.324,1.24,.674,.024,"252928",.009)
	for s in [-1,1]:
		for y in [.025,.59]:pin(n,.601*s,y,.338)
		tube(n,Vector3(.399*s,.691,0),Vector3(.399*s,.844,0),.026,brass)
	tube(n,Vector3(-.412,.844,0),Vector3(.412,.844,0),.038,ebony)
	if radio:
		for i in 13:box(n,-.239,.118+i*.033,.352,.594,.014,.022,nickel)
		box(n,.329,.469,.349,.424,.177,.04,"e8ae59")
		for i in 13:box(n,.149+i*.029,.477,.379,.005,.05+.031*(i%3),.012,ebony)
		for x in [.213,.439]:
			disk(n,x,.193,.385,.177,.084,nickel)
			disk(n,x,.193,.442,.146,.055,ebony)
			box(n,x,.228,.475,.012,.061,.009,paper)
	else:
		for x in [-.32,.32]:
			disk(n,x,.36,.363,.482,.062,ebony)
			disk(n,x,.36,.402,.439,.036,nickel)
			ring(n,x,.36,.43,.206,.012,brass,true)
			disk(n,x,.36,.454,.096,.092,brass)
			pin(n,x,.36,.51,.024)
		for i in 6:rounded(n,-.236+i*.092,.043,.362,.081,.054,.08,cloth if i==0 else ivory,.011)
		box(n,0,.345,.359,.052,.117,.037,amber)
func field_book(parent,x,y,z,ang,col):
	var n=group(parent,x,y,z,ang)
	rounded(n,0,.045,0,.524,.09,.376,paper,.016)
	for h in [.006,.096]:rounded(n,0,h,0,.566,.021,.414,col,.009)
	tube(n,Vector3(-.26,.051,-.197),Vector3(-.26,.051,.197),.052,col)
	for k in [-1,1]:
		box(n,.01,.109,k*.153,.416,.004,.006,brass)
		box(n,k*.209+.01,.109,0,.006,.004,.311,brass)
	box(n,.013,.111,0,.166,.005,.101,brass)
	box(n,.016,.114,0,.141,.004,.071,col)
	for j in 4:box(n,.015,.023+j*.015,.191,.466,.002,.003,ivory)
func study_tools(n,seed_id):
	var cup=group(n,-.53,.896,-.204)
	taper(cup,0,.091,0,.18,.059,.072,iron)
	ring(cup,0,.184,0,.069,.006,brass)
	for j in 4:
		var a=j*1.93+seed_id
		var tip=Vector3(.089*sin(a),.326+.038*sin(j*3.7),.073*cos(a))
		tube(cup,Vector3(0,.026,0),tip,.009,[cloth,brass,wood,navy][j])
		tube(cup,tip,tip+Vector3.UP*.026,.009,ivory)
func vault_console(n,id):
	for s in [-1,1]:
		for h in [-.455,.455]:pin(n,.674*s,h,.144,.022)
		box(n,.671*s,0,.158,.023,.64,.024,ice)
	var input=group(n,0,-.62,.251)
	input.rotation.x=-.79
	rounded(input,0,0,0,1.237,.381,.142,iron,.061)
	for i in 8:
		for j in 2:rounded(input,-.488+i*.136,.069-j*.134,.081,.114,.094,.063,ebony if i<7 else amber,.018)
func bench_trim(n):
	for side in [-1,1]:
		var x=side*1.217
		tube(n,Vector3(x,.35,-.325),Vector3(x,1.58,-.325),.038,iron)
		tube(n,Vector3(x,.73,.197),Vector3(x,1.02,.197),.042,iron)
		tube(n,Vector3(x,1.02,.197),Vector3(x,1.02,-.3),.039,iron)
		box(n,x,1.02,.19,.09,.09,.09,brass,1)
		for i in 5:pin(n,side*.91,1+i*.145,-.309,.016)
func thermos(n,x,y,z):
	var jar=group(n,x,y,z)
	taper(jar,0,.158,0,.316,.099,.109,ivory)
	taper(jar,0,.139,0,.128,.104,.111,skin)
	taper(jar,0,.336,0,.041,.122,.107,ebony)
	ring(jar,0,.316,0,.116,.008,ebony)
	disk(jar,0,.133,.11,.061,.013,brass)


func prop(b,s):
	if s in ["Recorder","Clinic radio"]:
		receiver(b,s=="Clinic radio")
	elif s=="Hideout":
		slide=Node3D.new()
		b.add_child(slide)
		box(slide,0,.5,0,1.2,1.2,.16,brass)
		box(slide,0,.5,.09,1.06,1.06,.08,"99deea")
		for j in 2:box(slide,.15+j*.17,.65,.15,.05,.58,.02,paper).rotation.z=-.43
