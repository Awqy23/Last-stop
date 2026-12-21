extends SceneTree
const S=preload("res://game/sim.gd")
const Save=preload("res://game/save.gd")
var sim=S.new()
var failed=0
func check(ok,msg):
	if not ok:
		failed+=1
		printerr("FAIL ",msg)

func prepare(d):
	sim.start(false,124)
	sim.s.day=d-1
	sim.next_day()
	sim.s.flags.stop=true
	return sim.s

func advance(n):
	for i in range(n*10):
		sim.tick(0.1)

func _initialize():
	var s=prepare(2)
	advance(151)
	check(s.scene.has("stolen") and "held" in s.rooms,"porter")
	sim.command("audit")
	check("held" not in s.rooms,"audit")
	s=prepare(2)
	sim.command("toggle")
	advance(201)
	check("held" not in s.rooms,"lock")
	s=prepare(3)
	advance(122)
	check(s.meter<100 and not s.outage,"meter")
	sim.command("isolate")
	advance(61)
	check(not s.outage and s.complaint==9,"isolated")
	s=prepare(3)
	advance(180)
	check(s.outage,"outage")
	sim.command("reset")
	check(not s.outage,"restored")
	s=prepare(4)
	advance(117)
	sim.people[1]={"pos":Vector3(-8,0,10),"moving":true,"quiet":false}
	sim.sight=func(_a,_b):return false
	advance(1)
	check(s.threat.alert<0,"wall")
	sim.sight=Callable()
	sim.command("hide")
	advance(3)
	check(s.threat and s.cash==240,"hide")
	sim.command("hide")
	sim.command("bell")
	advance(1)
	check(s.threat.dest.z< -7.0,"lure")
	s=prepare(5)
	advance(453)
	check(s.special.knock,"3 AM")
	s.special.real=true
	sim.command("listen")
	sim.command("open13")
	check("contract" in s.clue and not s.threat,"identify knock")
	s=prepare(5)
	sim.command("open13")
	check(not s.threat.is_empty(),"released")
	s=prepare(5)
	advance(721)
	check(s.cash==240+30*80-38,"room payment")
	s=prepare(9)
	sim.spawn()
	advance(16)
	for a in ["inspect","pay","take","give"]:
		sim.command(a,1,1 if a=="take" else 0)
	advance(120)
	sim.command("phone")
	advance(10)
	sim.command("inspect",1,1)
	sim.command("spare",1,1)
	check(sim.occupant(1).get("clone") and s.archive[-1].contains("Niemand"),"copy")
	s=prepare(6)
	var all={}
	for i in range(12):
		S.H.minor(sim)
		all[s.scene.minor_id]=true
	check(all.size()==12,"12 small events")
	sim.command("tape")
	sim.spawn()
	advance(20)
	sim.command("inspect")
	sim.command("pay")
	var file="user://incident_test.sav"
	check(Save.write(s,file),"write")
	var other=S.new()
	other.restore(Save.read_save(file))
	other.command("pay")
	check(other.s.cash==s.cash and other.s.clue==s.clue and other.s.guests==s.guests and other.rng.state==sim.rng.state,"reload")
	sim.command("photo")
	check(Save.write(s,file),"rotate")
	var f=FileAccess.open(file,FileAccess.WRITE)
	f.store_8(0)
	f.close()
	check(Save.read_save(file).clue==other.s.clue,"fallback")
	check(Save.write(s,file),"replace invalid")
	s=prepare(4)
	s.stars=5.0
	s.up=["parking"]
	for i in range(1,7):
		s.rooms[i]="free"
	sim.command("risk")
	advance(147)
	check(s.cash<0 and s.job.is_empty(),"failure penalty")
	print("Incidents and save / failures: ",failed)
	quit(failed)
