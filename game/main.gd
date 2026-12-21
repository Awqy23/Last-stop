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
	sim.start()
	add_child(world)
	world.build()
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
	ui.open("")
	sync_phase()

func sync_phase():
	var phase=sim.s.phase
	if phase==last_phase:
		return
	last_phase=phase
	if phase=="car":
		view.position=L.START+Vector3(-0.41,1.27,-1.21)
		view.look_at(Vector3(0,1.67,-10))
		view.current=true
	elif phase in ["morning","final","ending"]:
		if phase=="ending":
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
	if res and res!="✓" and ui.menu!="" and action not in ["inspect","pay","rate","buy","toggle","sheets","stock"]:
		ui.say(res)
	if res and res!="✓":
		ui.say(res)
	sync_phase()
	if action in ["inspect","pay","rate","buy","toggle","sheets","stock"]:
		if action=="buy" and res=="✓":
			save_game()
		ui.open(ui.menu)
	elif ui.menu not in ["morning","final","ending"]:
		ui.open("")

func cameras():
	var points=[[Vector3(3.2,2.72,-9.6),Vector3(-0.5,1.28,-14.5)],[Vector3(-10.9,2.79,-7.2),Vector3(-13.1,1.42,-10.93)],[Vector3(10.85,2.73,-10),Vector3(12.15,1.51,5)],[Vector3(-10.82,2.64,19),Vector3(-12,1.5,-2)]]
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

func _unhandled_input(e):
	if e is InputEventKey and e.pressed and not e.echo:
		if e.keycode==KEY_F11:
			var win=get_window()
			win.mode=Window.MODE_WINDOWED if win.mode==Window.MODE_FULLSCREEN else Window.MODE_FULLSCREEN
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
	if ui.menu!="" or not active:
		return
	if e is InputEventMouseButton and e.pressed:
		Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	if e is InputEventMouseMotion and Input.mouse_mode==Input.MOUSE_MODE_CAPTURED and sim.s.phase!="car":
		body.rotate_y(-e.relative.x*ui.opts.mouse*0.001)
		pitch=clampf(pitch-e.relative.y*ui.opts.mouse*0.001,-1.52,1.52)
		eyes.rotation.x=pitch

func _physics_process(dt):
	if not active:
		return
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
	net.render(dt)
	if ui.menu!="cctv" and (net.mode=="offline" or pid()!=1):
		world.effects.porter.visible=false
	if pid() in sim.s.scene.hidden:
		world.sky.ambient_light_energy=0.1
	eyes.fov=ui.opts.fov
	world.sky.ambient_light_energy=ui.opts.light*(0.39 if sim.s.outage else 0.65)
	ui.update(sim.s,dt,focus)
