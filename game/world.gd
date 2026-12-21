extends "res://game/art.gd"

const L=preload("res://game/layout.gd")
var targets={}
var rooms={}
var switches={}
var lamps=[]
var actors={}
var clouds=[]
var rain
var neon
var glow
var sky
var world_time=0.0
var dirty
var effects={}
var extras={}
var selected
var hooks=[]
var legends=[]
var first_car
var car_collider

func target(id,pos,de,en):
	targets[id]=[pos,de,en]

func signboard(text,pos,w,fs,col="ffd8a1",ry=0.0):
	var panel=box(pos.x,pos.y,pos.z,w,fs*1.52,0.07,"352329")
	panel.rotation.y=ry
	label(text,pos+Vector3(sin(ry),0,cos(ry))*0.044,fs,col,ry)

func build():
	random.seed=104
	var env=WorldEnvironment.new()
	sky=Environment.new()
	env.environment=sky
	add_child(env)
	sky.background_mode=Environment.BG_COLOR
	sky.background_color=Color("202e40")
	sky.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	sky.ambient_light_color=Color("b8cfed")
	sky.ambient_light_energy=0.52
	sky.fog_enabled=true
	sky.fog_density=0.018
	sky.fog_light_color=Color("475d70")
	sky.fog_sky_affect=0.55
	var moon=DirectionalLight3D.new()
	add_child(moon)
	moon.rotation_degrees=Vector3(-53,-42,0)
	moon.light_color=Color("98bdec")
	moon.light_energy=0.32
	grounds()
	build_office()
	for n in range(1,17):
		build_room(n)
	annex()
	for room in rooms.values():
		for panel in room.curtain.get_children():
			panel.set_meta("mutable",true)
	bake(find_children("*","MeshInstance3D",true,false))
	dynamic()
	make_rain()

func grounds():
	box(0,-0.17,11,90,0.34,56,"303440",true)
	box(0,0.012,27,90,0.018,7,"242935")
	box(0,0.025,23.68,90,0.02,0.09,"c5b495")
	for i in range(-10,11):
		box(i*4,0.025,27,2,0.025,0.12,"d1b987")
	for i in range(-3,4):
		box(i*3.1,0.025,16,0.095,0.02,6.6,"c9bf9f")
	for i in range(145):
		var x=random.randf_range(-11,11)
		var z=random.randf_range(-8,24)
		box(x,0.017,z,random.randf_range(0.35,2.4),0.008,random.randf_range(0.09,0.66),"424b59")
	for s in [-1,1]:
		box(s*21,2.2,6,0.3,4.6,50,"303439",true)
		box(s*16,0.98,21.9,6,2,0.22,"5b4639",true)
		for j in range(8):
			var z=4*j-10
			box(s*11.05,1.53,z+1.94,0.125,3.06,0.14,"836b53",true)
		box(s*12,0.012,4,2,0.024,32,"6f6963")
		box(s*15.3,3.18,4,9.3,0.32,32.4,"513736",true)
		box(s*10.68,3.16,4,0.08,0.13,32.42,"!da693d")
		box(s*16,1.5,-12,6,3,0.15,"875341",true)
		box(s*16,1.5,20,6,3,0.15,"875341",true)
		if s<0:
			box(s*19,1.5,4,0.16,3,32,"875341",true)
		else:
			box(19,1.5,-3.34,0.16,3,17.32,"875341",true)
			box(19,1.5,13.34,0.16,3,13.32,"875341",true)
			box(19,2.68,6,0.16,0.64,1.4,"875341",true)
		for z in [-9,0,9,18]:
			box(s*11.8,2.93,z,0.28,0.08,1.3,"!ffd292")
			lamps.append(lamp(Vector3(s*11.8,2.4,z),"ffad68",5.5,1.5))
	box(0,1.5,34,45,3,0.25,"272e32",true)
	box(0,1.55,-17.12,20.5,3.1,0.18,"4b3935",true)
	box(-15.6,1.55,-16.9,10.6,3.1,0.18,"4b3935",true)
	box(17,1.55,-16.9,8,3.1,0.18,"4b3935",true)
	for i in range(165):
		var x=random.randf_range(-38,38)
		var z=random.randf_range(-32,42)
		if abs(x)<22 and z> -19 and z<35:
			continue
		var h=random.randf_range(4,11)
		box(x,h*0.42,z,0.41,h*0.84,0.41,"231f26")
		for j in range(3):
			var cone=MeshInstance3D.new()
			var mesh=CylinderMesh.new()
			mesh.radial_segments=5
			mesh.top_radius=0
			mesh.bottom_radius=(0.24-j*0.04)*h
			mesh.height=0.5*h
			mesh.material=material(["142329","1c3030","223435"][j])
			cone.mesh=mesh
			add_child(cone)
			cone.position=Vector3(x,h*(0.39+j*0.18),z)
	for i in [-1,1]:
		box(-7.65+i*1.3,2.55,9,0.16,5.1,0.18,"5c4842",true)
	box(-7.65,5.07,9,5.38,1.86,0.28,"341820")
	for a in [-1,1]:
		box(-7.65,5.07+a*0.84,9.16,5.25,0.048,0.05,"!ff7959")
		box(-7.65+a*2.6,5.07,9.16,0.048,1.72,0.05,"!ff523c")
	neon=label("M O T E L",Vector3(-7.65,5.07,9.19),0.99,"ff463b")
	label("M O T E L",Vector3(-7.65,5.07,8.81),0.99,"ff463b",PI)
	signboard("★   VACANCY   ★",Vector3(-7.65,3.57,9.1),3.7,0.36,"ffd385")
	glow=lamp(Vector3(-7.65,3,10),"ff2818",7,4.8)
	for i in range(21):
		box(-7.6+random.randf_range(-1,1),0.033,random.randf_range(9,17),random.randf_range(0.15,1.15),0.008,0.066,"!85302c")
	for i in [-1,1]:
		box(i*10,3.1,22,0.17,6.2,0.17,"463b35",true)
		box(i*9.1,6.18,22,2,0.18,0.49,"9c8b70")
		box(i*8.4,6.05,22,0.7,0.08,0.46,"!ffe8bb")
		lamp(Vector3(i*8.4,5.7,22),"ffc586",9.5,2.4)

