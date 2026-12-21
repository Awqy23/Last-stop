extends RefCounted
const E=preload("res://game/economy.gd")
const L=preload("res://game/layout.gd")
const RULES=["copy","porter","power","walker","13","porter","power","walker","copy","13","power","walker","porter","13"]
const TASKS=[
	"Vergleiche Antons Koffer.|Compare Anton’s suitcase.",
	"Büro links: Spiele Mias Kassette ab.|Left office: Play Mia’s tape.",
	"Trenne den Ostkreis am Kasten links außen.|Isolate the east circuit on the left outside.",
	"Buche einen Filmdreh im Kassenbuch.|Book a film crew in the ledger.",
	"Prüfe Zimmer 13 um 03:00.|Check 13 at 03:00.",
	"Verriegle das Schlüsselbrett.|Lock the key board.",
	"Prüfe Papas Foto im Büro.|Examine Dad’s photo in the office.",
	"Öffne das Gitter hinter Zimmer 09.|Open the gate behind room 09.",
	"Lies die Rechnungen im Keller.|Read the basement invoices.",
	"Vergleiche das Klopfen mit dem Band.|Compare the knocks to the tape.",
	"Prüfe die Namen am Ostarchiv.|Check the east archive names.",
	"Suche Mia im Keller hinter 09.|Find Mia downstairs behind 09.",
	"Sichere das Gästebuch am Schreibtisch.|Secure the register in the office.",
	"Entscheide dich am Morgen.|Make your choice at dawn."]
const SMALL=[
	"Anruf aus einem leeren Zimmer. Es zählt rückwärts.|An empty room calls, counting backwards.",
	"Nasse Abdrücke führen zur Theke. Keine führen weg.|Wet prints lead to the desk. None lead away.",
	"Auf dem Familienfoto steht jetzt ein Gast.|A guest now stands in the family photo.",
	"Ein Auto fährt vorbei. Im Radio singt Mia.|A car passes. Mia is singing on its radio.",
	"Das Rohr unter dem Flur klopft zweimal.|The hall pipe knocks twice.",
	"Im Gästebuch trocknet frische Tinte.|Fresh ink dries in the ledger.",
	"Ein Schlüssel dreht sich von selbst.|A key turns by itself.",
	"Eine Gardine raschelt im leeren Zimmer.|A curtain stirs in the empty room.",
	"Die Spieluhr läuft im Büro.|The music box plays in the office.",
	"Ein Koffer fällt im Flur um.|A suitcase falls in the hall.",
	"Kälte im Treppenhaus. Für Sekunden verstummt der Regen.|The stairs turn cold. The rain goes silent.",
	"Die Glocke klingelt unter dem Tresen.|The bell rings under the desk."]
const CUES=["ring","gravel","keys","motor","pipe","wood","keys","cloth","song","pipe","silence","bell"]
const ENDINGS={
	"home":"Heimfahrt   /   Mia klopft kurz, kurz, lang. Das Buch brennt. Ihr fahrt gemeinsam in die Sonne.|Homebound   /   Mia taps short, short, long. The book burns. You drive into the sun together.",
	"paid":"Bezahlt   /   Die Tasche ist leer. Mia schläft neben dir. Aus dem Kofferraum kommt ihr Klopfen.|Paid   /   The bag is empty. Mia sleeps beside you. Her knock comes from the trunk.",
	"owner":"Der neue Besitzer   /   Du unterschreibst. Im ersten leeren Feld steht bereits deine Handschrift.|New owner   /   You sign. The first empty line already bears your handwriting.",
	"evac":"Evakuierung   /   Die Gäste sind in Sicherheit. Ein Platz im Bus bleibt für Mia frei.|Evacuation   /   The guests are safe. One seat on the bus stays empty for Mia.",
	"late":"Ausgebucht   /   06:01. Die nächste Reservierung trägt deinen Namen. Zimmer 13.|No vacancy   /   06:01. The next booking is in your name. Room 13."}

static func plan(sim):
	var s=sim.s
	s.incident=RULES[sim.rng.randi_range(1,7)] if s.loop else RULES[s.day-1]
	s.scene={"minor":50.0,"main":false,"end":0.0,"washer":true,"hidden":[],"cool":0.0,"noise":0.0,"spot":Vector3.ZERO,"gate":false}
	s.threat={}
	s.isolated=false
	s.outage=false
	s.meter=100.0
	s.special={}
	s.complaint=0
	if s.incident=="13":
		s.special={"real":sim.rng.randf()>0.5,"knock":false,"opened":false,"fee":30*E.room_rate(s)}
		sim.logline("13 / 30× bei geschlossener Tür bis 06:00. Um 03:00 genau zuhören.|13 / 30× for a closed door until dawn. Listen at 03:00.")
	if s.day>1:
		sim.logline(TASKS[mini(s.day-1,13)])

static func evidence(sim,k,msg):
	if k not in sim.s.clue:
		sim.s.clue.append(k)
		sim.s.archive.append(msg)
	sim.logline(msg)

