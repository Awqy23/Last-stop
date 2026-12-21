extends SceneTree
const S=preload("res://game/sim.gd")
const Save=preload("res://game/save.gd")
var sim
var failures=0

func check(ok,msg):
	if not ok:
		failures+=1
		printerr("FAIL ",msg)

func go(a,x=0):
	return sim.command(a,1,x)

func wait_sec(sec):
	for i in range(int(sec*4)):
		if sim.s.phase=="night":
			sim.tick(0.25)

func clean():
	var s=sim.s
	if "broken" in s.rooms:
		wait_sec(13)
		go("bed",s.rooms.find("broken"))
	if not "maid" in s.up:
		while "dirty" in s.rooms and s.phase=="night":
			if s.linen==0:
				go("sheets")
				wait_sec(6)
			go("linen")
			var n=s.rooms.find("dirty")
			wait_sec(12)
			go("door",n)
			go("bed",n)
			wait_sec(14)

func trade():
	var s=sim.s
	for i in range(6):
		if s.scene.has("stolen"):
			go("audit")
		var g=sim.waiting()
		var tries=0
		while g.get("state")!="wait" and tries<50:
			wait_sec(1)
			g=sim.waiting()
			tries+=1
		if not g:
			break
		if "free" not in s.rooms:
			clean()
		if "free" not in s.rooms:
			for j in range(26):
				if "dirty" in s.rooms or not sim.waiting():
					break
				wait_sec(5)
			clean()
		if g.state!="wait" or "free" not in s.rooms:
			continue
		go("inspect",g.id)
		wait_sec(3)
		go("pay",g.id)
		go("take",s.rooms.find("free"))
		wait_sec(5)
		go("give",g.id)
		wait_sec(8)
		if s.complaint:
			go("phone")

func play(risk,miss,verbose):
	sim=S.new()
	sim.start(false,818)
	go("exit")
	go("light")
	go("phone")
	var s=sim.s
	for d in range(1,15):
		if d==1:
			wait_sec(22)
			go("inspect")
			go("pay")
			go("take",1)
			go("give")
			wait_sec(30)
			go("linen")
			wait_sec(10)
			go("door",2)
			go("bed",2)
			wait_sec(12)
			go("inspect",1)
			go("pay",1)
			go("take",2)
			go("give",1)
			wait_sec(22)
			go("phone")
			wait_sec(9)
			go("inspect",2)
			go("deny",2)
		elif d<=3:
			if d==2:
				go("rate")
				go("tape")
			clean()
			if d==2:
				sim.people[1]={"pos":S.L.DESK,"quiet":false,"moving":false}
			if d==3:
				wait_sec(12)
				go("isolate")
				wait_sec(7)
				go("phone")
			trade()
			if d==3:
				go("isolate")
				go("phone")
		else:
			go("stop")
			if d in [6,13]:
				go("toggle")
			clean()
			wait_sec(76)
			if d>=8:
				wait_sec(12)
				go("gate")
				wait_sec(9)
				go("invoice")
			if d==7:
				go("photo")
			if d==12:
				wait_sec(6)
				go("mia")
			for block in range(2):
				if block==1 and d>=15-miss:
					continue
				clean()
				wait_sec(30)
				go("risk" if risk else "deal")
				if s.job and ("diner" in s.up or risk):
					wait_sec(14)
					while s.goods<s.job.rooms.size():
						go("stock")
						wait_sec(3)
					wait_sec(9)
					go("serve")
				wait_sec(149)
				if s.incident=="power":
					go("isolate")
					go("phone")
		if d>=4:
			check(s.flags.get("waves",0)==(1 if d>=15-miss else 2),"bookings day "+str(d))
		wait_sec(720)
		if verbose:
			print("%02d  available=%d  reserve=%d  rating=%.2f  blocks=%d  costs=%d"%[d,s.cash,s.reserve,s.stars,s.flags.get("waves",0),s.cost])
		check(s.day==d,"day index")
		if d==2:
			go("buy","parking")
		if d==3:
			go("buy","wing")
		if d==4:
			for k in ["wing","wing","wing","wing","wing","maid","diner","power","camera","beds","shop"]:
				go("buy",k)
		if d<14:
			go("next")
	check(s.phase=="final","final decision before loss")
	return s.cash

func _initialize():
	for x in [0,1,2,3]:
		var val=play(false,x,x==0)
		print("Regular missed ",x," => ",val)
		if x==0:
			check(val>=500000,"standard path")
		if x==2:
			check(val<500000 and val>=480000,"near miss")
	var high=play(true,0,false)
	print("Risk => ",high)
	var data=sim.s.duplicate(true)
	for ending in S.H.ENDINGS:
		sim.restore(data)
		go("choose",ending)
		check(sim.s.ending==ending,ending)
	sim.restore(data)
	sim.s.cash=499999
	go("choose","paid")
	check(sim.s.phase=="final","reject insufficient cash")
	go("choose","home")
	check(sim.s.ending=="home","rescue without cash")
	sim.start(true,6)
	go("exit")
	go("light")
	go("phone")
	for i in range(16):
		wait_sec(722)
		check(sim.s.phase=="morning","endless")
		go("next")
	print("Campaign / failures: ",failures)
	quit(failures)
