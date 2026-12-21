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
	await physics_frame
	await frame("title")
	game.new_game(false)
	await frame("car")
	game.interact()
	await physics_frame
	var e=InputEventMouseMotion.new()
	e.relative=Vector2(7600,390)
	var yaw=game.body.rotation.y
	game._unhandled_input(e)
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
	print("Scene / failures: ",failed," rendering=",visual)
	quit(failed)