static func task(s,k):
	if k==["safe","tape","isolate","deal","listen","toggle","photo","gate","invoice","listen","archive","mia","book","choice"][mini(s.day-1,13)] and not s.flags.get("task"):
		s.flags.task=true
		E.rating(s,0.12)

static func minor(sim):
	var s=sim.s
	var sc=s.scene
	var i=sim.rng.randi_range(0,11)
	while i in s.history:
		i=(i+1)%12
	if s.history.size()==11:
		s.history.clear()
	else:
		s.history.append(i)
	var n=sim.rng.randi_range(1,16)
	sc.minor=s.t+sim.rng.randf_range(92,144)
	sc.minor_id=i
	sc.minor_room=n
	sc.fade=s.t+24
	if i==6:
		for j in range(1,17):
			var k=1+(n+j-1)%16
			if s.rooms[k]=="free":
				s.doors[k]=not s.doors.get(k,false)
				n=k
				break
	if i==5:
		s.archive.append("%02d   /   …   /   %02d:00"%[n,sim.rng.randi_range(0,5)])
	var at=L.hall(n)
	match i:
		0:
			var empty=s.rooms.find("free")
			if empty<1:
				empty=s.rooms.find("dirty")
			if empty<1:
				empty=s.rooms.find("closed")
			s.whisper="%02d"%maxi(0,empty)
			at=Vector3(1.7,1,-13)
		1,5,11: at=Vector3(0,1,-13)
		2,8: at=Vector3(-8,1,-15)
		3: at=Vector3(0,1,25)
		6: at=L.BOARD
	sim.sound.emit(CUES[i],at)
	sim.logline(SMALL[i])

static func trigger(sim):
	var s=sim.s
	var sc=s.scene
	sc.main=true
	sc.end=s.t+85
	match s.incident:
		"porter":
			sim.logline("CAM 01 / Hinter dem Tresen. Schließ das Brett ab, bevor du gehst.|CAM 01 / Behind the counter. Lock the rack before leaving.")
			sim.ring("keys")
		"power":
			sim.logline("Zähler rückwärts. Ostkreis außen links trennen!|Meter reversing. Isolate east outside on the left!")
			sim.ring("buzz")
		"walker":
			s.threat={"pos":Vector3(-8,0,13),"dest":Vector3(0,0,3),"alert":0.0,"yaw":0.0,"step":0.0}
			sim.logline("Der Blinde hört dich. Strg schleichen. Wäsche aus, Glocke per Kamera oder Spind.|He hunts by sound. Ctrl to sneak. Shut off washers, ring via CCTV or hide.")
			sim.ring("pipe")
		"copy":
			if not sim.occupant(1).is_empty() and sim.waiting().is_empty():
				s.phone="copy"
				sim.ring()
			else:
				sc.main=s.t>365
				if sc.main:
					sc.end=s.t+1
		"13":
			s.special.knock=true
			sim.sound.emit("song" if s.special.real else "wrong",L.door(13))
			sim.logline("13 / »Bitte, ich bin’s!«   • • —|13 / “Please, it’s me!”   • • —" if s.special.real else "13 / »Bitte, ich bin’s!«   — • •|13 / “Please, it’s me!”   — • •")

static func tick(sim,dt):
	var s=sim.s
	var sc=s.scene
	if s.day==1 and not s.loop and s.incident=="copy":
		sc.main=s.count>=3
		return
	if not sc.main and s.t>=(450 if s.incident=="13" else 115):
		trigger(sim)
	if s.t>=sc.minor and (not sc.main or s.t>sc.end) and absf(s.t-(450 if s.incident=="13" else 115))>35:
		minor(sim)
	if sc.main and s.t<sc.end:
		match s.incident:
			"power":
				if not s.isolated:
					s.meter-=dt*2
					if s.meter<=0 and not s.outage:
						s.outage="power" not in s.up
						s.isolated=not s.outage
						sim.logline("Überspannung! Prüfe den Kasten.|Surge! Check the breaker.")
						E.book(s,-140)
			"porter":
				var attended=false
				for p in sim.people.values():
					if p.pos.distance_to(L.DESK)<5:
						attended=true
				if not attended and not s.locked and s.t>sc.end-55 and not sc.has("stolen"):
					var n=s.rooms.find("free")
					if n>0:
						sc.stolen=n
						s.rooms[n]="held"
						s.archive.append("%02d / ∅   00:00   [CAM 01]"%n)
						sim.ring("keys")
			"walker":
				hunt(sim,dt)
	elif s.threat:
		s.threat.clear()
		sim.logline("Die Schritte sind weg.|The footsteps fade.")

