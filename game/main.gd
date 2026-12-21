extends Node3D
const Sim=preload("res://game/sim.gd")
const UI=preload("res://game/ui.gd")
const World=preload("res://game/world.gd")
const Save=preload("res://game/save.gd")
const L=preload("res://game/layout.gd")
var sim=Sim.new()
var ui=UI.new()
var world=World.new()
var body=CharacterBody3D.new()
var eyes=Camera3D.new()
var view=Camera3D.new()
var torch=SpotLight3D.new()
var carried
var dash
var end_time=-1.0
var cam_index=0
var active=false
var focus=""
var foot=0.0
var crouch=false
var pitch=0.0
var last_phase=""
var step_timer=0.0
var net=preload("res://game/network.gd").new()
var dev=false
var sound

func _ready():
	get_tree().auto_accept_quit=false
	get_window().focus_entered.connect(_restore_capture)
	sim.start()
	add_child(world)
	world.build()
	# Keep the interior fixed to the car as the player turns their head.
	dash=world.group(Vector3.ZERO)
	world.box(0.31,0.42,0.31,1.98,0.09,2.13,"31292b",false,dash)
	world.box(0.31,-0.73,0.29,1.96,0.72,2.28,"211f24",false,dash)
	world.box(0.31,-0.40,1.10,1.89,0.51,0.30,"533632",false,dash)
	world.box(0.31,-0.41,-1.02,1.85,0.08,0.75,"7c3531",false,dash)
	for x in [-0.63,1.25]:
		world.box(x,-0.50,0.34,0.08,0.62,1.97,"362c30",false,dash)
		world.box(x,0.03,0.38,0.085,0.82,0.12,"25222a",false,dash)
		world.box(x,0.03,1.21,0.12,0.82,0.25,"25222a",false,dash)
		world.box(x,-0.17,0.33,0.12,0.04,1.92,"795247",false,dash)
	for x in [0.0,0.78]:
		world.box(x,-0.42,0.33,0.56,0.62,0.17,"543730",false,dash)
		world.box(x,-0.025,0.35,0.37,0.25,0.14,"49302a",false,dash)
	world.box(0,-0.405,-0.63,2.1,0.22,0.36,"27232a",false,dash)
	for side in [-1,1]:
		world.box(0.65*side,0.0,-0.64,0.059,0.99,0.05,"28292d",false,dash).rotation.z=side*0.25
	world.box(0,0.213,-0.42,0.23,0.058,0.035,"1e222b",false,dash)
	world.box(0,0.215,-0.399,0.211,0.043,0.004,"475667",false,dash)
	for i in range(13):
		var angle=i*TAU/13
		world.box(-0.15+cos(angle)*0.141,-0.34+sin(angle)*0.143,-0.45,0.041,0.083,0.04,"18191d",false,dash).rotation.z=angle
	for i in range(12):
		world.box(0.11+i*0.018,-0.287,-0.52,0.01,0.018,0.008,"!e58452",false,dash)
	world.label("22:00",Vector3(0.223,-0.327,-0.432),0.032,"ed884c",0,dash)
	carried=world.group(Vector3.ZERO,eyes)
	var blanket=world.group(Vector3(0.28,-0.28,-0.45),carried)
	for i in range(3):
		world.box(0,0.032*i,0,0.36,0.031,0.26,"dad0bc",false,blanket)
	var key=world.group(Vector3(0.22,-0.15,-0.31),carried)
	world.box(0,-0.04,0,0.051,0.091,0.018,"ba4130",false,key)
	world.box(0,0.019,0,0.011,0.068,0.013,"!e9bb78",false,key)
	world.box(-0.007,0.045,0,0.023,0.012,0.013,"!e9bb78",false,key)
	world.label("",Vector3(0,-0.031,0.011),0.025,"ffe6ba",0,key)
	body.collision_layer=2
	body.collision_mask=1
	body.floor_snap_length=0.45
	body.floor_max_angle=deg_to_rad(50)
	add_child(body)
	var collision=CollisionShape3D.new()
	collision.shape=CapsuleShape3D.new()
	collision.shape.radius=0.28
	collision.shape.height=1.69
	collision.position.y=0.86
	body.add_child(collision)
	body.add_child(eyes)
	eyes.position.y=1.6
	eyes.near=0.035
	eyes.add_child(torch)
	torch.spot_angle=28
	torch.spot_range=14
	torch.light_energy=4.8
	torch.light_color=Color("ffefcb")
	torch.visible=false
	add_child(view)
	add_child(ui)
	ui.build(self)
	sim.notice.connect(ui.say)
	sim.checkpoint.connect(save_game)
	sim.sight=clear_line
	setup_extra()
	reset()