func build_office():
	box(0,3.18,-12.82,21.55,0.36,8.55,"533534",true)
	box(0,3.12,-8.51,21.54,0.1,0.04,"!ffc16d")
	box(0,0.016,-13,20,0.03,8,"754839")
	for a in [-1,1]:
		box(a*10.15,1.5,-13,0.2,3,8.08,"875341",true)
		box(a*5.56,0.52,-9,9.07,1.04,0.16,"875341",true)
		box(a*5.56,2.74,-9,9.07,0.55,0.16,"875341",true)
		for x in [1.06,2.8,4.6,6.4,8.2,9.94]:
			box(x*a,1.7,-9,0.11,1.6,0.15,"4e3229",true)
		box(a*3.7,1.5,-14.5,0.12,3,5,"875341",true)
		box(a*3.7,1.5,-9.6,0.12,3,1.2,"875341",true)
		box(a*3.7,2.64,-11.1,0.12,0.72,1.8,"875341",true)
		for z in [-11,-15]:
			box(a*5.5,2.92,z,1.75,0.08,0.38,"!ffe4af")
		lamps.append(lamp(Vector3(a*6,2.5,-13),"ffc07a",8,3.6))
	signboard("R E C E P T I O N",Vector3(0,3.82,-8.92),7.2,0.65,"ffbc69")
	signboard("OFFICE    /    CCTV",Vector3(-6,2.73,-8.89),4.6,0.34)
	signboard("LAUNDRY    /    STORE",Vector3(6,2.73,-8.89),5,0.34)
	box(0,2.73,-9,2.1,0.53,0.18,"714135",true)
	box(0,0.055,-9.85,1.91,0.05,1.25,"722e2a")
	box(1.09,1.46,-8.87,0.28,0.41,0.11,"!eea83b")
	box(1.09,1.46,-8.79,0.11,0.19,0.08,"342125")
	target("light",Vector3(1.09,1.46,-8.76),"Licht einschalten","Lights on")
	box(0,0.52,-13.27,4.86,1.04,0.74,"573a32",true)
	box(0,1.065,-13.27,5.04,0.12,0.91,"ae8861",true)
	box(0,0.81,-12.89,4.8,0.07,0.03,"c5a75f")
	signboard("NIGHT DESK",Vector3(0,0.56,-12.88),2.52,0.25)
	box(1.74,1.24,-13.27,0.49,0.22,0.37,"862923")
	box(1.74,1.4,-13.27,0.57,0.105,0.15,"c94f35")
	box(1.74,1.36,-13.14,0.24,0.02,0.12,"c3a382")
	target("phone",Vector3(1.74,1.4,-13.27),"Telefon","Phone")
	box(-1.37,1.16,-13.27,0.71,0.095,0.5,"312122")
	box(-1.37,1.215,-13.27,0.67,0.02,0.46,"!f1dcb8")
	for i in range(5):
		box(-1.37,1.23,-13.41+i*0.07,0.54,0.01,0.015,"4c3b35")
	target("ledger",Vector3(-1.37,1.24,-13.27),"Kassenbuch","Ledger")
	box(0.65,1.17,-13.15,0.32,0.085,0.28,"251d21")
	box(0.65,1.27,-13.15,0.24,0.15,0.22,"d2ad54")
	box(0.65,1.37,-13.15,0.08,0.06,0.08,"f2db80")
	target("bell",Vector3(0.65,1.37,-13.15),"Glocke","Bell")
	box(-1,1.56,-16.77,3.44,1.73,0.24,"573a32",true)
	signboard("R O O M   K E Y S",Vector3(-1,2.61,-16.69),3.6,0.25)
	for i in range(16):
		var x=-2.4+(i%8)*0.4
		var y=1.96-floorf(i/8.0)*0.78
		label("%02d"%(i+1),Vector3(x,y+0.18,-16.61),0.14)
		box(x,y,-16.59,0.06,0.06,0.18,"bea676")
	target("keys",L.BOARD,"Schlüsselbrett","Key board")
	box(1.94,1.12,-16.36,1.73,2.24,0.82,"425153",true)
	box(1.94,1.22,-15.92,1.23,1.48,0.09,"171820")
	label("HIDE",Vector3(1.94,1.21,-15.85),0.21)
	target("hide",Vector3(1.94,1.21,-15.83),"Versteck","Hide")
	box(0,2.94,-13.22,2.96,0.095,0.42,"!ffebb8")
	lamps.append(lamp(Vector3(0,2.41,-13.14),"ffbd7f",7.5,4.4))
	for x in [5.1,6.85,8.6]:
		box(x,0.72,-16,1.45,1.44,1.37,"c5bcb1",true)
		box(x,0.7,-15.29,1.06,1.0,0.09,"424652")
		box(x,0.7,-15.22,0.82,0.76,0.12,"202c3a")
		box(x,1.27,-15.27,1.07,0.15,0.14,"414957")
		for j in range(3):
			box(x,1.52+j*0.14,-16,0.96,0.13,0.78,"d2d3bb")
	signboard("CLEAN LINEN",Vector3(6.7,2.44,-16.8),3.8,0.34)
	target("linen",Vector3(6.83,1.62,-15.49),"Frische Wäsche","Fresh linen")
	target("washer",Vector3(5.1,0.91,-15.21),"Maschinen","Washers")
	box(9.56,0.96,-11.55,0.9,1.92,2.53,"604732",true)
	for i in range(4):
		box(9,0.55+i*0.39,-11.55,0.24,0.35,2.25,"aa8853")
	target("stock",Vector3(8.83,1.35,-11.6),"Lager","Supplies")
	box(-6.8,0.47,-15.98,5.26,0.94,1.31,"5d4434",true)
	for i in range(2):
		box(-5.1-i*1.54,1.53,-16,1.4,1.15,0.86,"302e30")
		box(-5.1-i*1.54,1.56,-15.55,1.21,0.89,0.05,"!4b736e")
		label("CAM   0"+str(i+1),Vector3(-5.1-i*1.54,1.56,-15.51),0.16,"9cd8be")
	target("camera",Vector3(-5.72,1.51,-15.44),"Kameras","CCTV")
	box(-8.57,1.08,-15.76,0.77,0.25,0.41,"272028")
	target("tape",Vector3(-8.57,1.22,-15.61),"Tonband","Tape")
	box(-9.45,1.42,-8.78,0.88,1.27,0.34,"596060",true)
	box(-9.45,1.58,-8.57,0.56,0.31,0.08,"!adc1a2")
	label("⚡",Vector3(-9.45,1.13,-8.51),0.29,"ffbb4a")
	target("fuse",Vector3(-9.45,1.49,-8.5),"Sicherungen","Breaker")

