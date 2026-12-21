extends SceneTree
var game
var failed=0
var visual=false
func _initialize():
	run.call_deferred()

func check(ok,msg):
	if not ok:
		failed+=1
		printerr("FAIL ",msg)

func frame(tag):
	await process_frame
	await process_frame
	if visual:
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("user://"+tag+".png")

func pose(p,target):
	game.body.position=p
	game.body.look_at(Vector3(target.x,p.y,target.z))
	game.eyes.look_at(target)
	game.pitch=game.eyes.rotation.x

func run():
	visual=DisplayServer.get_name()!="headless"
	game=load("res://main.tscn").instantiate()
	root.add_child(game)
	game.sim.checkpoint.disconnect(game.save_game)
	await physics_frame
	await frame("title")
	game.new_game(false)
	await frame("car")
	game.interact()
	await physics_frame
	var e=InputEventMouseMotion.new()
	e.relative=Vector2(7600,390)
	var yaw=game.body.rotation.y
	e.position=root.get_visible_rect().get_center()
	e.screen_relative=e.relative
	root.push_input(e,true)
	if visual:
		check(abs(game.body.rotation.y-yaw)>0.1 and game.pitch<0 and Input.mouse_mode==Input.MOUSE_MODE_CAPTURED,"mouse")
	pose(Vector3(0,0.07,6),Vector3(0,1.8,-8))
	await frame("yard")
	pose(Vector3(0,0.07,-7.2),game.world.targets.light[0])
	await physics_frame
	check(game.world.point(game.eyes,game.sim.s)=="light","light")
	game.send("light")
	pose(Vector3(1.7,0.07,-11.6),game.world.targets.phone[0])
	await physics_frame
	check(game.world.point(game.eyes,game.sim.s)=="phone","phone")
	game.send("phone")
	for i in range(160):
		game.sim.tick(0.1)
	pose(Vector3(-0.4,0.07,-14.9),Vector3(0,1.35,-12.1))
	await frame("reception")
	check(game.world.point(game.eyes,game.sim.s)=="guest","guest")
	game.ui.open("guest")
	await frame("receipt")
	game.ui.open("")
	pose(Vector3(-0.95,0.07,-14.9),game.world.targets.keys[0])
	await physics_frame
	check(game.world.point(game.eyes,game.sim.s)=="keys","keys")
	pose(Vector3(-11.8,0.07,-6.93),Vector3(-13,1.4,-6.93))
	await physics_frame
	check(game.body.test_move(game.body.transform,Vector3(-2,0,0)),"closed door")
	game.send("door",2)
	game.world.refresh(game.sim.s,1.0,game.ui.opts)
	await physics_frame
	check(not game.body.test_move(game.body.transform,Vector3(-2,0,0)),"open door")
	pose(Vector3(-14.35,0.07,-6.83),game.world.targets.bed2[0])
	await frame("bed")
	check(game.world.point(game.eyes,game.sim.s)=="bed2","bed")
	game.ui.open("keys")
	await frame("rack")
	game.ui.open("options")
	await frame("options")
	game.ui.open("")
	game.send("inspect")
	game.send("pay")
	game.send("take",1)
	await frame("hand")
	game.send("give")
	game.sim.s.day=7
	game.sim.next_day()
	game.send("gate")
	game.world.refresh(game.sim.s,0.12,game.ui.opts)
	pose(Vector3(11.62,0.05,-14.5),Vector3(11.62,0.0,-25))
	await physics_frame
	check(not game.body.test_move(game.body.transform,Vector3(0,0,-2.14)),"east gate")
	await frame("gate")
	pose(Vector3(11.6,-2.92,-29.3),Vector3(11.6,-1.5,-33.5))
	await frame("cellar")
	for spec in [["linen",Vector3(6.7,0.09,-13.7)],["camera",Vector3(-5.4,0.09,-13.9)],["ledger",Vector3(-1.3,0.09,-11.7)],["fuse",Vector3(-9.45,0.1,-7.12)],["serve",Vector3(6.45,0.08,-11.6)],["stock",Vector3(7.5,0.07,-11.4)],["photo",Vector3(-8.14,0.07,-13.54)],["book",Vector3(-5.71,0.09,-14.15)],["back13",Vector3(20,0.05,6)],["invoice",Vector3(9.7,-2.9,-31.75)],["mia",Vector3(11.6,-2.9,-31.8)]]:
		pose(spec[1],game.world.targets[spec[0]][0])
		await physics_frame
		var point=game.world.point(game.eyes,game.sim.s)
		check(point==spec[0],"target "+spec[0]+" got "+point)
	game.sim.s.phase="morning"
	game.sync_phase()
	await frame("summary")
	game.ui.opts.en=true
	for pg in ["journal","ledger","morning","final","stock","options","pause","keys","network","developer","fuse","mia"]:
		game.ui.open(pg)
		await process_frame
	game.sim.s.day=14
	game.sim.s.phase="night"
	game.sim.s.flags={}
	game.sim.s.up=["diner","parking","camera"]
	game.sim.s.stars=5
	game.sim.s.t=6.0
	for i in range(1,17):
		game.sim.s.rooms[i]="free"
	game.send("deal")
	game.sim.s.t+=8
	pose(Vector3(-2,0.1,7.6),Vector3(2,1.46,0))
	await frame("crew")
	for ending_id in ["paid","home","late","owner","evac"]:
		game.sim.s.phase="ending"
		game.sim.s.ending=ending_id
		game.world.ending_scene(ending_id,game.view)
		game.ui.open("ending")
		await frame("end"+ending_id)
	game.ui.open("title")
	print("Scene / failures: ",failed," rendering=",visual)
	game.sound.drain()
	await create_timer(0.19).timeout
	quit(failed)
