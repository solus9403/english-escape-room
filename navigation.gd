extends SceneTree
# Flood-fill legal capsule centers on a 25 cm grid, then ray-test all stops from reachable space.
func _initialize():
	call_deferred("test")
func test():
	for level in 5:
		var scene=preload("locations.gd").new()
		root.add_child(scene)
		scene.build(preload("cases.gd").new(0),level,false)
		if level==1:
			scene.open_annex()
			await create_timer(.8).timeout
		await physics_frame
		await physics_frame
		var world=scene.get_world_3d().direct_space_state
		var query=PhysicsShapeQueryParameters3D.new()
		query.shape=CapsuleShape3D.new()
		query.shape.height=1.7
		query.shape.radius=.325
		var todo=[Vector2i(0,15 if level==4 else 17)]
		var visited={}
		var hits={}
		while todo.size()>0:
			var cell=todo.pop_back()
			if visited.has(cell):continue
			visited[cell]=true
			if abs(cell.x)>19 or cell.y< -20 or cell.y>37:continue
			var p=Vector3(cell.x*.25,.94,cell.y*.25)
			query.transform=Transform3D(Basis(),p)
			if not world.intersect_shape(query,1).is_empty():continue
			for dir in [Vector2i.RIGHT,Vector2i.LEFT,Vector2i.UP,Vector2i.DOWN]:todo.append(cell+dir)
			for j in 6:
				if hits.has(j):continue
				var target=scene.stations[j].global_position if j<5 else scene.door.position
				target.y=1.62
				var eye=p+Vector3.UP*.72
				if eye.distance_to(target)>2.9:continue
				var result=world.intersect_ray(PhysicsRayQueryParameters3D.create(eye,target))
				if result and result.collider.get_meta("id",-1)==j:hits[j]=true
		print("REACH ",level+1," ",hits.keys())
		if hits.size()!=6:
			quit(1)
			return
		scene.queue_free()
		await process_frame
	quit()