func build_room(n):
	var a=L.side(n)
	var z=L.row(n)
	var root=group(Vector3(a*13,0,z))
	root.rotation.y=PI/2 if a<0 else -PI/2
	# Local +Z points into the yard. Local X is mirrored between the wings.
	var dx=-0.93*a
	box(0,0.027,-3,3.94,0.042,5.86,["633840","545557","664c41"][n%3],false,root)
	if n%8!=0:
		box(2*a,1.5,-3,0.135,3,6,"a29075",true,root)
	box(-1.76*a,1.5,0,0.48,3,0.2,"875341",true,root)
	box(dx,2.67,0,1.22,0.66,0.2,"875341",true,root)
	box(0.84*a,0.5,0,2.32,1,0.18,"875341",true,root)
	box(0.84*a,2.7,0,2.32,0.6,0.18,"875341",true,root)
	for j in [-1,0,1]:
		box((0.84+1.08*j)*a,1.7,0,0.12,1.44,0.17,"523432",true,root)
	var curtain=group(Vector3.ZERO,root)
	for j in range(6):
		box((0.2+j*0.29)*a,1.72,-0.11,0.224,1.47,0.04,"!ac6743" if j%2==0 else "!d48c58",false,curtain)
	label("%02d"%n,Vector3(dx,2.68,0.114),0.31,"ffe3a2",0,root)
	box(dx,2.95,0.21,0.61,0.06,0.3,"!ffd18c",false,root)
	box(0.85*a,0.27,-4.21,1.65,0.54,2.85,"49302a",true,root)
	box(0.85*a,0.58,-5.7,1.76,1.16,0.18,"573a32",false,root)
	box(0.85*a,0.59,-4.21,1.63,0.17,2.8,"eee2cc",false,root)
	box(0.85*a,0.76,-5.22,1.17,0.22,0.61,"edd8c2",false,root)
	box(-0.54*a,0.33,-5.11,0.78,0.66,0.93,"694832",true,root)
	box(-0.54*a,0.92,-5.11,0.1,0.57,0.11,"ac8456",false,root)
	box(-0.54*a,1.23,-5.11,0.53,0.46,0.51,"!ffd394",false,root)
	box(0.86*a,1.99,-5.85,1.78,0.95,0.12,"563524",false,root)
	box(0.86*a,2,-5.77,1.52,0.73,0.048,"596f79",false,root)
	box(0.86*a,1.82,-5.732,1.53,0.33,0.035,"264342",false,root)
	box((0.45+n%3*0.29)*a,2.15,-5.727,0.21,0.21,0.04,"d7ba87",false,root)
	box(1.1*a,0.45,-0.79,1.48,0.9,0.93,"694832",true,root)
	box(1.28*a,1.28,-0.77,0.81,0.74,0.56,"2c2a2a",false,root)
	box(1.28*a,1.32,-1.06,0.71,0.54,0.05,"151821",false,root)
	# Small traces of former occupants.
	var stain=group(Vector3(-1.89*a,1.49,-3.78),root)
	for j in range(4):
		box(0,0.12*j,-0.13*j,0.016,0.035,0.1+n%4*0.03,"64483d",false,stain).rotation.x=0.36
	if n%3==1:
		for i in range(3):
			box(-0.74*a,0.695+i*0.05,-4.87,0.26,0.045,0.29,"95342d" if i%2 else "6b7261",false,root).rotation.y=0.29*i
	elif n%3==2:
		box(1.05*a,0.16,-2.14,0.72,0.23,0.51,"504746",false,root).rotation.y=0.26
	else:
		box(-1.02*a,0.13,-4.0,0.29,0.21,0.31,"5d3b28",false,root)
		box(-1.32*a,0.13,-4.25,0.29,0.21,0.31,"5d3b28",false,root)
	box(0.64*a,1.05,-0.9,0.16,0.3,0.16,["efe0c2","a7432f","688566"][n%3],false,root)
	target("door"+str(n),L.door(n)+Vector3(0,1.42,0),"Tür %02d"%n,"Door %02d"%n)
	target("bed"+str(n),Vector3(a*16.72,0.8,z+0.66),"Bett %02d"%n,"Bed %02d"%n)
	rooms[n]={"root":root,"dx":dx,"curtain":curtain}