func clear_line(a,b):
	var offset=Vector3.UP*1.3
	return get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(a+offset,b+offset,1)).is_empty()

func setup_extra():
	sound=preload("res://game/audio.gd").new()
	add_child(sound)
	sound.build(self)
	add_child(net)
	net.setup(self)
	dev="--dev" in OS.get_cmdline_user_args()

func host_game():
	if net.host():
		if not active:
			new_game(false)
		ui.open("")
		ui.say("Host aktiv   /   UDP 27413|Hosting   /   UDP 27413")
	else:
		ui.open("network")

func join_game():
	var address=ui.ip.text.strip_edges()
	if net.join(address):
		ui.open("connecting")
	else:
		ui.open("network")
		ui.line("IP oder Port prüfen|Check IP or port",18,UI.RED)

func debug_jump(a):
	if not dev or net.mode=="client":
		return
	if a=="day":
		sim.settle()
	elif a=="final":
		sim.s.phase="final"
		sim.s.cash=500000
		sim.s.clue=["contract","mia","tape"]
	else:
		sim.s.incident=a
		if a=="13":
			sim.s.special={"real":true,"knock":false,"opened":false,"fee":2400}
		if a=="copy" and not sim.occupant(1).is_empty() and not sim.waiting():
			sim.s.phone="copy"
		else:
			Sim.H.trigger(sim)
	ui.open("")
	sync_phase()

func _notification(what):
	if what==NOTIFICATION_WM_CLOSE_REQUEST:
		shutdown()

func shutdown():
	if sound:
		sound.drain()
		await get_tree().create_timer(0.13).timeout
	get_tree().quit()

func pid():
	return net.id()

func reset():
	net.stop()
	active=false
	torch.visible=false
	sim.start()
	view.position=Vector3(1.7,2.38,22.9)
	view.look_at(Vector3(-3.1,2.5,-4))
	view.fov=65
	view.current=true
	ui.open("title")

func new_game(loop):
	sim.start(loop)
	activate()

func resume_save(loop):
	var s=Save.read_save(Save.LOOP if loop else Save.SLOT)
	if s:
		sim.restore(s)
		activate()

func activate():
	active=true
	last_phase=""
	body.position=Vector3(2.46,0.11,19.5) if sim.s.phase=="car" else Vector3(-2,0.08,-11)
	body.rotation.y=0.11 if sim.s.phase=="car" else 0.0
	pitch=0
	eyes.rotation.x=0
	ui.open("")
	sync_phase()

func sync_phase():
	var phase=sim.s.phase
	if phase==last_phase:
		return
	if phase=="night" and last_phase=="morning":
		body.position=Vector3(-1.6+0.58*(pid()%4),0.11,-11.24)
		body.rotation.y=0
		eyes.rotation.x=-0.16
		pitch=-0.16
	last_phase=phase
	if phase=="car":
		view.position=L.START+Vector3(-0.31,1.27,-0.52)
		view.look_at(Vector3(0,1.67,-10))
		dash.global_transform=view.global_transform
		view.fov=ui.opts.fov
		view.current=true
	elif phase in ["morning","final","ending"]:
		if phase=="ending":
			end_time=0
			world.ending_scene(sim.s.ending,view)
			sound.play("song" if sim.s.ending=="home" else "wrong",view.position)
			var f=FileAccess.open("user://done",FileAccess.WRITE)
			if f:
				f.store_8(1)
		ui.open(phase)
	else:
		eyes.current=true
		ui.open("")

