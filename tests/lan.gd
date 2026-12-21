extends SceneTree
var game
var failed=0
var host=false

func check(ok,msg):
	if not ok:
		printerr("FAIL ",msg)
		failed+=1

func _initialize():
	run.call_deferred()

func until(cb,sec=8):
	var start=Time.get_ticks_msec()
	while not cb.call() and Time.get_ticks_msec()-start<sec*1000:
		await process_frame
	return cb.call()

func run():
	host="--host" in OS.get_cmdline_user_args()
	game=load("res://main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	if host:
		game.host_game()
		game.send("exit")
		game.send("light")
		game.send("phone")
		for i in range(165):
			game.sim.tick(0.1)
		check(await until(func():return game.sim.people.size()>1,20),"peer joins")
		check(await until(func():return game.sim.s.rooms[1]=="held"),"client holds key")
		game.send("take",1)
		check(str(game.sim.key())=="","host cannot duplicate")
		check(await until(func():return game.sim.people.size()==1),"peer leaves")
		check(game.sim.s.rooms[1]=="free" and game.sim.s.cash==320,"key released and cash only once")
	else:
		check(game.net.join("127.0.0.1"),"connect")
		check(await until(func():return game.active),"received snapshot")
		game.body.position=Vector3(0,0.07,-11.8)
		await create_timer(0.5).timeout
		for a in ["inspect","pay","pay"]:
			game.send(a)
			check(await until(func():return not game.net.pending),"ack "+a)
		check(game.sim.s.cash==320,"payment")
		game.body.position=Vector3(-1,0.07,-15.47)
		await create_timer(0.5).timeout
		game.send("take",1)
		check(await until(func():return not game.net.pending),"ack take")
		check(game.sim.s.rooms[1]=="held","synced room")
		await create_timer(0.6).timeout
		game.net.stop()
		await create_timer(0.2).timeout
	print("LAN ", "host" if host else "client"," / failures: ",failed)
	game.sound.drain()
	await create_timer(0.19).timeout
	quit(failed)