func annex():
	# Loading ramp down to the abandoned east archive.
	box(11.62,-1.62,-22,2.77,0.25,10.58,"676260",true).rotation.x=-atan(0.30)
	for a in [10.26,12.97]:
		box(a,-0.16,-21.5,0.16,6.4,11.3,"505251",true)
	box(11.62,2.94,-21.5,2.85,0.28,11,"313235",true)
	box(11.62,-3.15,-30.4,9,0.3,7,"434546",true)
	box(11.62,0.16,-30.4,9,0.35,7,"414046",true)
	for a in [7.17,16.07]:
		box(a,-1.5,-30.4,0.2,3.3,7,"505251",true)
	for a in [8.62,14.57]:
		box(a,-1.5,-27.03,3.3,3.3,0.18,"505251",true)
	box(11.62,-1.5,-33.8,9,3.3,0.2,"373338",true)
	box(11.62,-1.84,-33.58,1.51,2.32,0.18,"752b28",true)
	label("M",Vector3(11.62,-1.48,-33.46),0.38)
	target("mia",Vector3(11.62,-1.58,-33.33),"Anklopfen","Knock")
	box(8.15,-2.53,-31.25,1.58,0.94,3.4,"754839",true)
	for j in range(6):
		box(8.3,-2.01+j*0.058,-31.55,0.65,0.05,0.84,"c7b599").rotation.y=j*0.16
	target("invoice",Vector3(8.3,-1.69,-31.55),"Rechnungen","Invoices")
	for i in range(5):
		box(15.36,-1.72,-28.3-i,0.92,2.56,0.95,"354649",true)
		box(14.86,-1.35,-28.3-i,0.1,0.15,0.49,"bba675")
	target("archive",Vector3(14.72,-1.35,-30.3),"Archiv","Archive")
	lamp(Vector3(11.6,-0.8,-31.7),"ed6747",7,3)
	lamp(Vector3(11.6,0.35,-21),"86b5bc",7,1.8)
	signboard("EAST  /  B1",Vector3(11.58,2.57,-15.86),2.45,0.32,"f58a5a")
	target("gate",Vector3(11.55,1.5,-15.73),"Ostflügel","East wing")
	box(-9.81,1.71,-13.8,0.12,1.29,1.78,"704636")
	box(-9.73,1.73,-13.8,0.08,1.09,1.57,"899489")
	for i in range(2):
		box(-9.66,1.54,-14.22+i*0.49,0.08,0.61,0.37,"573839")
		box(-9.66,1.94,-14.22+i*0.49,0.08,0.28,0.28,"b99169")
	target("photo",Vector3(-9.57,1.75,-13.7),"Familienfoto","Family photo")
	box(-5.77,1.03,-15.4,0.54,0.14,0.37,"911f18")
	target("book",Vector3(-5.77,1.02,-15.18),"Gästebuch","Register")
	box(6.65,0.59,-9.77,3.29,1.18,0.67,"875341",true)
	target("serve",Vector3(6.65,1.25,-10.07),"Crew versorgen","Serve crew")
	label("CATERING",Vector3(6.65,0.85,-10.12),0.26,"ffda72",PI)
	# Access corridor behind the east wing.
	for z in [-6,2,10,18]:
		box(19.86,2.91,z,0.34,0.12,1.3,"!f1bf79")
	signboard("13   ›",Vector3(19.98,2.3,19.93),1.85,0.32)
	target("back13",Vector3(19.24,1.43,6),"Hintertür 13","Back door 13")