func save_game():
	if not Save.write(sim.s,Save.LOOP if sim.s.loop else Save.SLOT):
		ui.say("Speichern fehlgeschlagen|Save failed")

func send(action,arg=0):
	if net.mode=="client":
		net.request(action,arg)
		return
	var res=sim.command(action,pid(),arg)
	after(action,res)

func after(action,res):
	if res and res!="✓":
		ui.say(res)
	sync_phase()
	if action in ["inspect","pay","rate","buy","toggle","sheets","stock"]:
		if action=="buy" and res=="✓":
			sim.checkpoint.emit()
		ui.open(ui.menu)
	elif ui.menu not in ["morning","final","ending"]:
		ui.open("")

func cameras():
	var points=[[Vector3(3.2,2.72,-9.6),Vector3(-0.5,1.28,-14.5)],[Vector3(-13.46,2.63,-9.31),Vector3(-15.45,1.35,-10.85)],[Vector3(10.85,2.73,-10),Vector3(12.15,1.51,5)],[Vector3(-10.82,2.64,19),Vector3(-12,1.5,-2)]]
	cam_index=cam_index%(4 if "camera" in sim.s.up else 2)
	view.position=points[cam_index][0]
	view.look_at(points[cam_index][1])
	view.fov=79
	view.current=true
	ui.open("cctv")

func interact():
	if pid() in sim.s.scene.hidden:
		send("hide")
	elif focus in ["door13","back13"] and sim.s.special and not sim.s.special.opened:
		ui.open("thirteen")
	elif focus=="back13":
		send("door",13)
	elif sim.s.phase=="car":
		send("exit")
	elif focus in ["guest","ledger","keys","stock","mia","fuse"]:
		ui.open(focus)
	elif focus=="camera":
		cam_index=0
		cameras()
	elif focus.begins_with("door") or focus.begins_with("bed"):
		send("door" if focus.begins_with("door") else "bed",focus.to_int())
	elif focus:
		send(focus)

func _restore_capture():
	if active and ui.menu=="":
		Input.mouse_mode=Input.MOUSE_MODE_CAPTURED

func _input(e):
	# Read motion before GUI dispatch. Menus and CCTV still own their input.
	if not active or ui.menu!="":
		return
	if e is InputEventMouseButton and e.pressed:
		_restore_capture()
		return
	if not e is InputEventMouseMotion or Input.mouse_mode!=Input.MOUSE_MODE_CAPTURED:
		return
	var delta=e.screen_relative if e.screen_relative!=Vector2.ZERO else e.relative
	var turn=delta*ui.opts.mouse*0.001
	if sim.s.phase=="car":
		view.rotation.y-=turn.x
		view.rotation.x=clampf(view.rotation.x-turn.y,-1.52,1.52)
	else:
		body.rotate_y(-turn.x)
		pitch=clampf(pitch-turn.y,-1.52,1.52)
		eyes.rotation.x=pitch
	get_viewport().set_input_as_handled()

func _unhandled_input(e):
	if e is InputEventKey and e.pressed and not e.echo:
		if e.keycode==KEY_F11:
			var win=get_window()
			win.mode=Window.MODE_WINDOWED if win.mode==Window.MODE_FULLSCREEN else Window.MODE_FULLSCREEN
			_restore_capture.call_deferred()
			return
		if e.keycode==KEY_ESCAPE:
			if ui.menu=="options":
				ui.open(ui.prev)
			elif ui.menu=="connecting":
				reset()
			elif ui.menu=="network":
				ui.open("title")
			elif ui.menu not in ["title","morning","final","ending"]:
				if ui.menu=="cctv":
					eyes.current=true
				ui.open("pause" if ui.menu=="" else "")
			return
		if e.keycode==KEY_TAB and ui.menu=="journal":
			ui.open("")
			return
		if ui.menu=="cctv" and e.keycode==KEY_B:
			send("bell")
			eyes.current=true
			return
		if ui.menu=="cctv" and e.keycode==KEY_E:
			cam_index+=1
			cameras()
			return
		if not active or ui.menu!="":
			return
		if e.keycode==KEY_F8 and dev and net.mode!="client" and sim.s.phase=="night":
			ui.open("developer")
			return
		match e.keycode:
			KEY_E: interact()
			KEY_F: torch.visible=not torch.visible
			KEY_TAB: ui.open("journal")

