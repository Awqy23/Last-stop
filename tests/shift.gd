extends SceneTree
# Exercise the UI callbacks too. Test checkpoints never touch the campaign slot.
const Save=preload("res://game/save.gd")
const TEST="user://shift_test.sav"
var game
var failed=0
func _initialize():
	run.call_deferred()

func check(ok,msg):
	if not ok:
		failed+=1
		printerr("FAIL ",msg)

func click(prefix):
	for button in game.ui.column.find_children("*","Button",true,false):
		if button.text.begins_with(prefix) and not button.disabled:
			button.pressed.emit()
			return
	check(false,"no button "+prefix)

func press(key):
	var event=InputEventKey.new()
	event.keycode=key
	event.pressed=true
	game._unhandled_input(event)

func use(obj):
	game.focus=obj
	press(KEY_E)

func time(sec):
	for i in range(10*sec):
		game.sim.tick(0.1)
	game.sync_phase()

func run():
	game=load("res://main.tscn").instantiate()
	root.add_child(game)
	game.sim.checkpoint.disconnect(game.save_game)
	game.sim.checkpoint.connect(func():Save.write(game.sim.s,TEST))
	game.ui.opts.en=false
	game.ui.open("title")
	click("Neues Spiel")
	press(KEY_E)
	use("light")
	use("phone")
	time(22)
	use("guest")
	click("Buchung prüfen")
	click("Zahlung annehmen")
	press(KEY_ESCAPE)
	use("keys")
	click("01")
	use("guest")
	click("Schlüssel übergeben")
	time(29)
	use("linen")
	use("door2")
	use("bed2")
	time(14)
	use("guest")
	click("Buchung prüfen")
	click("Zahlung annehmen")
	press(KEY_ESCAPE)
	use("keys")
	click("02")
	use("guest")
	click("Schlüssel übergeben")
	time(18)
	use("phone")
	time(12)
	use("camera")
	press(KEY_E)
	check(game.cam_index==1 and game.view.current,"CCTV")
	press(KEY_ESCAPE)
	use("guest")
	click("Buchung prüfen")
	click("Abweisen")
	use("ledger")
	click("Bis zum Morgen")
	check(game.ui.menu=="morning","morning")
	click("Federbetten")
	click("Nächste Schicht")
	check(game.sim.s.day==2 and game.ui.menu=="","second shift")
	var saved=Save.read_save(TEST)
	check(saved.day==2 and saved.cash==172 and "beds" in saved.up and saved.log==game.sim.s.log,"checkpoint")
	game.sim.restore(saved)
	game.activate()
	check(game.sim.s.cash==172 and game.eyes.current,"resume")
	press(KEY_TAB)
	check(game.ui.menu=="journal","journal")
	press(KEY_TAB)
	press(KEY_ESCAPE)
	check(game.ui.menu=="pause","pause")
	click("Zum Hauptmenü")
	game.sound.drain()
	for i in range(10):
		await process_frame
	await create_timer(0.22).timeout
	print("Shift UI / failures: ",failed)
	quit(failed)
