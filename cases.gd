extends RefCounted
const titles=["The Mystery Agent","The Missing Timetable","The False Travel Record","The Secret Destination","Final Security"]
const units=["01   02   08","03   04   06","05   07   10","09   11   12","01 – 12"]
const sites=[
["Recorder","Witness","Passports","Lost & Found","Drawer","Exit"],
["Blackboard","Torn note","Timetable","Clock","Hideout","Exit"],
["Diary","Receipt","Clinic radio","Records","Suitcase","Exit"],
["Camera","Winter plan","Explorers","Town map","Treasure","Exit"],
["First","Last","Neighbors","Archive","Key slots","Exit"]]
const keys=["WATCH","CLOCK","SUITCASE","CAMERA"]
const codes=["4738","2591","6842"]
const orders=[[3,1,2,0],[2,0,3,1],[1,3,0,2]]
const agents=[
["Ben","Brazil","short curly","yellow","watch"],
["Max","Canada","long straight","blue","helmet"],
["Jay","Kenya","short curly","green","phone"],
["Bob","Brazil","long straight","blue","umbrella"],
["Mia","Canada","short curly","green","glasses"],
["Jim","Kenya","short curly","yellow","jacket"],
["Tom","Brazil","short curly","yellow","shoes"],
["Joe","Kenya","long straight","blue","socks"]]
const timetable=[["Art","2:30","Bedroom","mirror"],["Music","3:30","Kitchen","stove"],["Math","4:00","Living room","TV"],["Art","3:30","Garden","chair"],["Math","2:30","Tent","chair"],["Music","4:00","Bathroom","mirror"]]
const trips=[["Boat","Movie","spaghetti","headache","Get some sleep."],["Tennis","Boat","a steak","cold","Drink some warm water."],["Movie","Tennis","a sandwich","toothache","Go and see a doctor."]]
const verbs={"Boat":"rode in a boat","Movie":"watched a movie","Tennis":"played tennis"}
const people=["Roy","Lisa","Eddy","Ben"]
const hobbies=["take pictures","ride a bike","make videos"]
const plans=["join a space camp","go skiing","visit my cousins"]
const paths=["One block, left","One block, right","Two blocks, right","Two blocks, left"]
const places=["Bank","Park","Museum","Market"]
const goals=["녹음과 증언으로 요원을 찾아 소지품을 확인하세요.","시간표와 시계를 맞춘 뒤 물건 뒤를 조사하세요.","세 기록을 비교해 가방의 번호를 찾으세요.","탐험가의 길을 따라 보물의 위치를 찾으세요.","기록을 복원하고 열쇠를 꽂은 뒤 출구에 암호를 입력하세요."]
const hints=[
["Recorder와 Witness를 Passports와 비교하세요.","curly = 곱슬인   •   straight = 곧은   •   whose = 누구의","나라와 첫 글자, 머리, 옷이 모두 맞는 이름을 소유자 문장에서 찾으세요."],
["칠판과 쪽지를 시간표 옆에서 다시 읽어 보세요.","favorite = 가장 좋아하는   •   behind = 뒤에","과목과 귀가 시각이 같은 행의 방을 고르고 쪽지의 물건을 미세요."],
["일기, 영수증, 무전을 모아 기록표를 여세요.","morning = 오전   •   afternoon = 오후   •   ache = 통증","먼저 사진을 시간순으로 놓고 음식과 증상이 모두 일치하는 줄의 숫자를 찾으세요."],
["카메라와 겨울 계획을 탐험가 명단과 비교하세요.","free time = 여가   •   block = 한 구간   •   turn = 돌다","두 활동이 맞는 사람의 지시대로 북쪽으로 이동한 뒤 회전하고 한 칸 더 가세요."],
["J로 지난 방의 기록을 확인하고 세 벽면을 읽으세요.","first = 처음   •   last = 마지막   •   next to = 바로 옆","첫 열쇠 옆에 두 번째를 두고 끝을 고정하세요. Tab에서 숫자를 확인하세요."]]
var seed_id:int
var notes=[]
var rows=[]
var trip_rows=[]
var route:int
var agent
var table
var trip
var order=[]
var pin=""
func _init(n):
	seed_id=int(n)%3
	var s=seed_id
	agent=agents[s]
	table=timetable[s]
	trip=trips[s]
	order=orders[s]
	for k in order: pin+=codes[s][k]
	var book=""
	for i in [4,0,5,3,1,6,2,7]:
		var a=agents[i]
		book+="%s    /    %s    /    %s hair    /    %s T-shirt\n"%a.slice(0,4)
	var times=""
	for i in [3,1,4,0,2,5]:
		var t=timetable[i]
		times+="%s      •      %s      •      %s\n"%t.slice(0,3)
	var other=trips[(s+1)%3]
	route=[2,0,3][s]
	var logbook=""
	for i in 4:
		var j=(i-route+4)%4
		var h=hobbies[(s+j%2)%3]
		var w=plans[(s+int(j/2))%3]
		rows.append([h,w])
		logbook+="%s    /    %s    /    %s\n      Go straight %s. Then go one block.\n"%[people[i],h,w,paths[i].to_lower().replace(", ", " and turn ")]
		var r=trip.duplicate()
		var variant=(i-[2,3,1][s]+4)%4
		if variant==1:r[2]=other[2]
		if variant==2:r[3]=other[3]
		if variant==3:
			r[0]=trip[1]
			r[1]=trip[0]
		trip_rows.append(r.slice(0,4)+["6391"[[0,3,1,2][i]] if s!=0 else "6931"[i]])
	notes=[
	["Where are you from?\nI'm from %s.\nHow do you spell your name?\n%s..."%[agent[1],agent[0][0]],"He has %s hair.\nHe's wearing a %s T-shirt."%[agent[2],agent[3]],book.strip_edges()],
	["What's your favorite subject?\nMy favorite subject is %s."%table[0].to_lower(),"What time do you go home?\nI go home at %s.\nThere is a %s. Look behind it."%[table[1],table[3]],"Meet at my go-home time. Use my favorite subject.\n"+times.strip_edges()],
	["I %s in the morning.\nI %s in the afternoon."%[verbs[trip[0]],verbs[trip[1]]],"What would you like?\nI'd like %s and an orange juice."%trip[2],"What's wrong?\nI have a %s.\nThat's too bad. %s"%[trip[3],trip[4]]],
	["What do you do in your free time?\nI %s."%hobbies[s],"What will you do this winter?\nI'll %s."%plans[s],logbook.strip_edges()],
	["The %s is first."%keys[order[0]].to_lower(),"The %s is last."%keys[order[3]].to_lower(),"The %s is next to the %s."%[keys[order[1]].to_lower(),keys[order[0]].to_lower()]]]