func dynamic():
	effects.ending=group(Vector3.ZERO)
	effects.road=car(Vector3(38,0,26.5),"565049")
	effects.road.rotation.y=PI/2
	effects.bus_light=lamp(Vector3(4.2,2.1,8.35),"f63919",4,1.1)
	effects.ending.visible=false
	effects.staff=[]
	for i in range(15):
		var actor=figure(i+1,i%5)
		effects.staff.append(actor)
	effects.reception_copy=figure(0,0)
	effects.reception_copy.position=L.hall(1)
	effects.reception_copy.rotation.y=-PI/2
	effects.gate=group(Vector3(11.62,0,-15.94))
	for i in range(11):
		box(-1.28+i*0.255,1.19,0,0.085,2.38,0.1,"70645b",true,effects.gate)
	effects.rear=box(19,1.19,6,0.22,2.38,1.39,"813638",true)
	effects.walker=figure(4)
	effects.walker.scale=Vector3(0.87,1.36,0.87)
	box(0,1.63,0.18,0.41,0.13,0.06,"211922",false,effects.walker)
	effects.porter=figure(5)
	effects.porter.position=Vector3(0,0,-14.36)
	effects.visitor=figure(0)
	effects.visitor.position=Vector3(15,0,5.42)
	effects.visitor.rotation.y=-PI/2
	effects.photo=group(Vector3(-9.61,1.52,-13.23))
	box(0,0,0,0.09,0.64,0.32,"191b1d",false,effects.photo)
	box(0,0.43,0,0.09,0.28,0.26,"b78d68",false,effects.photo)
	effects.trail=group(Vector3.ZERO)
	for i in range(13):
		box(0.19*(-1 if i%2 else 1),0.09,-12+i*0.53,0.19,0.012,0.34,"151b23",false,effects.trail)
	effects.crew=group(Vector3(5,0,4))
	box(0,1.55,0,2.6,2.57,7.44,"9b523a",false,effects.crew)
	box(0,2.13,0,2.69,1.05,7.47,"151c28",false,effects.crew)
	label("UNIT  02",Vector3(0,1.13,3.74),0.36,"ffd08d",0,effects.crew)
	for k in ["shop","camera","parking","diner","maid","clerk","power"]:
		extras[k]=group(Vector3.ZERO)
	for i in range(6):
		box(2.61+i*0.76,0.045,2.7,0.14,0.032,8,"d6aa59",false,extras.parking)
		box(6+i*0.24,1.32,-9.77,0.18,0.24,0.18,"a84133",false,extras.diner)
	for i in range(5):
		box(3.21,0.36+i*0.33,-12.45,0.6,0.28,0.28,"a35c30",false,extras.shop)
		box(3.21,0.36+i*0.33,-12.41,0.63,0.1,0.29,"e5c363",false,extras.shop)
	for a in [-1,1]:
		box(11.8*a,2.58,-8,0.43,0.31,0.69,"1f2121",false,extras.camera)
	box(-8.04,0.53,-8.4,1.29,1.06,1.09,"a97a27",false,extras.power)
	for k in ["maid","clerk"]:
		var person=figure(2 if k=="maid" else 3)
		person.reparent(extras[k])
		person.position=Vector3(8.37,0,-13.83) if k=="maid" else Vector3(-2,0,-14.44)
	first_car=car(L.START,"7c3531")
	car_collider=box(1,0.56,20,1.91,1.1,4,"23252e",true)
	car_collider.get_child(1).visible=false
	for i in range(16):
		var hook=group(Vector3(-2.4+(i%8)*0.4,1.93-floorf(i/8.0)*0.78,-16.51))
		box(0,-0.07,0,0.15,0.19,0.061,"!c6974a",false,hook)
		box(0,-0.22,0,0.035,0.2,0.04,"!ffe19c",false,hook)
		hooks.append(hook)
	for n in rooms:
		var r=rooms[n]
		var a=L.side(n)
		r.door=box(r.dx,1.16,0,1.19,2.32,0.14,"35504e",true,r.root)
		for b in [-1,1]:
			box(0.42*a,0,0.11*b,0.118,0.13,0.14,"c5a95f",false,r.door)
		r.plank=box(r.dx,1.29,0.135,1.42,0.22,0.08,"b3906b",false,r.root)
		r.plank.rotation.z=0.19
		r.bed=box(0.85*a,0.74,-3.84,1.68,0.17,2.08,"a5674b",false,r.root)
		r.light=lamp(Vector3(-0.27*a,1.94,-4.63),"ffb66c",5.4,1.9,r.root)
		r.mess=group(Vector3(0.92*a,0.88,-3.62),r.root)
		for i in range(3):
			box(0,0.06*i,-0.49+i*0.48,1.36,0.13,0.43,"71605a",false,r.mess).rotation.y=(i-1)*0.37

