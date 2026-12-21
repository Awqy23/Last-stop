extends RefCounted

const G=preload("res://game/guests.gd")
const E=preload("res://game/economy.gd")
const L=preload("res://game/layout.gd")
const LIMIT=720.0
const OKAY="✓"
var s={}
var people={}
var rng=RandomNumberGenerator.new()
signal checkpoint
signal sound(cue,pos)
signal notice(msg)

func start(loop=false,seed_value=0):
	if seed_value:
		rng.seed=seed_value
	else:
		rng.randomize()
	s={"phase":"car","day":1,"t":0.0,"cash":240,"income":0,"cost":0,"reserve":0,"stars":3.0,"rate":0,
	"rooms":["", "free","dirty","dirty","dirty"],"doors":{},"guests":[],"up":[],"bags":{},"linen":8,"goods":0,
	"log":[],"archive":[],"flags":{},"ending":"","rng":rng.state,"loop":loop,"locked":false,
	"phone":"intro","next":0.0,"count":0,"summary":"","incident":"","clue":[],"job":{},"complaint":0,
	"meter":1.0,"outage":false,"isolated":false,"threat":{},"whisper":"","history":[],"special":{},"scene":{}}
	for i in range(12):
		s.rooms.append("closed")
	people.clear()

func restore(data):
	s=data.duplicate(true)
	rng.state=s.rng
	people.clear()
	for k in s.bags.keys():
		release(k)

func release(id):
	var item=s.bags.get(id,"")
	if item=="linen":
		s.linen+=1
	elif item is int and s.rooms[item]=="held":
		s.rooms[item]="free"
	s.bags.erase(id)
	people.erase(id)

func logline(msg):
	s.log.push_front(msg)
	if s.log.size()>80:
		s.log.pop_back()
	notice.emit(msg)

func ring(cue="ring"):
	sound.emit(cue,Vector3(1.7,1,-13))

func waiting():
	for g in s.guests:
		if g.state in ["drive","walk","wait"]:
			return g
	return {}

func occupant(n):
	for g in s.guests:
		if g.room==n and g.state in ["to_room","stay"]:
			return g
	return {}

func spawn(clone=false):
	var g=G.make(s.count,s.day,E.budget(s))
	if clone:
		var orig=occupant(1)
		if orig.is_empty():
			return
		for k in ["name","bag","look"]:
			g[k]=orig[k]
		g.clone=true
		g.pos=Vector3(0,0,-8)
		g.route=[L.DESK]
		g.state="walk"
	s.guests.append(g)
	s.count+=1
	ring("motor")

func evict(g):
	if g.get("paid",0)>0:
		E.book(s,-g.paid)
		g.paid=0
	g.state="leaving"
	g.route=[Vector3(0,0,-8),g.car]
	s.next=s.t+12

func tick(dt):
	if s.phase!="night":
		return
	s.t+=dt
	var w=waiting()
	if w.is_empty() and s.t>=s.next and s.count<2:
		spawn()
	for g in s.guests:
		var effect=G.move(g,dt)
		if effect=="bell":
			ring("bell")
		if effect=="arrived":
			s.doors[g.room]=false
		if g.state=="wait":
			g.wait+=dt
		elif g.state=="stay":
			g.left-=dt
			if g.left<=0:
				s.rooms[g.room]="dirty"
				G.checkout(g)
	if s.day==1 and s.count==2 and waiting().is_empty() and s.phone=="" and s.t>=s.next and not occupant(1).is_empty():
		s.phone="copy"
		ring()
	if s.t>=LIMIT:
		settle()
	s.rng=rng.state

func key(id=1):
	return s.bags.get(id,"")

