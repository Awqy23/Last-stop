extends SceneTree
var game
var failed=0
func _initialize():
	test.call_deferred()

func check(ok,msg):
	if not ok:
		printerr("FAIL ",msg," at ",game.body.position)
		failed+=1

func walk(x,z):
	var b=game.body
	for i in range(680):
		var target=Vector3(x,b.position.y,z)
		if b.position.distance_to(target)<0.085:
			return true
		var prev=b.position
		b.velocity=b.position.direction_to(target)*4.0
		b.velocity.y=-2 if b.is_on_floor() else b.velocity.y-6
		b.move_and_slide()
		if b.position.distance_to(prev)<0.0001:
			break
	check(false,"walk to "+str(Vector2(x,z)))
	return false

func test():
	game=load("res://main.tscn").instantiate()
	root.add_child(game)
	game.sim.checkpoint.disconnect(game.save_game)
	game.new_game(false)
	game.send("exit")
	await physics_frame
	await physics_frame
	walk(0,-7.2)
	game.send("light")
	walk(0,-10.9)
	walk(1.7,-11.7)
	game.send("phone")
	walk(3,-11.6)
	walk(3,-14.5)
	walk(-1,-15.0)
	walk(3,-14.7)
	walk(3,-11.2)
	walk(6.7,-11.2)
	walk(6.7,-14)
	walk(6.7,-11.2)
	walk(0,-11.2)
	walk(0,-7.65)
	walk(-11.68,-7.65)
	walk(-11.68,-6.93)
	game.send("door",2)
	game.world.refresh(game.sim.s,1.0,game.ui.opts)
	await physics_frame
	walk(-15.3,-6.93)
	walk(-11.68,-6.93)
	walk(-11.68,-7.65)
	walk(11.62,-7.65)
	walk(11.62,-14.4)
	game.sim.s.day=8
	game.send("gate")
	game.world.refresh(game.sim.s,1.0,game.ui.opts)
	await physics_frame
	walk(11.62,-31.0)
	check(game.body.position.y< -2.9,"descent")
	walk(11.62,-14.4)
	check(game.body.position.y> -0.15,"ascent")
	game.sound.drain()
	for i in range(10):
		await process_frame
	await create_timer(0.24).timeout
	print("Walk / failures: ",failed)
	quit(failed)
