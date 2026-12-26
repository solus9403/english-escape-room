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
			for j in 3:
				g.inspect(j)
				var obj=g.grip
				assert(not g.d.found.has(r*3+j))
				pull(obj,Vector2(455,350),Vector2(805,350))
				assert(g.d.found.has(r*3+j))
				g.resume()
			var c=g.c
			g.inspect(3)
			var board=g.grip
			g.open_notes()
			g.open_notes()
			assert(board==g.grip)
			match r:
				0:
					drop(board,[5,3,1,7,2,6,4,0].find(n),0)
					board.engage()
					drop(board,n,0)
				1:
					drop(board,1,0)
					drop(board,0,1)
					board.engage()
					for k in 2:
						var angle=int(c.table[1][0])*PI/6 if k==0 else int(c.table[1].substr(2))*PI/30
						var source=Vector2(640,360)+Vector2.UP.rotated(-board.hands[k].rotation.z)*(106+70*k)
						pull(board,source,Vector2(640,360)+Vector2.UP.rotated(angle)*(106+70*k))
				2:
					for k in 2:drop(board,board.labels.find(c.trip[k]),k)
					board.engage()
					drop(board,[2,3,1][n],0)
				3:
					for step in [[4,3],[4,5],[4,7,8],[4,7,6]][c.route]:
						pull(board,board.xy(board.cards[0]),board.anchors[step])
				4:set_wheels(board,[c.agent[1],c.table[0],c.trip[2],c.plans[n]])
			board.engage()
			assert(g.d.stage==1)
			g.inspect(4)
			board=g.grip
			match r:
				0:
					pull(board,Vector2(640,307),Vector2(640,470))
					assert(g.room.slide.position.z>.85)
					board.down(Vector2(640,275))
				1:set_wheels(board,c.table.slice(2,4))
				2:set_wheels(board,[c.trip_rows[[2,3,1][n]][4]])
				3:set_wheels(board,[c.places[c.route]])
				4:
					for k in 4:drop(board,c.order[k],k)
			if r>0:board.engage()

			assert(g.d.stage==2)
			if n!=1:
				g.restore()
				assert(g.paused and g.d.stage==2)
			elif r>0:assert(g.wing.size()==mini(5,r+2))
			g.p.position=g.room.position+Vector3(0,.94,-4)
			g.inspect(5)
			board=g.grip
			if r==4:set_wheels(board,[c.pin[0],c.pin[1],c.pin[2],c.pin[3]])
			else:drop(board,0,0)
			board.engage()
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
func pull(board,src,dst):
	board.down(src)
	board.drag(dst)
	board.up(dst)
func drop(board,j,k):
	pull(board,board.homes[j],board.anchors[k])
func set_wheels(board,values):
	for i in values.size():
		var v=board.anchors[i]
		var delta=board.labels[i].find(values[i])
		assert(delta>=0)
		pull(board,v,v-Vector2(0,34*delta))

