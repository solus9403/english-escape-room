extends CharacterBody3D
var eye=Camera3D.new()
var ray=RayCast3D.new()
var speed=0.0025
var pad=Vector2.ZERO
var turn=0.0
func _ready():
	var c=CollisionShape3D.new()
	c.shape=CapsuleShape3D.new()
	c.shape.height=1.7
	c.shape.radius=0.32
	add_child(c)
	add_child(eye)
	eye.position.y=0.72
	eye.add_child(ray)
	ray.target_position=Vector3(0,0,-5)
	ray.add_exception(self)
func look(d):
	rotate_y(-d.x*speed)
	eye.rotation.x=clamp(eye.rotation.x-d.y*speed,-1.25,1.25)
func walk(dt):
	rotate_y((float(Input.is_key_pressed(KEY_LEFT))-float(Input.is_key_pressed(KEY_RIGHT))+turn)*dt*1.8)
	var v=pad+Vector2(float(Input.is_key_pressed(KEY_D))-float(Input.is_key_pressed(KEY_A)),float(Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN))-float(Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP)))
	velocity=basis*Vector3(v.x,0,v.y).limit_length()*3.7
	move_and_slide()
func target():
	var hit=ray.get_collider()
	return hit.get_meta("id",-1) if hit else -1
