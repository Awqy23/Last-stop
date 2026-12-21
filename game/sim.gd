extends RefCounted

const G=preload("res://game/guests.gd")
const E=preload("res://game/economy.gd")
const L=preload("res://game/layout.gd")
const H=preload("res://game/events.gd")
var sight=Callable()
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
	H.plan(self)
	s.rng=rng.state

func clear_line(a,b):
	return not sight.is_valid() or sight.call(a,b)

func restore(data):
	s=data.duplicate(true)
	rng.state=s.rng
	people.clear()
	for k in s.bags.keys():
		release(k)

func release(id):
	var item=s.bags.get(id,"")
	if str(item)=="linen":
		s.linen+=1
	elif item is int and s.rooms[item]=="held":
		s.rooms[item]="free"
	s.bags.erase(id)
	people.erase(id)
	if s.scene.has("hidden"):
		s.scene.hidden.erase(id)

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
	if s.special and not s.special.opened:
		g.duration=mini(g.duration,400)
	if clone:
		var orig=occupant(1)
		if orig.is_empty():
			return
		for k in ["name","bag","look"]:
			g[k]=orig[k]
		g.clone=true
		g.pos=L.hall(1)
		g.route=[Vector3(-10.5,0,-7.6),Vector3(0,0,-7.6),L.DESK]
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
	business(dt)
	H.tick(self,dt)
	var w=waiting()
	if w.is_empty() and s.t>=s.next and s.count<E.demand(s) and s.t<610 and not s.job and s.phone=="" and not s.flags.get("stop",false):
		spawn()
	for g in s.guests:
		var effect=G.move(g,dt)
		if effect=="bell":
			ring("bell")
		if g.state=="to_room" and g.pos.distance_to(Vector3(2.53,0,-12.1))<0.24 and not g.served and s.goods>0:
			g.served=true
			s.goods-=1
			E.book(s,32)
			ring("keys")
		if effect=="arrived":
			s.doors[g.room]=false
		if g.state=="wait":
			g.wait+=dt
		elif g.state=="stay":
			g.left-=dt
			if g.left<=0:
				s.rooms[g.room]="dirty"
				G.checkout(g)
	if not s.loop and s.day==1 and s.count==2 and waiting().is_empty() and s.phone=="" and s.t>=s.next and not occupant(1).is_empty():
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
	if s.phase=="final" and action=="choose" and arg in H.ENDINGS:
		if arg=="home" and not ("mia" in s.clue and "contract" in s.clue):
			return "Mia fehlt|Mia is missing"
		if arg=="paid":
			if s.cash<500000:
				return "Geld fehlt|Insufficient cash"
			E.book(s,-500000)
		s.ending=arg
		s.phase="ending"
		return OKAY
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
		s.archive.append("Mit 19 erbst du Papas Motel. Mia ist seit drei Wochen weg. Das Band trägt das heutige Datum.|At 19 you inherit Dad’s motel. Mia vanished three weeks ago. The tape is dated today.")
		s.archive.append("Mia / »Ich höre die Gäste unter dem Ostflügel. Er klingt wie Papa.«|Mia / “I hear the guests under the east wing. He sounds like Dad.”")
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
	if action=="light":
		return "Licht an|Lights on"
	if action=="door" and arg==13 and s.special and not s.special.opened:
		return "13 / Verriegelt|13 / Sealed"
	var event=H.action(self,action,id,arg)
	if event!=null:
		return event
	if action in ["deal","risk"]:
		var offer=E.quote(s,action=="risk")
		if E.accept(s,offer):
			H.task(s,"deal")
			logline("Filmteam vor Ort. 144 s bis Abreise.|Crew on location. 144 s until departure.")
			return OKAY
		return "Ab Tag 4: Busplatz, 3,25 Sterne, 5 freie Zimmer, 144 s.|From day 4: bus bay, 3.25 stars, 5 free rooms, 144 s."
	if action=="serve" and s.job and not s.job.done and ("diner" in s.up or s.job.risk):
		var need=s.job.rooms.size()
		if s.goods<need:
			return "Zu wenig Waren. Bestelle im Lager.|Too few goods. Order in storage."
		s.goods-=need
		s.job.done=true
		return "Crew versorgt|Crew served"
	if action=="stop" and s.day>1:
		s.flags.stop=true
		return OKAY
	if action=="bed" and arg in range(1,17) and s.rooms[arg]=="broken":
		E.book(s,-45)
		s.rooms[arg]="dirty"
		return "Repariert. Jetzt Wäsche wechseln.|Fixed. Change sheets now."
	if action=="phone" and s.phone=="copy":
		s.phone=""
		logline("01 / »Warum hat der Mann vor meiner Tür meinen Schlüssel?«|01 / “Why does the man outside have my key?”")
		spawn(true)
		return OKAY
	if action=="phone" and s.complaint>0:
		s.complaint=0
		E.book(s,-18)
		E.rating(s,0.12)
		return "Beschwerde gelöst. −18 €|Complaint resolved. −€18"
	if action=="phone" and s.whisper:
		var message=s.whisper+"   /   3 … 2 … 1 …"
		s.whisper=""
		return message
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
	if action=="linen" and str(item)=="" and s.linen>0:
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
	if action=="door" and arg in range(1,17) and (s.rooms[arg]!="closed" or (arg==13 and s.special)):
		s.doors[arg]=not s.doors.get(arg,false)
		return OKAY
	if action=="bed" and arg in range(1,17) and str(item)=="linen" and s.rooms[arg]=="dirty":
		s.rooms[arg]="free"
		s.bags.erase(id)
		E.rating(s,0.04)
		return "Frisch bezogen|Fresh sheets"
	if action=="take" and arg==13 and s.special:
		return "13 ist für den Nachtgast reserviert.|13 is reserved for the night guest."
	if action=="take" and str(item)=="" and not s.locked and arg in range(1,17) and s.rooms[arg]=="free":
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
				H.task(s,"safe")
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
			G.assign(w,item,"shop" in s.up and s.goods>0)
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
				s.archive.append("01 / "+old.name+" → A. Niemand")
				E.rating(s,-0.6)
				return OKAY
	if action=="skip" and can_skip():
		settle()
		return OKAY
	return "Derzeit nicht möglich|Not possible now"

