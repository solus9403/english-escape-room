extends RefCounted
# Shared rounded blanks. Each face is sampled densely near the lip, leaving the flat
# center as just two triangles. Position and normal agree at all six face seams.
static var forms={}
var template=BoxMesh.new()
func _init():
	template.subdivide_width=6
	template.subdivide_height=6
	template.subdivide_depth=6
func blank(size:Vector3,r:float):
	var key=Vector4(size.x,size.y,size.z,r)
	if forms.has(key):return forms[key]
	var a=template.get_mesh_arrays()
	var v:PackedVector3Array=a[Mesh.ARRAY_VERTEX]
	var normals:PackedVector3Array=a[Mesh.ARRAY_NORMAL]
	var uv:PackedVector2Array=a[Mesh.ARRAY_TEX_UV]
	var tangent:PackedFloat32Array=a[Mesh.ARRAY_TANGENT]
	var tint=PackedColorArray()
	tint.resize(v.size())
	var core=size*.5-Vector3.ONE*r
	for i in v.size():
		var q=v[i]
		var n=normals[i]
		var s=q.sign()
		var xyz=Vector3.ZERO
		for j in 3:
			var step=roundi((.5-absf(q[j]))*7.)
			xyz[j]=s[j]*(core[j]+r*(1.-step/3.))
		var normal=(xyz-xyz.clamp(-core,core)).normalized()
		v[i]=xyz.clamp(-core,core)+normal*r
		normals[i]=normal
		var t=Vector3(tangent[4*i],tangent[4*i+1],tangent[4*i+2])
		var b=n.cross(t)*tangent[4*i+3]
		# Keep timber grain continuous through a fillet instead of sampling a box atlas seam.
		var rel=v[i]/size
		uv[i]=Vector2(rel.dot(t)+.5,rel.dot(b)+.5)
		var rim=1.-normal.dot(n)
		var patina=clampf(.92+.23*rim-.042*sin(27*v[i].x+13*v[i].y),.83,1.)
		tint[i]=Color(patina,patina,patina)
		t=t.slide(normal).normalized()
		for j in 3:tangent[4*i+j]=t[j]
	a[Mesh.ARRAY_COLOR]=tint
	a[Mesh.ARRAY_VERTEX]=v
	a[Mesh.ARRAY_NORMAL]=normals
	a[Mesh.ARRAY_TEX_UV]=uv
	a[Mesh.ARRAY_TANGENT]=tangent
	var result=ArrayMesh.new()
	result.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a)
	forms[key]=result
	return result
func finish(m):
	var size=m.scale.abs().snapped(Vector3.ONE*.0001)
	var edge=minf(size.x,minf(size.y,size.z))
	if edge<.024 or size.length()>4.22 or m.cast_shadow==0:return
	var radius=minf(edge*.27,.039)
	if m.has_meta("round"):radius=minf(m.get_meta("round"),edge*.475)
	m.mesh=blank(size,radius)
	m.scale=Vector3.ONE
