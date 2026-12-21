extends RefCounted

const COST = {"beds":190,"shop":140,"camera":160,"parking":280,"diner":420,"power":350,"maid":650,"clerk":850,"wing":380}
const NAMES = {"beds":"Federbetten|Bedding","shop":"Kiosk|Kiosk","camera":"Flurkameras|Hall cameras","parking":"Busparkplatz|Bus bay","diner":"Diner|Diner","power":"Notstrom|Generator","maid":"Reinigung|Cleaner","clerk":"Empfang|Receptionist","wing":"2 Zimmer|2 rooms"}
const RATES = [80,120,180,240]
const STOCK = 32
const LINEN = 20

static func budget(s):
	return 105+int((s.stars-3)*45)+int(s.up.has("beds"))*55+int(s.day/3.0)*15

static func room_rate(s):
	return RATES[s.rate]

static func book(s,amount):
	s.cash+=amount
	if amount>0:
		s.income+=amount
	else:
		s.cost-=amount

static func buy(s,key):
	if not COST.has(key) or s.cash<COST[key] or s.up.has(key):
		return false
	if key=="wing":
		var found=0
		for i in range(1,17):
			if s.rooms[i]=="closed":
				s.rooms[i]="free"
				found+=1
				if found==2:
					break
		if not found:
			return false
	else:
		s.up.append(key)
		if key=="shop":
			s.goods+=8
	book(s,-COST[key])
	return true

static func upkeep(s):
	return 38+int(s.up.has("maid"))*130+int(s.up.has("clerk"))*170+int(s.up.has("diner"))*50

static func rating(s,delta):
	s.stars=clampf(s.stars+delta,1,5)

# A coach carries a production crew. Quotes are per suite, inclusive of
# location hire. A maximum of two 144-second blocks fit in one shift.
const BLOCK=144.0
const CREW_RATE=1980
const FOOD_RATE=370
const MIN_STARS=3.25
const PREMIUM=1.45
const HOLD=0.05

static func demand(s):
	return 2 if s.day==1 else (6 if s.day<4 else 3+int(s.stars>=4)+(mini(6,int(s.day/4.0)) if s.loop else 0))

static func quote(s,risk):
	var ids=[]
	for i in range(1,17):
		if s.rooms[i]=="free" and i!=13:
			ids.append(i)
	var limit=mini(12+int(s.loop)*3,5+int((s.stars-MIN_STARS)*6))
	ids.resize(mini(ids.size(),maxi(0,limit)))
	var n=ids.size()
	var gross=roundi(n*CREW_RATE*(PREMIUM if risk else 1.0))
	var food=n*FOOD_RATE if "diner" in s.up else 0
	return {"rooms":ids,"gross":gross,"food":food,"risk":risk,"end":s.t+BLOCK,"done":false}

static func accept(s,offer):
	if s.day<4 or s.stars<MIN_STARS or "parking" not in s.up or s.job or s.flags.get("waves",0)>=2 or offer.end>715 or offer.rooms.size()<5:
		return false
	s.job=offer
	s.flags.waves=s.flags.get("waves",0)+1
	for n in offer.rooms:
		s.rooms[n]="full"
	return true

static func finish(s):
	var j=s.job
	var amount=j.gross
	if j.done:
		amount+=j.food
	elif j.risk:
		amount=-int(j.gross*0.25)
		rating(s,-0.5)
	var withheld=roundi(maxi(0,amount)*HOLD)
	s.reserve+=withheld
	book(s,amount-withheld)
	for n in j.rooms:
		s.rooms[n]="dirty"
	rating(s,0.12 if amount>0 else 0)
	s.job={}
	return amount-withheld