func make_rain():
	rain=MultiMeshInstance3D.new()
	var mesh=BoxMesh.new()
	mesh.size=Vector3(0.014,0.37,0.014)
	var mat=ShaderMaterial.new()
	mat.shader=Shader.new()
	mat.shader.code="""shader_type spatial;
render_mode unshaded, cull_disabled;
void vertex(){
 vec3 loc = MODEL_MATRIX[3].xyz;
 float t = mod(loc.y - TIME*12.0,10.0);
 VERTEX.y += t-loc.y;
 VERTEX.x += t*0.12;
}
void fragment(){ ALBEDO=vec3(0.49,0.59,0.68); ALPHA=0.39; }"""
	mesh.material=mat
	rain.multimesh=MultiMesh.new()
	rain.multimesh.transform_format=MultiMesh.TRANSFORM_3D
	rain.multimesh.mesh=mesh
	rain.multimesh.instance_count=2050
	for i in range(2050):
		var p=Vector3(random.randf_range(-21,21),random.randf_range(0,10),random.randf_range(-13,32))
		if p.z< -8.5 or (abs(p.x)>10.6 and p.z<20):
			p.z+=30
		rain.multimesh.set_instance_transform(i,Transform3D(Basis(),p))
	add_child(rain)

func refresh(s,dt,opts):
	world_time+=dt
	for k in extras:
		extras[k].visible=k in s.up
	effects.crew.visible=not s.job.is_empty() or s.ending=="evac"
	effects.bus_light.visible=effects.crew.visible
	effects.road.visible=s.scene.get("minor_id",-1)==3 and s.t<s.scene.fade
	if effects.road.visible:
		effects.road.position.x=34-(24-s.scene.fade+s.t)*11.8
	effects.ending.visible=s.phase=="ending"
	effects.reception_copy.visible=s.phone=="copy" and s.day==1
	for i in range(effects.staff.size()):
		var member=effects.staff[i]
		member.visible=not s.job.is_empty() and i<s.job.rooms.size()
		if not member.visible:
			continue
		var n=s.job.rooms[i]
		var ttl=s.job.end-s.t
		var elapsed=minf(144-ttl-i*0.68,ttl)
		var path=[Vector3(3.21,0,4.3),Vector3(1.65,0,-5),Vector3(10.44*L.side(n),0,-5),Vector3(10.44*L.side(n),0,L.hall(n).z),L.room(n)]
		var meters=maxf(0,elapsed*2.35)
		member.visible=elapsed>=0
		member.position=path[0]
		for j in range(1,path.size()):
			var offset=path[j]-member.position
			member.position=member.position.move_toward(path[j],meters)
			member.rotation.y=atan2(offset.x,offset.z)+(PI if ttl<35 else 0.0)
			meters-=offset.length()
			if meters<=0:
				break
		stride(member,world_time+i,meters<=0)
		if meters>0:
			member.rotation.y=-PI/2*L.side(n)
	effects.photo.visible=s.scene.get("minor_id",-1)==2 or s.day>=7
	effects.trail.visible=s.scene.get("minor_id",-1)==1 and s.t<s.scene.fade
	effects.gate.position.y=3 if s.scene.gate else 0
	effects.rear.position.z=7.6 if s.doors.get(13,false) else 6.0
	effects.visitor.visible=not s.special.is_empty() and not s.special.opened
	effects.walker.visible=not s.threat.is_empty() and s.phase=="night"
	if s.threat:
		effects.walker.position=s.threat.pos
		effects.walker.rotation.y=s.threat.yaw
		stride(effects.walker,world_time,true)
	effects.porter.visible=s.incident=="porter" and s.scene.main and s.t<s.scene.end
	if s.phase=="ending":
		effects.visitor.visible=false
	var lit=s.phase not in ["car","dark"] and not s.outage
	var flash=opts.flicker and sin(world_time*1.7)>0.88 and sin(world_time*47)>0.25
	neon.modulate=Color("793333" if flash else "ff5245")
	glow.light_energy=0.6 if flash else 4.8
	for light in lamps:
		light.visible=lit and not (s.isolated and light.position.x>10)
		if opts.flicker and s.incident=="power" and s.scene.main and not s.isolated and s.meter<98:
			light.light_energy=1.25+0.48*sin(world_time*21)
		else:
			if not light.has_meta("normal"):
				light.set_meta("normal",light.light_energy)
			light.light_energy=light.get_meta("normal")
	for n in rooms:
		var r=rooms[n]
		var state=s.rooms[n]
		hooks[n-1].visible=state in ["free","dirty"] and not s.locked and not (n==13 and s.special)
		r.plank.visible=state=="closed" and not (n==13 and s.special)
		r.mess.visible=state in ["dirty","broken"]
		if s.scene.get("minor_id",-1)==7 and n==s.scene.get("minor_room") and s.t<s.scene.fade:
			r.curtain.position.x=0.34*sin(world_time*4)
		else:
			r.curtain.position.x=0
		r.bed.material_override=material("d6bea0" if "beds" in s.up else "a5674b")
		r.bed.rotation.z=0.18 if state=="broken" else 0.0
		r.bed.position.y=0.59 if state=="broken" else 0.74
		r.light.visible=state!="closed" and lit and not (s.isolated and n>8)
		var open=s.doors.get(n,false)
		if s.job and n in s.job.rooms:
			var member=effects.staff[s.job.rooms.find(n)]
			if member.position.distance_to(L.door(n))<1.78:
				open=true
		for g in s.guests:
			if g.room==n and g.state in ["to_room","leaving"] and g.pos.distance_to(L.door(n))<2.1:
				open=true
		r.door.position.x=move_toward(r.door.position.x,r.dx+(1.45*L.side(n) if open else 0.0),dt*6.0)
	var live=[]
	targets.erase("guest")
	for g in s.guests:
		if g.state=="gone" or s.phase=="ending":
			continue
		live.append(g.id)
		if not actors.has(g.id):
			actors[g.id]=[figure(g.look,g.bag),car(g.car,["35424d","634635","294443"][g.id%3])]
		var t=actors[g.id][0]
		var auto=actors[g.id][1]
		auto.position=g.car
		auto.visible=not g.clone
		t.visible=g.state not in ["drive","away"]
		t.position=g.pos
		t.rotation.y=g.yaw
		stride(t,world_time,g.state not in ["wait","stay"])
		if g.state=="wait":
			target("guest",g.pos+Vector3(0,1.45,0),g.name,g.name)
	for id in actors.keys():
		if id not in live:
			for a in actors[id]:
				a.queue_free()
			actors.erase(id)

