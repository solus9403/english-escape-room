extends "res://room.gd"
func exterior():
	if index>3:return
	var rng=RandomNumberGenerator.new()
	rng.seed=1937+index
	if index==3:
		peaks()
		for side in [-1,1]:
			for i in 18:
				var x=side*rng.randf_range(6.8,15)
				var z=rng.randf_range(-10,10)
				var h=rng.randf_range(1.2,4.1)
				for j in 6:
					taper(self,x,-2+h*(.29+j*.122),z,h*.435,h*(.22-j*.034),.002,"193544")
					taper(self,x,-2+h*(.314+j*.122),z,h*.34,h*(.19-j*.029),.002,"9bb7cf")
	else:
		for side in ([-1,1] if index==0 else [-1]):
			var street=group(self,side*5.5,0,0,-side*PI/2)
			for j in 3:
				for i in range(-5,6):
					var h=rng.randf_range(6,14)+j*6
					var block=group(street,i*6.2+j*2,-6,-10-j*9+rng.randf_range(-1,1))
					var tower=box(block,0,h/2,0,5.65,h,5.8,"222d40")
					tower.material_override=facade()
					box(block,0,h,0,5.85,.24,6,"334051")
					box(block,1,h+.46,0,2,.87,1.6,"303d51")
					box(block,-1,h+1,0,.05,2,.05,iron)
					box(block,-1,h+2,0,.08,.08,.08,amber,1)
			box(street,0,-2.6,-3,52,.15,10,iron)
			for i in range(-3,4):
				var x=5*i+1.3
				tube(street,Vector3(x,-2.6,-3),Vector3(x,1.8,-3),.057,iron)
				tube(street,Vector3(x,1.8,-3),Vector3(x,2,-3.72),.044,iron)
				box(street,x,1.98,-3.72,.26,.13,.61,flame)
				aura(street,Vector3(x,1.91,-3.72),1.72,"ffd28a",.55)
			for y in [2.9,3.14]:
				for j in 20:
					var a=-10+j
					tube(street,Vector3(a,y+.25*cos(a),-2),Vector3(a+1,y+.25*cos(a+1),-2),.009,navy)
	for side in ([-1,1] if index in [0,3] else [-1]):
		var weather=CPUParticles3D.new()
		add_child(weather)
		weather.position=Vector3(side*7.6,6,0)
		weather.amount=120 if economical else 410
		weather.lifetime=5 if index==3 else 1.25
		weather.preprocess=weather.lifetime
		weather.emission_shape=CPUParticles3D.EMISSION_SHAPE_BOX
		weather.emission_box_extents=Vector3(2.1,.2,8)
		weather.gravity=Vector3(.11,-.47,0) if index==3 else Vector3(0,-6,0)
		weather.direction=Vector3(0,-1,0)
		weather.spread=12
		weather.initial_velocity_min=1 if index==3 else 6
		weather.initial_velocity_max=weather.initial_velocity_min*1.4
		weather.mesh=QuadMesh.new()
		weather.mesh.size=Vector2.ONE*.023 if index==3 else Vector2(.006,.148)
		var drops=StandardMaterial3D.new()
		drops.billboard_mode=BaseMaterial3D.BILLBOARD_ENABLED
		drops.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		drops.albedo_color=Color("b5cce3" if index==3 else "435d78")
		weather.material_override=drops
		weather.cast_shadow=0
var city_mat
func facade():
	if city_mat:return city_mat
	city_mat=ShaderMaterial.new()
	city_mat.shader=Shader.new()
	city_mat.shader.code="""shader_type spatial;
render_mode unshaded;
varying vec3 wp;
void vertex(){wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
vec2 uv=vec2(wp.x+wp.z,wp.y*.69);
vec2 q=fract(uv);
float h=fract(sin(dot(floor(uv),vec2(45.8,17.7)))*2128.5);
float pane=step(.16,q.x)*step(q.x,.84)*step(.22,q.y)*step(q.y,.81)*step(.024,abs(q.x-.5));
vec3 wall=vec3(.012,.021,.045)*(.7+.3*step(.13,q.y));
vec3 light=mix(vec3(.26,.45,.62),vec3(.92,.52,.18),step(.82,h));
ALBEDO=mix(wall,light*(.53+.3*q.y)*step(.67,h),pane);
ALBEDO=mix(ALBEDO,vec3(.034,.052,.10),smoothstep(9.,48.,distance(wp,CAMERA_POSITION_WORLD)));
}"""
	return city_mat
func peaks():
	var noise=FastNoiseLite.new()
	noise.frequency=.055
	noise.fractal_octaves=5
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var stride=116 if economical else 293
	for side in [-1,1]:
		var offset=0 if side==-1 else 91*stride
		for j in 91:
			for i in stride:
				var x=5.4+j*.62
				var z=(float(i)/stride-.5)*135
				var h=-2.6+(x-6)*(.29+noise.get_noise_2d(side*x,z)*.39)+noise.get_noise_2d(z,x)*2
				st.set_color(Color("c4d8ef") if h>1.4+noise.get_noise_2d(z*4,x)*3 else Color("334962"))
				st.add_vertex(Vector3(x*side,h,z))
				if j*i>0:
					var a=offset+j*stride+i
					for k in [a,a-stride,a-1,a-1,a-stride,a-stride-1]:st.add_index(k)
	var ridge=MeshInstance3D.new()
	ridge.mesh=st.commit()
	var m=ShaderMaterial.new()
	m.shader=Shader.new()
	m.shader.code="""shader_type spatial;
render_mode unshaded,cull_disabled;
void fragment(){
vec3 n=normalize(cross(dFdx(VERTEX),dFdy(VERTEX)));
float l=.052+.32*abs(dot(n,(VIEW_MATRIX*vec4(.56,.8,.2,0.)).xyz));
ALBEDO=mix(COLOR.rgb*l*vec3(.63,.8,1.),vec3(.04,.078,.16),smoothstep(16.,82.,length(VERTEX)));
}"""
	ridge.material_override=m
	add_child(ridge)