static func hunt(sim,dt):
	var s=sim.s
	var t=s.threat
	var sc=s.scene
	if not t:
		return
	t.alert-=dt
	if sc.noise>s.t:
		t.dest=Vector3(0,0,-7.7) if t.pos.z> -7.65 and absf(t.pos.x)>0.20 else sc.spot
		t.alert=2.0
	else:
		for id in sim.people:
			var p=sim.people[id]
			if id in sc.hidden or p.quiet or not p.moving or p.pos.distance_to(t.pos)>14:
				continue
			if sim.clear_line(t.pos,p.pos):
				t.dest=p.pos
				t.alert=3.0
				break
		if t.alert<=0:
			if not sc.washer:
				t.dest=Vector3(-8,0,14)
			elif t.pos.z> -7.65:
				t.dest=Vector3(0,0,-7.7)
			elif t.pos.z> -10.8:
				t.dest=Vector3(0,0,-11)
			elif t.pos.x<5.4:
				t.dest=Vector3(5.6,0,-11)
			else:
				t.dest=Vector3(5.4,0,-14.5)
	var dir=t.dest-t.pos
	t.yaw=atan2(dir.x,dir.z)
	var next=t.pos.move_toward(t.dest,dt*(3.74 if t.alert>0 else 1.65))
	if sim.clear_line(t.pos,next+dir.normalized()*0.22):
		t.pos=next
	t.step-=dt
	if t.step<=0:
		t.step=0.46
		sim.sound.emit("heavy",t.pos)
	for id in sim.people:
		var p=sim.people[id]
		if id not in sc.hidden and t.alert>0 and p.pos.distance_to(t.pos)<1.02 and sim.clear_line(t.pos,p.pos):
			E.book(s,-120)
			sim.logline("Der Wanderer zerreißt deine Tasche. −120 €|The walker tears your bag. −€120")
			t.clear()
			sc.end=s.t
			return

static func action(sim,a,id,arg):
	var s=sim.s
	var sc=s.scene
	if a in ["tape","photo","book","toggle"]:
		task(s,a)
	match a:
		"tape":
			evidence(sim,"tape","Mias Band / Kurz, kurz, lang. »Den Vertrag im Keller verbrennen.«|Mia’s tape / Short, short, long. “Burn the contract in the basement.”")
			sim.ring("song")
		"photo":
			evidence(sim,"photo","Foto / Mia mit Papas Buch. Hinter 09 führt eine Rampe hinab.|Photo / Mia holds Dad’s book. A ramp leads down behind 09.")
		"book":
			evidence(sim,"book","Gästebuch / Für jeden bezahlten Namen verschwindet ein Mensch.|Register / One person vanishes for each name sold.")
		"gate":
			if s.day<8:
				return "Versiegelt bis Tag 8|Sealed until day 8"
			sc.gate=true
			task(s,a)
		"invoice","archive":
			if not sc.gate:
				return ""
			task(s,a)
			evidence(sim,"contract","Rechnung 13 / Vater verkauft Identitäten. Mia lebt. Ihr Zeichen ist • • —.|Invoice 13 / Father sells identities. Mia lives. Her sign is • • —.")
		"mia","false_knock":
			if s.day<12 or not sc.gate:
				return "Erst ab Nacht 12 hörst du sie.|Listen again on night 12."
			if a=="mia" and "contract" in s.clue and s.clue.size()>=3:
				evidence(sim,"mia","Mia antwortet richtig. Am letzten Morgen den Vertrag verbrennen.|Mia answers correctly. Burn the contract on the final morning.")
				task(s,a)
			else:
				return "Keine Antwort. Sichere drei Beweise, darunter die Rechnung.|No answer. Collect three clues, including the invoice."
		"bell":
			sc.spot=Vector3(0,0,-10.65)
			sc.noise=s.t+11
			sim.ring("bell")
		"washer":
			sc.washer=not sc.washer
			return "Maschinen an|Washers on" if sc.washer else "Maschinen aus|Washers off"
		"hide":
			if id in sc.hidden:
				sc.hidden.erase(id)
			else:
				sc.hidden.append(id)
		"isolate":
			if s.incident=="power" and sc.main and not s.isolated:
				s.isolated=true
				s.outage=false
				s.complaint=9
				task(s,a)
				sim.logline("Ostflügel dunkel. Beschwerde am Telefon.|East wing dark. Complaint on the phone.")
		"reset":
			if s.outage:
				s.outage=false
				s.isolated=true
				sim.ring("buzz")
		"audit":
			if sc.has("stolen"):
				s.rooms[sc.stolen]="free"
				sc.erase("stolen")
				sc.end=s.t
				sim.logline("Falschen Eintrag gestrichen.|False entry cancelled.")
		"listen":
			if s.special.get("knock",false):
				task(s,"listen")
				return "• • —" if s.special.real else "— • •"
		"open13":
			if s.special and not s.special.opened:
				s.special.opened=true
				s.doors[13]=true
				if s.special.real and s.special.knock:
					evidence(sim,"contract","Mias Kopie / Der Vertrag bindet ihre Identität. • • —|Mia’s copy / The contract binds her identity. • • —")
				else:
					s.incident="walker"
					trigger(sim)
					E.rating(s,-0.28)
		_:
			return null
	return "✓"