func command(action,id=1,arg=0):
	var item=key(id)
	var w=waiting()
	if action=="exit" and s.phase=="car":
		s.phase="dark"
		return OKAY
	if action=="light" and s.phase=="dark":
		s.phase="call"
		ring()
		return OKAY
	if action=="phone" and s.phase=="call":
		s.phase="night"
		s.phone=""
		logline("Papa? »Mia lebt. 14 Tage. 500.000 € in bar.« [Spieluhr • • —]|Dad? “Mia lives. 14 days. €500,000 cash.” [Music box • • —]")
		ring("song")
		spawn()
		return OKAY
	if s.phase=="morning":
		if action=="buy" and E.buy(s,arg):
			return OKAY
		if action=="next":
			next_day()
			return OKAY
		return "Nicht verfügbar|Unavailable"
	if s.phase!="night":
		return ""
	if action=="phone" and s.phone=="copy":
		s.phone=""
		logline("01 / »Warum hat der Mann vor meiner Tür meinen Schlüssel?«|01 / “Why does the man outside have my key?”")
		spawn(true)
		return OKAY
	if action=="phone" and not occupant(1).is_empty():
		logline("01 / »Ich bin hier. Mein Koffer auch.«|01 / “I am here. So is my bag.”")
		return OKAY
	if action=="toggle":
		s.locked=not s.locked
		ring("keys")
		return OKAY
	if action=="rate":
		s.rate=(s.rate+1)%E.RATES.size()
		return OKAY
	if action=="linen" and item=="" and s.linen>0:
		s.linen-=1
		s.bags[id]="linen"
		return OKAY
	if action=="return":
		var person=people.get(id)
		release(id)
		if person!=null:
			people[id]=person
		return OKAY
	if action in ["stock","sheets"]:
		var cost=E.STOCK if action=="stock" else E.LINEN
		if s.cash>=cost:
			E.book(s,-cost)
			if action=="sheets":
				s.linen+=10
			else:
				s.goods+=10
			return OKAY
	if action=="door" and arg in range(1,17) and s.rooms[arg]!="closed":
		s.doors[arg]=not s.doors.get(arg,false)
		return OKAY
	if action=="bed" and arg in range(1,17) and item=="linen" and s.rooms[arg]=="dirty":
		s.rooms[arg]="free"
		s.bags.erase(id)
		E.rating(s,0.04)
		return "Frisch bezogen|Fresh sheets"
	if action=="take" and item=="" and not s.locked and arg in range(1,17) and s.rooms[arg]=="free":
		s.bags[id]=arg
		s.rooms[arg]="held"
		ring("keys")
		return OKAY
	if w.get("state")=="wait":
		if action=="inspect" and arg==w.id:
			w.checked=true
			return OKAY
		if action=="deny" and arg==w.id and w.checked:
			if w.clone:
				logline("Zweitschlüssel verweigert. Gast 01 ist sicher.|Spare key refused. Guest 01 is safe.")
				s.flags.safe=true
			else:
				E.rating(s,-0.15)
			evict(w)
			return OKAY
		if action=="pay" and arg==w.id and w.checked and w.paid==0 and not w.clone:
			if E.room_rate(s)>w.budget:
				return "Zu teuer. Preis im Kassenbuch senken.|Too much. Lower the ledger rate."
			w.paid=E.room_rate(s)
			E.book(s,w.paid)
			ring("keys")
			return OKAY
		if action=="give" and arg==w.id and w.paid and item is int and s.rooms[item]=="held":
			G.assign(w,item)
			s.rooms[item]="full"
			s.bags.erase(id)
			E.rating(s,0.17-minf(0.37,w.wait/350.0)-0.02*s.rate)
			s.next=s.t+10
			ring("keys")
			return OKAY
		if action=="spare" and arg==w.id and w.clone and w.checked and not s.locked:
			var old=occupant(1)
			if not old.is_empty():
				old.state="gone"
				w.name="A. Niemand"
				G.assign(w,1)
				s.archive.append("01 / Anton Kern → A. Niemand")
				E.rating(s,-0.6)
				return OKAY
	if action=="skip" and can_skip():
		settle()
		return OKAY
	return "Derzeit nicht möglich|Not possible now"

func can_skip():
	return waiting().is_empty() and s.count>=2 and s.phone=="" and (s.day>1 or s.count>=3 or occupant(1).is_empty())

func settle():
	if s.phase!="night":
		return
	for g in s.guests:
		if g.state in ["to_room","stay"]:
			s.rooms[g.room]="dirty"
			G.checkout(g)
		elif g.state=="wait":
			evict(g)
	for id in s.bags.keys():
		release(id)
	E.book(s,-E.upkeep(s))
	s.summary="%d €   +%d €   −%d €"%[s.cash,s.income,s.cost]
	s.phase="morning"
	s.rng=rng.state
	checkpoint.emit()

func next_day():
	s.day+=1
	s.phase="night"
	s.t=0.0
	s.income=0
	s.cost=0
	s.count=0
	s.next=2.0
	s.phone=""
	s.guests.clear()
	s.doors.clear()
	s.flags.clear()
	s.locked=false
	s.rng=rng.state
	checkpoint.emit()
