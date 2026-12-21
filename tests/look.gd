extends SceneTree
# Drive the viewport, including GUI event dispatch. Do not call input handlers directly.
var game
var failures=0

func _initialize():
	run.call_deferred()

func check(ok,label):
	if not ok:
		failures+=1
		printerr("FAIL ",label)
	else:
		print("PASS ",label)

func motion(dx,dy):
	var e=InputEventMouseMotion.new()
	e.position=root.get_visible_rect().get_center()
	e.global_position=e.position
	e.relative=Vector2(dx,dy)
	e.screen_relative=e.relative
	root.push_input(e,true)

func key(code):
	for down in [true,false]:
		var e=InputEventKey.new()
		e.pressed=down
		e.keycode=code
		e.physical_keycode=code
		root.push_input(e,true)

func click():
	for down in [true,false]:
		var e=InputEventMouseButton.new()
		e.button_index=MOUSE_BUTTON_LEFT
		e.pressed=down
		e.position=root.get_visible_rect().get_center()
		root.push_input(e,true)

func run():
	if DisplayServer.get_name()=="headless":
		printerr("This test needs a graphical display for mouse capture.")
		quit(2)
		return
	game=load("res://main.tscn").instantiate()
	root.add_child(game)
	game.sim.checkpoint.disconnect(game.save_game)
	await process_frame
	await process_frame
	game.ui.opts.mouse=2.5
	game.new_game(false)
	await process_frame
	var car_basis=game.view.global_basis
	var dash_basis=game.dash.global_basis
	motion(95,40)
	check(game.view.current and not game.view.global_basis.is_equal_approx(car_basis),"look inside parked car")
	check(game.dash.global_basis.is_equal_approx(dash_basis),"dashboard stays in place")
	key(KEY_E)
	await process_frame
	var yaw=game.body.rotation.y
	var pitch=game.eyes.rotation.x
	motion(120,-70)
	check(game.eyes.current and game.body.rotation.y<yaw and game.eyes.rotation.x>pitch,"turn right and up through the HUD")
	motion(-120,70)
	check(is_equal_approx(game.body.rotation.y,yaw) and is_equal_approx(game.eyes.rotation.x,pitch),"reverse both axes")
	for i in range(72):
		motion(80,0)
	check(absf(angle_difference(yaw,game.body.rotation.y))>0.6,"continuous turning past two revolutions")
	key(KEY_ESCAPE)
	var frozen=game.eyes.global_basis
	motion(95,32)
	check(game.ui.menu=="pause" and Input.mouse_mode==Input.MOUSE_MODE_VISIBLE and game.eyes.global_basis.is_equal_approx(frozen),"pause frees cursor and blocks look")
	key(KEY_ESCAPE)
	motion(95,32)
	check(Input.mouse_mode==Input.MOUSE_MODE_CAPTURED and not game.eyes.global_basis.is_equal_approx(frozen),"resume restores look")
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	click()
	check(Input.mouse_mode==Input.MOUSE_MODE_CAPTURED,"click recaptures mouse")
	game.ui.open("ledger")
	game.ui.open("")
	frozen=game.eyes.global_basis
	motion(45,34)
	check(not game.eyes.global_basis.is_equal_approx(frozen),"look after closing ledger")
	game.sound.drain()
	for i in range(5):
		await process_frame
	await create_timer(0.2).timeout
	print("Mouse look / failures: ",failures)
	quit(failures)