func point(cam,s):
	var best=0.0
	var key=""
	var eye=cam.global_position
	for id in targets:
		if s.phase=="night" and id=="light":
			continue
		if s.phase=="dark" and id!="light":
			continue
		if s.phase=="call" and id!="phone":
			continue
		var d=targets[id][0]-eye
		var dist=d.length()
		if dist>3.1 or dist<0.01:
			continue
		var dot=-cam.global_basis.z.dot(d.normalized())
		var score=dot-dist*0.017
		if dot<cos(atan2(0.57 if id!="keys" else 1.08,dist)+0.085) or score<=best:
			continue
		var hit=get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(eye,eye+d,1))
		if hit and hit.position.distance_to(eye)<dist-0.48:
			continue
		best=score
		key=id
	return key

func ending_scene(ending,cam):
	var root=effects.ending
	for node in root.get_children():
		node.queue_free()
	cam.current=true
	cam.fov=64
	match ending:
		"home","paid":
			var mia=figure(7)
			mia.reparent(root)
			mia.position=Vector3(2.78,0,20.33)
			mia.rotation.y=0.43
			lamp(Vector3(2.4,1.8,21.8),"ffa975" if ending=="home" else "df4835",6,2.4,root)
			cam.position=Vector3(4.5,1.68,24.38)
			cam.look_at(Vector3(3.75,1.36,20))
			if ending=="home":
				for i in range(8):
					box(2.1,0.12+i*0.05,21.25,0.39-i*0.03,0.14,0.26,"!ff9036" if i%2 else "!f74723",false,root).rotation.y=i
		"evac":
			for i in range(4):
				var t=figure(i,i)
				t.reparent(root)
				t.position=Vector3(1.13+i*0.76,0,6.12+i*0.44)
				t.rotation.y=2.2
			cam.position=Vector3(-1.5,2.32,12.2)
			cam.look_at(Vector3(5.36,1.38,6.2))
		"owner":
			var t=figure(5)
			t.reparent(root)
			t.position=Vector3(-0.2,0,-14.05)
			cam.position=Vector3(0,1.65,-10.65)
			cam.look_at(Vector3(1.05,1.53,-14.05))
		"late":
			cam.position=Vector3(10.47,1.58,4.84)
			cam.look_at(Vector3(13.45,1.59,6.84))
			lamp(Vector3(11.45,2,5.1),"a90f10",4,5,root)