func solution(r):
	return [agent[0]+" / "+agent[4],table[1]+" / "+table[2]+" / "+table[3],trip[0]+" → "+trip[1]+" / "+trip_rows[[2,3,1][seed_id]][4],people[route]+" / "+paths[route]+" / "+places[route],str(order.map(func(i):return keys[i]))+" / "+pin][r]
func tape(r,i):
	return (r==0 and i==0) or (r==2 and i==2)

const leads=[
["녹음에서 나라와 첫 글자를 들으세요.","목격자가 기억하는 머리와 옷을 확인하세요.","여권에서 두 증언과 일치하는 인물을 찾으세요.","서랍 손잡이를 당긴 뒤 열쇠를 꺼내세요."],
["요원이 좋아하는 과목을 찾으세요.","찢어진 쪽지에서 귀가 시각과 물건을 읽으세요.","과목과 시각이 겹치는 행을 찾으세요.","교실 뒤 비밀방에서 쪽지 속 물건을 찾으세요."],
["오전과 오후에 무엇을 했는지 확인하세요.","영수증에서 주문한 음식을 확인하세요.","무전으로 증상을 들으세요.","대조한 승차 기록의 숫자를 가방에 입력하세요."],
["사진가의 취미를 알아내세요.","달력에서 겨울 계획을 확인하세요.","두 단서와 맞는 탐험가의 길을 기억하세요.","도착한 장소의 표식을 상자에 맞추세요."],
["맨 앞의 열쇠를 확인하세요.","마지막 열쇠를 확인하세요.","서로 붙어 있는 열쇠를 확인하세요.","단서의 순서대로 네 열쇠를 꽂으세요."]]
const handoff=["시계 뒷면에 야간 학교의 귀가 시각을 찾으라는 쪽지가 있다.","숨겨진 승차권에 서로 다른 여행 기록이 겹쳐 있다.","가방 속 필름을 현상하자 설산 관측소가 나타났다.","마지막 열쇠를 찾았다. 이제 네 장소의 기록을 복원해야 한다."]