func _physics_process(dt):
	if not active:
		return
	if ui.menu=="guest" and sim.waiting().get("id",-1)!=ui.selected_guest:
		ui.open("")
	if ui.menu in ["pause","options","developer"] and net.mode=="offline":
		return
	if ui.menu=="" and sim.s.phase!="car" and pid() not in sim.s.scene.hidden:
		walk(dt)
	else:
		body.velocity=Vector3.ZERO
	sim.people[pid()]={"pos":body.position,"yaw":body.rotation.y,"quiet":crouch,"moving":body.velocity.length()>0.5}
	if net.mode!="client":
		sim.tick(dt)
	net.sync(dt)
	sync_phase()
	focus=world.point(eyes,sim.s) if ui.menu=="" and sim.s.phase!="car" else ""

func walk(dt):
	crouch=Input.is_physical_key_pressed(KEY_CTRL)
	var speed=1.56 if crouch else (6.6 if Input.is_physical_key_pressed(KEY_SHIFT) else 3.86)
	var dir=Vector3(int(Input.is_physical_key_pressed(KEY_D))-int(Input.is_physical_key_pressed(KEY_A)),0,int(Input.is_physical_key_pressed(KEY_S))-int(Input.is_physical_key_pressed(KEY_W)))
	var v=body.basis*dir.normalized()*speed
	body.velocity.x=v.x
	body.velocity.z=v.z
	body.velocity.y=-2 if body.is_on_floor() else body.velocity.y-dt*20
	body.move_and_slide()
	if v.length()>0.1 and body.is_on_floor():
		foot+=dt*speed*2.35
		step_timer-=dt
		if step_timer<=0:
			step_timer=1.63/speed
			steps()
	var bob=sin(foot)*0.035 if ui.opts.shake else 0.0
	eyes.position.y=lerpf(eyes.position.y,(1.08 if crouch else 1.63)+bob,dt*11)
	if body.position.y< -6:
		body.position=Vector3(0,0.15,-7)

func steps():
	var p=body.position
	sound.play("cloth" if L.in_room(p) else ("wood" if p.z< -9 and absf(p.x)<10 else "gravel"),p+Vector3.UP*0.2)

func _process(dt):
	if ui.pane==null:
		return
	world.refresh(sim.s,dt,ui.opts)
	if sim.s.phase=="ending":
		if sim.s.ending=="paid" and end_time<3.6 and end_time+dt>=3.6:
			sound.play("pipe",Vector3(1,1,22.0))
		end_time+=dt
		view.translate_object_local(Vector3(0,0,-0.06*dt*exp(-0.25*end_time)))
	var dawn=sim.s.ending in ["home","evac"]
	world.sky.background_color=Color("df906a") if dawn else Color("1b2837")
	world.sky.fog_light_color=Color("f99774") if dawn else Color("405872")
	world.rain.visible=not dawn
	net.render(dt)
	if ui.menu!="cctv" and (net.mode=="offline" or pid()!=1):
		world.effects.porter.visible=false
	dash.visible=active and sim.s.phase=="car"
	world.first_car.visible=not dash.visible
	var item=sim.key(pid())
	carried.visible=ui.menu==""
	carried.get_child(0).visible=str(item)=="linen"
	carried.get_child(1).visible=item is int
	if item is int:
		carried.get_child(1).get_child(3).text="%02d"%item
	carried.position.y=sin(foot)*0.009 if ui.opts.shake else 0

	eyes.fov=ui.opts.fov
	var dark=sim.s.outage or pid() in sim.s.scene.hidden or (sim.s.isolated and body.position.x>10)
	world.sky.ambient_light_energy=ui.opts.light*(0.16 if dark else (0.95 if dawn else 0.56))
	if ui.menu=="cctv" and sim.s.outage:
		eyes.current=true
		ui.open("")
	ui.update(sim.s,dt,focus)