func can_skip():
	if s.job or waiting() or s.phone or s.outage or s.complaint or s.threat or s.scene.has("stolen"):
		return false
	if s.day==1 and not s.loop:
		return s.count>=2 and (s.count>=3 or occupant(1).is_empty())
	return (s.scene.main and s.t>=s.scene.end and (s.count>=E.demand(s) or s.flags.get("stop") or s.t>=610))

func settle():
	if s.phase!="night":
		return
	if s.job:
		E.finish(s)
	if s.special and not s.special.opened:
		E.book(s,s.special.fee)
	if s.scene.has("stolen"):
		s.rooms[s.scene.stolen]="dirty"
		E.book(s,-95)
	if s.complaint:
		E.rating(s,-0.23)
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
	if s.day==1 and not s.flags.get("safe",false) and s.archive and s.archive[-1].contains("Niemand"):
		logline("Gästebuch geändert. Der alte Name ist verschwunden.|Register altered. The old name has vanished.")
	s.phase="final" if s.day>=14 and not s.loop else "morning"
	s.rng=rng.state
	checkpoint.emit()

func next_day():
	s.day+=1
	s.phase="night"
	s.t=0.0
	s.income=0
	s.cost=0
	s.cash+=s.reserve
	s.reserve=0
	s.count=0
	s.next=42.0 if s.day>=4 else 2.0
	s.phone=""
	s.guests.clear()
	s.doors.clear()
	s.flags.clear()
	s.whisper=""
	s.job={}
	H.plan(self)
	if s.day>=3 and s.day%3==0:
		var n=s.rooms.find("dirty")
		if n>0:
			s.rooms[n]="broken"
	s.locked=false
	s.rng=rng.state
	checkpoint.emit()

func business(dt):
	if s.job and s.t>=s.job.end:
		var earned=E.finish(s)
		logline("Filmteam abgereist. %d €|Crew checked out. €%d"%[earned,earned])
	if s.scene.get("service",0)>s.t:
		return
	s.scene.service=s.t+1.0
	if "maid" in s.up and s.t>=s.scene.get("clean",0) and "dirty" in s.rooms:
		if s.linen==0 and s.cash>=E.LINEN:
			command("sheets")
		if s.linen>0:
			var n=s.rooms.find("dirty")
			s.rooms[n]="free"
			s.linen-=1
			s.scene.clean=s.t+9
	var g=waiting()
	if g.get("state")=="wait" and not g.clone:
		var free=s.rooms.find("free")
		if free==13 and s.special:
			free=s.rooms.find("free",14)
		if free>0 and "clerk" in s.up and g.wait>=6 and not s.locked and "free" in s.rooms and g.budget>=E.room_rate(s) and not g.checked:
			command("inspect",-1,g.id)
			command("pay",-1,g.id)
			command("take",-1,free)
			command("give",-1,g.id)
		elif g.wait>165 and s.day>1:
			evict(g)
			E.rating(s,-0.25)
			logline("Gast abgereist. Wartezeit zu lang.|Guest left. Wait too long.")
	for p in s.guests:
		if p.state=="stay" and not p.served:
			p.served=true
		if p.state=="stay" and not p.has("called"):
			p.called=true
			if p.id==1 and s.day>1:
				s.complaint=p.room
				logline("Zimmer %02d / Beschwerde am Telefon.|Room %02d / Complaint on the phone."%[p.room,p.room])
				ring()
