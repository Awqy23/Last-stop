extends Node3D
# All textures and meshes are generated locally. Colour prefixes mark lit surfaces.
var cache={}
var random=RandomNumberGenerator.new()
var shapes={}
var batches={}

func material(code):
	if cache.has(code):
		return cache[code]
	var m=StandardMaterial3D.new()
	var glow=code.begins_with("!")
	var col=Color(code.trim_prefix("!"))
	if glow:
		m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		m.albedo_color=col
	else:
		var img=Image.create(32,32,false,Image.FORMAT_RGB8)
		var r=RandomNumberGenerator.new()
		r.seed=hash(code)
		for y in range(32):
			for x in range(32):
				var t=r.randf_range(0.84,1.12)
				if y%8==0 and code in ["875341","573a32","754839","a29075"]:
					t*=0.58
				if r.randf()<0.03:
					t*=0.58
				img.set_pixel(x,y,col*t)
		m.albedo_texture=ImageTexture.create_from_image(img)
		m.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
		m.roughness=0.9
	cache[code]=m
	return m

func box(x,y,z,w,h,d,c,solid=false,parent=null):
	var holder=parent if parent!=null else self
	var p=Vector3(x,y,z)
	var size=Vector3(w,h,d)
	var node
	if solid:
		node=StaticBody3D.new()
		holder.add_child(node)
		node.position=p
		var col=CollisionShape3D.new()
		var shape=BoxShape3D.new()
		shape.size=size
		col.shape=shape
		node.add_child(col)
	var mi=MeshInstance3D.new()
	var k=[size,c]
	if not shapes.has(k):
		var mesh=BoxMesh.new()
		mesh.size=size
		mesh.material=material(c)
		shapes[k]=mesh
	mi.mesh=shapes[k]
	if solid:
		node.add_child(mi)
	else:
		holder.add_child(mi)
		mi.position=p
	return node if solid else mi

func group(p,parent=null):
	var t=Node3D.new()
	(parent if parent else self).add_child(t)
	t.position=p
	return t

func label(txt,p,size,color="ffe6be",rot=0.0,parent=null):
	var l=Label3D.new()
	l.text=txt
	l.font_size=64
	l.pixel_size=size/64.0
	l.modulate=Color(color)
	l.outline_size=3
	l.double_sided=false
	l.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	(parent if parent else self).add_child(l)
	l.position=p
	l.rotation.y=rot
	return l

func lamp(pos,col,reach,strength=1.0,parent=null):
	var light=OmniLight3D.new()
	light.light_color=Color(col)
	light.light_energy=strength
	light.omni_range=reach
	light.omni_attenuation=1.7
	(parent if parent else self).add_child(light)
	light.position=pos
	return light

func car(p,c):
	var t=group(p)
	box(0,0.55,0,1.92,0.63,3.98,c,false,t)
	box(0,1.09,0,1.68,0.61,2.24,"17212b",false,t)
	box(0,1.42,0,1.82,0.12,2.36,c,false,t)
	box(0,0.53,-2,1.76,0.22,0.07,"191924",false,t)
	box(0,0.42,2,1.95,0.12,0.08,"b6b09b",false,t)
	box(0,0.62,2,0.47,0.17,0.08,"d6bea0",false,t)
	for a in [-1,1]:
		for b in [-1,1]:
			box(0.9*a,0.32,1.25*b,0.25,0.62,0.65,"12151d",false,t)
			box(1.038*a,0.32,1.25*b,0.04,0.34,0.34,"78787a",false,t)
			box(0.85*a,1.1,1.08*b,0.12,0.6,0.1,c,false,t)
		box(0.86*a,1.1,0,0.1,0.6,0.12,c,false,t)
		box(0.65*a,0.68,-2.015,0.46,0.19,0.04,"!ffdea0",false,t)
		box(0.65*a,0.68,2.02,0.43,0.19,0.04,"!e54131",false,t)
	return t

const BAG_COL=["b42c22","c49236","396450","345e84","181621"]
func figure(look,bag=-1):
	var t=group(Vector3.ZERO)
	var skin=["d19d79","92614c","c38d60","dfb694","eac3a1"][look%5]
	var coat=["916449","295c59","663344","414968","977640","424044"][look%6]
	var hair=["372626","190f16","cbae85","6c4536","737277"][look%5]
	var tall=0.94+(look%4)*0.035
	t.scale=Vector3(1,tall,1)
	var legs=[]
	for a in [-1,1]:
		var leg=group(Vector3(a*0.115,0.84,0),t)
		legs.append(leg)
		box(0,-0.37,0,0.19,0.73,0.21,"292937",false,leg)
		box(0,-0.76,0.04,0.21,0.16,0.31,"211c22",false,leg)
		box(0.315*a,1.07,0,0.146,0.55,0.21,coat,false,t).rotation.z=a*0.065
		box(0.33*a,0.76,0,0.12,0.16,0.15,skin,false,t)
	box(0,1.07,0,0.48,0.67,0.31,coat,false,t)
	box(0,1.09,0.16,0.035,0.59,0.022,"372925",false,t)
	box(0,1.39,0,0.18,0.16,0.2,skin,false,t)
	box(0,1.606,0,0.345,0.38,0.314,skin,false,t)
	box(0,1.786,-0.024,0.38,0.135,0.36,hair,false,t)
	box(0,1.61,-0.143,0.36,0.3+(look%2)*0.28,0.09,hair,false,t)
	box(0,1.58,0.18,0.053,0.08,0.061,"99634a",false,t)
	box(0,1.49,0.16,0.134,0.021,0.019,"603a37",false,t)
	for a in [-1,1]:
		box(0.085*a,1.658,0.16,0.098,0.018,0.014,hair,false,t).rotation.z=0.15*a
		box(0.085*a,1.617,0.159,0.076,0.034,0.015,"e8d9be",false,t)
		box(0.085*a,1.617,0.17,0.033,0.036,0.016,"17121b",false,t)
		box(0.17*a,1.58,0,0.047,0.11,0.083,skin,false,t)
	if look%3==0:
		box(0,1.83,0,0.39,0.14,0.37,coat,false,t)
		box(0,1.76,0.12,0.45,0.034,0.39,coat,false,t)
	if bag>=0:
		box(0.39,0.42,0,0.21,0.44,0.63,BAG_COL[bag],false,t)
		box(0.39,0.681,0,0.06,0.105,0.205,"171724",false,t)
		for z in [-0.18,0.18]:
			box(0.39,0.42,z,0.222,0.45,0.04,"a98555",false,t)
	t.set_meta("legs",legs)
	return t

func stride(t,time,walk):
	var legs=t.get_meta("legs")
	legs[0].rotation.x=0.47*sin(time*10) if walk else 0.0
	legs[1].rotation.x=-legs[0].rotation.x

# Bake immovable, repeated geometry into the same instanced draw.
func bake(list):
	for mi in list:
		if mi is MeshInstance3D and mi.mesh is BoxMesh and not mi.has_meta("mutable"):
			var m=mi.mesh.material
			if not batches.has(m):
				batches[m]=[]
			batches[m].append(mi.global_transform.scaled_local(mi.mesh.size))
			mi.free()
	for m in batches:
		var inst=MultiMeshInstance3D.new()
		var batch=MultiMesh.new()
		batch.transform_format=MultiMesh.TRANSFORM_3D
		batch.mesh=BoxMesh.new()
		batch.mesh.material=m
		batch.instance_count=batches[m].size()
		for i in range(batch.instance_count):
			batch.set_instance_transform(i,batches[m][i])
		inst.multimesh=batch
		add_child(inst)
	batches.clear()
