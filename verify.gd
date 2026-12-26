extends SceneTree
func _initialize():
	call_deferred("test")
func test():
	var g=load("res://main.tscn").instantiate()
	g.Save.path="user://room12-test.save"
	g.assist=true
	root.add_child(g)
	await process_frame
	for n in 3:
		g.scenario=n
		g.start(false)
		for r in 5:
			assert(g.r==r)
			if n==0:
				assert(g.room.stations.size()==5)
				for zone in ["wood","metal","stone","rug"]:
					for j in 4:assert(g.sample(zone+str(j)).get_length()>.15)
				for point in g.room.stations:assert(point!=null)
			g.inspect(5)
			assert(g.d.stage==0)
			for j in 3:g.inspect(j)
			var c=g.c
			g.inspect(3)
			g.check(false,1)
			assert(g.d.stage==0)
			if r==0:
				assert(c.agents.filter(func(a):return a[0][0]==c.agent[0][0] and a.slice(1,4)==c.agent.slice(1,4)).size()==1)
				g.identify()
				click(g,c.agent[0])
			if r==1:
				assert(c.timetable.filter(func(a):return a.slice(0,2)==c.table.slice(0,2)).size()==1)
				g.tick(true)
			if r==2:
				assert(c.trip_rows.filter(func(a):return a.slice(0,4)==c.trip.slice(0,4)).size()==1)
				g.append_photo(c.trip[0])
				g.append_photo(c.trip[1])
			if r==3:
				assert(c.rows.count([c.hobbies[n],c.plans[n]])==1)
				g.trail()
				click(g,c.people[c.route]+"    /    "+"   ·   ".join(c.rows[c.route]))
				g.move_map(0)
				if c.route>=2:g.move_map(0)
				g.move_map(1 if c.route in [1,2] else -1)
				g.move_map(0)
				assert(g.location()==c.route)
			if r==4:
				for i in 4:g.pick(i,n)
				assert(g.d.keys.size()==4)
				if n==0:assert(c.pin=="8734")
			var expected=[c.agent[4]+"     /     It's "+c.agent[0]+"'s.","May I come in?","순서 확정","도착 확인","기록 대조"][r]
			if r==1:
				while g.dial!=int(c.table[1][0]):g.tick(true)
				while g.minute!=int(c.table[1].substr(2)):g.tick(false)
			click(g,expected)
			if r==2:click(g,"%s → %s     /     %s     /     %s     /     %s"%c.trip_rows[[2,3,1][n]])
			g.inspect(4)
			if r==1:g.choose_room(n)
			if r==2:g.press(c.trip_rows[[2,3,1][n]][4])
			if r==4:
				for k in c.order:g.insert_key(k)
			if r==1:click(g,c.table[3])
			if r==2:click(g,"OPEN")
			if r==3:click(g,c.places[c.route])
			if r==4:click(g,"잠금 해제")
			assert(g.d.stage==2)
			if n!=1:
				g.restore()
				assert(g.paused and g.d.stage==2)
			elif r>0:assert(g.wing.size()==mini(5,r+2))
			g.p.position=g.room.position+Vector3(0,.94,-4)
			g.inspect(5)
			if r==4:
				for digit in c.pin:g.press(digit)
				click(g,"OPEN")
			else:g.use_key()
			assert(g.d.stage==3)
			await create_timer(.95).timeout
			g.p.position=g.room.position+Vector3(0,.94,-4)
			g.p.pad=Vector2.UP
			for frame in 132:
				var previous=g.p.position
				await physics_frame
				assert(previous.distance_to(g.p.position)<.15)
				if g.r!=r or g.d.done:break
			assert(g.r!=r or g.d.done)
			if r==0:
				for step in 80:await physics_frame
				assert(g.room.to_local(g.p.position).z<5)
			g.p.pad=Vector2.ZERO
			await process_frame
		assert(g.d.done)
		print("PASS CASE ",n+1)
	g.start(true)
	g.teams()
	g.lock_answers()
	assert(not g.gate())
	for t in g.d.teams:t.answers[0]="Ben"
	g.lock_answers()
	assert(g.gate())
	var team=g.d.teams[0]
	g.mark(team,0)
	assert(g.Save.score(team)==100)
	g.mark(team,0)
	assert(g.Save.score(team)==0)
	g.use_hint(0)
	g.restore()
	assert(g.Save.score(g.d.teams[0])==-50)
	g.journal()
	g.pause_game()
	g.resume()
	g.p.position=Vector3(0,.94,2.1)
	g.p.pad=Vector2.LEFT
	for frame in 80:await physics_frame
	assert(g.p.position.x> -3.3 and g.p.position.x< -2.5)
	g.p.position=Vector3(0,.94,4)
	g.p.pad=Vector2.DOWN
	for frame in 40:await physics_frame
	assert(g.p.position.z<5.5)
	print("PASS COLLISION")
	print("PASS CLASSROOM")
	g.voice.stop()
	g.music.stop()
	g.fx.stop()
	g.feet.stop()
	for a in g.pool:a.stop()
	await create_timer(.4).timeout
	g.queue_free()
	await process_frame
	await process_frame
	quit()
func click(g,s):
	for b in g.stack.find_children("*","Button",true,false):
		if b.text==s:
			b.pressed.emit()
			return
	assert(false,"Missing button "+s)
